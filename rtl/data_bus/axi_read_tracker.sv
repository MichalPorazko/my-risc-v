// Two-entry transaction table, extracted from the future AXI read adapter.
// allocate: reserve a slot BEFORE presenting a registered AR payload.
// issue: pulse on that payload's ARVALID && ARREADY handshake.
// r_ready_i: the real sink/buffer acceptance; this module stores no RDATA.
// A pipeline flush must NOT reset this table while bus responses remain.
module axi_read_tracker (
  input logic clk_i,
  input logic rst_ni,
  input logic alloc_valid_i,
  output logic alloc_ready_o,
  input axi_adapter_pkg::read_metadata_t alloc_metadata_i,
  output axi_adapter_pkg::axi_id_t alloc_id_o,
  input logic issue_valid_i,
  input axi_adapter_pkg::axi_id_t issue_id_i,
  input logic r_valid_i,
  input logic r_ready_i,
  input axi_adapter_pkg::axi_id_t r_id_i,
  input logic r_last_i,
  input logic [1:0] r_resp_i,
  output logic r_known_o,
  output axi_adapter_pkg::read_metadata_t r_metadata_o,
  output axi_adapter_pkg::beat_index_t r_beat_o,
  output logic r_expected_last_o,
  output logic r_error_o,
  output logic [1:0] busy_o,
  output logic protocol_error_o
);
  import axi_adapter_pkg::*;
  read_slot_t slots_q [READ_SLOTS];
  logic issue_known;

  always_comb begin
    alloc_ready_o = 1'b0;
    alloc_id_o = '0;
    for (int unsigned n = 0; n < READ_SLOTS; n++) begin
      busy_o[n] = slots_q[n].valid;
      if (!alloc_ready_o && !slots_q[n].valid) begin
        alloc_ready_o = 1'b1;
        alloc_id_o = axi_id_t'(n);
      end
    end
    // Gate lookups before indexing. IDs 2 and 3 must never alias 0 and 1.
    issue_known = 1'b0;
    if (issue_id_i < axi_id_t'(READ_SLOTS))
      issue_known = slots_q[issue_id_i[0]].valid &&
                    !slots_q[issue_id_i[0]].issued;
    r_known_o = 1'b0;
    r_metadata_o = '0;
    r_beat_o = '0;
    r_expected_last_o = 1'b0;
    r_error_o = 1'b0;
    if (r_id_i < axi_id_t'(READ_SLOTS)) begin
      if (slots_q[r_id_i[0]].valid && slots_q[r_id_i[0]].issued) begin
        r_known_o = 1'b1;
        r_metadata_o = slots_q[r_id_i[0]].metadata;
        r_beat_o = slots_q[r_id_i[0]].beat;
        r_expected_last_o = r_beat_o == r_metadata_o.last_beat;
        r_error_o = slots_q[r_id_i[0]].error_seen || r_resp_i[1] ||
                    (r_last_i != r_expected_last_o);
      end
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      for (int unsigned n = 0; n < READ_SLOTS; n++) slots_q[n] <= '0;
      protocol_error_o <= 1'b0;
    end else begin
      if (alloc_valid_i && alloc_ready_o) begin
        slots_q[alloc_id_o[0]] <= '{
          valid: 1'b1, issued: 1'b0, metadata: alloc_metadata_i,
          beat: '0, error_seen: 1'b0
        };
      end
      if (issue_valid_i) begin
        if (issue_known) slots_q[issue_id_i[0]].issued <= 1'b1;
        else protocol_error_o <= 1'b1;
      end
      if (r_valid_i && r_ready_i) begin
        if (!r_known_o) protocol_error_o <= 1'b1;
        else begin
          if (r_last_i != r_expected_last_o) protocol_error_o <= 1'b1;
          if (r_last_i) begin
            // Reuse only next cycle: no same-cycle free-list bypass.
            slots_q[r_id_i[0]].valid <= 1'b0;
            slots_q[r_id_i[0]].issued <= 1'b0;
          end else begin
            slots_q[r_id_i[0]].error_seen <= r_error_o;
            // Saturate on malformed overlong responses; do not wrap.
            if (slots_q[r_id_i[0]].beat != 3'd7)
              slots_q[r_id_i[0]].beat <= slots_q[r_id_i[0]].beat + 3'd1;
          end
        end
      end
    end
  end
endmodule
