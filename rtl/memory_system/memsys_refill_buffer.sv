// Collect one line. Context (address/set/way/etc.) is an opaque caller-defined type.
// A completed result with error_o=1 must NEVER install a valid cache entry.
module memsys_refill_buffer #(
  parameter int unsigned LINE_BYTES = 32,
  parameter int unsigned BEAT_BITS = 32,
  parameter type CONTEXT_T = logic [33:0]
) (
  input logic clk_i, rst_ni,
  input logic start_valid_i,
  output logic start_ready_o,
  input CONTEXT_T context_i,
  input logic beat_valid_i,
  output logic beat_ready_o,
  input logic [BEAT_BITS-1:0] beat_data_i,
  input logic beat_last_i, beat_error_i,
  output logic line_valid_o,
  input logic line_ready_i,
  output CONTEXT_T context_o,
  output logic [LINE_BYTES*8-1:0] line_o,
  output logic error_o
);
  localparam int unsigned BEATS = LINE_BYTES*8/BEAT_BITS;
  localparam int unsigned INDEX_BITS = (BEATS > 1) ? $clog2(BEATS) : 1;
  typedef enum logic [1:0] {EMPTY, RECEIVE, DRAIN, COMPLETE} state_t;
  state_t state_q, state_d;
  typedef struct packed {
    logic [INDEX_BITS-1:0] beat_index;
    logic error;
  } refill_progress_t;
  refill_progress_t progress_q;
  CONTEXT_T context_q;
  logic [LINE_BYTES*8-1:0] line_q;
  logic beat_fire, expected_last;
  assign start_ready_o = rst_ni && (state_q == EMPTY);
  assign beat_ready_o = rst_ni && ((state_q == RECEIVE) || (state_q == DRAIN));
  assign line_valid_o = rst_ni && (state_q == COMPLETE);
  assign context_o = context_q;
  assign line_o = line_q;
  assign error_o = progress_q.error;
  assign beat_fire = beat_valid_i && beat_ready_o;
  assign expected_last = (progress_q.beat_index == INDEX_BITS'(BEATS-1));
  always_comb begin
    state_d = state_q;
    case (state_q)
      EMPTY: if (start_valid_i && start_ready_o) state_d = RECEIVE;
      RECEIVE: if (beat_fire) begin
        if (beat_last_i) state_d = COMPLETE;
        else if (expected_last) state_d = DRAIN;
      end
      DRAIN: if (beat_fire && beat_last_i) state_d = COMPLETE;
      COMPLETE: if (line_valid_o && line_ready_i) state_d = EMPTY;
      default: state_d = EMPTY;
    endcase
  end
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      state_q <= EMPTY; progress_q <= '0; context_q <= '0;
    end else begin
      state_q <= state_d;
      if (start_valid_i && start_ready_o) begin
        progress_q <= '0; context_q <= context_i;
      end
      if (beat_fire && state_q == RECEIVE) begin
        line_q[progress_q.beat_index*BEAT_BITS +: BEAT_BITS] <= beat_data_i;
        progress_q.error <= progress_q.error || beat_error_i || (beat_last_i != expected_last);
        if (!expected_last) progress_q.beat_index <= progress_q.beat_index + 1'b1;
      end
      if (beat_fire && state_q == DRAIN) progress_q.error <= 1'b1;
    end
  end
  initial begin
    assert (BEAT_BITS >= 8 && BEAT_BITS % 8 == 0 &&
      LINE_BYTES*8 >= BEAT_BITS && (LINE_BYTES*8) % BEAT_BITS == 0)
      else $fatal(1, "Invalid refill-buffer geometry");
  end
endmodule
