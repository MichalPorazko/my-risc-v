// Exact-size, non-posted, single-beat AXI4 manager. One request outstanding.
// This is intentionally the uncached engine, NOT the line-refill AXI adapter.
module memsys_uncached_axi #(
  parameter logic [3:0] AXI_ID = 4'd0
) (
  input logic clk_i, rst_ni,
  input logic req_valid_i,
  output logic req_ready_o,
  input memory_access_pkg::memory_access_t req_i,
  output logic rsp_valid_o,
  input logic rsp_ready_i,
  output memory_access_pkg::memory_response_t rsp_o,
  output memory_axi_pkg::axi4_request_t axi_o,
  input memory_axi_pkg::axi4_response_t axi4_i,
  output memory_access_pkg::memory_events_t events_o
);
  import memory_access_pkg::*;
  import memory_axi_pkg::*;
  typedef enum logic [2:0] {IDLE, READ_ADDRESS, READ_DATA, WRITE_SEND, WRITE_RESPONSE, RESPONSE} state_t;
  state_t state_q, state_d;
  memory_access_t req_q;
  memory_response_t rsp_q;
  memory_access_decision_t decision;
  axi4_address_t address;
  logic aw_done_q, w_done_q, read_error_q;
  logic aw_fire, w_fire, r_fire, b_fire;

  always_comb begin
    decision = classify_access(req_i);
    address = '0;
    address.id = AXI_ID;
    address.addr = req_q.paddr; // Do not align down a byte/halfword device access.
    address.len = 8'd0;
    address.size = {1'b0, req_q.size};
    address.burst = 2'b01;
    address.cache = encode_axcache(req_q.attributes.kind);
    address.prot = {req_q.operation == MEM_FETCH, req_q.nonsecure, req_q.privileged};
    axi_o = '0;
    axi_o.aw = address; axi_o.ar = address;
    axi_o.w.data = req_q.wdata;
    axi_o.w.strb = req_q.wstrb;
    axi_o.w.last = 1'b1;
    // VALID and payload depend only on saved state, never on AXI READY inputs.
    if (rst_ni) begin
      axi_o.ar_valid = (state_q == READ_ADDRESS);
      axi_o.r_ready = (state_q == READ_DATA);
      axi_o.aw_valid = (state_q == WRITE_SEND) && !aw_done_q;
      axi_o.w_valid = (state_q == WRITE_SEND) && !w_done_q;
      axi_o.b_ready = (state_q == WRITE_RESPONSE);
    end
    req_ready_o = rst_ni && (state_q == IDLE);
    rsp_valid_o = rst_ni && (state_q == RESPONSE);
    rsp_o = rsp_q;
    aw_fire = axi_o.aw_valid && axi4_i.aw_ready;
    w_fire = axi_o.w_valid && axi4_i.w_ready;
    r_fire = axi_o.r_ready && axi4_i.r_valid;
    b_fire = axi_o.b_ready && axi4_i.b_valid;
    events_o = '0;
    events_o.request_accepted = req_valid_i && req_ready_o;
    events_o.bus_transaction_completed = b_fire || (r_fire && axi4_i.r.last);
    events_o.response_accepted = rsp_valid_o && rsp_ready_i;
    state_d = state_q;
    case (state_q)
      IDLE: if (events_o.request_accepted) begin
        if (decision.route != ROUTE_BYPASS) state_d = RESPONSE;
        else if (req_i.operation == MEM_STORE) state_d = WRITE_SEND;
        else state_d = READ_ADDRESS;
      end
      READ_ADDRESS: if (axi_o.ar_valid && axi4_i.ar_ready) state_d = READ_DATA;
      READ_DATA: if (r_fire && axi4_i.r.last) state_d = RESPONSE;
      WRITE_SEND: if ((aw_done_q || aw_fire) && (w_done_q || w_fire)) state_d = WRITE_RESPONSE;
      WRITE_RESPONSE: if (b_fire) state_d = RESPONSE;
      RESPONSE: if (events_o.response_accepted) state_d = IDLE;
      default: state_d = IDLE;
    endcase
  end
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      state_q <= IDLE; req_q <= '0; rsp_q <= '0;
      aw_done_q <= 1'b0; w_done_q <= 1'b0; read_error_q <= 1'b0;
    end else begin
      state_q <= state_d;
      if (events_o.request_accepted) begin
        req_q <= req_i;
        aw_done_q <= 1'b0; w_done_q <= 1'b0; read_error_q <= 1'b0;
        rsp_q <= '0;
        if (decision.route != ROUTE_BYPASS) begin
          rsp_q.source <= COMPLETE_REJECTED;
          rsp_q.status <= (decision.status == MEM_OK) ? MEM_ACCESS_FAULT : decision.status;
        end else rsp_q.source <= COMPLETE_EXTERNAL_ACCESS;
      end
      if (aw_fire) aw_done_q <= 1'b1;
      if (w_fire) w_done_q <= 1'b1;
      if (r_fire) begin
        // Unexpected extra beats are drained, not allowed to become another load.
        read_error_q <= read_error_q || !axi4_i.r.last ||
          (axi4_i.r.resp != 2'b00) || (axi4_i.r.id != AXI_ID);
        if (axi4_i.r.last) begin
          rsp_q.rdata <= axi4_i.r.data;
          rsp_q.status <= (read_error_q || (axi4_i.r.resp != 2'b00) ||
                           (axi4_i.r.id != AXI_ID)) ? MEM_BUS_ERROR : MEM_OK;
        end
      end
      if (b_fire) begin
        rsp_q.status <= ((axi4_i.b.resp != 2'b00) || (axi4_i.b.id != AXI_ID)) ? MEM_BUS_ERROR : MEM_OK;
      end
    end
  end
endmodule
