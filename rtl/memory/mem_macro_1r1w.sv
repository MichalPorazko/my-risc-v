// SPDX-License-Identifier: MIT
// Whole-word, common-clock 1R1W tile. No enabled same-address cross-port access.
module mem_macro_1r1w #(
    parameter integer BACKEND=1, WIDTH=32, DEPTH=256,
    parameter integer ADDR_BITS=(DEPTH>1)?$clog2(DEPTH):1
) (
`ifdef USE_POWER_PINS
    inout wire vdd_i, vss_i,
`endif
    input logic clk_i, rd_en_i, wr_en_i,
    input logic [ADDR_BITS-1:0] rd_addr_i, wr_addr_i,
    input logic [WIDTH-1:0] wdata_i,
    output wire [WIDTH-1:0] rdata_o
);
`ifndef SYNTHESIS
    always @(posedge clk_i)
        if (rd_en_i && wr_en_i && rd_addr_i==wr_addr_i)
            $fatal(1,"Forbidden native cross-port collision");
`endif
    generate
        if (BACKEND==1 && WIDTH==32 && DEPTH==256) begin : g_ihp_256
            RM_IHPSG13_2P_256x32_c2_bm_bist u_macro (
                .A_CLK(clk_i), .A_MEN(wr_en_i), .A_WEN(1'b1), .A_REN(1'b0),
                .A_ADDR(wr_addr_i), .A_DIN(wdata_i), .A_BM('1), .A_DOUT(), .A_DLY(1'b1),
                .A_BIST_EN(1'b0), .A_BIST_CLK(1'b0), .A_BIST_MEN(1'b0),
                .A_BIST_WEN(1'b0), .A_BIST_REN(1'b0), .A_BIST_ADDR('0), .A_BIST_DIN('0), .A_BIST_BM('0),
                .B_CLK(clk_i), .B_MEN(rd_en_i), .B_WEN(1'b0), .B_REN(1'b1),
                .B_ADDR(rd_addr_i), .B_DIN('0), .B_BM('0), .B_DOUT(rdata_o), .B_DLY(1'b1),
                .B_BIST_EN(1'b0), .B_BIST_CLK(1'b0), .B_BIST_MEN(1'b0),
                .B_BIST_WEN(1'b0), .B_BIST_REN(1'b0), .B_BIST_ADDR('0), .B_BIST_DIN('0), .B_BIST_BM('0)
            );
        end else if (BACKEND==1 && WIDTH==32 && DEPTH==512) begin : g_ihp_512
            RM_IHPSG13_2P_512x32_c2_bm_bist u_macro (
                .A_CLK(clk_i), .A_MEN(wr_en_i), .A_WEN(1'b1), .A_REN(1'b0),
                .A_ADDR(wr_addr_i), .A_DIN(wdata_i), .A_BM('1), .A_DOUT(), .A_DLY(1'b1),
                .A_BIST_EN(1'b0), .A_BIST_CLK(1'b0), .A_BIST_MEN(1'b0),
                .A_BIST_WEN(1'b0), .A_BIST_REN(1'b0), .A_BIST_ADDR('0), .A_BIST_DIN('0), .A_BIST_BM('0),
                .B_CLK(clk_i), .B_MEN(rd_en_i), .B_WEN(1'b0), .B_REN(1'b1),
                .B_ADDR(rd_addr_i), .B_DIN('0), .B_BM('0), .B_DOUT(rdata_o), .B_DLY(1'b1),
                .B_BIST_EN(1'b0), .B_BIST_CLK(1'b0), .B_BIST_MEN(1'b0),
                .B_BIST_WEN(1'b0), .B_BIST_REN(1'b0), .B_BIST_ADDR('0), .B_BIST_DIN('0), .B_BIST_BM('0)
            );
        end else if (BACKEND==3 && WIDTH==32 && DEPTH==256) begin : g_sky_256
            sky130_sram_1kbyte_1rw1r_32x256_8 u_macro (
`ifdef USE_POWER_PINS
                .vccd1(vdd_i), .vssd1(vss_i),
`endif
                .clk0(clk_i), .csb0(!wr_en_i), .web0(1'b0),
                .wmask0('1), .addr0(wr_addr_i), .din0(wdata_i), .dout0(),
                .clk1(clk_i), .csb1(!rd_en_i), .addr1(rd_addr_i), .dout1(rdata_o)
            );
`ifndef SYNTHESIS
            defparam u_macro.VERBOSE = 0;
`endif
        end else if (BACKEND==3 && WIDTH==8 && DEPTH==1024) begin : g_sky_1024
            sky130_sram_1kbyte_1rw1r_8x1024_8 u_macro (
`ifdef USE_POWER_PINS
                .vccd1(vdd_i), .vssd1(vss_i),
`endif
                .clk0(clk_i), .csb0(!wr_en_i), .web0(1'b0),
                .wmask0('1), .addr0(wr_addr_i), .din0(wdata_i), .dout0(),
                .clk1(clk_i), .csb1(!rd_en_i), .addr1(rd_addr_i), .dout1(rdata_o)
            );
`ifndef SYNTHESIS
            defparam u_macro.VERBOSE = 0;
`endif
        end else begin : g_unsupported
            UNSUPPORTED_MEMORY_MACRO_CONFIGURATION invalid_configuration();
        end
    endgenerate
endmodule
