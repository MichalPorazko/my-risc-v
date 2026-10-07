// Registered ready/valid FIFO. DEPTH=2 is a conservative AXI channel cut:
// no combinational path from output READY to input READY, or input VALID to output VALID.
// It is not a zero-latency, fall-through skid buffer.
module memsys_rv_fifo #(
  parameter type PAYLOAD_T = logic [31:0],
  parameter int unsigned DEPTH = 2
) (
  input logic clk_i, rst_ni,
  input logic flush_i,       // Tie LOW for AXI. Use only for discardable streams.
  input logic in_valid_i,
  output logic in_ready_o,
  input PAYLOAD_T in_payload_i,
  output logic out_valid_o,
  input logic out_ready_i,
  output PAYLOAD_T out_payload_o
);
  localparam int unsigned PTR_BITS = DEPTH > 1 ? $clog2(DEPTH) : 1;
  localparam int unsigned COUNT_BITS = $clog2(DEPTH+1);
  PAYLOAD_T storage [DEPTH];
  logic [PTR_BITS-1:0] read_q, write_q;
  logic [COUNT_BITS-1:0] count_q;
  logic push, pop;
  assign in_ready_o = rst_ni && !flush_i && count_q < COUNT_BITS'(DEPTH);
  assign out_valid_o = rst_ni && !flush_i && count_q != 0;
  assign out_payload_o = storage[read_q];
  assign push = in_valid_i && in_ready_o;
  assign pop = out_valid_o && out_ready_i;
  always_ff @(posedge clk_i) begin
    if (!rst_ni || flush_i) begin
      count_q <= '0; read_q <= '0; write_q <= '0;
    end else begin
      case ({push,pop})
        2'b10: count_q <= count_q + 1'b1;
        2'b01: count_q <= count_q - 1'b1;
        default: ;
      endcase
      if (push) begin
        storage[write_q] <= in_payload_i;
        write_q <= (write_q == PTR_BITS'(DEPTH-1)) ? '0 : write_q + 1'b1;
      end
      if (pop) read_q <= (read_q == PTR_BITS'(DEPTH-1)) ? '0 : read_q + 1'b1;
    end
  end
  initial assert (DEPTH > 0) else $fatal(1, "FIFO DEPTH must be positive");
endmodule
