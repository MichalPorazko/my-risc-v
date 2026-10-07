# Memory access semantics and cache/AXI component boundary

This is an independent component library, not a replacement CPU or a completed cache.
The existing pipeline, cache RTL, cache geometry and top-level Makefile are unchanged.
Compile packages in this order: rv32_memory_pkg, memory_access_pkg, memory_axi_pkg.
The new code lives in rtl/memory_system; tests are separate from the legacy build.

## Run

```
bash test/memory_system/run.sh
```

Requires Verilator with --binary and --timing, and a C++ build toolchain. The script
compiles two assertion-enabled SV testbenches. Its logs are in build/memory_system.
The cached-path responder in the access test is a MODEL, not a tested cache controller.

## Vocabulary and types

A load/store/fetch is an operation. Cacheability belongs to the effective attributes
of the address being accessed; it is not another RISC-V opcode and not inferred from
the stored data. memory_access_t combines operation, original physical byte address,
size, lane-positioned store data, strobes, and memory_attributes_t.

memory_kind_t distinguishes normal cached memory, normal uncached memory, device
register space, and invalid mappings. Normal uncached RAM still stores ordinary data;
this requester must reach the downstream system instead of reusing a local cached copy.

memory_attributes_t is INPUT to this library. A platform region/PMA mechanism must
produce it and combine it with protection/translation checks. No PMA checker is added.
The three memory kinds are deliberately a small effective-policy profile, not all PMA,
PMP, MMU, memory-ordering, atomicity or AXI attribute choices.

New packages reuse the existing 32-bit data and 34-bit physical address types. The
transport profile is little-endian, naturally aligned, byte/halfword/word operations,
one outstanding access, no AMOs or exclusives, and no RVC fetch assembly. Generic
buffers independently parameterize beat/line sizes and payload/context types.

The existing memory_beat_request_t discards original access size and describes an
aligned word. It MUST NOT be directly used to launch narrow device reads. Use the
new memory_access_t before any speculative widening/splitting. Existing cached LSU
windows can remain behind an explicit native-to-cache adapter. No such adapter is
silently connected here.

## Structure

```
Native request + effective attributes + safe_to_issue
                         |
                 memsys_request_router
                  /                  
      cached native port       bypass native port
      (future cache)                  |
                              memsys_uncached_axi
                                     |
                          exact-size AXI4 manager
```

memsys_frontend wires these blocks. The cache port is EXPOSED, not a stub that silently
completes operations. A future cached AXI engine and the uncached manager must join
through a real AXI mux with correct response routing and AW/W association. They must
not be wired together. The one-outstanding frontend serializes architectural requests;
it does not globally order independently active I-cache, DMA or background writebacks.

safe_to_issue_i means the request is on a non-speculative path with required older
operations resolved. It is NOT a requirement to wait until this same load/store has
already retired (that would deadlock). All stores and device accesses require it.
A system may be more conservative for normal loads too. An accepted request cannot
be canceled by withdrawing VALID or by a branch flush; its response must be drained.
The upstream stage is responsible for not resending an already accepted instruction.

## Exact access example

For an unsigned byte load at device address 0x10000002:

- Native operation MEM_LOAD, size MEM_SIZE_BYTE, kind MEM_DEVICE.
- No cache lookup, allocation or refill. Do not align the address to a line or word.
- ARADDR=0x10000002, ARLEN=0, ARSIZE=0, ARBURST=INCR, ARCACHE=0000.
- Wait for the R-channel handshake. On this 32-bit lane-positioned interface the
  selected byte is RDATA[23:16]. The LSU extracts and zero/sign-extends it.
- A second byte load must initiate a second device access, not reuse the first value.

For a byte store of 0x55 to the same address: AWADDR unchanged, AWLEN=0, AWSIZE=0,
WDATA=0x00550000, WSTRB=0100 and WLAST=1. AW and W handshakes are independent. The
engine waits for B before reporting the native completion; it does not post writes.
Unsupported widths/misalignment/device execution are rejected without AXI traffic.
A downstream bridge must preserve the target's register semantics. AXI4-Lite lacks
ARSIZE; do not assume it preserves a byte-read intent for arbitrary register layouts.

For a 32-byte RAM-line refill on a 32-bit beat interface, use line-aligned address,
eight beats and word size (AxLEN=7, AxSIZE=2). memsys_transfer_shape demonstrates
that selection and explicitly disallows a line request for a device/uncached access.
For writeback its input address must be the SAVED VICTIM ADDRESS, not the missed
request's address. The caller must check permissions/properties for the entire line,
keep lines within one uniform region, and prevent cacheable/uncacheable aliases.
Line shape defaults are EXAMPLES, not changes to the repository's cache geometry.

## AXI versus local cache attributes

memory_axi_pkg uses these initial outgoing mappings:

| Native kind | AxCACHE | Meaning |
|---|---|---|
| MEM_DEVICE | 0000 | Device Non-bufferable |
| MEM_NORMAL_UNCACHED | 0010 | Normal Non-cacheable Non-bufferable |
| MEM_NORMAL_CACHED | 1111 | Write-back Read and Write Allocate |

