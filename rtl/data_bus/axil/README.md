# AXI-Lite crossbar: arbitration foundation

This is the first independently compilable stage of a custom crossbar: **address
selection, ownership arbitration, a reusable pending counter, and interface
views**. `axil_xbar_control` is a control module, not a complete AXI-Lite crossbar.
It does not generate AXI READY, move payloads, pair AW with W, or return responses.

The existing draft files in `rtl/data_bus` are preserved. The explicit `files.f`
selects only this foundation, so unrelated incomplete drafts are not part of its
test build. This has not been connected to the SoC, formally proved as a complete
bus, or synthesized/placed for a PDK.

## Start here

Read the modules in this order:

| File | Responsibility |
| --- | --- |
| `axil_target_arbiter.sv` | One target chooses one source; hold ownership until release. |
| `axil_arbiter_bank.sv` | Collect a request column for every target; prevent one source owning two targets. |
| `axil_xbar_control.sv` | Instantiate address decoders and separate read/write arbiter banks. |
| `axil_addr_decode.sv` | Convert an address into one target selection, a miss, or an overlap error. |
| `axil_pending_counter.sv` | Count admitted transactions awaiting completion; report available capacity. |
| `../../defines/interfaces/AXI_LITE.sv` | Five AXI-Lite channels with separate read/write modports. |

The round-robin algorithm is reused from Alex Forencich, through the small wrapper.
Only `arbiter.v` and its `priority_encoder.v` dependency are imported. Their MIT
notices and exact upstream revision are recorded in `vendor/verilog_axi`.

## Names and dimensions

Use **source** for an external initiator such as the CPU or DMA, and **target**
for a destination such as a peripheral. AXI interface roles are relative to the
crossbar itself:

| This scaffold | ZipCPU | Forencich | PULP |
| --- | --- | --- | --- |
| `NUM_SOURCES`, `src` | `NM`, `N` | `S_COUNT`, source-side loop | `Cfg.NoSlvPorts` |
| `NUM_TARGETS`, `dst` | `NS`, `M` | `M_COUNT`, target-side loop | `Cfg.NoMstPorts` |

An external master attaches to a **slave interface of the crossbar**. An external
slave attaches to a **master interface of the crossbar**. Loop variable names do
not change this relationship.

`request[src][dst]` means that source `src` wants target `dst` in one direction.
For example:

| Source | Target 0 | Target 1 |
| --- | --- | --- |
| 0 | 1 | 0 |
| 1 | 1 | 0 |
| 2 | 0 | 1 |

Target 0's arbiter sees `3'b011`; target 1's sees `3'b100` (source 0 is bit 0).
Target 0 can choose source 0 while target 1 chooses source 2 on the same clock.
Each source row is one-hot-or-zero before arbitration; each target grant column
is one-hot-or-zero after arbitration. The complete matrix need not be one-hot.

The nested `genvar` loops elaborate separate hardware and wires. In particular,
this transpose creates no register or cycle of delay:

```systemverilog
assign requests[src] = request_i[src][dst] && !source_owned_o[src];
assign grant_o[src][dst] = grants[src];
```

There are `NUM_TARGETS` target arbiters in each bank and two banks, giving
`2 * NUM_TARGETS` wrapper instances. In the single-source case the backend is
padded to two ports, with the unused request tied low; this avoids its raw
`$clog2(1)` encoded-port width. Synthesis can remove unused logic.

## What the three reference designs actually do

| Reference | Arbitration and routing structure |
| --- | --- |
| ZipCPU `axilxbar.v` | Inline read/write grant matrices, fixed-priority acquisition, and retained connections while transactions remain pending. Not a single global winner. |
| Forencich `axil_crossbar_rd/wr.v` | One AR and one AW arbiter per target; separate FIFOs preserve return routing/order. |
| Forencich `axi_crossbar_rd/wr.v` (full AXI) | The target address arbiters plus one R and one B arbiter per source. Four declaration sites expand to `2*(S_COUNT+M_COUNT)` instances. |
| PULP `axi_lite_xbar` | One demux per source, one mux per target; each nontrivial mux contains AW and AR round-robin arbitration. FIFOs store routing decisions. |

