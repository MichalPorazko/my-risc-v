// Queue of already assembled 32-bit instruction records. RVC assembly is upstream.
// A redirect discards queued instructions; it does NOT cancel accepted AXI reads.
module memsys_instruction_queue #(
  parameter int unsigned DEPTH = 4
) (
  input logic clk_i, rst_ni, redirect_i,
  input logic fetch_valid_i,
  output logic fetch_ready_o,
  input memory_access_pkg::instruction_queue_entry_t fetch_i,
  output logic decode_valid_o,
  input logic decode_ready_i,
  output memory_access_pkg::instruction_queue_entry_t decode_o
);
  memsys_rv_fifo #(
    .PAYLOAD_T(memory_access_pkg::instruction_queue_entry_t), .DEPTH(DEPTH)
  ) u_fifo (
    .clk_i, .rst_ni, .flush_i(redirect_i),
    .in_valid_i(fetch_valid_i), .in_ready_o(fetch_ready_o), .in_payload_i(fetch_i),
    .out_valid_o(decode_valid_o), .out_ready_i(decode_ready_i), .out_payload_o(decode_o)
  );
endmodule
