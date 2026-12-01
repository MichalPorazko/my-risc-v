// Retain a dirty line THROUGH its external completion, not merely WLAST.
// A failure is sticky and retains data/context. No automatic retry or discard.
module memsys_writeback_buffer #(
  parameter int unsigned LINE_BYTES = 32,
  parameter int unsigned BEAT_BITS = 32,
  parameter type CONTEXT_T = logic [33:0]
) (
  input logic clk_i, rst_ni,
  input logic line_valid_i,
  output logic line_ready_o,
  input CONTEXT_T context_i,
  input logic [LINE_BYTES*8-1:0] line_i,
  output logic command_valid_o,
  input logic command_ready_i,
  output CONTEXT_T context_o,
  output logic beat_valid_o,
  input logic beat_ready_i,
  output logic [BEAT_BITS-1:0] beat_data_o,
  output logic [BEAT_BITS/8-1:0] beat_strb_o,
  output logic beat_last_o,
  input logic completion_valid_i,
  output logic completion_ready_o,
  input logic completion_error_i,
  input logic retry_i,         // Explicit system recovery; never automatic
  output logic failed_o,
  output logic released_o     // Success pulse; owner may now discard this copy
);
  localparam int unsigned BEATS = LINE_BYTES*8/BEAT_BITS;
  localparam int unsigned INDEX_BITS = (BEATS > 1) ? $clog2(BEATS) : 1;
  typedef enum logic [2:0] {EMPTY, COMMAND, DATA, WAIT_COMPLETION, FAILED} state_t;
  state_t state_q, state_d;
  CONTEXT_T context_q;
  logic [LINE_BYTES*8-1:0] line_q;
  logic [INDEX_BITS-1:0] beat_index_q;
  assign line_ready_o = rst_ni && state_q == EMPTY;
  assign command_valid_o = rst_ni && state_q == COMMAND;
  assign context_o = context_q;
  assign beat_valid_o = rst_ni && state_q == DATA;
  assign beat_data_o = line_q[beat_index_q*BEAT_BITS +: BEAT_BITS];
  assign beat_strb_o = '1;
  assign beat_last_o = beat_index_q == INDEX_BITS'(BEATS-1);
  assign completion_ready_o = rst_ni && state_q == WAIT_COMPLETION;
  assign failed_o = rst_ni && state_q == FAILED;
  assign released_o = completion_valid_i && completion_ready_o && !completion_error_i;
  always_comb begin
    state_d = state_q;
    case (state_q)
      EMPTY: if (line_valid_i && line_ready_o) state_d = COMMAND;
      COMMAND: if (command_valid_o && command_ready_i) state_d = DATA;
      DATA: if (beat_valid_o && beat_ready_i && beat_last_o) state_d = WAIT_COMPLETION;
      WAIT_COMPLETION: if (completion_valid_i && completion_ready_o)
        state_d = completion_error_i ? FAILED : EMPTY;
      FAILED: if (retry_i) state_d = COMMAND;
      default: state_d = EMPTY;
    endcase
  end
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      state_q <= EMPTY; context_q <= '0; beat_index_q <= '0;
    end else begin
      state_q <= state_d;
      if (line_valid_i && line_ready_o) begin
        line_q <= line_i; context_q <= context_i; beat_index_q <= '0;
      end
      if (beat_valid_o && beat_ready_i && !beat_last_o) beat_index_q <= beat_index_q + 1'b1;
      if (failed_o && retry_i) beat_index_q <= '0;
    end
  end
  initial begin
    assert (BEAT_BITS >= 8 && BEAT_BITS % 8 == 0 &&
      LINE_BYTES*8 >= BEAT_BITS && (LINE_BYTES*8) % BEAT_BITS == 0)
      else $fatal(1, "Invalid writeback-buffer geometry");
  end
endmodule
