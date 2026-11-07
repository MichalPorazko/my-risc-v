# Bounded cache / AXI thesis scope

Status: architecture recommendation and illustrative code, NOT a new implemented cache or bus controller. This note does not alter the RTL, the cache geometry, or any existing interface. The SystemVerilog below is a small teaching contract, not an additional production package. No new simulation or synthesis result is claimed for this documentation-only change.

## Recommended boundary

Keep the previously chosen RISC-V / AXI hierarchy: a bare core with native instruction/data ports, and sibling I/D memory subsystems inside the CPU wrapper. Focus the initial thesis work on the D-side cache and one bounded AXI manager. This is not a project to implement a general AXI crossbar or the PULP AXI library.

For the D-side, use:

```
                    native CPU request
                            |
                      request router
                       /          \
               cacheable        uncached
                  |                |
             cache_core       uncached_access
                  |                |
             line transfers   scalar transfers
                       \          /
                  native transfer selector
                            |
                     axi_master_backend
                            |
                       AXI manager
```

The uncached controller is a sibling of cache_core, not part of the cache lookup/replacement controller. Both can be enclosed in data_memory_subsystem. The placement inside or outside a module named `cache` is a packaging decision; the access semantics are the requirement.

A cache-only component can require its caller to send only cacheable requests. A SoC that uses side-effecting MMIO must still provide a suitable path to those registers somewhere. With one native CPU request active until its response and no independent background requests, only one branch is active. Preserve that branch's ownership until completion rather than creating a general AXI crossbar. The instruction side remains a separate subsystem; a later merge of AXI managers can reuse a library component.

## Initial feature profile

- Four-way cache and tree-PLRU, retaining the existing educational goal.
- Blocking cache: do not accept another CPU request during an outstanding miss.
- One write policy: retain the previously discussed write-back/write-allocate policy. Do not implement a selectable write-through/write-back combination initially.
- AXI4 INCR line reads and writebacks; fixed data width initially; one outstanding transaction total per backend and a constant ID. The backend must still handle arbitrary legal channel stalls and independent AW/W acceptance.
- A separate scalar bypass for supported, naturally aligned byte/halfword/word accesses. Preserve address and size; do not turn a device read into a line refill.
- Refill storage, failed-refill rejection, and dirty-data retention until successful writeback.
- Fixed, disjoint, line-aligned cacheable and device regions in the initial test platform. No cached/uncached aliases or dynamic memory-type changes.
- No new crossbar, coherence, atomics, MMU/PMA implementation, Linux boot, or generic malformed-peer recovery subsystem as a prerequisite to component validation.

There must still be a documented maintenance/ownership rule before introducing self-modifying code, DMA, or cached/uncached aliases. Serial CPU requests alone do not make dirty cache data visible to an incoherent device.

## What uncached means in this design

A cacheable miss may fetch and install a reusable line. An uncached access performs the requested external access without satisfying it from or allocating it in this local cache. These are different cases, not two names for a miss.

For a hypothetical counter register, consecutive reads must consult the device again, not reuse the previous read value. Reading an adjacent device register as part of a speculative line fill could also cause an unintended side effect. A temporary register that holds the current response under backpressure is not a cache entry.

Do not confuse uncacheable with write-through: write-through still maintains cached copies on hits. Do not confuse no-write-allocate with uncacheable either: it describes what happens on a store miss, not whether the location can ever reside in the cache.

## Error ownership

The backend owns AXI handshakes, beat counting, RLAST/WLAST interpretation, RRESP/BRESP decoding and transfer completion. The cache owns whether returned data may become valid cache state and whether modified data may be released. The CPU/system owns architectural fault handling and system recovery.

RLAST is a final-read-beat marker, not an error flag. An error in RRESP is a normal protocol response, whereas a wrong RLAST position is a protocol violation. For a legal error response, finish the required response traffic and report failure; do not silently install a line or automatically retry a side-effecting operation. For protocol violations, simulation assertions and a documented fatal/isolation policy can be the initial scope; arbitrary recovery from a broken peer is a different project. A timeout does not cancel an accepted AXI transaction.

The ordinary, successful final beat must not hide an error on an earlier beat. The backend must accumulate transfer-wide failure and include the last beat's status.

### Illustrative typed result (not wired into the existing design)

```systemverilog
package cache_backend_contract_example_pkg;
    // 32-byte line is an EXAMPLE, not a change to the repository geometry.
    localparam int unsigned LINE_BITS = 256;

    typedef struct packed {
        logic access_error;   // A legal bus response reported failure.
        logic protocol_error; // The observed protocol was malformed.
    } transfer_status_t;

    typedef struct packed {
        logic [LINE_BITS-1:0] line_data;
        transfer_status_t    status;
    } refill_result_t;
endpackage

module refill_install_example (
    input logic result_valid_i,
    output logic result_ready_o,
    input cache_backend_contract_example_pkg::refill_result_t result_i,
    input logic cache_can_consume_i,
    output logic install_line_o,
    output logic refill_failed_o
);
    logic accepted;
    logic failed;

    assign result_ready_o = cache_can_consume_i;
    assign accepted = result_valid_i && result_ready_o;
    assign failed = result_i.status.access_error ||
                    result_i.status.protocol_error;

    assign install_line_o  = accepted && !failed;
    assign refill_failed_o = accepted &&  failed;
endmodule
```

