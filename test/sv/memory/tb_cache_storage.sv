`timescale 1ns/1ps
module tb_cache_storage;
    parameter integer BACKEND=0;
    localparam integer TW=(BACKEND==2)?8:32;
    logic clk=0,rst_n='x,req='x,tw='x,dw='x;
    logic [1:0] tway=0,dway=0;
    logic [5:0] ls=5,ts=5,ds=5;
    logic [2:0] lw=3,dword=3;
    logic [22:0] td=0;
    logic [31:0] dd=0;
    logic [3:0] be=4'hf;
    wire ready,valid;
    wire [3:0][22:0] tags;
    wire [3:0][31:0] words;
    supply1 vdd;supply0 vss;
    logic [22:0] golden_tags[0:3];
    logic [31:0] golden_words[0:3];
    logic expected_valid=0;
    logic [22:0] expected_tags[0:3];
    logic [31:0] expected_words[0:3];
    integer checks=0;
    always #50 clk=~clk;
    cache_storage #(.BACKEND(BACKEND),.TAG_TILE_WIDTH(TW),.DATA_TILE_WIDTH(TW)) dut (
`ifdef USE_POWER_PINS
        .vdd_i(vdd),.vss_i(vss),
`endif
        .clk_i(clk),.rst_ni(rst_n),.lookup_req_i(req),.lookup_ready_o(ready),
        .lookup_set_i(ls),.lookup_word_i(lw),.lookup_valid_o(valid),
        .lookup_tags_o(tags),.lookup_words_o(words),
        .tag_write_i(tw),.tag_way_i(tway),.tag_set_i(ts),.tag_wdata_i(td),
        .data_write_i(dw),.data_way_i(dway),.data_set_i(ds),.data_word_i(dword),
        .data_wdata_i(dd),.data_byte_enable_i(be));
    always @(posedge clk) begin
        if(!rst_n) expected_valid=0;
        else begin
            if(valid!==expected_valid) $fatal(1,"cache array valid mismatch");
            if(expected_valid) begin
                for(integer w=0;w<4;w=w+1)
                    if(tags[w]!==expected_tags[w] || words[w]!==expected_words[w])
                        $fatal(1,"cache array way %0d mismatch",w);
                checks=checks+1;
            end
            if((tw||dw) && ready) $fatal(1,"lookup accepted during update");
            if(tw) golden_tags[tway]=td;
            if(dw) for(integer b=0;b<4;b=b+1)
                if(be[b]) golden_words[dway][8*b+:8]=dd[8*b+:8];
            expected_valid=req && ready;
            if(expected_valid) for(integer w=0;w<4;w=w+1) begin
                expected_tags[w]=golden_tags[w];expected_words[w]=golden_words[w];
            end
        end
    end
    initial begin
        #1;rst_n=0;req=0;tw=0;dw=0;
        repeat(3) @(negedge clk);#1;rst_n=1;
        for(integer w=0;w<4;w=w+1) begin
            @(negedge clk);#1;tw=1;dw=1;tway=2'(w);dway=2'(w);td=23'(w+100);dd=32'(w+1000);
        end
        @(negedge clk);#1;tw=0;dw=0;req=1;
        repeat(3) @(negedge clk);
        #1;dw=1;dway=2;be=4'b0010;dd=32'h0000aa00;
        @(negedge clk);#1;dw=0;
        repeat(3) @(negedge clk);
        #1;req=0;
        repeat(2) @(negedge clk);
        if(checks<4) $fatal(1,"insufficient cache lookups");
        $display("PASS cache_storage backend=%0d four ways, tag padding, byte update, lookup arbitration",BACKEND);
        $finish;
    end
    initial begin #1000000;$fatal(1,"timeout");end
endmodule
