`timescale 1ns/1ps
module tb_memsys_buffers;
  import rv32_memory_pkg::*;
  import memory_access_pkg::*;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  typedef struct packed {paddr_t line_address; logic [5:0] set_index; logic [1:0] way;} context_t;
  context_t ctx = '{line_address:34'h080000000,set_index:6'd3,way:2'd2}, refill_ctx, wb_ctx;
  logic start_valid = 0, start_ready, beat_valid = 0, beat_ready, beat_last = 0, beat_error = 0;
  logic [31:0] beat_data = 0;
  logic line_valid, line_ready = 0, line_error;
  logic [255:0] line;
  memsys_refill_buffer #(.CONTEXT_T(context_t)) refill (
    .clk_i(clk), .rst_ni(rst_n), .start_valid_i(start_valid), .start_ready_o(start_ready), .context_i(ctx),
    .beat_valid_i(beat_valid), .beat_ready_o(beat_ready), .beat_data_i(beat_data),
    .beat_last_i(beat_last), .beat_error_i(beat_error),
    .line_valid_o(line_valid), .line_ready_i(line_ready), .context_o(refill_ctx), .line_o(line), .error_o(line_error)
  );
  logic wb_valid = 0, wb_ready, cmd_valid, cmd_ready = 0, wvalid, wready = 0, wlast;
  logic [255:0] victim = '0;
  logic [31:0] wdata;
  logic [3:0] wstrb;
  logic completion = 0, completion_ready, completion_error = 0, retry = 0, failed, released;
  memsys_writeback_buffer #(.CONTEXT_T(context_t)) writeback (
    .clk_i(clk), .rst_ni(rst_n), .line_valid_i(wb_valid), .line_ready_o(wb_ready),
    .context_i(ctx), .line_i(victim), .command_valid_o(cmd_valid), .command_ready_i(cmd_ready), .context_o(wb_ctx),
    .beat_valid_o(wvalid), .beat_ready_i(wready), .beat_data_o(wdata), .beat_strb_o(wstrb), .beat_last_o(wlast),
    .completion_valid_i(completion), .completion_ready_o(completion_ready), .completion_error_i(completion_error),
    .retry_i(retry), .failed_o(failed), .released_o(released)
  );
  logic iv = 0, ir, ov, ordy = 0, flush = 0;
  logic [31:0] ip = 0, op;
  memsys_rv_fifo #(.PAYLOAD_T(logic [31:0]),.DEPTH(2)) fifo (
    .clk_i(clk),.rst_ni(rst_n),.flush_i(flush),.in_valid_i(iv),.in_ready_o(ir),.in_payload_i(ip),
    .out_valid_o(ov),.out_ready_i(ordy),.out_payload_o(op)
  );
  logic redirect = 0, fv = 0, fr, dv, dr = 0;
  instruction_queue_entry_t fi = '0, di;
  memsys_instruction_queue iq (
    .clk_i(clk),.rst_ni(rst_n),.redirect_i(redirect),.fetch_valid_i(fv),.fetch_ready_o(fr),.fetch_i(fi),
    .decode_valid_o(dv),.decode_ready_i(dr),.decode_o(di)
  );
  task automatic tick; @(posedge clk); #1; endtask
  task automatic start_refill;
    @(negedge clk); start_valid = 1; tick();
    @(negedge clk); start_valid = 0;
  endtask
  task automatic feed(int index, bit last, bit error);
    @(negedge clk); beat_valid = 1; beat_data = 32'h100 + index; beat_last = last; beat_error = error;
    assert (beat_ready); tick();
    @(negedge clk); beat_valid = 0; tick();
  endtask
  task automatic consume_line;
    @(negedge clk); line_ready = 1; tick();
    @(negedge clk); line_ready = 0;
  endtask
  task automatic send_writeback;
    while (!cmd_valid) tick();
    repeat (2) tick();
    @(negedge clk); cmd_ready = 1; tick();
    @(negedge clk); cmd_ready = 0;
    for (int i=0;i<8;i++) begin
      assert (wvalid && wdata == 32'h100 + i && wstrb == 4'hf && wlast == (i==7)) else $fatal(1,"Bad WB beat");
      tick(); // Backpressure must not advance data.
      assert (wdata == 32'h100 + i);
      @(negedge clk); wready = 1; tick();
      @(negedge clk); wready = 0;
    end
    assert (completion_ready && !wb_ready && !released) else $fatal(1,"WB freed at last data beat");
  endtask
  initial begin
    repeat (3) tick(); @(negedge clk); rst_n = 1;
    start_refill();
    for (int i=0;i<8;i++) feed(i,i==7,0);
    assert (line_valid && !line_error && refill_ctx == ctx);
    for (int i=0;i<8;i++) assert (line[i*32 +: 32] == 32'h100 + i);
    repeat (3) tick(); assert (line_valid && !start_ready);
    victim = line; consume_line();
    start_refill();
    for (int i=0;i<8;i++) feed(i,i==7,i==3);
    assert (line_valid && line_error) else $fatal(1,"Lost an early refill error");
    consume_line();
    start_refill(); feed(0,1,0);
    assert (line_valid && line_error) else $fatal(1,"Early LAST accepted as complete line");
    consume_line();
    // Missing LAST at the expected boundary: drain until LAST, then reject.
    start_refill(); for (int i=0;i<8;i++) feed(i,0,0);
    assert (!line_valid && beat_ready); feed(8,1,0);
    assert (line_valid && line_error); consume_line();

    @(negedge clk); wb_valid = 1; tick(); @(negedge clk); wb_valid = 0;
    send_writeback(); repeat (3) tick();
    @(negedge clk); completion = 1; completion_error = 1; tick();
    @(negedge clk); completion = 0;
    repeat (3) tick();
    assert (failed && !wb_ready && !cmd_valid && wb_ctx == ctx) else $fatal(1,"Lost failed victim");
    @(negedge clk); retry = 1; tick(); @(negedge clk); retry = 0;
    send_writeback();
    @(negedge clk); completion = 1; completion_error = 0; #1;
    assert (released); tick();
    @(negedge clk); completion = 0;
    assert (wb_ready && !failed);

    // Two-entry registered channel buffer, including full backpressure.
    @(negedge clk); iv = 1; ip = 32'h11; tick();
    @(negedge clk); ip = 32'h22; tick();
    @(negedge clk); iv = 0;
    assert (!ir && ov && op == 32'h11); repeat (2) tick();
    @(negedge clk); ordy = 1; tick(); assert (ov && op == 32'h22);
    tick(); @(negedge clk); ordy = 0; assert (!ov && ir);
    @(negedge clk); fv = 1; fi = '{pc:32'h80000000,instruction:32'h13,fetch_error:1'b0}; tick();
    @(negedge clk); fv = 0; assert (dv && di == fi);
    redirect = 1; tick(); @(negedge clk); redirect = 0; assert (!dv);
    $display("PASS tb_memsys_buffers: refill/error retention, writeback lifetime/retry, registered FIFO, instruction redirect");
    $finish;
  end
  initial begin #100000; $fatal(1,"Timeout"); end
endmodule
