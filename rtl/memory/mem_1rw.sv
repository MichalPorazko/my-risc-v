// SPDX-License-Identifier: MIT
// Fixed-latency single read/write port. A write produces NO read response.
// A request sampled at edge E is consumed as a response at edge E+1.
// Data need not be valid immediately after E (the SKY130 model uses both edges).
// BACKEND: 0=inferred RTL, 1=IHP, 2=GF180MCU, 3=RISu064 SKY130.
module mem_1rw #(
    parameter integer WIDTH = 32,
    parameter integer DEPTH = 512,
    parameter integer GRANULE = 8,
    parameter integer BACKEND = 0,
    parameter integer TILE_WIDTH = 32,
    parameter integer TILE_DEPTH = 256,
    parameter integer ADDR_BITS = (DEPTH > 1) ? $clog2(DEPTH) : 1,
    parameter integer MASK_BITS = (WIDTH + GRANULE - 1) / GRANULE
) (
`ifdef USE_POWER_PINS
    inout wire vdd_i, vss_i,
`endif
    input  logic clk_i, rst_ni,
    input  logic req_i, write_i,
    input  logic [ADDR_BITS-1:0] addr_i,
    input  logic [WIDTH-1:0] wdata_i,
    input  logic [MASK_BITS-1:0] wmask_i,
    output logic rvalid_o,
    output logic [WIDTH-1:0] rdata_o
);
    localparam integer COLS = (WIDTH + TILE_WIDTH - 1) / TILE_WIDTH;
    localparam integer BANKS = (DEPTH + TILE_DEPTH - 1) / TILE_DEPTH;
    localparam integer PAD_WIDTH = COLS * TILE_WIDTH;
    localparam integer BANK_BITS = (BANKS > 1) ? $clog2(BANKS) : 1;
    localparam integer ROW_BITS = (TILE_DEPTH > 1) ? $clog2(TILE_DEPTH) : 1;
    wire active = req_i && rst_ni;

    initial begin
        if (WIDTH < 1 || DEPTH < 1 || TILE_WIDTH < 1 || TILE_DEPTH < 1)
            $fatal(1, "Memory dimensions must be positive");
        if (GRANULE != WIDTH && !(GRANULE == 8 && WIDTH % 8 == 0))
            $fatal(1, "Use full-word writes or complete byte lanes");
        if (ADDR_BITS != ((DEPTH > 1) ? $clog2(DEPTH) : 1) ||
            MASK_BITS != WIDTH/GRANULE)
            $fatal(1, "Do not override derived address/mask widths");
        if (BACKEND < 0 || BACKEND > 3)
            $fatal(1, "Unknown memory backend");
    end
`ifndef SYNTHESIS
    always @(posedge clk_i)
        if (active && $unsigned(addr_i) >= DEPTH)
            $fatal(1, "mem_1rw: address outside logical depth");
`endif
    always_ff @(posedge clk_i) begin
        if (!rst_ni) rvalid_o <= 1'b0;
        else         rvalid_o <= req_i && !write_i;
    end

    generate
        if (BACKEND == 0) begin : g_inferred
            // No RAM reset or initialization: compatible with physical SRAM.
            // FPGA synthesis must be checked for actual block-RAM mapping.
            logic [WIDTH-1:0] ram [0:DEPTH-1];
            always_ff @(posedge clk_i) begin
                if (active) begin
                    if (write_i) begin
                        for (integer m=0; m<MASK_BITS; m=m+1)
                            if (wmask_i[m])
                                ram[addr_i][m*GRANULE +: GRANULE]
                                    <= wdata_i[m*GRANULE +: GRANULE];
                    end else rdata_o <= ram[addr_i];
                end
            end
        end else begin : g_tiled
            wire [PAD_WIDTH-1:0] padded_data = {{(PAD_WIDTH-WIDTH){1'b0}}, wdata_i};
            wire [PAD_WIDTH-1:0] bit_enable;
            wire [BANK_BITS-1:0] bank = BANK_BITS'(addr_i / TILE_DEPTH);
            wire [ROW_BITS-1:0] row = ROW_BITS'(addr_i % TILE_DEPTH);
            wire [PAD_WIDTH-1:0] bank_data [0:BANKS-1];
            logic [BANK_BITS-1:0] read_bank_q;
            for (genvar bitno=0; bitno<PAD_WIDTH; bitno=bitno+1) begin : g_mask
                if (bitno < WIDTH) assign bit_enable[bitno] = wmask_i[bitno/GRANULE];
                else               assign bit_enable[bitno] = 1'b0;
            end
            always_ff @(posedge clk_i) begin
                if (!rst_ni) read_bank_q <= '0;
                else if (active && !write_i) read_bank_q <= bank;
            end
            // Select the RESPONSE bank, never the current request's bank.
            assign rdata_o = bank_data[read_bank_q][WIDTH-1:0];
            for (genvar b=0; b<BANKS; b=b+1) begin : g_bank
                for (genvar c=0; c<COLS; c=c+1) begin : g_col
                    mem_macro_1rw #(.BACKEND(BACKEND), .WIDTH(TILE_WIDTH),
                        .DEPTH(TILE_DEPTH)) u_tile (
`ifdef USE_POWER_PINS
                        .vdd_i(vdd_i), .vss_i(vss_i),
`endif
                        .clk_i(clk_i), .en_i(active && bank == BANK_BITS'(b)),
                        .write_i(write_i), .addr_i(row),
                        .wdata_i(padded_data[c*TILE_WIDTH +: TILE_WIDTH]),
                        .bit_enable_i(bit_enable[c*TILE_WIDTH +: TILE_WIDTH]),
                        .rdata_o(bank_data[b][c*TILE_WIDTH +: TILE_WIDTH])
                    );
                end
            end
        end
    endgenerate
endmodule
