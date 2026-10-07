// One accepted request at a time. Preserve its selected path until its response.
// Downstream responders must not return a response in the request-accept cycle.
module memsys_request_router (
  input logic clk_i, rst_ni,
  input logic req_valid_i,
  output logic req_ready_o,
  input memory_access_pkg::memory_access_t req_i,
  // Assert only when this request is no longer speculative and older operations
  // cannot cause it to be squashed. This is NOT a retirement acknowledgement.
  input logic safe_to_issue_i,
  output logic rsp_valid_o,
  input logic rsp_ready_i,
  output memory_access_pkg::memory_response_t rsp_o,
  output logic cached_valid_o,
  input logic cached_ready_i,
  output memory_access_pkg::memory_access_t cached_req_o,
  input logic cached_rsp_valid_i,
  output logic cached_rsp_ready_o,
  input memory_access_pkg::memory_response_t cached_rsp_i,
  output logic bypass_valid_o,
  input logic bypass_ready_i,
  output memory_access_pkg::memory_access_t bypass_req_o,
  input logic bypass_rsp_valid_i,
  output logic bypass_rsp_ready_o,
  input memory_access_pkg::memory_response_t bypass_rsp_i
);
  import memory_access_pkg::*;
  typedef enum logic [2:0] {IDLE, SEND_CACHE, WAIT_CACHE, SEND_BYPASS, WAIT_BYPASS, REJECT} state_t;
  state_t state_q, state_d;
  memory_access_t req_q;
  memory_access_decision_t decision;
  memory_status_t fault_q;

  always_comb begin
    decision = classify_access(req_i);
    state_d = state_q;
    req_ready_o = rst_ni && (state_q == IDLE) &&
      (!decision.requires_safe_issue || safe_to_issue_i);
    rsp_valid_o = 1'b0; rsp_o = '0;
    cached_valid_o = 1'b0; cached_rsp_ready_o = 1'b0;
    bypass_valid_o = 1'b0; bypass_rsp_ready_o = 1'b0;
    cached_req_o = req_q; bypass_req_o = req_q;
    case (state_q)
      IDLE: if (req_valid_i && req_ready_o) begin
        case (decision.route)
          ROUTE_CACHE: state_d = SEND_CACHE;
          ROUTE_BYPASS: state_d = SEND_BYPASS;
          default: state_d = REJECT;
        endcase
      end
      SEND_CACHE: begin
        cached_valid_o = rst_ni;
        if (cached_valid_o && cached_ready_i) state_d = WAIT_CACHE;
      end
      WAIT_CACHE: begin
        rsp_valid_o = rst_ni && cached_rsp_valid_i;
        rsp_o = cached_rsp_i; cached_rsp_ready_o = rst_ni && rsp_ready_i;
        if (rsp_valid_o && rsp_ready_i) state_d = IDLE;
      end
      SEND_BYPASS: begin
        bypass_valid_o = rst_ni;
        if (bypass_valid_o && bypass_ready_i) state_d = WAIT_BYPASS;
      end
      WAIT_BYPASS: begin
        rsp_valid_o = rst_ni && bypass_rsp_valid_i;
        rsp_o = bypass_rsp_i; bypass_rsp_ready_o = rst_ni && rsp_ready_i;
        if (rsp_valid_o && rsp_ready_i) state_d = IDLE;
      end
      REJECT: begin
        rsp_valid_o = rst_ni;
        rsp_o.status = fault_q; rsp_o.source = COMPLETE_REJECTED;
        if (rsp_valid_o && rsp_ready_i) state_d = IDLE;
      end
      default: state_d = IDLE;
    endcase
  end
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      state_q <= IDLE; req_q <= '0; fault_q <= MEM_OK;
    end else begin
      state_q <= state_d;
      if (req_valid_i && req_ready_o) begin
        req_q <= req_i; fault_q <= decision.status;
      end
    end
  end
endmodule
