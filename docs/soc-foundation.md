# SoC foundation: fixed map and a two-entry AXI read tracker

## Status and scope

This is a standalone learning increment, not a replacement for the running CPU
or an integrated Linux-capable SoC. The existing source lists, top levels,
`rtl/SoC/memory_map.sv`, and unfinished `rtl/defines/axi.svh` are unchanged.
The latter currently mixes AXI declarations with Cheshire examples. Also,
`AXI_Cache_Interface.sv` currently contains an AHB module despite its filename.

New synthesizable RTL is intentionally split into two independently testable
blocks: `soc_address_decode` and `axi_read_tracker`. Neither instantiates a
memory, peripheral, AXI crossbar, cache, MMU, or complete AXI manager.

Run the directed SystemVerilog tests with Verilator 5.x:

```sh
bash scripts/test_soc_foundation.sh
```

The script uses an explicit source list, not the whole project's draft RTL.
The GitHub Actions workflow runs the same command. No GDS, timing closure,
formal proof, full-core regression, or Linux boot is claimed by this increment.

## Proposed fixed physical address map

`rtl/defines/soc_map_pkg.sv` is the source of truth for this increment.
Every range is **[start, end)**: start included, end excluded.
These are *reservations*, not claims that the devices already exist.
Optional unimplemented targets must go to an error responder in a future SoC.

| Target | Start | Exclusive end | Size | Intent |
|---|---:|---:|---:|---|
| Boot ROM | 0x00001000 | 0x00005000 | 16 KiB | Initial boot code |
| SRAM | 0x00010000 | 0x00020000 | 64 KiB | Scratch/boot memory |
| CLINT-compatible registers | 0x02000000 | 0x02010000 | 64 KiB | RV32 timer/MSIP access |
| PLIC-compatible registers | 0x0c000000 | 0x10000000 | 64 MiB aperture | External interrupts |
| UART | 0x10000000 | 0x10001000 | 4 KiB | Byte-access 16550-style intent |
| SPI | 0x10040000 | 0x10041000 | 4 KiB | Reuse existing peripheral IP |
| GPIO | 0x10060000 | 0x10061000 | 4 KiB | Reuse existing peripheral IP |
| DMA control | 0x10070000 | 0x10071000 | 4 KiB | Later extension |
| I3C control | 0x10080000 | 0x10090000 | 64 KiB aperture | Later extension |
| Biosignal control | 0x10090000 | 0x10091000 | 4 KiB | Educational digital peripheral |
| Main RAM | 0x80000000 | 0x82000000 | 32 MiB | Simulation model, later external RAM |

The PLIC and I3C apertures do not allocate RAM of those sizes. Actual device
register offsets and compatibility must be validated when selecting IP.
The initial 32 MiB main-RAM capacity is a planning choice, not a measured Linux
memory requirement or a promise to implement 32 MiB of on-chip IHP SRAM.

## What the decoder does

The package describes destinations and a small PMA subset: readable, writable,
executable, cacheable, idempotent, and supported aligned access sizes. UART
allows byte accesses; other proposed MMIO blocks allow word accesses. RAM
allows byte, halfword, and word accesses. All proposed MMIO is uncached,
non-executable, and conservatively treated as non-idempotent.

The decoder returns a hit, target ID, local byte offset, attributes, and
`access_ok`. An address can hit a region but fail its access checks. The caller
must check BOTH hit and access_ok, raising an appropriate access/misalignment
exception or bus error rather than issuing a forbidden access. A downstream
peripheral still validates its own register offsets and read/write permissions.
This is NOT the complete privileged-architecture protection logic.

It checks one naturally aligned access. It does not validate AXI bursts,
4-KiB boundaries, atomics, process permissions, PMP, or split misaligned
requests. Do not connect an arbitrary AXI AxSIZE by dropping its top bit:
explicitly reject unsupported sizes before conversion to mem_size_t.
An AXI4-to-AXI4-Lite bridge must preserve narrow-access and byte-lane semantics;
AXI4-Lite itself has no AxSIZE signal.

Widths are different concepts:

* RV32 effective/virtual address: 32 bits.
* Physical address: the existing `rv32_memory_pkg::paddr_t` is 34 bits.
* AXI data: planned 32 bits; this does not constrain AXI addresses to 32 bits.
* Access size: 1, 2, or 4 bytes, independently of aperture size.
* Local peripheral offset: address minus the decoded base.

All initial regions are below 4 GiB, but upper PA bits are checked rather than
silently truncated. The testbench checks that 0x1_80000000 cannot alias RAM at
0x80000000. The exclusive access-end calculation has an additional overflow bit.

## The transaction table, step by step

`axi_adapter_pkg.sv` defines descriptive packed types. Each of two slots stores
valid/issued state, physical address, owner, request token, beat index, expected
last beat, and accumulated response error. The 2-bit AXI ID uses values 0 and 1
for these slots; IDs 2 and 3 are rejected, not truncated to a slot index.

1. `alloc_valid_i && alloc_ready_o` reserves a slot and saves metadata. Capture
   alloc_id_o at this edge; it is only a combinational allocation candidate.
