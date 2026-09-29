`timescale 1ns/1ps
module tb_soc_foundation;
  import rv32_memory_pkg::*;
  import soc_map_pkg::*;
  import axi_adapter_pkg::*;
  logic clk = 0, rst_n;
  paddr_t address;
  mem_size_t size;
  access_t access_kind;
  decode_t decoded;
  soc_address_decode decode_dut(address, size, access_kind, decoded);

  logic alloc_valid, alloc_ready, issue_valid, r_valid, r_ready, r_last;
  axi_id_t alloc_id, issue_id, r_id;
  read_metadata_t alloc_metadata, r_metadata;
  logic [1:0] r_resp, busy;
  logic r_known, r_expected_last, r_error, protocol_error;
  beat_index_t r_beat;
  axi_read_tracker tracker_dut (
    .clk_i(clk), .rst_ni(rst_n),
    .alloc_valid_i(alloc_valid), .alloc_ready_o(alloc_ready),
    .alloc_metadata_i(alloc_metadata), .alloc_id_o(alloc_id),
    .issue_valid_i(issue_valid), .issue_id_i(issue_id),
    .r_valid_i(r_valid), .r_ready_i(r_ready), .r_id_i(r_id),
    .r_last_i(r_last), .r_resp_i(r_resp), .r_known_o(r_known),
    .r_metadata_o(r_metadata), .r_beat_o(r_beat),
    .r_expected_last_o(r_expected_last), .r_error_o(r_error),
    .busy_o(busy), .protocol_error_o(protocol_error)
  );

  task automatic tick;
    #5; clk = 1; #5; clk = 0;
  endtask
  task automatic reset_tracker;
    rst_n = 0;
    alloc_valid = 0; issue_valid = 0; r_valid = 0; r_ready = 1;
    issue_id = 0; r_id = 0; r_last = 0; r_resp = 0;
    alloc_metadata = '0;
    tick(); rst_n = 1; tick();
    assert(busy == 0 && !protocol_error) else $fatal(1, "Reset");
  endtask
  task automatic lookup(input paddr_t a, input mem_size_t s,
                        input access_t kind);
    address = a; size = s; access_kind = kind; #1;
  endtask
  task automatic allocate(input axi_id_t expected_id,
                          input read_metadata_t metadata);
    alloc_metadata = metadata; alloc_valid = 1; #1;
    assert(alloc_ready && alloc_id == expected_id)
      else $fatal(1, "Allocation ID");
    tick(); alloc_valid = 0;
  endtask
  task automatic issue(input axi_id_t id);
    issue_id = id; issue_valid = 1; tick(); issue_valid = 0;
  endtask
  task automatic response(input axi_id_t id, input beat_index_t beat,
                          input request_token_t token, input logic last,
                          input logic [1:0] resp, input logic error_expected);
    r_id = id; r_last = last; r_resp = resp; r_valid = 1; r_ready = 1; #1;
    assert(r_known && r_beat == beat && r_metadata.token == token &&
           r_error == error_expected) else $fatal(1, "Response metadata/error");
    tick(); r_valid = 0;
  endtask

  initial begin
    address = '0; size = MEM_SIZE_WORD; access_kind = ACCESS_READ;
    reset_tracker();
    for (int n = 0; n < REGION_COUNT; n++) begin
      assert(REGIONS[n].start_addr < REGIONS[n].end_addr)
        else $fatal(1, "Empty region");
      for (int j = n + 1; j < REGION_COUNT; j++)
        assert(REGIONS[n].end_addr <= REGIONS[j].start_addr ||
               REGIONS[j].end_addr <= REGIONS[n].start_addr)
          else $fatal(1, "Overlapping regions");
      lookup(REGIONS[n].start_addr, MEM_SIZE_BYTE, ACCESS_READ);
      assert(decoded.hit && decoded.target == REGIONS[n].target && decoded.offset == 0)
        else $fatal(1, "Region start");
      lookup(REGIONS[n].end_addr - paddr_t'(1), MEM_SIZE_BYTE, ACCESS_READ);
      assert(decoded.hit && decoded.target == REGIONS[n].target)
        else $fatal(1, "Last byte");
      lookup(REGIONS[n].end_addr, MEM_SIZE_BYTE, ACCESS_READ);
      assert(!decoded.hit || decoded.target != REGIONS[n].target)
        else $fatal(1, "Exclusive end");
    end
    lookup(paddr_t'('h8000_0000), MEM_SIZE_WORD, ACCESS_WRITE);
    assert(decoded.access_ok && decoded.pma.cacheable && decoded.pma.idempotent)
      else $fatal(1, "RAM PMA");
    lookup(paddr_t'('h0000_1000), MEM_SIZE_WORD, ACCESS_WRITE);
    assert(decoded.hit && !decoded.access_ok) else $fatal(1, "ROM write");
    lookup(paddr_t'('h0000_1000), MEM_SIZE_WORD, ACCESS_EXECUTE);
    assert(decoded.access_ok) else $fatal(1, "ROM execute");
    lookup(paddr_t'('h1000_0005), MEM_SIZE_BYTE, ACCESS_READ);
    assert(decoded.access_ok && decoded.offset == 5 && !decoded.pma.cacheable)
      else $fatal(1, "UART byte");
    lookup(paddr_t'('h1000_0000), MEM_SIZE_WORD, ACCESS_READ);
    assert(!decoded.access_ok) else $fatal(1, "UART word must be rejected");
    lookup(paddr_t'('h1006_0000), MEM_SIZE_WORD, ACCESS_EXECUTE);
    assert(!decoded.access_ok) else $fatal(1, "MMIO execute");
    lookup(paddr_t'('h1006_0000), MEM_SIZE_WORD, ACCESS_WRITE);
    assert(decoded.access_ok && !decoded.pma.idempotent) else $fatal(1, "MMIO write");
    lookup(paddr_t'('h8000_0001), MEM_SIZE_WORD, ACCESS_READ);
    assert(!decoded.access_ok) else $fatal(1, "Misalignment");
    lookup(paddr_t'('h8000_0000), mem_size_t'(3), ACCESS_READ);
    assert(!decoded.access_ok) else $fatal(1, "Invalid transfer size");
    lookup(paddr_t'('h1_8000_0000), MEM_SIZE_WORD, ACCESS_READ);
    assert(!decoded.hit) else $fatal(1, "Upper PA bits must not alias");
    lookup(paddr_t'('1), MEM_SIZE_WORD, ACCESS_READ);
    assert(!decoded.hit && !decoded.access_ok) else $fatal(1, "Address overflow");
    $display("PASS: fixed map boundaries, non-overlap, PMAs, widths");

    allocate(0, '{paddr_t'('h8000_0000), OWNER_IFETCH, 4'ha, 3'd7});
    issue(0);
    allocate(1, '{paddr_t'('h8000_0020), OWNER_DATA, 4'hb, 3'd0});
    issue(1);
    #1;
    assert(busy == 2'b11 && !alloc_ready) else $fatal(1, "Table full");
    alloc_valid = 1; tick(); alloc_valid = 0;
    assert(busy == 2'b11) else $fatal(1, "Full table overwrite");
    response(1, 0, 4'hb, 1, 0, 0); // Second request completes first.
    assert(busy == 2'b01) else $fatal(1, "Reverse completion");
    r_id = 0; r_last = 0; r_resp = 0; r_valid = 1; r_ready = 0;
    repeat (3) begin
      tick();
      assert(busy == 2'b01 && r_beat == 0 && r_metadata.token == 4'ha)
        else $fatal(1, "Backpressure changed table");
    end
    r_ready = 1; tick(); r_valid = 0;
    for (int b = 1; b < 8; b++)
      response(0, beat_index_t'(b), 4'ha, b == 7,
               b == 2 ? 2'b10 : 2'b00, b >= 2);
    assert(busy == 0 && !protocol_error) else $fatal(1, "Burst/error propagation");

    // Different slots: completing one and allocating another in one cycle.
    allocate(0, '{paddr_t'('h8000_0040), OWNER_PAGE_WALK, 4'hc, 3'd0}); issue(0);
    alloc_metadata = '{paddr_t'('h8000_0080), OWNER_DMA, 4'hd, 3'd0};
    alloc_valid = 1; r_valid = 1; r_id = 0; r_resp = 0; r_last = 1; #1;
    assert(alloc_ready && alloc_id == 1 && r_known) else $fatal(1, "Concurrent events");
    tick(); alloc_valid = 0; r_valid = 0;
    assert(busy == 2'b10) else $fatal(1, "Concurrent table update");
    issue(1); response(1, 0, 4'hd, 1, 0, 0);
    $display("PASS: allocation, full, reverse order, backpressure, bursts, bus errors");

    reset_tracker();
    allocate(0, '{paddr_t'('h8000_0000), OWNER_DATA, 4'h1, 3'd0});
    r_valid = 1; r_id = 0; r_last = 1; #1;
    assert(!r_known) else $fatal(1, "Unissued response accepted");
    tick(); r_valid = 0;
    assert(protocol_error && busy == 1) else $fatal(1, "Unissued response handling");

    reset_tracker();
    allocate(0, '{paddr_t'('h8000_0000), OWNER_DATA, 4'h2, 3'd0}); issue(0);
    r_valid = 1; r_id = 2; r_last = 1; #1;
    assert(!r_known) else $fatal(1, "ID 2 aliased ID 0");
    tick(); r_valid = 0;
    assert(protocol_error && busy == 1) else $fatal(1, "Unknown ID handling");

    reset_tracker();
    allocate(0, '{paddr_t'('h8000_0000), OWNER_DATA, 4'h3, 3'd7}); issue(0);
    response(0, 0, 4'h3, 1, 0, 1);
    assert(protocol_error && busy == 0) else $fatal(1, "Early RLAST");

    reset_tracker();
    allocate(0, '{paddr_t'('h8000_0000), OWNER_DATA, 4'h4, 3'd0}); issue(0);
    response(0, 0, 4'h4, 0, 0, 1);
    assert(protocol_error && busy == 1) else $fatal(1, "Missing RLAST");
    response(0, 1, 4'h4, 1, 0, 1);
    assert(busy == 0) else $fatal(1, "Late RLAST drain");

    reset_tracker(); issue(0);
    assert(protocol_error) else $fatal(1, "Invalid issue");
    $display("PASS: invalid IDs, issue state, malformed RLAST");
    $display("ALL SOC FOUNDATION TESTS PASSED");
    $finish;
  end
  initial begin #100000; $fatal(1, "Timeout"); end
endmodule
