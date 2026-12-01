# Portable memory layer for the cache–AXI subsystem

## Status and scope

This branch adds a separately testable memory layer and a four-way cache-array integration example. It does not finish the cache controller, AXI adapter, branch predictor, or CPU integration. Existing `rtl/cache/cache.sv` is an unfinished design sketch; it has deliberately not been silently replaced. The default branch is unchanged.

Implementation evidence: [workflow run 39613802471](https://github.com/MichalPorazko/my-risc-v/actions/runs/39613802471), code commit `7d61e4da01bffbbcd0b2e9143c88d0a1324a10c4`.

- 43 Icarus Verilog functional regression configurations passed, including actual, unmodified selected vendor models.
- Yosys 0.33 mapped the inferred 512x32 `mem_1rw` and `mem_1r1w` reference configurations to one `RAMB18E1` each for Xilinx 7-series. Surrounding control/forwarding logic is additional.
- The workflow downloaded and hash-checked all 392 files under the pinned library prefixes plus selected root license files: IHP 246, GF180 130, SKY130/RISu064 16.
- The inventory contains 30 IHP macro names (20 single-port, 10 two-port), four GF180 macro names, and three SKY130 macro names. All have corresponding GDS/LEF/Liberty filenames in this snapshot. This is an inventory check, NOT an audit proving all views agree or all macros are qualified.

Artifacts in that run are `memory-evidence` (catalogue, logs, summaries) and `sram-macro-views` (downloaded files with provenance/licenses preserved). Large generated/vendor assets are not committed into RTL source control.

Not performed: ASIC synthesis with technology black boxes, static timing analysis, SDF timing simulation, DRC/LVS, power-grid integration, FPGA placement/routing or board execution, GateMate mapping, formal proof, or complete cache/AXI/CPU verification. The tests use a deliberately generous 100 ns clock period. Functional pass is not a maximum-frequency result.

## 1. Implementation is distinct from simulation

`BACKEND=0` selects synthesizable inferred RTL; the same RTL is executable in simulation and can infer FPGA RAM. It is not guaranteed to become block RAM for every geometry or FPGA. Small memories can become LUT RAM or flip-flops. The synthesis report must identify what was actually inferred.

`BACKEND=1`, `2`, and `3` instantiate IHP, GF180 and SKY130 hard-macro adapters respectively. Those ASIC configurations also need simulation: compile their functional vendor models for simulation. For ASIC synthesis use matching black-box declarations/Liberty, not the behavioral memory model as synthesizable logic. Physical implementation additionally needs the correct technology's LEF/GDS and power connections. Do not merge SKY130 layout into IHP or GF180 layout.

References: [Yosys memory mapping](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/synthesis/memory.html), [Wally ram1p1rwbe](https://github.com/openhwfoundation/cvw/blob/main/src/generic/mem/ram1p1rwbe.sv). Wally selects specific hard macros for supported `USE_SRAM`/geometry combinations and otherwise uses inferred RTL. Our explicit unsupported native tile combinations fail elaboration instead of silently turning into registers.

## 2. Public modules and clock contract

| Module | Purpose | Restrictions |
|---|---|---|
| `mem_1rw` | One shared read/write port; masks; width/depth tiling | A write returns no read response |
| `mem_1r1w` | Independent logical read/write requests; explicit collision handling | Common clock; full-word writes only; ready must be honored |
| `mem_macro_1rw` | Exact physical tile bindings | Internal adapter, not a general bit-mask interface for SKY130 |
| `mem_macro_1r1w` | Physical read/write subset of two-port macros | Same-address native collision is forbidden |
| `cache_storage` | Instantiate per-way tags/data, read all ways, arbitrate updates | No hit detection, valid/dirty/pLRU or AXI controller |

All public controls and masks are active-high. Addresses are MEMORY-WORD addresses, not CPU byte addresses. Uninitialized memory contents are unspecified. Reset suppresses requests and resets response-valid/control state; it does not erase the SRAM array. All-zero write mask is a no-op, not a read.

An accepted read at rising edge E is consumed by the caller at rising edge E+1. `rvalid_o` is registered at E; `rdata_o` may settle later during that cycle. Do not sample it immediately after E just because valid has risen. This matters with the selected SKY130 model, which samples inputs on the rising edge and updates outputs after the falling edge. There is no response backpressure: consume the response at E+1 or provide a response/skid buffer outside the memory. Clock period and setup/hold constraints still need timing closure.

For `mem_1rw`, request acceptance is `rst_ni && req_i`. For `mem_1r1w`, acceptance is `req && ready` independently for each logical port. A refused read must remain pending or be retried; it is not silently completed.

## 3. Geometry mapping

The logical dimensions need not match a physical macro:

```
columns = ceil(logical_width / tile_width)
banks   = ceil(logical_depth / tile_depth)
instances = columns * banks
```

Columns share the same address and store different bit slices. Banks store different address ranges. The selected read bank is registered with the read request so that the response mux does not accidentally select the bank of the next request. Unused rows are inaccessible through the logical interface; unused high bits are padding, not extra cache capacity.

Mask support is intentionally bounded: use `GRANULE=8` with a byte-multiple width for data, or `GRANULE=WIDTH` for whole-entry writes to tags/BTB payloads. Arbitrary bit-write emulation on a byte-mask macro is NOT implemented. Writing a padded partial last byte is safe only because its other bits are unused padding, never another live entry.

Supported native tiles:

| Backend | Single-port binding | Two-port binding used as 1R1W |
|---|---|---|
| IHP (1) | 256x32, 512x32, 64x64, all `_bm_bist` | 256x32, 512x32 `_bm_bist` |
| GF180 (2) | 64x8, 128x8, 256x8, 512x8 | No native dual-port adapter; serialized single-port fallback |
| SKY130 (3) | 256x32 or 1024x8 using port 0 of the 1RW1R macro | Same macros, port 0 writes and port 1 reads |

Other macros are catalogued and downloaded, not automatically enabled or regression-tested.

For the proposed four-way, 64-set, 32-byte-line, 32-bit data-word organization, each way needs a 64x23 tag memory and a 512x32 data memory. Example bindings:

- IHP: one 64x64 tag macro (padding), one 512x32 data macro per way.
- GF180: three 64x8 tag macros (24 physical bits), four 512x8 data macros per way.
- SKY130: one 256x32 tag macro (unused rows/bits), two banked 256x32 data macros per way.

These are demonstration mappings, not measured area optima. In particular, macro overhead can dominate tiny tag arrays. A fully mapped area comparison is needed before choosing padding, a different shape, packing, or standard-cell storage.

Example parameter selections for `cache_storage`:

```
IHP:    BACKEND=1 TAG_TILE_WIDTH=64 TAG_TILE_DEPTH=64
                   DATA_TILE_WIDTH=32 DATA_TILE_DEPTH=512
GF180:  BACKEND=2 TAG_TILE_WIDTH=8 TAG_TILE_DEPTH=64
                   DATA_TILE_WIDTH=8 DATA_TILE_DEPTH=512
SKY130: BACKEND=3 TAG_TILE_WIDTH=32 TAG_TILE_DEPTH=256
                   DATA_TILE_WIDTH=32 DATA_TILE_DEPTH=256
FPGA/simulation: BACKEND=0
```

The cache-array regression uses smaller common tile depths to exercise depth banking. It is a storage smoke test, not cache-coherence or AXI verification.

## 4. Collision policies and forwarding

`1RW` is one shared address port. `1R1W` means one independent read and one independent write port. `1RW1R` can perform two reads, or one write plus one read; it cannot perform two writes. `2RW` has two independent read/write-capable ports. More ports do not guarantee safe same-address collisions, more cache ways, or multiple CPU requests per cycle.

`mem_1r1w.RDW_POLICY`:

- 0 (`STALL`): on a same-address read/write request, accept the write, refuse the read. The later accepted read observes the then-current memory state; this is not OLD-data behavior.
- 1 (`NEW`): accept both, suppress the physical read, register the entire write data and bypass-select, and return the captured write data. The native macro never sees an enabled same-address cross-port collision.
- 2 (`OLD`): reference inferred RTL only. Read returns the addressed pre-write value. Not supported as a promise for the selected ASIC backends.

GF180 uses a single physical port: different-address simultaneous requests are serialized with write priority. Same-address NEW can still complete logically through forwarding. Sustained writes can starve reads; this initial adapter has no fairness queue. This is a functional portability mechanism, NOT an equal-throughput substitute for native 1R1W.

The elementary distinction is demonstrated by `tb_rdw_reference`: memory[A] before write = 0x11223344, write data = 0x55667788, previous read output from B = 0xdeadbeef. The coincident A read/write returns OLD=11223344, NEW=55667788, NO_CHANGE=deadbeef, or undefined (the test model uses X). NO_CHANGE is not necessarily old contents at A. Physical undefined data need not appear as X in an RTL simulator.

The [FPGA CPU simple dual-port source](https://fpgacpu.ca/fpga/RAM_Simple_Dual_Port.html) encodes OLD/NEW behavior using nonblocking versus ordered blocking assignments; a synthesis tool can infer a comparator/mux although no explicit mux appears in the source. The author warns about clocked blocking-assignment races. [Vivado RW_ADDR_COLLISION documentation](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/RW_ADDR_COLLISION) explicitly describes inferred bypass logic. The implementation in this branch uses an explicit bypass instead of relying on that coding idiom.

Byte writes are more complicated. With old=0x11223344, wdata=0xAABBCCDD and byte_enable=0010, the updated word is 0x1122CC44. Forwarding all of wdata is wrong. A masked bypass needs known old unmodified bytes, or a buffer/read-modify-write/retry mechanism. This is why the concurrent 1R1W wrapper is full-word-only while the single-port data wrapper supports bytes.

Independent-clock memories need their own collision-window and clock-domain analysis; this implementation does not support them. Same-address dual writes and arbitrary multiport memories are also outside this layer.

## 5. Documented PDK pin audit

### IHP SG13G2

Primary pinned datasheets:

- [1P 512x32 interface and operation tables](https://github.com/IHP-GmbH/IHP-Open-PDK/blob/5e6d592e4002946a4616f798c357f0f3c06cf3b6/ihp-sg13g2/libs.ref/sg13g2_sram/doc/RM_IHPSG13_1P_512x32_c2_bm_bist.txt)
- [2P 256x32 interface and operation tables](https://github.com/IHP-GmbH/IHP-Open-PDK/blob/5e6d592e4002946a4616f798c357f0f3c06cf3b6/ihp-sg13g2/libs.ref/sg13g2_sram/doc/RM_IHPSG13_2P_256x32_c2_bm_bist.txt)

For these macros, MEN, WEN, REN and each BM bit are active-high. Inputs are sampled at the positive clock edge. DLY must be tied to 1; it is an internal timing selection pin, not a configurable cycle count. On one port, MEN=1/REN=1/WEN=1 is documented write-through. The two-port datasheet explicitly does not include conflict handling: do not extrapolate same-port write-through into guaranteed cross-port forwarding.

The `_bm_bist` interface includes per-bit masks and a test-access selection interface. It does not contain an autonomous test algorithm with a pass/fail result. Our adapter disables test access, ties test inputs inactive, and does not switch BIST mode. The datasheet requires an access-free interval around BIST mode changes.

The functional models omit explicit power pins. Physical views have VDD, VSS, VDDARRAY: the physical flow must connect each correctly. Wrapper `USE_POWER_PINS` does not by itself complete IHP power-grid hookup.

### GF180MCU

[Official 512x8 datasheet, sections 1 and 2](https://gf180mcu-pdk.readthedocs.io/en/latest/IPs/SRAM/gf180mcu_fd_ip_sram/cells/gf180mcu_fd_ip_sram__sram512x8m8wm1/gf180mcu_fd_ip_sram__sram512x8m8wm1.html).

CEN is active-low, GWEN=0 selects write and GWEN=1 selects read, and each WEN bit is active-low. WEN is a BIT mask, not a byte mask. Hence `CEN=!enable`, `GWEN=!write`, `WEN=~expanded_bit_enable`. Inputs latch at the rising edge. Output retains its previous data during write/standby. CEN must be high before the first operation; reset gating provides that inactive phase.

Documentation discrepancy: the online 512-word page labels the address bus A[6:0], but 512 locations need nine address bits. The [pinned 512x8 Verilog declaration](https://github.com/google/globalfoundries-pdk-ip-gf180mcu_fd_ip_sram/blob/9c411928870ce15226228fa52ddb6ecc0ea4ffbe/cells/gf180mcu_fd_ip_sram__sram512x8m8wm1/gf180mcu_fd_ip_sram__sram512x8m8wm1.v) has A[8:0]. The adapter uses nine bits. This discrepancy must not be hidden by claiming every documentation field is correct.

The vendor simulation model initializes its array to zero and contains event-sensitive CEN startup checks. The portable contract does not promise power-on zero contents. Tests explicitly initialize locations and drive inactive controls after time zero so the model observes startup transitions. Vendor models are not edited.

### SKY130, RISu064 prebuilt OpenRAM macros

[Exact pinned 256x32 functional model](https://github.com/zephray/RISu064/blob/7b017fb3a24ba2aa2ad58ba66e3acb4e3d80849c/asic/sky130/ram/sky130_sram_1kbyte_1rw1r_32x256_8.v).

This directory does not provide a separate SRAM datasheet: the exact generated model and accompanying views are the available interface evidence. `csb0/csb1` are documented active-low in the model, `web0=0` writes, `web0=1` reads, and `wmask0[i]=1` writes byte i. Do not invert the byte mask merely because chip-select and write-enable are inverted.

The model samples controls on rising edges, invalidates output after T_HOLD, and performs modeled access on falling edges with DELAY. Its comments identify these delays as arbitrary; they are not timing-signoff values. Use the matching Liberty characterization for physical timing. The model warns on same-address cross-port read/write; no portable OLD or NEW guarantee is assumed. Our adapter suppresses that native collision.

The catalogue also includes the 2 KiB 512x32 macro. Its `.bb.v` module declaration drops `_8`, whereas its functional model includes `_8`. It is therefore not enabled as a tested backend. The selected directory contains TT characterization, not a complete multi-corner signoff package. Collecting files does not certify fabrication readiness.

## 6. Cache-specific safety rules

Keep resettable valid bits and frequently updated small metadata separate initially. A tag stored in SRAM has no meaning until its valid state is known. Publish valid only after the line data and tag have been installed, or explicitly implement transient/partial-line validity. An extra tag read port does not make incompletely refilled data safe to read.

The baseline `cache_storage` serializes lookups against any array update. A later nonblocking/cache-under-refill experiment can use `mem_1r1w` for tag updates plus lookups, but it still needs coherent tag/valid/dirty snapshots, refill tracking and sufficient data-array ports. A memory wrapper alone does not add hit-under-miss support.

Other useful experiments for the cache–AXI thesis: writeback/refill FIFO payload storage, burst buffers, a bus-attached scratchpad, and later BTB payload storage. Keep shallow FIFO control, small pLRU state, associative miss-status lookup metadata and tiny valid arrays in registers until measured size justifies SRAM.

## 7. Reproducing the evidence

From repository root, with Python 3, Icarus Verilog and Yosys available:

```sh
# Inventory and selected unmodified functional models only:
python3 tools/memory/catalog.py --test-models
python3 tools/memory/run_tests.py --vendor
python3 tools/memory/check_fpga.py

# All files in the three PINNED library directories, including physical views:
python3 tools/memory/catalog.py --all

# Pure inferred/reference simulations, without downloading vendor libraries:
python3 tools/memory/run_tests.py
```

The lock file identifies exact commits. Downloads are checked against Git blob SHA; network failures or truncated API trees abort rather than produce a misleading complete inventory. `--all` concerns the three listed directories, not every SRAM ever published for those technologies.

Results go to `build/memory/`. Use the catalogue's view list and cell-name audit before preparing ASIC file lists. Never compile functional and black-box definitions of the same module together. Never use the functional vendor model as proof that synthesis instantiated a hard SRAM.

## 8. Thesis comparison plan

Hold logical cache capacity/ways/line size and workloads fixed while changing physical mappings. Report logical payload bits, allocated macro bits, macro count, wasted capacity, arbitration stalls, read latency and sustained throughput separately. Keep timing corner, voltage, clock constraints and tool versions explicit. Compare power only after a reproducible activity and characterization setup; a typical-corner Liberty file is not a worst-case timing certificate.

The current implementation establishes a tested common contract, not an exhaustive universal-memory abstraction. Next engineering work should be guided by the cache's actual scheduling requirements rather than implementing every theoretical port permutation.