PULP's `gen_assign_mst` and `gen_assign_slv` loops are in the interface wrapper.
They copy interface members to/from request/response structs. They do not
instantiate arbitration. The real crossbar uses demuxes, a wiring transpose, and
muxes. PULP has useful documentation for all three of these modules; links appear
below.

The ZipCPU blog's detailed arbitration walk-through uses its Wishbone crossbar
as the example. Its AXI implementations adapt and duplicate this logic for the
independent read/write directions. Exact variable names therefore differ.

## Define the release event before wiring an arbiter

| Wrapper signal | Contract |
| --- | --- |
| `request_i[src]` | This source is eligible to acquire this target. More than one source may request it. |
| `grant_o[src]` | The source currently owns the shared resource; at most one bit is high. |
| `grant_valid_o` | The grant has a meaningful owner. |
| `owner_o` | Binary source index; meaningful only while the grant is valid. |
| `release_i` | The current owner has completed the operation for which this arbiter reserves the resource. |

The backend uses round-robin, blocking-until-acknowledged mode. The wrapper maps:

```systemverilog
backend_request = request_i & ~grant;
backend_acknowledge = grant & {NUM_SOURCES{release_i}};
```

The actual implementation also pads the one-source configuration. Excluding the
existing grant prevents its old request from being selected again on the release
edge. A still-asserted new request can compete later. The arbiter remembers its
owner even if the original request subsequently goes low.

**The release event is an architectural choice.** In Forencich's pipelined
crossbar, the address arbiter releases at the selected internal AW/AR handshake.
Routing FIFOs and W-selection state retain information needed afterwards.

This foundation instead reserves a route for a whole transaction. A future read
controller releases on the corresponding `RVALID && RREADY`; a write controller
releases on `BVALID && BREADY`, at the source completion boundary. For AXI-Lite
there is one response beat per transaction. A response buffer could become a
different boundary later, but only if it safely retains routing and ordering.

The initial data-path policy should be one outstanding read and one outstanding
write per source, with one owned transaction per target per direction. Read and
write allocations are independent. This is intentionally lower throughput than
the pipelined reference crossbars and makes owner lifetime explicit.

Round-robin fairness is measured in completed turns, not clock cycles. A blocked
response can retain the target indefinitely. Replacing ZipCPU's fixed-priority
selection with round-robin alone would not force a continuously busy owner to
release its connection.

## Contracts for the future payload controllers

1. Hold an internal candidate and its address stable until a route is acquired.
   The controller must keep the accepted payload after acquisition.
2. A grant is a held ownership level, **not READY and not a one-cycle acceptance
   pulse**. Track channel handshakes so a held grant does not resend an AW, W, or AR.
3. Remove or replace the old candidate before it can arbitrate again after
   release. Keeping an old candidate permanently asserted requests another turn.
4. An owned source cannot acquire a second target in the same direction.
   It becomes eligible after its old route releases. This introduces a deliberate
   one-cycle eligibility gap for that source; another free source may take over
   the target directly on the release edge.
5. Keep every externally asserted VALID and payload stable while READY is low.
   The owner wrapper stores selection, not channel payload.
6. AW chooses the write destination; W must follow the corresponding saved AW
   decision. Do not use an independent W arbiter. Accept/buffer AW and W
   independently, so W-before-AW and AW-before-W are both handled.
7. `source_owned_o` covers **real-target routes only**. Misses and overlaps do not
   acquire a target. A future source controller needs local error/busy state and
   must inhibit new candidates while an older DECERR is pending.
8. A missing address must eventually return ordered DECERR. A write error must
   consume both AW and its matching W before BVALID. Never issue to two targets
   because of an overlapping map; reject that configuration or report its error.

Suggested read controller phases: capture AR, acquire route, send AR once,
wait/forward R, release on accepted R. Suggested write controller phases: capture
AW and W independently, acquire using AW, track AW-sent and W-sent separately,
wait/forward B, release on accepted B. Synchronous positive-edge, two/three-process
controllers are a suitable next implementation step.

## Separate read/write groups with interface views

`AXI_LITE` contains a single bundle. Its modports expose these subsets:

| View | Channels | Crossbar-facing usage |
| --- | --- | --- |
| `Slave_read` | AR and R | Toward external sources, in the read controller |
| `Master_read` | AR and R | Toward external targets, in the read controller |
| `Slave_write` | AW, W, B | Toward external sources, in the write controller |
| `Master_write` | AW, W, B | Toward external targets, in the write controller |

