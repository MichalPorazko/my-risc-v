// Number of admitted transactions that have not yet completed.
// inc_i and dec_i are ALREADY ACCEPTED events at the same accounting boundary,
// not VALID signals and not speculative requests. For example, count accepted
// read addresses here and subtract their completed R responses at that boundary.
//
// The caller must gate admission using can_accept_o. This counter deliberately
// does not saturate or discard inc_i: hiding an accepted transfer would corrupt
// the transaction count. Illegal events are reported by simulation assertions.
module axil_pending_counter #(
    parameter int unsigned MAX_PENDING = 1,
    parameter int unsigned COUNT_WIDTH =
        (MAX_PENDING > 1) ? $clog2(MAX_PENDING + 1) : 1
) (
    input  logic                   clk_i,
    input  logic                   rst_i,  // Synchronous, active high.
    input  logic                   inc_i,
    input  logic                   dec_i,
    output logic [COUNT_WIDTH-1:0] count_o,
    output logic                   full_o,
    output logic                   empty_o,
    output logic                   can_accept_o
);
    assign full_o       = (count_o == COUNT_WIDTH'(MAX_PENDING));
    assign empty_o      = (count_o == '0);
    // Conservative admission: no combinational path from response completion
    // back into admission. A full counter opens again on the following cycle.
    assign can_accept_o = !full_o;

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            count_o <= '0;
        end else begin
`ifndef SYNTHESIS
            // There is no empty-cycle bypass: every completion must refer to
            // an admission from an earlier cycle, even when inc_i is also high.
            assert (!(dec_i && empty_o))
                else $fatal(1, "axil_pending_counter: completion at empty");
            assert (!(inc_i && full_o && !dec_i))
                else $fatal(1, "axil_pending_counter: admission at full");
`endif
            case ({inc_i, dec_i})
                2'b10: count_o <= count_o + COUNT_WIDTH'(1);
                2'b01: count_o <= count_o - COUNT_WIDTH'(1);
                default: count_o <= count_o;
            endcase
        end
    end

    // Simultaneous inc_i/dec_i keeps the count unchanged, including at full.
    // That capability does not change the conservative can_accept_o contract:
    // callers following it will not admit a replacement on a full cycle.
`ifndef SYNTHESIS
    initial begin
        if (MAX_PENDING < 1 || COUNT_WIDTH < 1 ||
            COUNT_WIDTH < $clog2(MAX_PENDING + 1))
            $fatal(1, "axil_pending_counter: invalid capacity or counter width");
    end
`endif
endmodule
