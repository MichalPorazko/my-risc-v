// Bus-independent icache subsystem. Core-specific logic is in icache_core.
module icache_subsystem #(
    parameter int unsigned PA_W = 32,
    parameter int unsigned DATA_W = 32,
    parameter int unsigned BEAT_W = 32,
    parameter int unsigned WAYS = 4,
    parameter int unsigned LINE_BYTES = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    cache_mem_if.requester mem
);
    cache_cpu_if #(.PA_W(PA_W), .DATA_W(DATA_W)) cached_cpu ();
    cache_cpu_if #(.PA_W(PA_W), .DATA_W(DATA_W)) uncached_cpu ();
    cache_mem_if #(.PA_W(PA_W), .BEAT_W(BEAT_W)) cached_mem ();
    cache_mem_if #(.PA_W(PA_W), .BEAT_W(BEAT_W)) uncached_mem ();

    // One CPU request outstanding; remember selected route through response.
    cache_cpu_router u_router (
        .clk_i, .rst_ni, .cpu(cpu),
        .cached(cached_cpu), .uncached(uncached_cpu)
    );

    icache_core #(
        .PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W),
        .WAYS(WAYS), .LINE_BYTES(LINE_BYTES)
    ) u_core (.clk_i, .rst_ni, .cpu(cached_cpu), .mem(cached_mem));

    uncached_unit #(.PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W))
        u_uncached (.clk_i, .rst_ni, .cpu(uncached_cpu), .mem(uncached_mem));

    // Hold selected owner for command, write beats, and all response beats.
    cache_mem_mux2 u_mem_mux (
        .clk_i, .rst_ni, .in0(cached_mem), .in1(uncached_mem), .out(mem)
    );
endmodule

// Bus-independent dcache subsystem. Core-specific logic is in dcache_core.
module dcache_subsystem #(
    parameter int unsigned PA_W = 32,
    parameter int unsigned DATA_W = 32,
    parameter int unsigned BEAT_W = 32,
    parameter int unsigned WAYS = 4,
    parameter int unsigned LINE_BYTES = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    cache_mem_if.requester mem
);
    cache_cpu_if #(.PA_W(PA_W), .DATA_W(DATA_W)) cached_cpu ();
    cache_cpu_if #(.PA_W(PA_W), .DATA_W(DATA_W)) uncached_cpu ();
    cache_mem_if #(.PA_W(PA_W), .BEAT_W(BEAT_W)) cached_mem ();
    cache_mem_if #(.PA_W(PA_W), .BEAT_W(BEAT_W)) uncached_mem ();

    // One CPU request outstanding; remember selected route through response.
    cache_cpu_router u_router (
        .clk_i, .rst_ni, .cpu(cpu),
        .cached(cached_cpu), .uncached(uncached_cpu)
    );

    dcache_core #(
        .PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W),
        .WAYS(WAYS), .LINE_BYTES(LINE_BYTES)
    ) u_core (.clk_i, .rst_ni, .cpu(cached_cpu), .mem(cached_mem));

    uncached_unit #(.PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W))
        u_uncached (.clk_i, .rst_ni, .cpu(uncached_cpu), .mem(uncached_mem));

    // Hold selected owner for command, write beats, and all response beats.
    cache_mem_mux2 u_mem_mux (
        .clk_i, .rst_ni, .in0(cached_mem), .in1(uncached_mem), .out(mem)
    );
endmodule
