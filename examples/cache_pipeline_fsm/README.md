# Cache pipeline and miss FSM: isolated timing experiment

This directory is a teaching experiment, **not a finished cache and not a replacement for the production cache RTL**. It does not import or modify `rtl/defines/cache_pkg.sv`. The existing cache architecture, associativity and pLRU design are unchanged.

## What to observe

The Address stage (A) presents an address to synchronous tag/status storage. At a rising edge, both the memory address and the corresponding request metadata are sampled. After that edge, the memory result and the saved address belong to the Data stage (D).

`STATE_ACCESS` is a controller state, not a pipeline stage. The controller can stay in it while D completes an older hit and A issues the next lookup. A miss holds the same D-stage request while the controller goes through:

```
ACCESS -> FETCH_REQUEST -> FETCH_WAIT -> INSTALL -> REPLAY -> ACCESS
```

`FETCH_REQUEST` can wait for acceptance; `FETCH_WAIT` can wait for completion. `INSTALL` uses an edge to write the tag/status memory. `REPLAY` uses a later edge to read it again. This deliberately conservative replay is not a claim that every cache must implement the same miss-return timing; refill-buffer bypass is a separate optimization.

There is no alternating ADDRESS/DATA FSM and no second copy of all miss states for A.

## Files and scope

`cache_pipeline_fsm_demo.sv` contains independent study types, the D-stage address/valid registers, and a two-process miss controller. Its refill interface is an abstract successful transaction, **not AXI**.

`cache_pipeline_fsm_demo_tb.sv` supplies a synchronous tag/status memory model, a delayed refill engine, and directed checks. The fixture has one tag per set only to demonstrate timing; it is NOT a proposal to replace the project's four-way cache with a direct-mapped cache.

This experiment omits actual data lines, CPU stores, dirty eviction, byte merging, pLRU, translation, exceptions, cancellation, invalidation, cache maintenance and AXI. Do not integrate it as a working cache. In the real cache, the D-stage record must retain the operation, store data, byte mask and all other required request metadata alongside the address. A miss engine must also retain the selected victim information before its source can change.

## Naming

| Signal | Meaning |
| --- | --- |
| `address_stage_addr_i` | Incoming request address; owned by the upstream producer until acceptance |
| `data_stage_addr_o` | Saved address of the current D-stage request |
| `tag_sram_set_index_o` | Row address currently driven onto the tag SRAM port; it is not a stored tag |
| `lookup_read_enable_o` | Issue a synchronous tag/status read on the upcoming rising edge |
| `install_enable_o` | Install the held request's tag/status on the upcoming rising edge |
| `data_stage_valid_o` | Whether the D-stage address represents a real pending request |
| `state_o` | Progress of the miss controller, independent of pipeline occupancy |

The source has no internal A-stage buffer. When `address_stage_valid_i && !address_stage_ready_o`, the upstream producer must hold its address and valid indication stable. A request is accepted only at a rising edge with valid and ready both asserted. `response_valid_o` is held until `response_ready_i` accepts it; an old response and a new address can transfer on the same edge.

The tag/status outputs must hold when `lookup_read_enable_o` is low. Holding only the request address while overwriting the associated SRAM result would corrupt a stalled lookup.

Do not connect pipeline cancellation to the reset input. Cancellation of an accepted memory transaction needs an explicit protocol and retained transaction state. This experiment does not implement that protocol.

## Study dimensions (not a production configuration change)

The package explicitly assumes a 34-bit physical address, 32-bit words, 32-byte lines and 64 sets. Thus:

```
word bytes = 32 / 8 = 4
byte offset bits = log2(4) = 2
word offset bits = log2(32 / 4) = 3
set bits = log2(64) = 6
tag bits = 34 - 2 - 3 - 6 = 23
```

For the project's four ways this would imply 8 KiB of data capacity. A 64-byte-line alternative would instead have 22 tag bits and 16 KiB total data capacity. The production draft currently contains both 32-byte and 64-byte line-related constants and several inconsistent identifiers/syntax fragments. This directory deliberately does not choose between those production configurations or silently repair that package.

## Run the directed experiment

From this directory, using Verilator 5.x with a working C++ toolchain:

```sh
verilator --binary --timing --trace --assert \
  --top-module cache_pipeline_fsm_demo_tb \
  --Mdir obj_dir \
  cache_pipeline_fsm_demo.sv cache_pipeline_fsm_demo_tb.sv
./obj_dir/Vcache_pipeline_fsm_demo_tb
```

Open `cache_pipeline_fsm_demo.vcd` in a waveform viewer. Inspect `a_addr`, `d_addr`, `a_valid`, `a_ready`, `read_enable`, `sram_index`, `read_tag_q`, `read_valid_q`, `state`, and the refill/response handshakes.

The stimulus presents requests for sets 1, 2, 7 and 3. Sets 1 and 2 hit on consecutive cycles; set 7 misses and holds D while the younger set-3 request waits at A. Following installation and replay, set 3 is accepted; its response is then deliberately backpressured for three cycles.

Expected checks cover overlapping hits, preservation of a missed request, single-port tag read/write exclusion, ordered responses and response holding. This is not exhaustive verification and does not exercise a complete cache.

**Validation status at creation: source reviewed, but this SystemVerilog testbench was NOT compiled or simulated in the authoring environment because no simulator was available. No passing RTL simulation is claimed.**

## Relationship to the real design

Keep three separate concepts in the production cache:

1. Request records: A and D addresses plus metadata and validity.
2. Array-port commands: tag/data set indices, read enables, write enables, data and masks.
3. Controller state: eviction, refill, installation, replay and explicit maintenance operations.

For a single-ported write-back data cache, a store hit in D can write the data array while a younger store in A reads the *separate* tag array. A younger load instead also needs a data-array read, so that overlap requires stalling, replay, forwarding or another suitable memory port. The real cache must explicitly schedule that conflict; this address-only experiment intentionally does not implement store scheduling.

Useful primary references:

- Wally cache datapath: https://github.com/openhwfoundation/cvw/blob/main/src/cache/cache.sv
- Wally cache controller: https://github.com/openhwfoundation/cvw/blob/main/src/cache/cachefsm.sv
- Wally cache way/arrays: https://github.com/openhwfoundation/cvw/blob/main/src/cache/cacheway.sv
- Ibex cache documentation: https://ibex-core.readthedocs.io/en/latest/03_reference/icache.html
- CVA6 write-through-cache read controller (overlap inside READ): https://github.com/openhwfoundation/cva6/blob/master/core/cache_subsystem/wt_dcache_ctrl.sv
- Verilator executable simulation example: https://verilator.org/guide/latest/example_cc.html
