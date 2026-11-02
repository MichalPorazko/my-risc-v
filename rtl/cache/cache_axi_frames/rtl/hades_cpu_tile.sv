// Schematic integration boundary, not a replacement for your existing core.
// Both externally supplied AXI interfaces must have widths matching parameters.
module hades_cpu_tile #(
    parameter int unsigned PA_W = 32,
    parameter int unsigned DATA_W = 32,
    parameter int unsigned BEAT_W = 32
) (
    input logic clk_i, rst_ni,
    AXI_BUS.Master axi_i,
    AXI_BUS.Master axi_d
);
    cache_cpu_if #(.PA_W(PA_W), .DATA_W(DATA_W)) imem ();
    cache_cpu_if #(.PA_W(PA_W), .DATA_W(DATA_W)) dmem ();

    hades_pipeline_frame u_pipeline (
        .clk_i, .rst_ni, .imem(imem), .dmem(dmem)
    );
    icache_axi #(.PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W))
        u_icache (.clk_i, .rst_ni, .cpu(imem), .axi(axi_i));
    dcache_axi #(.PA_W(PA_W), .DATA_W(DATA_W), .BEAT_W(BEAT_W))
        u_dcache (.clk_i, .rst_ni, .cpu(dmem), .axi(axi_d));
endmodule