2. The future adapter stores the corresponding AR payload in a register and
   holds ARVALID and all AR fields stable until ARREADY is sampled high.
3. `issue_valid_i` pulses on that AR handshake, with its saved issue_id_i.
4. A response lookup uses RID, not the order of requests. Thus slot 1 can
   complete while slot 0 is still waiting for a cache-line refill.
5. Beat state advances only on RVALID && RREADY. RLAST retires the slot on that
   handshake. Error responses and malformed RLAST are reported.

The interface intentionally requires allocation before issue, and issue before
response; the future registered AXI channel engine must respect that contract.
A freed slot becomes allocatable in the next cycle. There is no same-cycle
free-list bypass. Other slots can be allocated/completed concurrently.

This table does **not** buffer RDATA or generate AR/R handshakes. RREADY must
come from a sink that really can accept/store the beat. Metadata/error outputs
are meaningful with a known valid response. Consume final metadata at the
handshake before the entry is freed. A complete adapter must provide a way to
report/drain unknown-ID or malformed responses rather than deadlock the bus.
The sticky protocol_error_o is diagnostic, not a complete recovery mechanism.

A pipeline flush is not an AXI cancellation. Already issued requests must be
drained. This table has no kill/flush input; a later fetch wrapper must retain
ownership information and discard stale responses without reusing a live ID.
Reset is safe only with a coordinated reset/drain of the attached bus system.

A two-entry bus table is not a reorder buffer or a nonblocking cache. A blocking
five-stage pipeline may initially use one data request at a time while I/D
traffic or a DMA engine exercises bus concurrency. MMIO must not be speculated
or reordered merely because two slots are available.

### Next adapter increment

Add a registered AR request buffer and R response/refill buffering around this
table. Support aligned single-beat reads, then 8-beat 32-bit INCR refills. Reject
bursts crossing 4 KiB or region boundaries. Keep the CPU-side interface physical
and independent of AXI; both a cache-miss controller and uncached request path
can use it. Add a separate write path later: independent AW/W handshakes, W
bursts in AW order, and completion on B rather than on AW or W acceptance.

## Linux and device-tree direction

Target a deliberately configured RV32 Linux build with Sv32 rather than making
no-MMU Linux the final architecture. Plan RV32IMA + Zicsr + Zifencei, M/S/U,
required CSRs/traps/delegation, a timer, external interrupts, and a consistent
cache/fence implementation. Build the kernel and userspace for supported
extensions and a soft-float ABI if no F/D hardware exists. Compressed instructions
can be disabled consistently in firmware, kernel, and userspace.

A minimal Sv32 implementation can have small TLBs, a single page-table walker,
and ASIDLEN=0 with conservative TLB flushes. Preserve architectural semantics:
4 KiB pages and 4 MiB leaves, permission/reserved-bit checks, correct page/access
faults, SFENCE.VMA, and one of the specified A/D-bit schemes. Page-table reads
must observe CPU stores even when a write-back data cache exists. PTW accesses
are physical and must not recursively trigger the MMU.

The memory map routes physical addresses. Page tables, maintained by software
in ordinary RAM, translate virtual addresses. PMAs describe physical target
properties; PTE permissions and PMP answer different protection questions.
A global PTE mapping is not permission for every user process to access it.

A DTS describes the IMPLEMENTED platform; it does not create RTL. For example,
this is only a memory-node fragment for a parent using two address/size cells:

```dts
memory@80000000 {
    device_type = "memory";
    reg = <0x0 0x80000000 0x0 0x02000000>;
};
```

A bootable DTS additionally needs the CPU/ISA/MMU description, clocks/timebase,
interrupt topology, chosen console, enabled compatible peripherals, and any
reserved firmware memory. Disable/omit unimplemented devices. A simulation RAM
model can satisfy the memory contract before a physical board exists. Later,
replace it with a real controller/macro wrapper without changing software-visible
addresses. An FPGA board supplies pins and external parts, not an automatically
correct description of arbitrary custom logic.

## Primary reference entry points

* RISC-V privileged ISA: https://docs.riscv.org/reference/isa/priv/supervisor.html
  and https://docs.riscv.org/reference/isa/priv/machine.html
* Linux boot contract: https://docs.kernel.org/arch/riscv/boot.html
* KianV platform description:
  https://github.com/splinedrive/kianv-sv32-tt-linux-soc/blob/main/docs/info.md
* Smaller AXI cache example: https://github.com/ultraembedded/riscv/tree/master/top_cache_axi/src_v
* Cheshire constant map generation: https://github.com/pulp-platform/cheshire/blob/main/hw/cheshire_soc.sv
* OpenTitan register generation: https://opentitan.org/book/util/reggen/index.html
* Topwrap integration examples: https://antmicro.github.io/topwrap/

## Verification coverage

The directed testbench checks every region's boundaries and pairwise non-overlap;
ROM/MMIO restrictions; alignment and invalid sizes; high physical-address bits;
allocation/full-table behavior; reversed completion order; backpressure; an
8-beat refill; error accumulation; concurrent allocation/completion; invalid IDs;
unissued responses; and early/missing RLAST. Passing this test is not a proof of
AXI compliance. The full channel engine is deliberately not implemented here.
