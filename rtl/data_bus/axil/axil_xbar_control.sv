// Arbitration/decoding foundation ONLY. This is not an AXI-Lite data path.
// The eventual read/write controllers supply buffered address candidates and
// final-response completion pulses. No AXI READY, payload, or response is
// generated here; see README.md for the remaining controller contracts.
module axil_xbar_control #(
    parameter int unsigned ADDR_WIDTH = 32,
    parameter int unsigned NUM_SOURCES = 2,
    parameter int unsigned NUM_TARGETS = 2,
    parameter logic [NUM_TARGETS-1:0][ADDR_WIDTH-1:0] BASE_ADDR = '0,
    parameter logic [NUM_TARGETS-1:0][ADDR_WIDTH-1:0] ADDR_MASK = '1,
    parameter int unsigned SOURCE_INDEX_WIDTH = (NUM_SOURCES > 1) ? $clog2(NUM_SOURCES) : 1
) (
    input  logic clk_i,
    input  logic rst_i,
    input  logic [NUM_SOURCES-1:0] read_candidate_i,
    input  logic [NUM_SOURCES-1:0][ADDR_WIDTH-1:0] read_addr_i,
    input  logic [NUM_SOURCES-1:0] write_candidate_i,
    input  logic [NUM_SOURCES-1:0][ADDR_WIDTH-1:0] write_addr_i,
    input  logic [NUM_TARGETS-1:0] read_complete_i,
    input  logic [NUM_TARGETS-1:0] write_complete_i,
    output logic [NUM_SOURCES-1:0][NUM_TARGETS-1:0] read_grant_o,
    output logic [NUM_SOURCES-1:0][NUM_TARGETS-1:0] write_grant_o,
    output logic [NUM_SOURCES-1:0] read_source_owned_o,
    output logic [NUM_SOURCES-1:0] write_source_owned_o,
    output logic [NUM_TARGETS-1:0] read_target_owned_o,
    output logic [NUM_TARGETS-1:0] write_target_owned_o,
    output logic [NUM_TARGETS-1:0][SOURCE_INDEX_WIDTH-1:0] read_owner_o,
    output logic [NUM_TARGETS-1:0][SOURCE_INDEX_WIDTH-1:0] write_owner_o,
    output logic [NUM_SOURCES-1:0] read_miss_o,
    output logic [NUM_SOURCES-1:0] write_miss_o,
    output logic [NUM_SOURCES-1:0] read_overlap_o,
    output logic [NUM_SOURCES-1:0] write_overlap_o
);
    logic [NUM_SOURCES-1:0][NUM_TARGETS-1:0] read_requests, write_requests;

    for (genvar src = 0; src < NUM_SOURCES; src++) begin : gen_decode
        axil_addr_decode #(
            .ADDR_WIDTH(ADDR_WIDTH), .NUM_TARGETS(NUM_TARGETS),
            .BASE_ADDR(BASE_ADDR), .ADDR_MASK(ADDR_MASK)
        ) u_read_decode (
            .addr_i(read_addr_i[src]),
            .valid_i(read_candidate_i[src] && !read_source_owned_o[src]),
            .match_o(), .select_o(read_requests[src]), .hit_o(),
            .miss_o(read_miss_o[src]), .overlap_o(read_overlap_o[src]),
            .select_index_o()
        );
        axil_addr_decode #(
            .ADDR_WIDTH(ADDR_WIDTH), .NUM_TARGETS(NUM_TARGETS),
            .BASE_ADDR(BASE_ADDR), .ADDR_MASK(ADDR_MASK)
        ) u_write_decode (
            .addr_i(write_addr_i[src]),
            .valid_i(write_candidate_i[src] && !write_source_owned_o[src]),
            .match_o(), .select_o(write_requests[src]), .hit_o(),
            .miss_o(write_miss_o[src]), .overlap_o(write_overlap_o[src]),
            .select_index_o()
        );
    end

    axil_arbiter_bank #(
        .NUM_SOURCES(NUM_SOURCES), .NUM_TARGETS(NUM_TARGETS),
        .SOURCE_INDEX_WIDTH(SOURCE_INDEX_WIDTH)
    ) u_read_arbitration (
        .clk_i(clk_i), .rst_i(rst_i), .request_i(read_requests),
        .release_i(read_complete_i), .grant_o(read_grant_o),
        .source_owned_o(read_source_owned_o),
        .target_owned_o(read_target_owned_o), .target_owner_o(read_owner_o)
    );
    axil_arbiter_bank #(
        .NUM_SOURCES(NUM_SOURCES), .NUM_TARGETS(NUM_TARGETS),
        .SOURCE_INDEX_WIDTH(SOURCE_INDEX_WIDTH)
    ) u_write_arbitration (
        .clk_i(clk_i), .rst_i(rst_i), .request_i(write_requests),
        .release_i(write_complete_i), .grant_o(write_grant_o),
        .source_owned_o(write_source_owned_o),
        .target_owned_o(write_target_owned_o), .target_owner_o(write_owner_o)
    );

    // A decode miss/overlap never grants a real target. The future source
    // controller must consume that request and produce an ordered DECERR.
    // For writes it must also consume the matching W before asserting BVALID.
endmodule
