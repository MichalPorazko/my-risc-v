

module cache_axi_adapter #(
    parameter int unsigned PA_W = 32,
    parameter int unsigned DATA_W = 32,
    parameter int unsigned BEAT_W = 32,
    parameter int unsigned WAYS = 4,
    parameter int unsigned LINE_BYTES = 32
) (
    input logic clk, rst_ni,
    AXI_BUS.Master axi
);


    always_ff @( clk ) begin : blockName

        
        if (axi.aw_t.valid && axi.aw_t.ready)
            


    end




endmodule