`timescale 1ns/1ps
module tb_mem_1r1w;
    parameter integer WIDTH=32,DEPTH=257,BACKEND=0,RDW_POLICY=1,TILE_WIDTH=32,TILE_DEPTH=256;
    localparam integer AW=(DEPTH>1)?$clog2(DEPTH):1;
    logic clk=0,rst_n=0,rr=0,wr=0;
    logic [AW-1:0] ra='0,wa='0;
    logic [WIDTH-1:0] wd='0;
    wire ready,wready,valid;
    wire [WIDTH-1:0] out;
    supply1 vdd;supply0 vss;
    always #50 clk=~clk;
    mem_1r1w #(.WIDTH(WIDTH),.DEPTH(DEPTH),.BACKEND(BACKEND),.RDW_POLICY(RDW_POLICY),
        .TILE_WIDTH(TILE_WIDTH),.TILE_DEPTH(TILE_DEPTH)) dut (
`ifdef USE_POWER_PINS
        .vdd_i(vdd),.vss_i(vss),
`endif
        .clk_i(clk),.rst_ni(rst_n),.rd_req_i(rr),.rd_ready_o(ready),.rd_addr_i(ra),
        .wr_req_i(wr),.wr_ready_o(wready),.wr_addr_i(wa),.wdata_i(wd),.rvalid_o(valid),.rdata_o(out));
    logic [WIDTH-1:0] golden [0:DEPTH-1];
    logic expected_valid=0;
    logic [WIDTH-1:0] expected;
    integer checks=0,collisions=0,denied=0;
    always @(posedge clk) begin
        if(!rst_n) expected_valid=0;
        else begin
            if(valid!==expected_valid) $fatal(1,"1R1W valid mismatch");
            if(expected_valid) begin
                if(out!==expected) $fatal(1,"1R1W data mismatch got=%h expected=%h",out,expected);
                checks=checks+1;
            end
            if(wready!==1'b1) $fatal(1,"write unexpectedly refused");
            if(rr && wr && ra==wa) collisions=collisions+1;
            if(rr && !ready) denied=denied+1;
            if(BACKEND==2 && rr && wr && ra!=wa && ready) $fatal(1,"GF single port overcommitted");
            if(RDW_POLICY==0 && rr && wr && ra==wa && ready) $fatal(1,"collision was not stalled");
            expected_valid=rr && ready;
            if(expected_valid) begin
                if(wr && wa==ra && RDW_POLICY==1) expected=wd;
                else expected=golden[ra];
            end
            if(wr && wready) golden[wa]=wd;
        end
    end
    task automatic drive(input bit re,input integer raddr,input bit we,input integer waddr,
                         input logic [WIDTH-1:0] wdata);
        @(negedge clk);#1;rr=re;ra=AW'(raddr);wr=we;wa=AW'(waddr);wd=wdata;
    endtask
    initial begin
        repeat(3) @(negedge clk);#1;rst_n=1;
        for(integer a=0;a<DEPTH;a=a+1) drive(0,0,1,a,WIDTH'(a ^ 32'h11223344));
        drive(1,0,0,0,'0);
        drive(1,0,1,0,WIDTH'(32'h55667788));
        drive(1,0,0,0,'0); // Retry held read after a possible refusal.
        drive(1,DEPTH-1,1,0,'1);
        for(integer a=0;a<1000;a=a+1) begin
            integer raddr,waddr;
            raddr=$urandom_range(0,DEPTH-1);
            waddr=($urandom_range(0,2)==0)?raddr:$urandom_range(0,DEPTH-1);
            drive($urandom_range(0,3)!=0,raddr,$urandom_range(0,1),waddr,{$urandom,$urandom});
        end
        for(integer a=0;a<DEPTH;a=a+1) drive(1,a,0,0,'0);
        drive(0,0,0,0,'0);drive(0,0,0,0,'0);
        @(negedge clk);
        if(checks<DEPTH || collisions==0) $fatal(1,"insufficient coverage");
        if((BACKEND==2 || RDW_POLICY==0) && denied==0) $fatal(1,"no backpressure covered");
        $display("PASS 1R1W backend=%0d policy=%0d shape=%0dx%0d checks=%0d collisions=%0d denied=%0d",
                 BACKEND,RDW_POLICY,DEPTH,WIDTH,checks,collisions,denied);
        $finish;
    end
    initial begin #10000000;$fatal(1,"timeout");end
endmodule
