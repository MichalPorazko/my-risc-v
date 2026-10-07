// Integration seam: native cache path remains exposed; uncached path is working.
// The future cached AXI engine joins uncached_axi_o at an AXI mux, NOT by wiring
// independent manager outputs together. No cache array/controller is invented here.
module memsys_frontend (
  input logic clk_i, rst_ni,
  input logic req_valid_i,
  output logic req_ready_o,
  input memory_access_pkg::memory_access_t req_i,
  input logic safe_to_issue_i,
  output logic rsp_valid_o,
  input logic rsp_ready_i,
  output memory_access_pkg::memory_response_t rsp_o,
  output logic cached_valid_o,
  input logic cached_ready_i,
  output memory_access_pkg::memory_access_t cached_req_o,
  input logic cached_rsp_valid_i,
  output logic cached_rsp_ready_o,
  input memory_access_pkg::memory_response_t cached_rsp_i,
  output memory_axi_pkg::axi4_request_t uncached_axi_o,
  input memory_axi_pkg::axi4_response_t uncached_axi_i,
  output memory_access_pkg::memory_events_t uncached_events_o
);
  import memory_access_pkg::*;
  logic bypass_valid, bypass_ready, bypass_rsp_valid, bypass_rsp_ready;
  memory_access_t bypass_req;
  memory_response_t bypass_rsp;
  memsys_request_router u_router (
    .clk_i, .rst_ni, .req_valid_i, .req_ready_o, .req_i, .safe_to_issue_i,
    .rsp_valid_o, .rsp_ready_i, .rsp_o,
    .cached_valid_o, .cached_ready_i, .cached_req_o,
    .cached_rsp_valid_i, .cached_rsp_ready_o, .cached_rsp_i,
    .bypass_valid_o(bypass_valid), .bypass_ready_i(bypass_ready), .bypass_req_o(bypass_req),
    .bypass_rsp_valid_i(bypass_rsp_valid), .bypass_rsp_ready_o(bypass_rsp_ready), .bypass_rsp_i(bypass_rsp)
  );
  memsys_uncached_axi u_uncached (
    .clk_i, .rst_ni, .req_valid_i(bypass_valid), .req_ready_o(bypass_ready), .req_i(bypass_req),
    .rsp_valid_o(bypass_rsp_valid), .rsp_ready_i(bypass_rsp_ready), .rsp_o(bypass_rsp),
    .axi_o(uncached_axi_o), .axi4_i(uncached_axi_i), .events_o(uncached_events_o)
  );
endmodule
