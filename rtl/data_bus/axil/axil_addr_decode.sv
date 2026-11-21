// Combinational address selection, independent of arbitration and AXI timing.
// A mask bit of 1 must match BASE_ADDR; a mask bit of 0 is ignored.
// Example: BASE_ADDR=32'h1000_0000, ADDR_MASK=32'hffff_f000 selects 4 KiB.
// Supply an explicit map: the default all-zero bases are not a useful
// multi-target map. Packed element [0] is the least-significant array element.
module axil_addr_decode #(
    parameter int unsigned ADDR_WIDTH = 32,
    parameter int unsigned NUM_TARGETS = 2,
    parameter logic [NUM_TARGETS-1:0][ADDR_WIDTH-1:0] BASE_ADDR = '0,
    parameter logic [NUM_TARGETS-1:0][ADDR_WIDTH-1:0] ADDR_MASK = '1
) (
    input  logic                  valid_i,
    input  logic [ADDR_WIDTH-1:0] addr_i,

    // Raw, valid-gated address matches; may contain multiple ones.
    output logic [NUM_TARGETS-1:0] match_o,
    // Safe one-hot selection; zero on either a miss or overlapping matches.
    output logic [NUM_TARGETS-1:0] select_o,
    output logic                  hit_o,
    output logic                  miss_o,
    output logic                  overlap_o,
    // Meaningful only when hit_o is asserted.
    output logic [((NUM_TARGETS > 1) ? $clog2(NUM_TARGETS) : 1)-1:0]
                                  select_index_o
);
    localparam int unsigned INDEX_WIDTH =
        (NUM_TARGETS > 1) ? $clog2(NUM_TARGETS) : 1;

    logic any_match;

    always_comb begin
        match_o        = '0;
        select_o       = '0;
        select_index_o = '0;
        any_match      = 1'b0;
        overlap_o      = 1'b0;

        for (int unsigned target = 0; target < NUM_TARGETS; target++) begin
            match_o[target] = valid_i &&
                (((addr_i ^ BASE_ADDR[target]) & ADDR_MASK[target]) == '0);
            if (match_o[target]) begin
                overlap_o      = overlap_o || any_match;
                any_match      = 1'b1;
                select_index_o = INDEX_WIDTH'(target);
            end
        end

        hit_o  = any_match && !overlap_o;
        miss_o = valid_i && !any_match;

        if (hit_o)
            select_o = match_o;
        else
            select_index_o = '0;
    end

    // This module reports errors; a crossbar must turn a miss into an ordered
    // DECERR response. It must also reject an overlapping configuration rather
    // than issue the same transaction to multiple targets. Neither error is an
    // AXI handshake, and this decoder does not itself generate any response.
`ifndef SYNTHESIS
    initial begin
        if (ADDR_WIDTH < 1 || NUM_TARGETS < 1)
            $fatal(1, "axil_addr_decode: widths and target count must be positive");
    end
`endif
endmodule
