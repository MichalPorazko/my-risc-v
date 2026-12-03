// One shared resource, NUM_SOURCES contenders. The caller defines its lifetime.
// This is a wrapper around an existing round-robin implementation, not a new
// arbitration algorithm. See vendor/verilog_axi/README.md for provenance.
module axil_target_arbiter #(
    parameter int unsigned NUM_SOURCES = 2,
    parameter int unsigned INDEX_WIDTH = (NUM_SOURCES > 1) ? $clog2(NUM_SOURCES) : 1
) (
    input  logic                         clk_i,
    input  logic                         rst_i,
    input  logic [NUM_SOURCES-1:0]       request_i,
    input  logic                         release_i,
    output logic [NUM_SOURCES-1:0]       grant_o,
    output logic                         grant_valid_o,
    output logic [INDEX_WIDTH-1:0]       owner_o
);
    // The upstream Verilog primitive uses $clog2(PORTS) directly. Pad the
    // one-source case to two ports so every encoded index has a legal width.
    localparam int unsigned BACKEND_PORTS = (NUM_SOURCES > 1) ? NUM_SOURCES : 2;
    localparam int unsigned BACKEND_INDEX_WIDTH = $clog2(BACKEND_PORTS);

    logic [BACKEND_PORTS-1:0] requests, acknowledgements, grants;
    logic [BACKEND_INDEX_WIDTH-1:0] owner;

    for (genvar src = 0; src < BACKEND_PORTS; src++) begin : gen_requests
        if (src < NUM_SOURCES) begin : gen_real_source
            // Do not reselect the old transaction on its release edge. A
            // continuing/new request may compete again on a later cycle.
            assign requests[src] = request_i[src] && !grants[src];
        end else begin : gen_padding
            assign requests[src] = 1'b0;
        end
    end
    assign acknowledgements = grants & {BACKEND_PORTS{release_i}};
    assign grant_o = grants[NUM_SOURCES-1:0];
    assign owner_o = INDEX_WIDTH'(owner);

    arbiter #(
        .PORTS(BACKEND_PORTS),
        .ARB_TYPE_ROUND_ROBIN(1),
        .ARB_BLOCK(1),
        .ARB_BLOCK_ACK(1),
        .ARB_LSB_HIGH_PRIORITY(1)
    ) u_round_robin (
        .clk(clk_i),
        .rst(rst_i),
        .request(requests),
        .acknowledge(acknowledgements),
        .grant(grants),
        .grant_valid(grant_valid_o),
        .grant_encoded(owner)
    );

    // A grant is registered and held even after request_i goes low. Only
    // release_i ends it. A stalled visible AXI transfer must keep its payload
    // stable in the caller; this module remembers ownership, not that payload.
    // For this project's first control stage release_i means final response
    // acceptance. A pipelined address-only use would instead release on AW/AR
    // acceptance AND would need separate W/response routing storage.
    // synthesis translate_off
    initial begin
        assert (NUM_SOURCES > 0) else $fatal(1, "NUM_SOURCES must be positive");
        assert (INDEX_WIDTH >= ((NUM_SOURCES > 1) ? $clog2(NUM_SOURCES) : 1))
            else $fatal(1, "INDEX_WIDTH cannot encode every source");
    end
    always_ff @(posedge clk_i) begin
        if (!rst_i) begin
            assert ($onehot0(grant_o)) else $fatal(1, "Grant must be one-hot or zero");
            assert (grant_valid_o == (|grant_o)) else $fatal(1, "Grant validity mismatch");
            assert (!release_i || grant_valid_o) else $fatal(1, "Release without an owner");
        end
    end
    // synthesis translate_on
endmodule
