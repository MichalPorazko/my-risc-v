// Intentionally inactive pipeline placeholder. No instruction execution exists.
// Replace this module later, or use a test-only producer with the same port list.
// The execution-side address calculation, translation/property-context producer,
// retirement, interrupt handling and fetch scheduling all remain unimplemented.
module riscv_pipeline_frame (
  input logic clk_i, rst_ni,
  input logic [31:0] reset_vector_i,
  input logic irq_external_i, irq_timer_i, irq_software_i,
  output logic i_req_valid_o,
  input logic i_req_ready_i,
  output memory_access_pkg::memory_access_t i_req_o,
  input logic i_rsp_valid_i,
  output logic i_rsp_ready_o,
  input memory_access_pkg::memory_response_t i_rsp_i,
  output logic execute_valid_o,
  input logic execute_ready_i,
  output rv32_memory_pkg::lsu_request_t execute_o,
  output core_boundary_pkg::lsu_memory_context_t context_o,
  input logic result_valid_i,
  output logic result_ready_o,
  input rv32_memory_pkg::lsu_response_t result_i
);
  assign i_req_valid_o = 1'b0;
  assign i_req_o = '0;
  assign i_rsp_ready_o = 1'b0;
  assign execute_valid_o = 1'b0;
  assign execute_o = '0;
  assign context_o = '0;
  assign result_ready_o = 1'b0;
endmodule
