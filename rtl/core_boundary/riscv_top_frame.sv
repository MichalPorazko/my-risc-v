// CPU WRAPPER boundary: core + future I/D cache subsystems. AXI starts here.
// axi_i_req_o and axi_d_req_o are two MANAGER ports. Never wire them together;
// connect them to a proper AXI mux/interconnect when building the SoC.
module riscv_top_frame (
  input logic clk_i, rst_ni,
  input logic [31:0] reset_vector_i,
  input logic irq_external_i, irq_timer_i, irq_software_i,
  output memory_axi_pkg::axi4_request_t axi_i_req_o,
  input memory_axi_pkg::axi4_response_t axi_i_rsp_i,
  output memory_axi_pkg::axi4_request_t axi_d_req_o,
  input memory_axi_pkg::axi4_response_t axi_d_rsp_i
);
  logic i_valid, i_ready, i_rsp_valid, i_rsp_ready;
  logic d_valid, d_ready, d_rsp_valid, d_rsp_ready;
  memory_access_pkg::memory_access_t i_req, d_req;
  memory_access_pkg::memory_response_t i_rsp, d_rsp;
  riscv_core_frame u_core (
    .clk_i, .rst_ni, .reset_vector_i,
    .irq_external_i, .irq_timer_i, .irq_software_i,
    .i_req_valid_o(i_valid), .i_req_ready_i(i_ready), .i_req_o(i_req),
    .i_rsp_valid_i(i_rsp_valid), .i_rsp_ready_o(i_rsp_ready), .i_rsp_i(i_rsp),
    .d_req_valid_o(d_valid), .d_req_ready_i(d_ready), .d_req_o(d_req),
    .d_rsp_valid_i(d_rsp_valid), .d_rsp_ready_o(d_rsp_ready), .d_rsp_i(d_rsp)
  );
  // These are explicitly non-functional endpoint placeholders, not caches.
  // Replace u_icache with the I-cache+adapter subsystem and u_dcache with the
  // D-cache+bypass+adapter subsystem. Their native/AXI boundaries are the point.
  cache_axi_endpoint_placeholder u_icache (
    .clk_i, .rst_ni, .req_valid_i(i_valid), .req_ready_o(i_ready), .req_i(i_req),
    .rsp_valid_o(i_rsp_valid), .rsp_ready_i(i_rsp_ready), .rsp_o(i_rsp),
    .axi_req_o(axi_i_req_o), .axi_rsp_i(axi_i_rsp_i)
  );
  cache_axi_endpoint_placeholder u_dcache (
    .clk_i, .rst_ni, .req_valid_i(d_valid), .req_ready_o(d_ready), .req_i(d_req),
    .rsp_valid_o(d_rsp_valid), .rsp_ready_i(d_rsp_ready), .rsp_o(d_rsp),
    .axi_req_o(axi_d_req_o), .axi_rsp_i(axi_d_rsp_i)
  );
endmodule

// Deliberately does NOT implement cache behavior or silently turn it into bypass.
module cache_axi_endpoint_placeholder (
  input logic clk_i, rst_ni,
  input logic req_valid_i,
  output logic req_ready_o,
  input memory_access_pkg::memory_access_t req_i,
  output logic rsp_valid_o,
  input logic rsp_ready_i,
  output memory_access_pkg::memory_response_t rsp_o,
  output memory_axi_pkg::axi4_request_t axi_req_o,
  input memory_axi_pkg::axi4_response_t axi_rsp_i
);
  assign req_ready_o = 1'b0;
  assign rsp_valid_o = 1'b0;
  assign rsp_o = '0;
  assign axi_req_o = '0;
  // synthesis translate_off
  always @(posedge clk_i)
    if (rst_ni && req_valid_i)
      $fatal(1, "Cache/AXI endpoint is a boundary placeholder, not an implemented cache");
  // synthesis translate_on
endmodule
