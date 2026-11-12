# HaDes-V: cache / AXI connection frames

## Status

These are original, provisional interface definitions and structural wrappers, NOT a functioning cache, CPU, or AXI bridge. The user's promised pipeline-interface guidelines were not included in the message, so no final inter-stage payload has been selected. No repository was modified.

No simulator, compiler, synthesis run, or protocol verification was performed on these files. Unimplemented modules deliberately stop simulation with `$fatal`. Do not synthesize the placeholder file. Replace each shell with its real implementation rather than removing the guard and using undriven outputs.

## Recommended hierarchy

    hades_cpu_tile
      hades_pipeline_frame (replace with existing pipeline integration)
        imem: native requester -> icache_axi.cpu
        dmem: native requester -> dcache_axi.cpu
      icache_axi
        icache_subsystem -> native transfer port -> cache_axi_adapter -> AXI I manager
      dcache_axi
        dcache_subsystem -> native transfer port -> cache_axi_adapter -> AXI D manager

Each bus-independent cache subsystem contains:

    native CPU port -> cache_cpu_router -> cached CPU port -> [i/d]cache_core --+
                                      -> uncached CPU port -> uncached_unit -+-> cache_mem_mux2

The two AXI ports may remain separate or enter a proper AXI mux/interconnect. They must not be electrically tied together. The mux must preserve transaction ownership and route responses/IDs. One outstanding transfer in each local adapter permits I/D overlap in a fabric that supports both.

The existing shared/common cache mechanisms (arrays, lookup, metadata, PLRU) belong inside the two controllers. No generic I_CACHE/D_CACHE mode switch is required in those mechanisms.

## Interface contracts

All interfaces use the same clock domain and active-low reset convention in their connected modules. Interface declarations contain wires/variables only: no FIFO, registers, arbitration, or automatic protocol checking.

On any ready/valid stream, transfer happens at a rising edge with valid && ready. The sender asserts valid independently of ready and holds valid and its entire payload stable while stalled. A response producer has the same obligation. Reset behavior must be implemented in endpoints; these unclocked interface declarations do not implement reset themselves.

### cache_cpu_if

This is a native request/response memory port, not AXI and not an inter-stage pipeline record. The initial contract permits one outstanding request per I or D port, and exactly one response per accepted read OR write. Request acceptance is not operation completion. No cancellation or CPU request IDs are defined yet.

The example uses physical BYTE addresses. req_size is log2(bytes accessed); req_wstrb identifies byte lanes; req_wdata is lane positioned. The example assumes little-endian, ordinary naturally aligned accesses that fit in a data word. The cache returns raw lane-positioned data and the LSU performs extraction/sign extension. The response's unused read lanes have no meaning for a narrow uncached read. Cached reads can return the containing word.

This is an illustrative word-sized payload, NOT a decision to abandon the previously discussed two-word LSU window. Before integrating that datapath, replace/extend the payload and document its base-address, read-window, write-window and mask conventions. Native response/window width and AXI beat width are separate choices. Merely increasing DATA_W does not define a two-word window's alignment semantics.

PA_W is independent of XLEN; use the intended physical address width consistently through the cache, adapter, and fabric. Default example widths are 32. These interfaces do not truncate address bits automatically.

req_cacheable selects local cached versus uncached behavior. It is not the AXI AxCACHE field. Full memory-type, privilege, instruction/data, and ordering attributes need an explicit system policy before MMIO/Linux integration.

For the I port, only reads of permitted executable memory are legal. The frontend must not issue writes or speculate into side-effecting device regions. Enforce this contract in the actual implementation.

A successful write-back cache store response means the store was accepted into the local cache under its completion policy; it does not mean memory has received an AXI write. Uncached stores must not report AXI success before the B response.

### cache_mem_if

This is an internal transfer protocol, not an AXI subset advertised as AXI compliant. It has three streams: command, write data, response. The baseline accepts no second command until the final response for the first is consumed.

The motivation for retaining a native middle interface is concrete: I want your cache controller to say “read this line”, rather than to manage ARVALID, ARREADY, RID, and the lifetime of AXI response channels. Similarly, I do not want your AXI adapter to decide which cache way to evict.


