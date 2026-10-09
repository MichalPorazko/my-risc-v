// Initial LSU boundary with a small, testable naturally-aligned-access controller.
// NOT a complete LSU: no split sequencer, MMU, atomics, store buffer or fences.
// Only issue instructions that are safe to execute: accepted requests cannot be
// cancelled. A branch/pipeline flush is NOT connected to this module's reset.
module riscv_lsu_frame (
  input logic clk_i, rst_ni,
  input logic execute_valid_i,
  output logic execute_ready_o,
  input rv32_memory_pkg::lsu_request_t execute_i,
  input core_boundary_pkg::lsu_memory_context_t context_i,
  output logic result_valid_o,
  input logic result_ready_i,
  output rv32_memory_pkg::lsu_response_t result_o,

  // Native data port, passed through the bare core to its sibling D subsystem.
  output logic d_req_valid_o,
  input logic d_req_ready_i,
  output memory_access_pkg::memory_access_t d_req_o,
  input logic d_rsp_valid_i,
  output logic d_rsp_ready_o,
  input memory_access_pkg::memory_response_t d_rsp_i
);
  import rv32_memory_pkg::*;
  import memory_access_pkg::*;
  import core_boundary_pkg::*;
  typedef enum logic [2:0] {IDLE, CHECK, ISSUE, WAIT_RESPONSE, RESULT} state_t;
  state_t state_q, state_d;
  lsu_request_t request_q;
  lsu_memory_context_t context_q;
  logic [63:0] two_word_window_q;
  logic error_q;
  lsu_window_result_t formatted;
  memory_access_decision_t decision;

  always_comb begin
    formatted = format_lsu_window(request_q, two_word_window_q);
    d_req_o = '0;
    d_req_o.operation = request_q.is_store ? MEM_STORE : MEM_LOAD;
    d_req_o.paddr = context_q.paddr; // Keep ORIGINAL address and access size.
    d_req_o.size = request_q.size;
    d_req_o.wdata = formatted.store_window[31:0];
    d_req_o.wstrb = request_q.is_store ? formatted.byte_mask[3:0] : 4'b0;
    d_req_o.attributes = context_q.attributes;
    d_req_o.privileged = context_q.privileged;
    d_req_o.nonsecure = context_q.nonsecure;
    decision = classify_access(d_req_o);

    execute_ready_o = rst_ni && state_q == IDLE;
    d_req_valid_o = rst_ni && state_q == ISSUE;
    d_rsp_ready_o = rst_ni && state_q == WAIT_RESPONSE;
    result_valid_o = rst_ni && state_q == RESULT;
    result_o = '0;
    result_o.error = error_q;
    result_o.misaligned = formatted.misaligned;
    result_o.crossed_word = formatted.crossed_word;
    result_o.load_data = (request_q.is_load && !error_q) ? formatted.load_data : 32'b0;

    state_d = state_q;
    case (state_q)
      IDLE: if (execute_valid_i && execute_ready_o) state_d = CHECK;
      CHECK: begin
        if (formatted.illegal || formatted.misaligned ||
            decision.route == ROUTE_REJECT ||
            context_q.paddr[1:0] != request_q.effective_addr[1:0]) state_d = RESULT;
        else state_d = ISSUE;
      end
      ISSUE: if (d_req_valid_o && d_req_ready_i) state_d = WAIT_RESPONSE;
      WAIT_RESPONSE: if (d_rsp_valid_i && d_rsp_ready_o) state_d = RESULT;
      RESULT: if (result_valid_o && result_ready_i) state_d = IDLE;
      default: state_d = IDLE;
    endcase
  end

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      state_q <= IDLE; request_q <= '0; context_q <= '0;
      two_word_window_q <= '0; error_q <= 1'b0;
    end else begin
      state_q <= state_d;
      if (execute_valid_i && execute_ready_o) begin
        request_q <= execute_i; context_q <= context_i;
        two_word_window_q <= '0; error_q <= 1'b0;
      end
      if (state_q == CHECK && state_d == RESULT) error_q <= 1'b1;
      if (d_rsp_valid_i && d_rsp_ready_o) begin
        // Initial aligned profile needs only the first word. A future split
        // controller fills BOTH halves before calling the same formatter.
        two_word_window_q <= {32'b0, d_rsp_i.rdata};
        error_q <= d_rsp_i.status != MEM_OK;
      end
    end
  end
endmodule
