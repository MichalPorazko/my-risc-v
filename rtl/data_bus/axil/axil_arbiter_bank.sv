// One traffic direction: request rows select targets; each target arbitrates
// its column. Each source and each target has at most one owned route.
module axil_arbiter_bank #(
    parameter int unsigned NUM_SOURCES = 2,
    parameter int unsigned NUM_TARGETS = 2,
    parameter int unsigned SOURCE_INDEX_WIDTH = (NUM_SOURCES > 1) ? $clog2(NUM_SOURCES) : 1
) (
    input  logic clk_i,
    input  logic rst_i,
    input  logic [NUM_SOURCES-1:0][NUM_TARGETS-1:0] request_i,
    input  logic [NUM_TARGETS-1:0] release_i,
    output logic [NUM_SOURCES-1:0][NUM_TARGETS-1:0] grant_o,
    output logic [NUM_SOURCES-1:0] source_owned_o,
    output logic [NUM_TARGETS-1:0] target_owned_o,
    output logic [NUM_TARGETS-1:0][SOURCE_INDEX_WIDTH-1:0] target_owner_o
);
    for (genvar src = 0; src < NUM_SOURCES; src++) begin : gen_sources
        assign source_owned_o[src] = |grant_o[src];
        // A decoder must never request two targets for the same source.
        // synthesis translate_off
        always_ff @(posedge clk_i) begin
            if (!rst_i) begin
                assert ($onehot0(request_i[src])) else $fatal(1, "Overlapping request row");
                assert ($onehot0(grant_o[src])) else $fatal(1, "Source owns two targets");
            end
        end
        // synthesis translate_on
    end

    for (genvar dst = 0; dst < NUM_TARGETS; dst++) begin : gen_targets
        logic [NUM_SOURCES-1:0] requests;
        logic [NUM_SOURCES-1:0] grants;

        for (genvar src = 0; src < NUM_SOURCES; src++) begin : gen_column
            // Matrix transpose is wiring, not another arbiter. Busy sources
            // cannot acquire a second target before their old route retires.
            assign requests[src] = request_i[src][dst] && !source_owned_o[src];
            assign grant_o[src][dst] = grants[src];
        end

        axil_target_arbiter #(
            .NUM_SOURCES(NUM_SOURCES),
            .INDEX_WIDTH(SOURCE_INDEX_WIDTH)
        ) u_target (
            .clk_i(clk_i),
            .rst_i(rst_i),
            .request_i(requests),
            .release_i(release_i[dst]),
            .grant_o(grants),
            .grant_valid_o(target_owned_o[dst]),
            .owner_o(target_owner_o[dst])
        );
    end

    // Both the existing grant and source_owned_o come from registered
    // arbitration state. A just-released source competes again next cycle;
    // this intentional bubble keeps the first version's admission rules clear.
    // synthesis translate_off
    initial begin
        assert (NUM_SOURCES > 0 && NUM_TARGETS > 0)
            else $fatal(1, "Crossbar dimensions must be positive");
    end
    // synthesis translate_on
endmodule
