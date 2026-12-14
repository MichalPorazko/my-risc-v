`timescale 1ns/1ps
// Educational full-word reference, NOT a promise about any physical macro.
module rdw_reference #(parameter integer MODE=0)(
    input logic clk,re,we,input logic [1:0] ra,wa,input logic [31:0] wd,
    output logic [31:0] rd);
    logic [31:0] ram [0:3];
    always_ff @(posedge clk) begin
        if(we) ram[wa]<=wd;
        if(re) begin
            if(we && wa==ra) begin
                case(MODE)
                    0: rd<=ram[ra]; // OLD: addressed word before this write.
                    1: rd<=wd;      // NEW: explicit forwarding.
                    2: rd<=rd;      // NO_CHANGE: previous output, not ram[ra].
                    3: rd<='x;      // UNDEFINED: model deliberately poisons it.
                endcase
            end else rd<=ram[ra];
        end
    end
endmodule
module tb_rdw_reference;
    logic clk=0,re=0,we=0;logic [1:0] ra=0,wa=0;logic[31:0]wd=0;
    wire [31:0] rd[0:3];
    always #5 clk=~clk;
    for(genvar m=0;m<4;m=m+1) begin:g
        rdw_reference #(.MODE(m)) d(.clk(clk),.re(re),.we(we),.ra(ra),.wa(wa),.wd(wd),.rd(rd[m]));
    end
    initial begin
        @(negedge clk);we=1;wa=0;wd=32'h11223344;
        @(negedge clk);wa=1;wd=32'hdeadbeef;
        @(negedge clk);we=0;re=1;ra=1;
        @(negedge clk);we=1;wa=0;ra=0;wd=32'h55667788;
        @(negedge clk);
        if(rd[0]!==32'h11223344 || rd[1]!==32'h55667788 || rd[2]!==32'hdeadbeef || rd[3]!==32'hxxxxxxxx)
            $fatal(1,"RDW mode distinction failed");
        $display("PASS RDW: OLD=11223344 NEW=55667788 HOLD=deadbeef UNDEFINED=x");$finish;
    end
endmodule
