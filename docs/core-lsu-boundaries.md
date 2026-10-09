# Begin with the boundary: core, LSU, caches, AXI, and SoC

## One fixed hierarchy for this project

```text
soc_top (future system integration)
  |
  +-- riscv_top_frame (CPU wrapper; AXI manager ports)
  |     |
  |     +-- riscv_core_frame (bare core; native memory ports)
  |     |     +-- riscv_pipeline_frame (INACTIVE placeholder)
  |     |     +-- riscv_lsu_frame (small aligned-access controller)
  |     |
  |     +-- u_icache (NON-FUNCTIONAL cache/AXI endpoint placeholder)
  |     +-- u_dcache (NON-FUNCTIONAL cache/AXI endpoint placeholder)
  |
  +-- AXI interconnect (future)
  +-- RAM/ROM or memory-controller targets (future)
  +-- UART, timer, GPIO targets (future)
```

This is a chosen RTL hierarchy, not a requirement of RISC-V or AXI. Do not
connect an additional AXI port directly to the LSU in parallel with the native
D port. The wrapper, not the bare core, presents AXI to the SoC.

A cache subsystem includes its cached path, any required uncached bypass, and
its transport adapter. An MMIO access passes through the subsystem boundary
but does not pass through cache storage. The D subsystem must contain the
cached/uncached router already developed in `rtl/memory_system`.

## What each port means

`i_req_*` / `i_rsp_*`: instruction-side native access. The eventual frontend
sends MEM_FETCH, and consumes raw instruction words. The common request type
is a wiring convenience; the I path must not accept ordinary stores.

`d_req_*` / `d_rsp_*`: LSU's native data-side access. Original byte address,
size, store byte lanes, and effective memory attributes are retained. This is
not an AXI interface. Requests and responses each use valid/ready. A transfer
occurs at a rising edge with valid && ready, and a stalled producer holds its
payload. One operation is outstanding in the initial LSU. Once a request is
accepted it must not be replayed merely because the pipeline remains stalled.

`axi_i_req_o` / `axi_i_rsp_i`, `axi_d_req_o` / `axi_d_rsp_i`: the two AXI4
manager ports of the CPU wrapper. They connect to a proper AXI mux or
interconnect, NOT to each other. The current frames use the previously added
34-bit-address/32-bit-data AXI records. No separate third memory protocol is
introduced by this change.

`req` and `rsp` on the AXI record names mean signal DIRECTION at the wrapper;
for example, RREADY is in the manager-to-fabric record although it is a read
response-channel handshake signal. On the native port these names instead
identify the two native transaction channels. Neither packed struct creates
queues or implements a protocol by itself.

## Preserving earlier LSU work without pretending it is all integrated

The existing `rtl/core/LSU/` files, including `AlignmentUnit.sv`,
`lsu_adapter.sv`, `subwordread.sv`, `subwordwrite.sv`, `swbytemask.sv`, and
`LoadStoreUnit.sv`, are NOT changed or replaced. Several of these are design
work-in-progress. This isolated build does not compile them or claim they
already form a complete LSU.

The new frame reuses `rv32_memory_pkg::lsu_request_t` and `lsu_response_t` and
the previous `memory_access_t` / `memory_response_t` data-memory interface.
It preserves byte/halfword/word selection, signed versus unsigned loads,
byte masks, lane shifting, misalignment reporting, and the two-word formatting
concept through `lsu_window_result_t` and `format_lsu_window`.

`two_word_window[31:0]` is the first aligned word and `[63:32]` is the next.
The byte mask is eight bits and the shifted store window is 64 bits. These
are INTERNAL formatting objects, not a command to read eight bytes from a
device and not yet a wide cache-facing data port. The initial transport is one
32-bit response. The future splitter can assemble two responses; a future
wide cache port would need an explicit new contract.

The formatter can describe cross-word operations. The controller intentionally
rejects misaligned operations before memory issue; it does not implement the
split controller yet. This is a first test profile, not a decision to abandon
misaligned-access support. A future splitter needs per-part fault/attribute
checks, line/page-boundary handling, and a policy for partial stores. Device
accesses must not be widened or split automatically.

The frame accepts a resolved physical-address/property context from the future
translation/property producer. For current tests paddr is the zero-extended
effective address. No translation, PMA/PMP checker, privilege engine, or Linux
boot capability is implied. Only safe-to-execute instructions may be offered
to execute_valid_i. A future pipeline must not offer a speculative store or
read-sensitive device operation and later try to cancel it.

## Status of the code

- `core_boundary_pkg.sv`: compiled request-context and formatting-result types.
- `riscv_lsu_frame.sv`: one-outstanding naturally aligned load/store controller.
- `riscv_pipeline_frame.sv`: intentionally inactive port placeholder.
- `riscv_core_frame.sv`: structural pipeline/LSU connections.
- `riscv_top_frame.sv`: structural core/cache-slot connections and AXI ports.