cmd_beats is the ACTUAL number of beats (1..256); cmd_size is log2(bytes per beat). For the initial mapping, commands use naturally aligned incrementing transfers, with size no wider than BEAT_W/8, and must not cross an AXI 4 KiB boundary. Arbitrary unaligned bursts are outside this baseline.

A read command generates exactly cmd_beats response beats; rsp_last is set on the final beat. rsp_error describes its beat; the cache must accumulate errors and not mark a partially failed refill valid. Even after an error, the adapter must drain the remaining AXI burst according to the implemented protocol contract.

A write command is followed by exactly cmd_beats write-data handshakes, with w_last on the final beat. Write data is offered after native command acceptance; the native producer must not wait for an AXI address handshake. There is ONE response for the whole write, after the AXI B response, with rsp_last=1 and rsp_data ignored. The adapter buffers/retains that completion if the native consumer is stalled.

A 32-byte line on a 32-bit AXI data bus uses 8 beats. The adapter maps that to AxLEN=7, AxSIZE=2, INCR. A narrow uncached access uses one beat with its original byte address and transfer size; do not widen side-effecting MMIO reads into cache-line reads.

AXI channel state and IDs belong in cache_axi_adapter. Its AW/W engines must progress independently; valid must not depend on ready. A common ID is sufficient for a single-outstanding local adapter, but a mux combining I and D must distinguish their owners. An AXI transaction ID is not a cache tag or way index.

### rv_channel_if

A reusable ONE-WAY ready/valid envelope with a parameterized payload type. It may carry pipeline records, memory requests, memory responses, or other data. It is not AXI just because it has valid/ready. Pipeline flush/kill behavior must be defined separately; a branch flush is not cache invalidation and must not silently cancel an accepted memory/AXI transaction.

## Intentionally not settled or implemented

- Pipeline-stage payloads, flush/kill priority, precise exception/retirement integration.
- Cache maintenance request/completion interface and FENCE/FENCE.I sequencing.
- Atomic/LR/SC behavior, coherence, DMA/cache consistency, MMU/PTW routing.
- Cache arrays, cache FSMs, miss/hit timing, AXI FSMs, buffering, width conversion.
- Multiple outstanding requests within a single cache, IDs, MSHRs.

The structure leaves room for these; it does not claim they already work.

## PULP dependency and source order

Use PULP AXI's existing AXI_BUS interface; do not create a second competing AXI interface for these wrappers. In the inspected source its modport is named Master, so the wrappers use AXI_BUS.Master. AXI_BUS itself does not implement an AXI controller.

Typical source order (adapt to your chosen PULP checkout/build system):

    <pulp-axi>/src/axi_pkg.sv
    <pulp-axi>/src/axi_intf.sv
    rtl/rv_channel_if.sv
    rtl/cache_cpu_if.sv
    rtl/cache_mem_if.sv
    rtl/cache_subsystems.sv
    rtl/cache_axi_wrappers.sv
    templates/unimplemented_blocks.sv   # ONLY while inspecting/elaborating frames
    rtl/hades_cpu_tile.sv

Construct AXI_BUS instances in the parent with matching AXI_ADDR_WIDTH / AXI_DATA_WIDTH and nonzero AXI_ID_WIDTH / AXI_USER_WIDTH (e.g. 1 for each initially). Future AXI ID width depends on the selected mux/fabric. Full interface parameters and payload attributes must be checked against the actual integration configuration.

## Source references inspected

These references inform the architectural discussion; the frames do not reproduce their controller implementations.

- https://github.com/ultraembedded/riscv/blob/master/top_cache_axi/src_v/riscv_top.v
- https://github.com/ultraembedded/riscv/blob/master/top_cache_axi/src_v/dcache.v
- https://github.com/openhwfoundation/cva6/blob/master/core/cva6.sv
- https://github.com/openhwfoundation/cvw/blob/main/src/lsu/lsu.sv
- https://github.com/AleksandarLilic/ama-riscv/blob/master/src/ama_riscv_core_top.sv
- https://github.com/pulp-platform/axi/blob/master/src/axi_intf.sv

Snapshots accessed during this conversation; pin a commit in your project before implementation.
