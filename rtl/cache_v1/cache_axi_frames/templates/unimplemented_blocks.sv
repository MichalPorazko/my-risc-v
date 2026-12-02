// These shells only describe module boundaries. They do NOT implement hardware.
// They deliberately stop simulation rather than pretending to answer requests.
// Do not include this file when real modules with these names exist.

module icache_core #(
    parameter int unsigned PA_W = 32, DATA_W = 32, BEAT_W = 32,
    parameter int unsigned WAYS = 4, LINE_BYTES = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    cache_mem_if.requester mem
);
    // Instantiate common arrays, lookup, metadata, and PLRU mechanisms here.
    // I/D policy and sequencing remain in their respective controllers.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "icache_core is an unimplemented connection template");
endmodule

module dcache_core #(
    parameter int unsigned PA_W = 32, DATA_W = 32, BEAT_W = 32,
    parameter int unsigned WAYS = 4, LINE_BYTES = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    cache_mem_if.requester mem
);
    // Instantiate common arrays, lookup, metadata, and PLRU mechanisms here.
    // I/D policy and sequencing remain in their respective controllers.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "dcache_core is an unimplemented connection template");
endmodule

module cache_axi_adapter #(
    parameter int unsigned PA_W = 32, BEAT_W = 32
) (
    input logic clk_i, rst_ni,
    cache_mem_if.responder mem,
    AXI_BUS.Master axi
);
    // Own AXI channel state, local IDs, burst counters, and error handling.
    // AW and W progress independently. Writes complete after the B response.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "cache_axi_adapter is an unimplemented connection template");
endmodule

module cache_cpu_router (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    cache_cpu_if.requester cached,
    cache_cpu_if.requester uncached
);
    // Route by req_cacheable; retain ownership until CPU response handshake.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "cache_cpu_router is an unimplemented connection template");
endmodule

module cache_mem_mux2 (
    input logic clk_i, rst_ni,
    cache_mem_if.responder in0,
    cache_mem_if.responder in1,
    cache_mem_if.requester out
);
    // Lock owner from command handshake through final response handshake.
    // This is a transaction arbiter, not independent muxes on each stream.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "cache_mem_mux2 is an unimplemented connection template");
endmodule

module uncached_unit #(
    parameter int unsigned PA_W = 32, DATA_W = 32, BEAT_W = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    cache_mem_if.requester mem
);
    // Preserve byte address, access size, and strobes. cmd_beats = 1.
    // DATA_W != BEAT_W requires explicit lane/width conversion logic.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "uncached_unit is an unimplemented connection template");
endmodule

module hades_pipeline_frame (
    input logic clk_i, rst_ni,
    cache_cpu_if.requester imem,
    cache_cpu_if.requester dmem
);
    // Placeholder for the existing pipeline, including its native memory ports.
    // Not a definition of the five inter-stage payloads.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "hades_pipeline_frame is an unimplemented connection template");
endmodule
