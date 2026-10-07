// Shape selection only; this is not an AXI transaction engine or a PMA checker.
module memsys_transfer_shape #(
  parameter int unsigned LINE_BYTES = 32
) (
  input memory_access_pkg::memory_access_t access_i,
  input memory_access_pkg::memory_transfer_purpose_t purpose_i,
  output memory_access_pkg::memory_transfer_shape_t shape_o,
  output logic legal_o
);
  import rv32_memory_pkg::*;
  import memory_access_pkg::*;
  memory_access_decision_t decision;
  always_comb begin
    decision = classify_access(access_i);
    shape_o = '0;
    shape_o.address = access_i.paddr;
    shape_o.beats = 9'd1;
    shape_o.beat_size = access_i.size;
    legal_o = (decision.route != ROUTE_REJECT);
    case (purpose_i)
      TRANSFER_UNCACHED: legal_o = legal_o && (decision.route == ROUTE_BYPASS);
      TRANSFER_REFILL, TRANSFER_WRITEBACK: begin
        // A line transfer is NEVER a fallback for an uncached/device access.
        legal_o = legal_o && (decision.route == ROUTE_CACHE);
        shape_o.address = access_i.paddr & ~paddr_t'(LINE_BYTES - 1);
        shape_o.beats = 9'(LINE_BYTES / 4);
        shape_o.beat_size = MEM_SIZE_WORD;
      end
      default: legal_o = 1'b0;
    endcase
  end
  initial begin
    assert (LINE_BYTES >= 4 && LINE_BYTES <= 1024 &&
            (LINE_BYTES & (LINE_BYTES - 1)) == 0)
      else $fatal(1, "LINE_BYTES must be a power of two in [4,1024]");
  end
endmodule
