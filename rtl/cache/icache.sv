

module icache()(

input  logic [1:0]             CacheReadEnable,           // [1] Read, [0] Write

);







endmodule

module icache_core #(
    parameter int unsigned PA_W = 32, DATA_W = 32, BEAT_W = 32,
    parameter int unsigned WAYS = 4, LINE_BYTES = 32
) (
    input logic clk_i, rst_ni,
    cache_cpu_if.responder cpu,
    cache_mem_if.requester mem
);
    
    
    always_ff @(posedge clk)
        //cache invalidate
        if (reset)
            cache.lines.meta.common.valid = 0;
        else



endmodule