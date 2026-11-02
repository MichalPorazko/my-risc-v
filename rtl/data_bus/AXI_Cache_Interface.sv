

module cache_axi_adapter #(
    parameter int unsigned PA_W = 32, BEAT_W = 32
) (
    input logic clk_i, rst_ni,
    cache_axi_if.responder mem,
    AXI_BUS.Master axi
);
    // Own AXI channel state, local IDs, burst counters, and error handling.
    // AW and W progress independently. Writes complete after the B response.
    // UNIMPLEMENTED: replace this template with real RTL before simulation.
    initial $fatal(1, "cache_axi_adapter is an unimplemented connection template");
endmodule

