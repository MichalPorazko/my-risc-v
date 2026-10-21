`timescale 1ns/1ps
module tb_mem_1rw;
    parameter integer WIDTH=32, DEPTH=257, GRANULE=8, BACKEND=0;
    parameter integer TILE_WIDTH=32, TILE_DEPTH=256;
    localparam integer AW=(DEPTH>1)?$clog2(DEPTH):1;
    localparam integer MW=WIDTH/GRANULE;
    logic clk=0, rst_n=0, req=0, wr=0;
    logic [AW-1:0] addr='0;
    logic [WIDTH-1:0] data='0;
    logic [MW-1:0] mask='0;
    wire valid;
    wire [WIDTH-1:0] out;
    supply1 vdd;
    supply0 vss;
    always #50 clk=~clk;
    mem_1rw #(.WIDTH(WIDTH),.DEPTH(DEPTH),.GRANULE(GRANULE),.BACKEND(BACKEND),
        .TILE_WIDTH(TILE_WIDTH),.TILE_DEPTH(TILE_DEPTH)) dut (
`ifdef USE_POWER_PINS
        .vdd_i(vdd),.vss_i(vss),
`endif
        .clk_i(clk),.rst_ni(rst_n),.req_i(req),.write_i(wr),.addr_i(addr),
        .wdata_i(data),.wmask_i(mask),.rvalid_o(valid),.rdata_o(out));
    logic [WIDTH-1:0] golden [0:DEPTH-1];
    logic expected_valid=0;
    logic [WIDTH-1:0] expected;
    integer checks=0;
    // Sample BEFORE NBA updates: response to preceding accepted request.
    always @(posedge clk) begin
        if (!rst_n) expected_valid=0;
        else begin
            if (valid !== expected_valid) $fatal(1,"valid mismatch");
            if (expected_valid) begin
                if (out !== expected) $fatal(1,"data mismatch got=%h expected=%h",out,expected);
                checks=checks+1;
            end
            expected_valid=req && !wr;
            if (req && wr)
                for(integer m=0;m<MW;m=m+1)
                    if(mask[m]) golden[addr][m*GRANULE+:GRANULE]=data[m*GRANULE+:GRANULE];
            if(req && !wr) expected=golden[addr];
        end
    end
    task automatic drive(input bit en, input bit we, input integer a,
                          input logic [WIDTH-1:0] d, input logic [MW-1:0] m);
        @(negedge clk); #1; req=en;wr=we;addr=AW'(a);data=d;mask=m;
    endtask
    initial begin
        repeat(3) @(negedge clk);
        #1;rst_n=1;
        for(integer a=0;a<DEPTH;a=a+1) drive(1,1,a,WIDTH'(64'h0123456789abcdef ^ a),'1);
        for(integer a=0;a<DEPTH;a=a+1) drive(1,0,a,'0,'0);
        // Boundary bank switching and ignored/zero masks.
        for(integer a=0;a<20;a=a+1) drive(1,0,(a%2)?0:DEPTH-1,'0,'0);
        drive(1,1,DEPTH-1,'1,'0);
        drive(1,0,DEPTH-1,'0,'0);
        for(integer a=0;a<1000;a=a+1)
            drive($urandom_range(0,3)!=0,$urandom_range(0,1),$urandom_range(0,DEPTH-1),
                  {$urandom,$urandom},MW'($urandom));
        drive(0,0,0,'0,'0);
        drive(0,0,0,'0,'0);
        // Reset control only; an asserted request during reset must not write.
        @(negedge clk);#1;rst_n=0;req=1;wr=1;addr='0;data='1;mask='1;
        repeat(2) @(negedge clk);
        #1;req=0;rst_n=1;
        drive(1,0,0,'0,'0);
        drive(0,0,0,'0,'0);
        drive(0,0,0,'0,'0);
        @(negedge clk);
        if(checks<DEPTH) $fatal(1,"Insufficient read coverage");
        $display("PASS 1RW backend=%0d shape=%0dx%0d tile=%0dx%0d checks=%0d",
                 BACKEND,DEPTH,WIDTH,TILE_DEPTH,TILE_WIDTH,checks);
        $finish;
    end
    initial begin #10000000;$fatal(1,"timeout");end
endmodule
