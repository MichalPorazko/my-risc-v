`timescale 1ns/1ps
module tb_lsu_boundary;
  import rv32_memory_pkg::*;
  import memory_access_pkg::*;
  import core_boundary_pkg::*;
  logic clk = 0;
  always #5 clk = !clk;
  logic rst_n = 0, execute_valid = 0, execute_ready, result_valid, result_ready = 0;
  logic req_valid, req_ready = 0, rsp_valid = 0, rsp_ready;
  lsu_request_t execute_request;
  lsu_memory_context_t context_record;
  lsu_response_t result_record, saved_result;
  memory_access_t request_record, saved_request;
  memory_response_t response_record;
  lsu_window_result_t window_result;
  int request_count = 0;

  riscv_lsu_frame dut (
    .clk_i(clk), .rst_ni(rst_n), .execute_valid_i(execute_valid),
    .execute_ready_o(execute_ready), .execute_i(execute_request), .context_i(context_record),
    .result_valid_o(result_valid), .result_ready_i(result_ready), .result_o(result_record),
    .d_req_valid_o(req_valid), .d_req_ready_i(req_ready), .d_req_o(request_record),
    .d_rsp_valid_i(rsp_valid), .d_rsp_ready_o(rsp_ready), .d_rsp_i(response_record)
  );
  always @(posedge clk) if (rst_n && req_valid && req_ready) request_count <= request_count + 1;

  task automatic submit(input bit store, input logic [31:0] addr,
                        input mem_size_t size, input bit unsign,
                        input memory_kind_t kind, input logic [31:0] data);
    @(negedge clk);
    execute_request = '0;
    execute_request.is_load = !store; execute_request.is_store = store;
    execute_request.effective_addr = addr; execute_request.size = size;
    execute_request.load_unsigned = unsign; execute_request.store_data = data;
    context_record = '0; context_record.paddr = paddr_t'(addr);
    context_record.attributes.kind = kind;
    context_record.attributes.readable = 1;
    context_record.attributes.writable = 1;
    context_record.attributes.size_supported = 3'b111;
    execute_valid = 1;
    do @(posedge clk); while (!execute_ready);
    @(negedge clk); execute_valid = 0;
  endtask

  task automatic serve(input logic [31:0] raw_word, input bit bus_error);
    wait(req_valid); @(negedge clk); saved_request = request_record;
    repeat (3) begin
      @(posedge clk); assert(req_valid && request_record == saved_request)
        else $fatal(1, "Request changed under backpressure");
    end
    @(negedge clk); req_ready = 1;
    @(posedge clk);
    @(negedge clk); req_ready = 0;
    repeat (3) begin
      @(posedge clk); assert(!req_valid) else $fatal(1, "Request repeated while waiting");
    end
    @(negedge clk);
    response_record = '0; response_record.rdata = raw_word;
    response_record.status = bus_error ? MEM_BUS_ERROR : MEM_OK;
    response_record.source = COMPLETE_EXTERNAL_ACCESS;
    rsp_valid = 1;
    do @(posedge clk); while (!rsp_ready);
    @(negedge clk); rsp_valid = 0;
  endtask

  task automatic consume(input logic [31:0] value, input bit error,
                         input bit misaligned, input bit crossed);
    wait(result_valid); @(negedge clk); saved_result = result_record;
    assert(result_record.load_data == value && result_record.error == error &&
           result_record.misaligned == misaligned && result_record.crossed_word == crossed)
      else $fatal(1, "Incorrect LSU result: %h", result_record);
    repeat (3) begin
      @(posedge clk); assert(result_valid && result_record == saved_result)
        else $fatal(1, "Result changed under backpressure");
    end
    @(negedge clk); result_ready = 1;
    @(posedge clk);
    @(negedge clk); result_ready = 0;
  endtask

  initial begin
    execute_request = '0; context_record = '0; response_record = '0;
    repeat (3) @(negedge clk); rst_n = 1;
    // LB at lane 1: local cacheability survives the LSU boundary.
    submit(0, 32'h80000001, MEM_SIZE_BYTE, 0, MEM_NORMAL_CACHED, 0);
    serve(32'h0000ff00, 0);
    assert(saved_request.paddr == paddr_t'(32'h80000001) &&
      saved_request.attributes.kind == MEM_NORMAL_CACHED && saved_request.size == MEM_SIZE_BYTE)
      else $fatal(1, "Lost address/attributes/size");
    consume(32'hffffffff, 0, 0, 0);
    // LBU has identical memory request size but a different architectural result.
    submit(0, 32'h10000002, MEM_SIZE_BYTE, 1, MEM_DEVICE, 0);
    serve(32'h00c10000, 0); consume(32'h000000c1, 0, 0, 0);
    // Narrow MMIO store retains original byte address, lane data and mask.
    submit(1, 32'h10000002, MEM_SIZE_BYTE, 0, MEM_DEVICE, 32'h55);
    serve(0, 0);
    assert(saved_request.paddr == paddr_t'(32'h10000002) &&
      saved_request.wdata == 32'h00550000 && saved_request.wstrb == 4'b0100 &&
      saved_request.attributes.kind == MEM_DEVICE)
      else $fatal(1, "Incorrect MMIO byte lane");
    consume(0, 0, 0, 0);
    // The initial controller rejects misaligned accesses BEFORE issuing any read.
    submit(0, 32'h80000003, MEM_SIZE_WORD, 0, MEM_NORMAL_CACHED, 0);
    consume(0, 1, 1, 1);
    assert(request_count == 3) else $fatal(1, "Rejected operation reached memory");
    // Native error propagates instead of yielding a successful load.
    submit(0, 32'h80000004, MEM_SIZE_WORD, 0, MEM_NORMAL_UNCACHED, 0);
    serve(32'hdeadbeef, 1); consume(0, 1, 0, 0);
    // The FORMATTER retains split-window capability even though the controller
    // does not yet sequence those accesses.
    execute_request = '0; execute_request.is_load = 1;
    execute_request.size = MEM_SIZE_WORD; execute_request.effective_addr = 3;
    window_result = format_lsu_window(execute_request, 64'h7766554433221100);
    assert(window_result.load_data == 32'h66554433 && window_result.byte_mask == 8'h78 &&
      window_result.crossed_word && window_result.misaligned)
      else $fatal(1, "Two-word formatter contract lost");
    $display("PASS: LSU boundary, held handshakes, original MMIO address/size, signed/unsigned loads, errors and two-word formatting");
    $finish;
  end
  initial begin #20000; $fatal(1, "Test timeout"); end
endmodule
