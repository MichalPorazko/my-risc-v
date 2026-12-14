// SPDX-License-Identifier: MIT
// Common-clock one-read/one-write logical memory, FULL-WORD writes only.
// RDW_POLICY: 0=STALL read on collision, 1=NEW (explicit whole-word bypass),
//             2=OLD (inferred reference backend only; not an ASIC promise).
// Requests transfer only with ready. Responses have no backpressure.
module mem_1r1w #(
    parameter integer WIDTH=32, DEPTH=256, BACKEND=0, RDW_POLICY=1,
    parameter integer TILE_WIDTH=32, TILE_DEPTH=256,
    parameter integer ADDR_BITS=(DEPTH>1)?$clog2(DEPTH):1
) (
`ifdef USE_POWER_PINS
    inout wire vdd_i, vss_i,
`endif
    input logic clk_i, rst_ni,
    input logic rd_req_i,
    output logic rd_ready_o,
    input logic [ADDR_BITS-1:0] rd_addr_i,
    output logic rvalid_o,
    output wire [WIDTH-1:0] rdata_o,
    input logic wr_req_i,
    output logic wr_ready_o,
    input logic [ADDR_BITS-1:0] wr_addr_i,
    input logic [WIDTH-1:0] wdata_i
);
    localparam integer COLS=(WIDTH+TILE_WIDTH-1)/TILE_WIDTH;
    localparam integer BANKS=(DEPTH+TILE_DEPTH-1)/TILE_DEPTH;
    localparam integer PAD_WIDTH=COLS*TILE_WIDTH;
    localparam integer BANK_BITS=(BANKS>1)?$clog2(BANKS):1;
    localparam integer ROW_BITS=(TILE_DEPTH>1)?$clog2(TILE_DEPTH):1;
    wire same_address = rd_addr_i == wr_addr_i;
    wire collision = rd_req_i && wr_req_i && same_address;
    wire forward = collision && RDW_POLICY == 1;
    wire read_fire = rd_req_i && rd_ready_o;
    wire write_fire = wr_req_i && wr_ready_o;
    wire physical_read = read_fire && !forward;
    wire [WIDTH-1:0] physical_data;
    logic forward_q;
    logic [WIDTH-1:0] forward_data_q;

    initial begin
        if (WIDTH<1 || DEPTH<1 || TILE_DEPTH<1 || TILE_WIDTH<1)
            $fatal(1,"Memory dimensions must be positive");
        if (BACKEND<0 || BACKEND>3 || RDW_POLICY<0 || RDW_POLICY>2)
            $fatal(1,"Unsupported backend/policy");
        if (RDW_POLICY==2 && BACKEND!=0)
            $fatal(1,"OLD collision data not guaranteed by selected macro");
        if (ADDR_BITS != ((DEPTH>1)?$clog2(DEPTH):1))
            $fatal(1,"Do not override derived address width");
    end
    always_comb begin
        wr_ready_o = rst_ni;
        if (BACKEND==2)
            // Single-port GF fallback. Different-address operations serialize.
            rd_ready_o = rst_ni && (!wr_req_i || forward);
        else
            rd_ready_o = rst_ni && !(collision && RDW_POLICY==0);
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            rvalid_o <= 1'b0;
            forward_q <= 1'b0;
        end else begin
            rvalid_o <= read_fire;
            forward_q <= read_fire && forward;
            if (read_fire && forward) forward_data_q <= wdata_i;
        end
    end
    assign rdata_o = forward_q ? forward_data_q : physical_data;
`ifndef SYNTHESIS
    always @(posedge clk_i) begin
        if (read_fire && $unsigned(rd_addr_i)>=DEPTH) $fatal(1,"Bad read address");
        if (write_fire && $unsigned(wr_addr_i)>=DEPTH) $fatal(1,"Bad write address");
        if (BACKEND!=0 && physical_read && write_fire && same_address)
            $fatal(1,"Physical cross-port collision was not suppressed");
    end
`endif
    generate
        if (BACKEND==0) begin : g_inferred
            logic [WIDTH-1:0] ram [0:DEPTH-1];
            logic [WIDTH-1:0] read_q;
            always_ff @(posedge clk_i) begin
                if (write_fire) ram[wr_addr_i] <= wdata_i;
                if (physical_read) read_q <= ram[rd_addr_i];
            end
            assign physical_data = read_q;
        end else if (BACKEND==2) begin : g_serialized
            mem_1rw #(.WIDTH(WIDTH), .DEPTH(DEPTH), .GRANULE(WIDTH),
                .BACKEND(BACKEND), .TILE_WIDTH(TILE_WIDTH),
                .TILE_DEPTH(TILE_DEPTH)) u_single_port (
`ifdef USE_POWER_PINS
                .vdd_i(vdd_i), .vss_i(vss_i),
`endif
                .clk_i(clk_i), .rst_ni(rst_ni),
                .req_i(write_fire || physical_read), .write_i(write_fire),
                .addr_i(write_fire ? wr_addr_i : rd_addr_i),
                .wdata_i(wdata_i), .wmask_i(1'b1), .rvalid_o(),
                .rdata_o(physical_data)
            );
        end else begin : g_native_dual
            wire [PAD_WIDTH-1:0] padded_data={{(PAD_WIDTH-WIDTH){1'b0}},wdata_i};
            wire [BANK_BITS-1:0] rd_bank=BANK_BITS'(rd_addr_i/TILE_DEPTH);
            wire [BANK_BITS-1:0] wr_bank=BANK_BITS'(wr_addr_i/TILE_DEPTH);
            wire [ROW_BITS-1:0] rd_row=ROW_BITS'(rd_addr_i%TILE_DEPTH);
            wire [ROW_BITS-1:0] wr_row=ROW_BITS'(wr_addr_i%TILE_DEPTH);
            wire [PAD_WIDTH-1:0] bank_data [0:BANKS-1];
            logic [BANK_BITS-1:0] read_bank_q;
            always_ff @(posedge clk_i) begin
                if (!rst_ni) read_bank_q <= '0;
                else if (physical_read) read_bank_q <= rd_bank;
            end
            assign physical_data=bank_data[read_bank_q][WIDTH-1:0];
            for (genvar b=0;b<BANKS;b=b+1) begin : g_bank
                for (genvar c=0;c<COLS;c=c+1) begin : g_col
                    mem_macro_1r1w #(.BACKEND(BACKEND), .WIDTH(TILE_WIDTH),
                        .DEPTH(TILE_DEPTH)) u_tile (
`ifdef USE_POWER_PINS
                        .vdd_i(vdd_i), .vss_i(vss_i),
`endif
                        .clk_i(clk_i), .rd_en_i(physical_read && rd_bank==BANK_BITS'(b)),
                        .wr_en_i(write_fire && wr_bank==BANK_BITS'(b)),
                        .rd_addr_i(rd_row), .wr_addr_i(wr_row),
                        .wdata_i(padded_data[c*TILE_WIDTH +: TILE_WIDTH]),
                        .rdata_o(bank_data[b][c*TILE_WIDTH +: TILE_WIDTH])
                    );
                end
            end
        end
    endgenerate
endmodule
