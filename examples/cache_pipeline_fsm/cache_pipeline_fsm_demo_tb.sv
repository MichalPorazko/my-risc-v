`timescale 1ns/1ps

module cache_pipeline_fsm_demo_tb;
  import cache_pipeline_demo_pkg::*;

  logic clk = 1'b0;
  always #5 clk = ~clk;
  logic rst = 1'b1;
  logic a_valid = 1'b0, a_ready;
  cache_addr_fields_t a_addr = '0, d_addr;
  logic d_valid, hit, response_valid;
  logic response_ready = 1'b1;
  logic refill_valid, refill_ready, refill_done;
  logic read_enable, install_enable;
  cache_set_index_t sram_index;
  cache_demo_state_t state;

  cache_pipeline_fsm_demo dut (
    .clk_i(clk), .rst_i(rst),
    .address_stage_valid_i(a_valid), .address_stage_ready_o(a_ready),
    .address_stage_addr_i(a_addr),
    .data_stage_valid_o(d_valid), .data_stage_addr_o(d_addr),
    .lookup_hit_i(hit), .response_valid_o(response_valid),
    .response_ready_i(response_ready),
    .refill_request_valid_o(refill_valid),
    .refill_request_ready_i(refill_ready), .refill_done_i(refill_done),
    .lookup_read_enable_o(read_enable), .tag_sram_set_index_o(sram_index),
    .install_enable_o(install_enable), .state_o(state)
  );

  // A deliberately small test fixture: ONE tag per set, no data RAM.
  // This is not the proposed four-way cache architecture or its replacement policy.
  cache_tag_t tag_memory [NUM_SETS];
  logic valid_memory [NUM_SETS];
  cache_tag_t read_tag_q;
  logic read_valid_q;
  assign hit = read_valid_q && (read_tag_q == d_addr.addr_tag);

  initial begin
    for (int i = 0; i < NUM_SETS; i++) begin
      tag_memory[i] = cache_tag_t'(5);
      valid_memory[i] = 1'b1;
    end
    valid_memory[7] = 1'b0; // The third request will miss.
  end

  // Synchronous SRAM-interface model. Read address is sampled at the edge;
  // read result and the matching D-stage address change AFTER that edge.
  // No read enable means hold the old result, not read a new address.
  always @(posedge clk) begin
    if (rst) begin
      read_tag_q <= '0;
      read_valid_q <= 1'b0;
    end else begin
      if (install_enable) begin
        tag_memory[sram_index] <= d_addr.addr_tag;
        valid_memory[sram_index] <= 1'b1;
      end else if (read_enable) begin
        read_tag_q <= tag_memory[sram_index];
        read_valid_q <= valid_memory[sram_index];
      end
    end
  end

  // Abstract successful refill engine, with both request backpressure and
  // delayed completion. A real AXI adapter would implement its own protocol.
  int unsigned cycle_count = 0;
  int unsigned delay_count = 0;
  logic refill_active = 1'b0;
  assign refill_ready = !refill_active && (cycle_count % 4 == 0);
  assign refill_done = refill_active && (delay_count == 0);
  always @(posedge clk) begin
    if (rst) begin
      cycle_count <= 0;
      delay_count <= 0;
      refill_active <= 1'b0;
    end else begin
      cycle_count <= cycle_count + 1;
      if (refill_valid && refill_ready) begin
        refill_active <= 1'b1;
        delay_count <= 3;
      end else if (refill_active && delay_count != 0) begin
        delay_count <= delay_count - 1;
      end else if (refill_done) begin
        refill_active <= 1'b0;
      end
    end
  end

  function automatic cache_addr_fields_t address_for_set(input int unsigned index);
    cache_addr_fields_t result;
    result = '0;
    result.addr_tag = cache_tag_t'(5);
    result.set_index = cache_set_index_t'(index);
    return result;
  endfunction

  int accepted = 0;
  int responded = 0;
  int expected_sets [4] = '{1, 2, 7, 3};
  always @(posedge clk) begin
    if (!rst) begin
      if (a_valid && a_ready) accepted++;
      if (response_valid && response_ready) begin
        assert (responded < 4) else $fatal(1, "Unexpected extra response");
        assert (d_addr.set_index == cache_set_index_t'(expected_sets[responded]))
          else $fatal(1, "Response/address mismatch at response %0d", responded);
        responded++;
      end
      assert (!(read_enable && install_enable))
        else $fatal(1, "Single-port tag RAM read/write conflict");
      if (state != STATE_ACCESS) begin
        assert (d_valid && d_addr.set_index == cache_set_index_t'(7))
          else $fatal(1, "Miss request was not preserved");
        assert (!a_ready && !response_valid)
          else $fatal(1, "Unexpected progress during miss handling");
      end
      $display("cycle=%0d state=%s Avalid=%b Aready=%b Aset=%0d Dvalid=%b Dset=%0d read=%b RAMset=%0d response=%b",
        cycle_count, state.name(), a_valid, a_ready, a_addr.set_index,
        d_valid, d_addr.set_index, read_enable, sram_index, response_valid);
    end
  end

  initial begin
    $dumpfile("cache_pipeline_fsm_demo.vcd");
    $dumpvars(0, cache_pipeline_fsm_demo_tb);
    repeat (2) @(posedge clk);

    @(negedge clk);
    rst = 1'b0;
    a_valid = 1'b1;
    a_addr = address_for_set(1);
    @(posedge clk);
    assert (a_ready) else $fatal(1, "First request not accepted");

    @(negedge clk);
    a_addr = address_for_set(2);
    @(posedge clk);
    assert (a_ready && response_valid && state == STATE_ACCESS)
      else $fatal(1, "First hit did not overlap the second address");

    @(negedge clk);
    a_addr = address_for_set(7);
    @(posedge clk);
    assert (a_ready && response_valid && state == STATE_ACCESS)
      else $fatal(1, "Second hit did not overlap the third address");

    @(negedge clk);
    a_addr = address_for_set(3);
    // Keep offering request 3. The miss on set 7 must block its acceptance.
    do begin
      @(posedge clk);
      if (!a_ready) begin
        assert (d_valid && d_addr.set_index == cache_set_index_t'(7))
          else $fatal(1, "D-stage address changed while handling the miss");
      end
    end while (!a_ready);

    @(negedge clk);
    a_valid = 1'b0;
    response_ready = 1'b0;
    repeat (3) begin
      @(posedge clk);
      assert (response_valid && d_valid && !a_ready && !read_enable &&
              d_addr.set_index == cache_set_index_t'(3))
        else $fatal(1, "Completed hit was not held under response backpressure");
    end
    @(negedge clk);
    response_ready = 1'b1;
    @(posedge clk);
    @(negedge clk);
    assert (accepted == 4 && responded == 4 && !d_valid)
      else $fatal(1, "Final counts/occupancy incorrect: %0d %0d", accepted, responded);
    $display("PASS: hit overlap, variable-latency miss, replay, held response");
    $finish;
  end

  initial begin
    #10000;
    $fatal(1, "Timeout");
  end
endmodule
