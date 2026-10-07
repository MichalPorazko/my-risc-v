`timescale 1ns/1ps
module tb_memsys_access;
  import rv32_memory_pkg::*;
  import memory_access_pkg::*;
  import memory_axi_pkg::*;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0, req_valid = 0, req_ready, safe = 1;
  memory_access_t req = '0, cached_req;
  logic rsp_valid, rsp_ready = 0;
  memory_response_t rsp, cached_rsp;
  logic cached_valid, cached_ready, cached_rsp_valid = 0, cached_rsp_ready;
  axi4_request_t ax;
  axi4_response_t target;
  memory_events_t events;
  memory_access_t shape_req = '0;
  memory_transfer_purpose_t purpose = TRANSFER_UNCACHED;
  memory_transfer_shape_t shape;
  logic shape_legal;
  memsys_transfer_shape u_shape (.access_i(shape_req), .purpose_i(purpose), .shape_o(shape), .legal_o(shape_legal));
  memsys_frontend dut (
    .clk_i(clk), .rst_ni(rst_n), .req_valid_i(req_valid), .req_ready_o(req_ready), .req_i(req),
    .safe_to_issue_i(safe), .rsp_valid_o(rsp_valid), .rsp_ready_i(rsp_ready), .rsp_o(rsp),
    .cached_valid_o(cached_valid), .cached_ready_i(cached_ready), .cached_req_o(cached_req),
    .cached_rsp_valid_i(cached_rsp_valid), .cached_rsp_ready_o(cached_rsp_ready), .cached_rsp_i(cached_rsp),
    .uncached_axi_o(ax), .uncached_axi_i(target), .uncached_events_o(events)
  );

  // A deliberately simple cached-path responder. It is NOT a cache implementation.
  int cached_requests = 0;
  assign cached_ready = !cached_rsp_valid;
  always_ff @(posedge clk) begin
    if (!rst_n) begin cached_rsp_valid <= 0; cached_rsp <= '0; cached_requests <= 0; end
    else begin
      if (cached_valid && cached_ready) begin
        cached_rsp_valid <= 1; cached_requests <= cached_requests + 1;
        cached_rsp.rdata <= 32'h11223344; cached_rsp.status <= MEM_OK;
        cached_rsp.source <= COMPLETE_LOCAL_CACHE;
      end
      if (cached_rsp_valid && cached_rsp_ready) cached_rsp_valid <= 0;
    end
  end

  // Behavioral AXI target. A byte read of +2 consumes exactly one RX item.
  // Read sensitive neighbors are represented by unexpected_reads.
  int cycle = 0, rdelay = 0, bdelay = 0;
  int rx_reads = 0, ram_reads = 0, unexpected_reads = 0, writes = 0;
  int bus_completions = 0;
  logic rvalid = 0, bvalid = 0, aw_seen = 0, w_seen = 0;
  logic w_before_aw = 1;
  axi4_read_data_t r = '0;
  axi4_write_response_t b = '0;
  axi4_address_t saved_aw = '0;
  axi4_write_data_t saved_w = '0;
  always_comb begin
    target = '0;
    target.ar_ready = rst_n && !rvalid && rdelay == 0 && (cycle % 3 == 0);
    target.aw_ready = rst_n && !aw_seen && !bvalid && bdelay == 0 &&
      (!w_before_aw || w_seen);
    target.w_ready = rst_n && !w_seen && !bvalid && bdelay == 0 &&
      (w_before_aw || aw_seen);
    target.r_valid = rvalid; target.r = r;
    target.b_valid = bvalid; target.b = b;
  end
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      cycle <= 0; rdelay <= 0; bdelay <= 0; rvalid <= 0; bvalid <= 0;
      aw_seen <= 0; w_seen <= 0; rx_reads <= 0; ram_reads <= 0;
      unexpected_reads <= 0; writes <= 0; bus_completions <= 0;
      r <= '0; b <= '0; saved_aw <= '0; saved_w <= '0;
    end else begin
      cycle <= cycle + 1;
      if (events.bus_transaction_completed) bus_completions <= bus_completions + 1;
      if (rdelay > 0) begin rdelay <= rdelay - 1; if (rdelay == 1) rvalid <= 1; end
      if (rvalid && ax.r_ready) rvalid <= 0;
      if (ax.ar_valid && target.ar_ready) begin
        assert (ax.ar.len == 0 && ax.ar.burst == 1) else $fatal(1,"Unexpected read burst");
        r <= '0; r.id <= ax.ar.id; r.last <= 1; rdelay <= 3;
        case (ax.ar.addr)
          34'h010000002: begin
            assert (ax.ar.size == 0 && ax.ar.cache == 0) else $fatal(1,"Widened or cacheable device read");
            r.data <= (32'hC1 + rx_reads) << 16; rx_reads <= rx_reads + 1;
          end
          34'h080000000: begin
            assert (ax.ar.cache == 4'b0010 && ax.ar.size == 2) else $fatal(1,"Uncached RAM attributes");
            r.data <= 32'h87654321; ram_reads <= ram_reads + 1;
          end
          34'h010000010: r.resp <= 2'b10;
          default: begin unexpected_reads <= unexpected_reads + 1; r.resp <= 2'b11; end
        endcase
      end
      if (ax.aw_valid && target.aw_ready) begin saved_aw <= ax.aw; aw_seen <= 1; end
      if (ax.w_valid && target.w_ready) begin saved_w <= ax.w; w_seen <= 1; end
      if (aw_seen && w_seen && !bvalid && bdelay == 0) begin
        assert (saved_aw.len == 0 && saved_w.last && saved_aw.cache == 0) else $fatal(1,"Bad device write shape");
        if (saved_aw.addr == 34'h010000002) begin
          assert (saved_aw.size == 0 && saved_w.strb == 4'b0100 && saved_w.data == 32'h00550000)
            else $fatal(1,"Bad byte lane in device write");
        end
        writes <= writes + 1; bdelay <= 3; b <= '0; b.id <= saved_aw.id;
      end
      if (bdelay > 0) begin
        bdelay <= bdelay - 1;
        if (bdelay == 1) begin bvalid <= 1; aw_seen <= 0; w_seen <= 0; end
      end
      if (bvalid && ax.b_ready) bvalid <= 0;
    end
  end

  assert property (@(posedge clk) disable iff (!rst_n)
    ax.ar_valid && !target.ar_ready |=> ax.ar_valid && $stable(ax.ar));
  assert property (@(posedge clk) disable iff (!rst_n)
    ax.aw_valid && !target.aw_ready |=> ax.aw_valid && $stable(ax.aw));
  assert property (@(posedge clk) disable iff (!rst_n)
    ax.w_valid && !target.w_ready |=> ax.w_valid && $stable(ax.w));
  assert property (@(posedge clk) disable iff (!rst_n)
    rsp_valid && !rsp_ready |=> rsp_valid && $stable(rsp));

  function automatic memory_access_t request_for(memory_kind_t kind, memory_operation_t op,
                                                 paddr_t address, mem_size_t size);
    memory_access_t value;
    value = '0; value.operation = op; value.paddr = address; value.size = size;
    value.attributes.kind = kind; value.attributes.readable = 1; value.attributes.writable = 1;
    value.attributes.executable = kind != MEM_DEVICE;
    value.attributes.size_supported = 3'b111;
    value.attributes.speculative_read_ok = kind != MEM_DEVICE;
    if (op == MEM_STORE) begin
      value.wstrb = access_byte_mask(size,address[1:0]);
      value.wdata = 32'h55 << (8*address[1:0]);
    end
    return value;
  endfunction
  task automatic tick;
    @(posedge clk); #1;
  endtask
  task automatic issue(memory_access_t value);
    @(negedge clk); req = value; req_valid = 1;
    do @(posedge clk); while (!req_ready);
    @(negedge clk); req_valid = 0; req = '0;
  endtask
  task automatic response(memory_status_t status, memory_completion_source_t source, logic [31:0] data);
    while (!rsp_valid) tick();
    assert (rsp.status == status && rsp.source == source) else $fatal(1,"Bad response status/source");
    if (status == MEM_OK) assert (rsp.rdata == data) else $fatal(1,"Bad response data: %h",rsp.rdata);
    repeat (3) tick(); // Deliberate CPU-side response backpressure.
    @(negedge clk); rsp_ready = 1;
    tick();
    @(negedge clk); rsp_ready = 0;
  endtask

  memory_access_t value;
  initial begin
    repeat (3) tick(); @(negedge clk); rst_n = 1;
    // Device read cannot issue while speculative.
    req = request_for(MEM_DEVICE,MEM_LOAD,34'h010000002,MEM_SIZE_BYTE); req_valid = 1; safe = 0;
    repeat (4) begin tick(); assert (!req_ready && !ax.ar_valid && rx_reads == 0) else $fatal(1,"Speculative MMIO"); end
    @(negedge clk); safe = 1;
    do @(posedge clk); while (!req_ready);
    @(negedge clk); req_valid = 0; req = '0;
    response(MEM_OK,COMPLETE_EXTERNAL_ACCESS,32'h00C10000);
    // A second read must reach the device again, not return a cached C1.
    issue(request_for(MEM_DEVICE,MEM_LOAD,34'h010000002,MEM_SIZE_BYTE));
    response(MEM_OK,COMPLETE_EXTERNAL_ACCESS,32'h00C20000);
    assert (rx_reads == 2 && unexpected_reads == 0 && cached_requests == 0) else $fatal(1,"Extra/missing device read");
    // Both legal AXI address/data acceptance orders must work.
    issue(request_for(MEM_DEVICE,MEM_STORE,34'h010000002,MEM_SIZE_BYTE));
    response(MEM_OK,COMPLETE_EXTERNAL_ACCESS,0);
    w_before_aw = 0;
    issue(request_for(MEM_DEVICE,MEM_STORE,34'h010000000,MEM_SIZE_WORD));
    response(MEM_OK,COMPLETE_EXTERNAL_ACCESS,0);
    assert (writes == 2) else $fatal(1,"Store repeated or lost");
    // Normal uncached memory still stores ordinary RAM data.
    repeat (2) begin
      issue(request_for(MEM_NORMAL_UNCACHED,MEM_LOAD,34'h080000000,MEM_SIZE_WORD));
      response(MEM_OK,COMPLETE_EXTERNAL_ACCESS,32'h87654321);
    end
    assert (ram_reads == 2) else $fatal(1,"Uncached RAM incorrectly reused a copy");
    issue(request_for(MEM_NORMAL_CACHED,MEM_LOAD,34'h080000000,MEM_SIZE_WORD));
    response(MEM_OK,COMPLETE_LOCAL_CACHE,32'h11223344);
    assert (cached_requests == 1 && ram_reads == 2) else $fatal(1,"Wrong route");
    // Invalid width, misalignment and device execution are rejected before AXI.
    value = request_for(MEM_DEVICE,MEM_LOAD,34'h010000002,MEM_SIZE_BYTE);
    value.attributes.size_supported = 3'b100;
    issue(value); response(MEM_ACCESS_FAULT,COMPLETE_REJECTED,0);
    issue(request_for(MEM_DEVICE,MEM_LOAD,34'h010000002,MEM_SIZE_WORD));
    response(MEM_MISALIGNED,COMPLETE_REJECTED,0);
    issue(request_for(MEM_DEVICE,MEM_FETCH,34'h010000000,MEM_SIZE_WORD));
    response(MEM_ACCESS_FAULT,COMPLETE_REJECTED,0);
    issue(request_for(MEM_DEVICE,MEM_LOAD,34'h010000010,MEM_SIZE_WORD));
    response(MEM_BUS_ERROR,COMPLETE_EXTERNAL_ACCESS,0);
    assert (bus_completions == 7 && unexpected_reads == 0) else $fatal(1,"Completion count mismatch");
    // Identical scalar address: device remains one byte; cached refill rounds to a line.
    shape_req = request_for(MEM_DEVICE,MEM_LOAD,34'h010000002,MEM_SIZE_BYTE);
    purpose = TRANSFER_UNCACHED; #1;
    assert (shape_legal && shape.address == shape_req.paddr && shape.beats == 1 && shape.beat_size == MEM_SIZE_BYTE);
    purpose = TRANSFER_REFILL; #1; assert (!shape_legal);
    shape_req = request_for(MEM_NORMAL_CACHED,MEM_LOAD,34'h080000002,MEM_SIZE_BYTE); #1;
    assert (shape_legal && shape.address == 34'h080000000 && shape.beats == 8 && shape.beat_size == MEM_SIZE_WORD);
    $display("PASS tb_memsys_access: route, exact MMIO width, no speculation/repetition, AXI backpressure and completion");
    $finish;
  end
  initial begin #100000; $fatal(1,"Timeout"); end
endmodule