The two cache slots do NOT perform cache lookups, refills, or bypass accesses.
They keep ready low and fail simulation if used as functioning caches. This
prevents an incomplete hierarchy from silently looking like a cacheless CPU.
The top hierarchy is for PORT/ELABORATION CHECKING, not SoC execution or ASIC
synthesis. The LSU is tested separately against a native response model.

Run `bash test/core_boundary/run.sh`. This lints the complete wrapper hierarchy
and simulates the LSU boundary. Tests check retained address/attributes/size,
request and response backpressure, no repeated request while waiting, LB/LBU
formatting, exact MMIO byte lanes, rejection before bus issue, response errors,
and the two-word formatter independently of the future splitter.

## Why a whole SoC still has ports

The UART controller can be inside soc_top while the terminal is outside it.
The CPU communicates with the controller through its bus-facing register
interface; uart_tx_o/uart_rx_i connect the controller to the outside world.
Similarly, an external RAM controller is inside the SoC while the memory
package and its electrical interface may be outside it. If RAM/ROM is internal,
its data/address wires need not be top-level ports.

A proposed first logical top interface (NOT a completed module here) is:

```systemverilog
module soc_top (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       uart_rx_i,
  output logic       uart_tx_o,
  input  logic [7:0] gpio_i,
  output logic [7:0] gpio_o,
  output logic [7:0] gpio_oe_o
);
  // CPU wrapper, AXI fabric, boot ROM/RAM, UART, GPIO, timer instances.
endmodule
```

GPIO data-in/data-out/output-enable are a logical pad-wrapper convention; IHP
I/O cells and any bidirectional package pins belong in a later chip wrapper.
These example ports are not a final pinout. Reset synchronization, external
input synchronization, boot storage, memory capacity, test/debug and pad/power
requirements need their own integration choices. Do not expose every internal
AXI wire as a chip pin merely to make a top-level port list.

Testing is hierarchical: drive the LSU port now; later drive native cache
requests with a bus-response model; later run code in boot memory and observe
UART/GPIO pins. A simulation testbench may have no ports because it GENERATES
its own clock/reset and environment. A real SoC receives them from outside or
has additional clock/reset-generation circuitry.

## Sources and reading route

These are external sources for the architecture, not claims that this frame
copies their exact protocols. Pin repository references to the commit used in
a thesis; cite protocol document revision and textbook edition as well.

1. Sarah L. Harris and David Harris, *Digital Design and Computer Architecture:
   RISC-V Edition*, Morgan Kaufmann, 2021. Read memory-system/cache material and
   the freely provided Chapter 9, *Embedded I/O Systems*. Author resources:
   https://pages.hmc.edu/harris/ddca/ddcarv.html
   Author videos: https://pages.hmc.edu/harris/ddca/ddcarv/ddcarv_videos.html
2. David Harris, James Stine, Rose Thompson, and Sarah Harris, *RISC-V
   System-on-Chip Design*. Read Bus Interface, Caches, Load/Store Unit,
   Instruction Fetch Unit and Peripherals in small sections, not all at once.
   https://pages.hmc.edu/harris/ddca/rvsocd.html
3. lowRISC Ibex documentation, *Load-Store Unit* and *Data-Side Memory Interface*:
   https://ibex-core.readthedocs.io/en/stable/03_reference/load_store_unit.html
   This is a concrete example of native request/grant/response, not AXI. Its
   aligned-address/byte-enable convention differs from our original-address/size
   convention; do not mix them without an adapter contract.
4. Arm, *Getting started with AMBA and AMBA AXI*, official introductory videos:
   https://developer.arm.com/community/arm-community-blogs/b/architectures-and-processors-blog/posts/getting-started-with-amba-and-amba-axi
5. Arm, *AMBA AXI and ACE Protocol Specification*, IHI 0022H, 2020, Part A:
   https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/IHI0022H_amba_axi_protocol_spec.pdf
   Study channel directions and handshake before IDs, bursts and ordering.
6. Ultraembedded, *riscv*: `top_cache_axi/src_v/riscv_top.v` (sibling core/caches),
   `dcache.v` (cached/bypass/AXI decomposition), `dcache_mux.v` (routing),
   `icache.v` (lookup and refill).
   https://github.com/ultraembedded/riscv
7. KianV examples and variants: https://github.com/splinedrive/kianRiscV
   Useful end-to-end scope reference; select a concrete Linux SoC subdirectory.
8. quasiSoC: https://github.com/regymm/quasiSoC
   Its README describes a multicycle CPU, a custom memory-mapped bus and bus
   converters for AXI peripherals. It is a SoC integration reference, not proof
   that every internal CPU-memory connection must be AXI. For outer pins inspect
   `rtl/board-specific/muzy-2/quasi_main.v` (clock, UART, GPIO, SD and SDRAM pins).

For a thesis, separate: architectural/AXI requirements; choices made by reference
implementations; your own design choices; and measured simulation/synthesis
results. A block diagram explains the design, but is not verification evidence.