The local L1 allocation decision is separate from permissions/hints to downstream
components. In AXI4 AxCACHE[1] is Modifiable, not a direct local-cache enable bit.
Setting ARCACHE=0000 cannot undo an extra read the CPU already issued. The native
router and transfer size logic must prevent that extra read in the first place.
AxPROT contains instruction/data, security and privilege information, not UART opcodes.
The nonsecure field must follow the system's security convention; it is not a synonym
for RISC-V U-mode. LOCK is zero; the library is not an atomic/coherent AXI extension.
The record fields can be explicitly mapped to PULP AXI_BUS / typedef macros in a
separate adapter; these standalone record types do not import/vendor PULP's library.

## Separate completion concepts

memory_events_t contains independent handshake pulses: request accepted, bus
transaction completed, response accepted. They are not a universal progression:
a cache-hit load/store need not produce a bus transaction at all.
memory_response_t.source distinguishes local-cache completion, external-access
completion, and rejected requests. Device-task completion is a DEVICE protocol
(status/interrupt) and deliberately is not invented as an AXI event.

The uncached engine's states distinguish address transmission, read response, the two
independent write sends, write response, and held native response. It drains malformed
extra read beats, flags errors and waits for LAST; a permanently broken target can
still hang the port. No timeout, bus-isolation or reset-recovery protocol is implemented.
Reset must be coordinated with the interconnect; resetting only this block with live
transactions is not a cancellation mechanism.

## Buffers and ownership

memsys_refill_buffer collects native beats into a line, preserves an opaque context
record, holds completion under backpressure and accumulates errors. Early/missing
LAST causes an errored result; excess beats are drained without overwriting memory.
Never install a result with error_o=1. Old RAM contents are irrelevant before a complete,
non-error line. Data bits intentionally have no reset; control and validity do.

memsys_writeback_buffer snapshots a dirty line and context, issues a command followed
by beats, and retains that copy until successful external completion. Failure enters a
sticky FAILED state. It must not free the data at the last outgoing beat. retry_i is an
EXPLICIT recovery decision, not a policy to repeat writes to devices. Device stores
never enter this buffer. For a first blocking cache keep the original victim reserved
until success. Letting it be reused early requires extra forwarding/hazard rules.

memsys_rv_fifo is a registered, parameterized FIFO. At DEPTH=2 it can cut an AXI channel's
combinational path. It is not a zero-latency fall-through skid buffer. Use separate
instances for AW/W/B/AR/R as necessary and tie flush_i LOW for all AXI channels. Do not
flush accepted AXI transfers on a branch redirect. The FIFO's full state conservatively
introduces an input bubble on recovery; this is an explicit timing/throughput tradeoff.

memsys_instruction_queue specializes the FIFO for already assembled 32-bit instruction
records. Redirect flushes the queue. The frontend still must suppress stale responses
from earlier fetches (for example by a generation/epoch tracker or by draining before
restart). The queue alone does not solve in-flight-fetch cancellation.

## Fences, cleaning and late errors

fence_request_t represents predecessor/successor I/O/memory sets, not an AXI command.
cache_maintenance_request_t separately represents clean, invalidate, and clean+invalidate.
No fence or cache-maintenance CONTROLLER is implemented by these records.
For a conservative first implementation stall younger selected operations, finish older
outstanding accesses to the required observation point, then acknowledge the fence.
This need not flush every dirty line. A noncoherent DMA handoff additionally requires
cache synchronization/cleaning before the doorbell, or a suitable uncached/coherent
buffer policy. A fence alone does not supply data the DMA cannot observe.

writeback_fault_t records a failed line's address and bus response. A later writeback
can fail after the original store retired. Do not pretend that failure is a precise
exception for that retired store. Retain data, block unsafe progress and use an explicit
platform machine-error/recovery policy. The writeback buffer provides retention/sticky
failure; platform reporting, recovery and architectural exception delivery remain work.
A successful local store response is not a persistence guarantee.

## Sources to study beside the code

- Arm AMBA AXI/ACE IHI0022H, A3.3/A3.4 (handshakes and transfer sizes), A4.3/A4.4
  (attributes), B1 (AXI4-Lite):
  https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/IHI0022H_amba_axi_protocol_spec.pdf
- RISC-V machine ISA, Physical Memory Attributes:
  https://docs.riscv.org/reference/isa/v20260120/priv/machine.html
- RISC-V base ISA, Memory Ordering Instructions:
  https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html
- RISC-V cache management operations:
  https://docs.riscv.org/reference/isa/v20260120/unpriv/cmo.html
- Linux device I/O and DMA APIs:
  https://docs.kernel.org/driver-api/device-io.html
  https://docs.kernel.org/core-api/dma-api-howto.html
- Ultraembedded: top_cache_axi/src_v/dcache_mux.v, dcache_if_pmem.v, dcache.v.
  https://github.com/ultraembedded/riscv/tree/master/top_cache_axi/src_v
  Study the native cached/uncached split; its simplified fixed-width bus interface is
  not a general guarantee for every narrow side-effecting register layout.
- Wally: src/ebu/ahbcacheinterface.sv (cached versus uncached sizes; FetchBuffer).
  https://github.com/openhwfoundation/cvw/blob/main/src/ebu/ahbcacheinterface.sv
- PULP: axi_pkg.sv (memory attributes), axi_cut.sv / axi_cut_intf (channel cuts).
  https://github.com/pulp-platform/axi

This component slice is not yet wired into the CPU, a complete cache, a full line-burst
AXI engine, or the ASIC flow. Directed simulation is useful evidence, not formal proof,
whole-SoC validation, Linux capability, PPA measurement or IHP synthesis signoff.
