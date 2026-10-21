// SPDX-License-Identifier: MIT
// Array integration only: NOT a cache controller and NOT a complete cache.
// Four-way default; lookup all tags and one data word per way in parallel.
// Valid/dirty/pLRU, refill publication, tag comparison and AXI remain outside.
// Baseline scheduling rejects a lookup during ANY tag/data update.
module cache_storage #(
    parameter integer WAYS=4, SETS=64, LINE_BYTES=32, WORD_BITS=32, TAG_BITS=23,
    parameter integer BACKEND=0,
    parameter integer TAG_TILE_WIDTH=32, TAG_TILE_DEPTH=256,
    parameter integer DATA_TILE_WIDTH=32, DATA_TILE_DEPTH=256,
    parameter integer SET_BITS=(SETS>1)?$clog2(SETS):1,
    parameter integer WORDS_PER_LINE=LINE_BYTES/(WORD_BITS/8),
    parameter integer WORD_INDEX_BITS=(WORDS_PER_LINE>1)?$clog2(WORDS_PER_LINE):1,
    parameter integer WAY_BITS=(WAYS>1)?$clog2(WAYS):1
) (
`ifdef USE_POWER_PINS
    inout wire vdd_i, vss_i,
`endif
    input logic clk_i, rst_ni,
    input logic lookup_req_i,
    output wire lookup_ready_o,
    input logic [SET_BITS-1:0] lookup_set_i,
    input logic [WORD_INDEX_BITS-1:0] lookup_word_i,
    output logic lookup_valid_o,
    output wire [WAYS-1:0][TAG_BITS-1:0] lookup_tags_o,
    output wire [WAYS-1:0][WORD_BITS-1:0] lookup_words_o,
    input logic tag_write_i,
    input logic [WAY_BITS-1:0] tag_way_i,
    input logic [SET_BITS-1:0] tag_set_i,
    input logic [TAG_BITS-1:0] tag_wdata_i,
    input logic data_write_i,
    input logic [WAY_BITS-1:0] data_way_i,
    input logic [SET_BITS-1:0] data_set_i,
    input logic [WORD_INDEX_BITS-1:0] data_word_i,
    input logic [WORD_BITS-1:0] data_wdata_i,
    input logic [WORD_BITS/8-1:0] data_byte_enable_i
);
    localparam integer DATA_DEPTH=SETS*WORDS_PER_LINE;
    localparam integer DATA_ADDR_BITS=(DATA_DEPTH>1)?$clog2(DATA_DEPTH):1;
    wire lookup_fire=lookup_req_i && lookup_ready_o;
    wire [DATA_ADDR_BITS-1:0] lookup_addr=DATA_ADDR_BITS'(lookup_set_i*WORDS_PER_LINE+lookup_word_i);
    wire [DATA_ADDR_BITS-1:0] write_addr=DATA_ADDR_BITS'(data_set_i*WORDS_PER_LINE+data_word_i);
    assign lookup_ready_o=rst_ni && !tag_write_i && !data_write_i;
    initial begin
        if (WAYS<1 || SETS<1 || TAG_BITS<1 || WORD_BITS<8 || WORD_BITS%8!=0 ||
            LINE_BYTES<WORD_BITS/8 || LINE_BYTES%(WORD_BITS/8)!=0)
            $fatal(1,"Invalid cache storage geometry");
    end
`ifndef SYNTHESIS
    always @(posedge clk_i) if (rst_ni) begin
        if (tag_write_i && (tag_way_i>=WAYS || tag_set_i>=SETS)) $fatal(1,"Invalid tag index");
        if (data_write_i && (data_way_i>=WAYS || data_set_i>=SETS || data_word_i>=WORDS_PER_LINE))
            $fatal(1,"Invalid data index");
        if (lookup_fire && (lookup_set_i>=SETS || lookup_word_i>=WORDS_PER_LINE))
            $fatal(1,"Invalid lookup index");
    end
`endif
    always_ff @(posedge clk_i)
        if (!rst_ni) lookup_valid_o<=1'b0;
        else         lookup_valid_o<=lookup_fire;
    for (genvar w=0;w<WAYS;w=w+1) begin : g_way
        wire tw=tag_write_i && tag_way_i==WAY_BITS'(w);
        wire dw=data_write_i && data_way_i==WAY_BITS'(w);
        mem_1rw #(.WIDTH(TAG_BITS), .DEPTH(SETS), .GRANULE(TAG_BITS),
            .BACKEND(BACKEND), .TILE_WIDTH(TAG_TILE_WIDTH), .TILE_DEPTH(TAG_TILE_DEPTH)) u_tags (
`ifdef USE_POWER_PINS
            .vdd_i(vdd_i), .vss_i(vss_i),
`endif
            .clk_i(clk_i), .rst_ni(rst_ni), .req_i(lookup_fire||tw), .write_i(tw),
            .addr_i(tw ? tag_set_i : lookup_set_i), .wdata_i(tag_wdata_i), .wmask_i(1'b1),
            .rvalid_o(), .rdata_o(lookup_tags_o[w])
        );
        mem_1rw #(.WIDTH(WORD_BITS), .DEPTH(DATA_DEPTH), .GRANULE(8),
            .BACKEND(BACKEND), .TILE_WIDTH(DATA_TILE_WIDTH), .TILE_DEPTH(DATA_TILE_DEPTH)) u_data (
`ifdef USE_POWER_PINS
            .vdd_i(vdd_i), .vss_i(vss_i),
`endif
            .clk_i(clk_i), .rst_ni(rst_ni), .req_i(lookup_fire||dw), .write_i(dw),
            .addr_i(dw ? write_addr : lookup_addr), .wdata_i(data_wdata_i),
            .wmask_i(data_byte_enable_i), .rvalid_o(), .rdata_o(lookup_words_o[w])
        );
    end
endmodule