For example, the eventual read module can have ports:

```systemverilog
AXI_LITE.Slave_read  sources [NUM_SOURCES],
AXI_LITE.Master_read targets [NUM_TARGETS]
```

The write module uses `Slave_write` and `Master_write` over the same parent bus
bundles. Read includes the returned R channel, and write includes the returned B
channel. Modports do not add storage, protocol conversion, or latency.

The existing `AXI_BUS` is a full-AXI-oriented draft containing IDs and bursts.
This separate Lite bundle includes only AWADDR/AWPROT, WDATA/WSTRB, BRESP,
ARADDR/ARPROT, RDATA/RRESP, and their VALID/READY signals. Address width is
independent of the core's XLEN; data width is 32 or 64 for AXI4-Lite.

## Address decoding: compare the region bits

The comparator is:

```systemverilog
((addr_i ^ BASE_ADDR[target]) & ADDR_MASK[target]) == '0
```

XOR identifies differing bits. AND retains only the bits marked significant by
the mask. Zero means all significant bits agree. Equivalently compare
`addr_i & mask` with `base & mask`.

For a 4 KiB region at `0x1000_0000`, set base `32'h1000_0000` and mask
`32'hffff_f000`. The upper 20 bits choose the region; the lower 12 bits are an
offset. `0x1000_0044` matches; `0x1000_1044` does not. Decode does not delete or
shift those low address bits, and it does not perform address alignment.

The existing Wally-derived `adrdec` uses:

```systemverilog
&((PhysicalAddress ~^ Base) | Range)
```

Here a one in `Range` means *ignore this bit*, so `ADDR_MASK = ~Range`. The same
4 KiB region uses `Range = 32'h0000_0fff`. This is an inverse bit convention, not
a different kind of routing. Contiguous low ignored bits with an aligned base
form a power-of-two region; an arbitrary mask need not describe one interval.

The decoder reports raw `match_o`, a unique `select_o`, `hit_o`, `miss_o`, and
`overlap_o`. Valid-low produces no selections/errors. On overlap, `hit_o` and
`select_o` are zero; error handling must inspect `miss_o || overlap_o`.

Every source needs independent AW and AR decoding. W, B, and R carry no address
to decode; their destinations follow the transaction's saved route.

## Extracting the pending counter

Use the reusable counter for an obligation count:

```text
next_count = count + accepted_request - accepted_response
```

The inputs are completed acceptance/retirement events, not VALID levels.
`can_accept_o = !full_o` is conservative: a full counter permits admission again
after a response has reduced its count. The caller must apply that admission
rule before accepting an additional transaction. Assertions catch illegal
increment-only at full and any retirement at empty; the counter does not silently
saturate or discard an event which has already handshaken.

Both events together leave the count unchanged. The arithmetic also supports
replacement at full, but the provided conservative admission signal does not
request that optimization. There is no empty-cycle bypass: a completion must
refer to an admission from an earlier cycle.

Choose the accounting boundary deliberately. ZipCPU's internal `awpending`
starts at admission after its input skid/decoder stages, then retires at the
source B handshake. It therefore excludes incoming requests still buffered
before admission. Moving the increment to external AW acceptance changes what
the counter includes.

| ZipCPU state | Adds | Subtracts | Obligation |
| --- | --- | --- | --- |
| `awpending` | Internal AW admission | Source B handshake | Writes awaiting response |
| `rpending` | Internal AR admission | Source R handshake | Reads awaiting response |
| `missing_wdata` | Internal AW admission | Associated internal W transfer | Addresses waiting for data |

The generic counter is deliberately separate from `axil_xbar_control`. Its
handshake inputs belong in the future payload controllers. With capacity one,
busy state often already represents the same obligation; do not add duplicate
state without a purpose. Increasing `MAX_PENDING` alone does not create storage,
W pairing, or response ordering for a multi-outstanding crossbar.

### Why ZipCPU's full flag looks at all bits except bit zero

For a three-bit counter, `swfull <= &awpending[2:1]` in the increment-only branch
uses the **old** count, just like `awpending <= awpending + 1`:

