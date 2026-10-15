// Educational control/timing experiment, NOT a complete cache.
// Independent of rtl/defines/cache_pkg.sv; see README.md for assumptions.
`timescale 1ns/1ps

package cache_pipeline_demo_pkg;
  // Explicit STUDY configuration, not a change to the production cache.
  localparam int unsigned PADDR_BITS = 34;
  localparam int unsigned WORD_BITS = 32;
  localparam int unsigned WORD_BYTES = WORD_BITS / 8;
  localparam int unsigned LINE_BYTES = 32;
  localparam int unsigned NUM_SETS = 64;
  localparam int unsigned SET_BITS = $clog2(NUM_SETS);
  localparam int unsigned WORD_OFFSET_BITS = $clog2(LINE_BYTES / WORD_BYTES);
  localparam int unsigned BYTE_OFFSET_BITS = $clog2(WORD_BYTES);
  localparam int unsigned TAG_BITS = PADDR_BITS - SET_BITS
                                    - WORD_OFFSET_BITS - BYTE_OFFSET_BITS;

  typedef logic [TAG_BITS-1:0] cache_tag_t;
  typedef logic [SET_BITS-1:0] cache_set_index_t;
  typedef struct packed {
    logic [WORD_OFFSET_BITS-1:0] word_offset;
    logic [BYTE_OFFSET_BITS-1:0] byte_offset;
  } cache_line_offset_t;
  typedef struct packed {
    cache_tag_t addr_tag;
    cache_set_index_t set_index;
    cache_line_offset_t line_offset;
  } cache_addr_fields_t;

  typedef enum logic [2:0] {
    STATE_ACCESS,
    STATE_FETCH_REQUEST,
    STATE_FETCH_WAIT,
    STATE_INSTALL,
    STATE_REPLAY
  } cache_demo_state_t;
endpackage

module cache_pipeline_fsm_demo
  import cache_pipeline_demo_pkg::*;
(
  input  logic clk_i,
  input  logic rst_i,

  // A stage is presented by the upstream producer, not stored here.
  // Hold valid and address stable until valid && ready at a rising edge.
  input  logic address_stage_valid_i,
  output logic address_stage_ready_o,
  input  cache_addr_fields_t address_stage_addr_i,

  // D-stage storage is inside this module. This is an address-only demo;
  // a real cache must retain operation, write data, mask and other metadata.
  output logic data_stage_valid_o,
  output cache_addr_fields_t data_stage_addr_o,

  // From synchronous tag/status outputs, compared with the D-stage tag.
  input  logic lookup_hit_i,
  output logic response_valid_o,
  input  logic response_ready_i,

  // Abstract successful refill transaction; NOT an AXI interface.
  output logic refill_request_valid_o,
  input  logic refill_request_ready_i,
  input  logic refill_done_i,

  // Commands to the demonstration tag/status memory.
  // At a rising edge with lookup_read_enable_o: sample this set index.
  output logic lookup_read_enable_o,
  output cache_set_index_t tag_sram_set_index_o,
  // At a rising edge with install_enable_o: install the held D-stage tag.
  output logic install_enable_o,
  output cache_demo_state_t state_o
);
  cache_demo_state_t state_q, state_d;
  cache_addr_fields_t data_stage_addr_q;
  logic data_stage_valid_q;
  logic accept_address, consume_response;

  assign state_o = state_q;
  assign data_stage_addr_o = data_stage_addr_q;
  assign data_stage_valid_o = data_stage_valid_q;
  assign accept_address = address_stage_valid_i && address_stage_ready_o;
  assign consume_response = response_valid_o && response_ready_i;

  // Next state and outputs. Pipeline progress is NOT encoded by alternating
  // STATE_ADDRESS and STATE_DATA: STATE_ACCESS supports overlapping hits.
  always_comb begin
    state_d = state_q;
    address_stage_ready_o = 1'b0;
    response_valid_o = 1'b0;
    refill_request_valid_o = 1'b0;
    lookup_read_enable_o = 1'b0;
    tag_sram_set_index_o = address_stage_addr_i.set_index;
    install_enable_o = 1'b0;

    case (state_q)
      STATE_ACCESS: begin
        if (!data_stage_valid_q) begin
          address_stage_ready_o = 1'b1;
        end else if (lookup_hit_i) begin
          response_valid_o = 1'b1;
          // The old response may leave on the SAME edge as a new address
          // enters. If the consumer stalls, preserve D and the SRAM result.
          address_stage_ready_o = response_ready_i;
        end else begin
          state_d = STATE_FETCH_REQUEST;
        end
        lookup_read_enable_o = address_stage_valid_i && address_stage_ready_o;
      end

      STATE_FETCH_REQUEST: begin
        refill_request_valid_o = 1'b1;
        if (refill_request_ready_i)
          state_d = refill_done_i ? STATE_INSTALL : STATE_FETCH_WAIT;
      end

      STATE_FETCH_WAIT: begin
        if (refill_done_i) state_d = STATE_INSTALL;
      end

      STATE_INSTALL: begin
        tag_sram_set_index_o = data_stage_addr_q.set_index;
        install_enable_o = 1'b1;
        state_d = STATE_REPLAY;
      end

      STATE_REPLAY: begin
        // The install used the preceding edge. Re-read the held request
        // through the synchronous memory before checking the hit again.
        tag_sram_set_index_o = data_stage_addr_q.set_index;
        lookup_read_enable_o = 1'b1;
        state_d = STATE_ACCESS;
      end

      default: state_d = STATE_ACCESS;
    endcase

    if (rst_i) begin
      state_d = STATE_ACCESS;
      address_stage_ready_o = 1'b0;
      response_valid_o = 1'b0;
      refill_request_valid_o = 1'b0;
      lookup_read_enable_o = 1'b0;
      install_enable_o = 1'b0;
    end
  end

  // State and pipeline metadata update concurrently on each rising edge.
  always_ff @(posedge clk_i) begin
    if (rst_i) begin
      state_q <= STATE_ACCESS;
      data_stage_valid_q <= 1'b0;
      data_stage_addr_q <= '0;
    end else begin
      state_q <= state_d;
      if (accept_address) begin
        data_stage_valid_q <= 1'b1;
        data_stage_addr_q <= address_stage_addr_i;
      end else if (consume_response) begin
        data_stage_valid_q <= 1'b0;
      end
      // Otherwise HOLD the D-stage request, including throughout the miss.
    end
  end
endmodule
