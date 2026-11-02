// Complete icache path plus an AXI manager adapter.
module icache_axi #(
    parameter int unsigned PA_W = 32,
    parameter int unsigned DATA_W = 32,
    parameter int unsigned BEAT_W = 32,
    parameter int unsigned WAYS = 4,
    parameter int unsigned LINE_BYTES = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    AXI_BUS.Master axi
);
    cache_mem_if #(.PA_W(PA_W), .BEAT_W(BEAT_W)) mem ();

    icache_subsystem #(
        .PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W),
        .WAYS(WAYS), .LINE_BYTES(LINE_BYTES)
    ) u_cache (.clk_i, .rst_ni, .cpu(cpu), .mem(mem));

    cache_axi_adapter #(.PA_W(PA_W), .BEAT_W(BEAT_W))
        u_axi (.clk_i, .rst_ni, .mem(mem), .axi(axi));
endmodule

// Complete dcache path plus an AXI manager adapter.
module dcache_axi #(
    parameter int unsigned PA_W = 32,
    parameter int unsigned DATA_W = 32,
    parameter int unsigned BEAT_W = 32,
    parameter int unsigned WAYS = 4,
    parameter int unsigned LINE_BYTES = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    AXI_BUS.Master axi
);
    cache_mem_if #(.PA_W(PA_W), .BEAT_W(BEAT_W)) mem ();

    dcache_subsystem #(
        .PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W),
        .WAYS(WAYS), .LINE_BYTES(LINE_BYTES)
    ) u_cache (.clk_i, .rst_ni, .cpu(cpu), .mem(mem));

    cache_axi_adapter #(.PA_W(PA_W), .BEAT_W(BEAT_W))
        u_axi (.clk_i, .rst_ni, .mem(mem), .axi(axi));
endmodule