| Old count | Event | New count | New full |
| --- | --- | --- | --- |
| `101` (5) | Increment | `110` (6) | 0 |
| `110` (6) | Increment | `111` (7) | 1 |
| `111` (7) | Further request offered | 7, because admission blocks it | 1 |
| `111` (7) | Response accepted | `110` (6) | 0 |

A legal increment cannot start at seven. Therefore both upper old bits being one
identify the transition six-to-seven. This predicts the registered full flag; it
does not make the arithmetic saturate. The protected capacity is `2^K - 1` for
the current K-bit ZipCPU counter. Its `LGMAXBURST` name does not mean AXI-Lite
contains multi-beat bursts. The new helper uses an explicit `MAX_PENDING` and
derives width from the inclusive range zero through that maximum.

## Decide storage from what must be remembered

| Example state | Reason |
| --- | --- |
| AW buffer: address + protection + valid | Address may arrive before write data. |
| W buffer: data + strobes + valid | Write data may arrive before its address. |
| AR buffer: address + protection + valid | An accepted read may wait for its route. |
| Target owner and valid, independently for read/write | Return responses to the correct source. |
| Channel-sent flags | A held route must not resend channels already accepted. |
| Optional response payload/valid buffer | Retain a response while its receiver stalls. |

One AW buffer has `ADDR_WIDTH + 3 + 1` bits. One W buffer has
`DATA_WIDTH + DATA_WIDTH/8 + 1` bits. These are storage examples, not the final
flip-flop budget. The imported arbiter also stores its round-robin mask, one-hot
grant, encoded grant, and validity. A declaration of `wire` connecting these
outputs is not another bank of registers.

## Verification

From the repository root, with Python 3, a C++20 compiler and Verilator 5:

```sh
python3 rtl/data_bus/axil/tests/run.py
```

For a non-default simulator path, set `VERILATOR=/path/to/verilator`.
Logs and generated executables go under `build/axil_control/`.

The suite compiles/simulates 1x1, 3x2, 2x3, and 5x3 configurations. It checks
concurrent target service, independent read/write allocations, round-robin turns,
held ownership, no second target for a busy source, release, address boundaries,
unmapped/overlapping decode, split modport directions, and counter capacities
1/3/7 including simultaneous events. Each configuration also runs 400 cycles of
deterministic traffic with independently delayed completions. Negative tests
require the named overflow and underflow assertions to fire.

This is control-level verification. It does not test complete AXI transactions,
AW/W pairing, actual DECERR responses, buffer timing, or whole-SoC integration;
those functions are not implemented in this stage. Lint warnings from the
unmodified vendor implementation and unused test/interface signals remain visible
in build logs; this is not a claim of a warning-free full-repository build.

## Reference reading

- [ZipCPU crossbar article](https://zipcpu.com/blog/2019/07/17/crossbar.html)
- [ZipCPU AXI-Lite crossbar](https://github.com/ZipCPU/wb2axip/blob/2e8d3bc2d26ddc33d1881022a2a2b9d3f0c16b9b/rtl/axilxbar.v)
- [Forencich AXI-Lite read crossbar](https://github.com/alexforencich/verilog-axi/blob/516bd5dadc3365b7f9e225d2af8fe0b8d804fe53/rtl/axil_crossbar_rd.v)
- [Forencich AXI-Lite write crossbar](https://github.com/alexforencich/verilog-axi/blob/516bd5dadc3365b7f9e225d2af8fe0b8d804fe53/rtl/axil_crossbar_wr.v)
- [Forencich full-AXI read crossbar](https://github.com/alexforencich/verilog-axi/blob/516bd5dadc3365b7f9e225d2af8fe0b8d804fe53/rtl/axi_crossbar_rd.v)
- [PULP crossbar documentation](https://github.com/pulp-platform/axi/blob/ee000c0eba9e1c2b6ffdab163a2957419d143461/doc/axi_lite_xbar.md)
- [PULP mux documentation](https://github.com/pulp-platform/axi/blob/ee000c0eba9e1c2b6ffdab163a2957419d143461/doc/axi_lite_mux.md)
- [PULP demux documentation](https://github.com/pulp-platform/axi/blob/ee000c0eba9e1c2b6ffdab163a2957419d143461/doc/axi_lite_demux.md)
- [Arm AXI specification, IHI 0022H](https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/IHI0022H_amba_axi_protocol_spec.pdf), especially A3 (handshakes) and B1 (AXI4-Lite).
