// BARE CORE boundary: native instruction/data ports, not AXI.
// Caches will be siblings of this module in riscv_top_frame.
module riscv_core_frame (
  input logic clk_i, rst_ni,
  input logic [31:0] reset_vector_i,
  input logic irq_external_i, irq_timer_i, irq_software_i,
  output logic i_req_valid_o,
  input logic i_req_ready_i,
  output memory_access_pkg::memory_access_t i_req_o,
  input logic i_rsp_valid_i,
  output logic i_rsp_ready_o,
  input memory_access_pkg::memory_response_t i_rsp_i,
  output logic d_req_valid_o,
  input logic d_req_ready_i,
  output memory_access_pkg::memory_access_t d_req_o,
  input logic d_rsp_valid_i,
  output logic d_rsp_ready_o,
  input memory_access_pkg::memory_response_t d_rsp_i
);
  logic execute_valid, execute_ready, result_valid, result_ready;
  rv32_memory_pkg::lsu_request_t execute_request;
  rv32_memory_pkg::lsu_response_t execute_result;
  core_boundary_pkg::lsu_memory_context_t memory_context;

  riscv_pipeline_frame u_pipeline (
    .clk_i, .rst_ni, .reset_vector_i,
    .irq_external_i, .irq_timer_i, .irq_software_i,
    .i_req_valid_o, .i_req_ready_i, .i_req_o,
    .i_rsp_valid_i, .i_rsp_ready_o, .i_rsp_i,
    .execute_valid_o(execute_valid), .execute_ready_i(execute_ready),
    .execute_o(execute_request), .context_o(memory_context),
    .result_valid_i(result_valid), .result_ready_o(result_ready), .result_i(execute_result)
  );
  riscv_lsu_frame u_lsu (
    .clk_i, .rst_ni,
    .execute_valid_i(execute_valid), .execute_ready_o(execute_ready),
    .execute_i(execute_request), .context_i(memory_context),
    .result_valid_o(result_valid), .result_ready_i(result_ready), .result_o(execute_result),
    .d_req_valid_o, .d_req_ready_i, .d_req_o,
    .d_rsp_valid_i, .d_rsp_ready_o, .d_rsp_i
  );
endmodule