Contract: one outstanding refill; the requester has retained destination set/way. The producer holds a complete result stable until acceptance. `install_line_o` means permission to install the assembled result, not proof that an SRAM can write a full line in one cycle. This snippet is not an AXI error detector, a complete fill controller, or a promise that a backend can terminate any malformed AXI exchange. A backend that becomes stuck after a protocol violation may instead signal a fatal status and stop.

## What to borrow from the references

Joao Vieira Rodrigues de Almeida Roque, *Development Environment for a RISC-V processor: Cache*, January 2021 (the supplied thesis):

- Section 3.1 / Figure 3.1, printed pp. 11-13: Front-End, Cache-Memory, Back-End partition.
- Section 3.5 / Figure 3.14, printed pp. 27-34: separate read/write backend controllers.
- Section 4.1 / Figure 4.1, printed p. 36 (PDF page 52): UART and other peripherals are separate interconnect destinations from the external-memory cache branch.
- The described cache is write-through/no-write-allocate with a write-through buffer. It is not a write-back cache; section 6.2 lists write-back/write-allocate as future work. Borrow the partition, not all its state machines.
- The native `ready` signal in section 3.2 acknowledges completion. It must not be confused with request acceptance on our decoupled request/response interface.
- Critical protocol distinction: Figure 3.16 waits for AWREADY before entering its WVALID state. Arm IHI 0022H, A3.3.1, warns against that dependency for a general AXI manager. Treat the thesis diagram as the author's design description, not a normative AXI requirement. Its automatic retry policy is also not a generally safe policy for arbitrary MMIO.

Ultraembedded:
- `dcache.v` encloses cached and uncached submodules plus a memory-side mux and adapter.
- `dcache_axi.v` provides buffering/tracking and instantiates `dcache_axi_axi.v` for AXI channel logic.
- `inport` / `outport` name endpoint sides; `_i` / `_o` name signal directions relative to the module. Thus `inport_rdata_o` is data returned toward the upstream client.

Wally:
- In `src/lsu/lsu.sv`, ordinary `BusRW` and `CacheRWM` requests are gated on opposite values of CacheableM. The cache instance and AHB interface are distinct modules. This is an example of keeping normal uncached loads/stores outside the cache module; maintenance operations have separate rules.

HPDcache:
- The documented Uncacheable Handler issues memory requests through the cache-memory interfaces. Its location is an integration choice, not a requirement to copy HPDcache's other machinery.
- The Cacheability section specifies an uncacheable request attribute and warns about changing attributes for the same line.

## Suggested experiments

A candidate thesis question is: how do line size and the cache-to-AXI buffering boundary affect miss latency, sustained burst throughput, and hardware cost under controlled memory latency/backpressure?

Measure a small number of variants with a fixed workload and fixed total cache capacity. Compare line sizes while adjusting set count appropriately. Compare a buffered backend variant against the chosen baseline only after baseline correctness. Use directed and randomized traffic, a reference memory model, and assertions. Include repeated read-sensitive MMIO and first/middle/last-beat read errors. Record synthesis memory assumptions so a register-based array is not misrepresented as a physical SRAM macro.

A mini-SoC is the integration target; a custom processor, custom crossbar, Linux boot, and three PDK ports are not required to validate the cache/AXI component thesis. Supervisor agreement is still needed on the academic scope.

## External sources

- HPDcache architecture, Uncacheable Handler: https://openhw-group-cv-hpdcache.readthedocs-hosted.com/architecture.html#uncacheable-handler
- HPDcache interfaces, Cacheability: https://openhw-group-cv-hpdcache.readthedocs-hosted.com/interface.html#cacheability
- Wally LSU: https://github.com/openhwfoundation/cvw/blob/main/src/lsu/lsu.sv
- Ultraembedded cache wrapper: https://github.com/ultraembedded/riscv/blob/master/top_cache_axi/src_v/dcache.v
- Ultraembedded AXI wrapper: https://github.com/ultraembedded/riscv/blob/master/top_cache_axi/src_v/dcache_axi.v
- Ultraembedded AXI channel adapter: https://github.com/ultraembedded/riscv/blob/master/top_cache_axi/src_v/dcache_axi_axi.v
- Arm IHI 0022H, especially A3.2, A3.3.1, A3.4.5: https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/IHI0022H_amba_axi_protocol_spec.pdf
- Linux Bus-Independent Device Accesses, Memory Mapped IO / ioremap: https://docs.kernel.org/driver-api/device-io.html

The thesis page references are to the supplied January 2021 PDF, not claims about the current IOb-Cache implementation.
