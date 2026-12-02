

// SPDX-License-Identifier: MIT
// Internal physical tile binding. See docs/memory/README.md for exact sources.
// SKY130 masks are byte-wide. The caller guarantees byte/full-word granularity;
// partially used final bytes contain padding only.
module mem_macro_1rw #(
    parameter integer BACKEND=1, WIDTH=32, DEPTH=256,
    parameter integer ADDR_BITS=(DEPTH>1)?$clog2(DEPTH):1
) (
`ifdef USE_POWER_PINS
    inout wire vdd_i, vss_i,
`endif
    input logic clk_i, en_i, write_i,
    input logic [ADDR_BITS-1:0] addr_i,
    input logic [WIDTH-1:0] wdata_i, bit_enable_i,
    output wire [WIDTH-1:0] rdata_o
);
`ifndef USE_POWER_PINS
    supply1 vdd_sim;
    supply0 vss_sim;
`endif
    generate
        if (BACKEND==1 && DEPTH==256 && WIDTH==32) begin : g_ihp_256x32
            RM_IHPSG13_1P_256x32_c2_bm_bist u_macro (
                .A_CLK(clk_i), .A_MEN(en_i), .A_WEN(write_i),
                .A_REN(!write_i), .A_ADDR(addr_i), .A_DIN(wdata_i),
                .A_BM(bit_enable_i), .A_DOUT(rdata_o), .A_DLY(1'b1),
                .A_BIST_EN(1'b0), .A_BIST_CLK(1'b0), .A_BIST_MEN(1'b0),
                .A_BIST_WEN(1'b0), .A_BIST_REN(1'b0), .A_BIST_ADDR('0),
                .A_BIST_DIN('0), .A_BIST_BM('0)
            );
        end else if (BACKEND==1 && DEPTH==512 && WIDTH==32) begin : g_ihp_512x32
            RM_IHPSG13_1P_512x32_c2_bm_bist u_macro (
                .A_CLK(clk_i), .A_MEN(en_i), .A_WEN(write_i),
                .A_REN(!write_i), .A_ADDR(addr_i), .A_DIN(wdata_i),
                .A_BM(bit_enable_i), .A_DOUT(rdata_o), .A_DLY(1'b1),
                .A_BIST_EN(1'b0), .A_BIST_CLK(1'b0), .A_BIST_MEN(1'b0),
                .A_BIST_WEN(1'b0), .A_BIST_REN(1'b0), .A_BIST_ADDR('0),
                .A_BIST_DIN('0), .A_BIST_BM('0)
            );
        end else if (BACKEND==1 && DEPTH==64 && WIDTH==64) begin : g_ihp_64x64
            RM_IHPSG13_1P_64x64_c2_bm_bist u_macro (
                .A_CLK(clk_i), .A_MEN(en_i), .A_WEN(write_i),
                .A_REN(!write_i), .A_ADDR(addr_i), .A_DIN(wdata_i),
                .A_BM(bit_enable_i), .A_DOUT(rdata_o), .A_DLY(1'b1),
                .A_BIST_EN(1'b0), .A_BIST_CLK(1'b0), .A_BIST_MEN(1'b0),
                .A_BIST_WEN(1'b0), .A_BIST_REN(1'b0), .A_BIST_ADDR('0),
                .A_BIST_DIN('0), .A_BIST_BM('0)
            );
        end else if (BACKEND==2 && DEPTH==64 && WIDTH==8) begin : g_gf_64x8
            gf180mcu_fd_ip_sram__sram64x8m8wm1 u_macro (
                .CLK(clk_i), .CEN(!en_i), .GWEN(!write_i),
                .WEN(~bit_enable_i), .A(addr_i), .D(wdata_i), .Q(rdata_o),
`ifdef USE_POWER_PINS
                .VDD(vdd_i), .VSS(vss_i)
`else
                .VDD(vdd_sim), .VSS(vss_sim)
`endif
            );
        end else if (BACKEND==2 && DEPTH==128 && WIDTH==8) begin : g_gf_128x8
            gf180mcu_fd_ip_sram__sram128x8m8wm1 u_macro (
                .CLK(clk_i), .CEN(!en_i), .GWEN(!write_i),
                .WEN(~bit_enable_i), .A(addr_i), .D(wdata_i), .Q(rdata_o),
`ifdef USE_POWER_PINS
                .VDD(vdd_i), .VSS(vss_i)
`else
                .VDD(vdd_sim), .VSS(vss_sim)
`endif
            );
        end else if (BACKEND==2 && DEPTH==256 && WIDTH==8) begin : g_gf_256x8
            gf180mcu_fd_ip_sram__sram256x8m8wm1 u_macro (
                .CLK(clk_i), .CEN(!en_i), .GWEN(!write_i),
                .WEN(~bit_enable_i), .A(addr_i), .D(wdata_i), .Q(rdata_o),
`ifdef USE_POWER_PINS
                .VDD(vdd_i), .VSS(vss_i)
`else
                .VDD(vdd_sim), .VSS(vss_sim)
`endif
            );
        end else if (BACKEND==2 && DEPTH==512 && WIDTH==8) begin : g_gf_512x8
            gf180mcu_fd_ip_sram__sram512x8m8wm1 u_macro (
                .CLK(clk_i), .CEN(!en_i), .GWEN(!write_i),
                .WEN(~bit_enable_i), .A(addr_i), .D(wdata_i), .Q(rdata_o),
`ifdef USE_POWER_PINS
                .VDD(vdd_i), .VSS(vss_i)
`else
                .VDD(vdd_sim), .VSS(vss_sim)
`endif
            );
        end else if (BACKEND==3 && DEPTH==256 && WIDTH==32) begin : g_sky_256x32
            wire [3:0] byte_enable;
            for (genvar m=0; m<4; m=m+1) begin : g_byte
                assign byte_enable[m] = |bit_enable_i[8*m +: 8];
            end
            sky130_sram_1kbyte_1rw1r_32x256_8 u_macro (
`ifdef USE_POWER_PINS
                .vccd1(vdd_i), .vssd1(vss_i),
`endif
                .clk0(clk_i), .csb0(!en_i), .web0(!write_i),
                .wmask0(byte_enable), .addr0(addr_i), .din0(wdata_i), .dout0(rdata_o),
                .clk1(clk_i), .csb1(1'b1), .addr1('0), .dout1()
            );
`ifndef SYNTHESIS
            defparam u_macro.VERBOSE = 0;
`endif
        end else if (BACKEND==3 && DEPTH==1024 && WIDTH==8) begin : g_sky_1024x8
            wire [0:0] byte_enable;
            for (genvar m=0; m<1; m=m+1) begin : g_byte
                assign byte_enable[m] = |bit_enable_i[8*m +: 8];
            end
            sky130_sram_1kbyte_1rw1r_8x1024_8 u_macro (
`ifdef USE_POWER_PINS
                .vccd1(vdd_i), .vssd1(vss_i),
`endif
                .clk0(clk_i), .csb0(!en_i), .web0(!write_i),
                .wmask0(byte_enable), .addr0(addr_i), .din0(wdata_i), .dout0(rdata_o),
                .clk1(clk_i), .csb1(1'b1), .addr1('0), .dout1()
            );
`ifndef SYNTHESIS
            defparam u_macro.VERBOSE = 0;
`endif
        end else begin : g_unsupported
            // Deliberately fail elaboration rather than silently build flip-flops.
            UNSUPPORTED_MEMORY_MACRO_CONFIGURATION invalid_configuration();
        end
    endgenerate
endmodule