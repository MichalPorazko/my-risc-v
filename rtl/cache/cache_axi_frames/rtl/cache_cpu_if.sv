// Native CPU-to-memory transaction port, NOT AXI.
// Illustrative ordinary, naturally aligned accesses. No IDs or cancellation.
// PA_W is independent of the CPU's XLEN.
interface cache_cpu_if #(
    parameter int unsigned PA_W   = 32
) ();
    logic                       req_valid;
    logic                       req_ready;
    cache_addr_fields_t         req_addr;    // Physical BYTE address; retain low address bits.

    input  cache_addr_fields_t address_stage_addr_i,

  // D-stage storage is inside this module. This is an address-only demo;
  // a real cache must retain operation, write data, mask and other metadata.
  output logic data_stage_valid_o,
  output cache_addr_fields_t data_stage_addr_o,

    logic                       req_write;
    logic [2:0]                 req_size;        // log2(bytes accessed): 0=byte, 1=halfword, 2=word.
    logic [WORD_LENGTH-1:0]     req_wdata; // Byte-lane positioned, not an ISA operand.
    logic [WORD_LENGTH/8-1:0]   req_bytemask;
    logic                       req_cacheable;         // Native routing attribute; NOT AXI AxCACHE.
    logic                       FlushCache;        // Flush all dirty lines back to memory
    logic                       InvalidateCache;   // Clear all valid bits
    logic                       Stall;             // Stall the cache, preventing new accesses. In-flight access finished but does not return to READY
    logic                       FlushStage;        // Pipeline flush of second stage (prevent writes and bus operations)
    logic                       InvalidateFlushStage; // Pipeline flush of second stage (prevent writes and bus operations)

    logic                       rsp_valid;
    logic                       rsp_ready;
    logic [WORD_LENGTH-1:0]     rsp_rdata; // Raw lane-positioned data; LSU formats a load.
    logic                       rsp_error;
    logic                       CacheStall;

    modport requester (
        output req_valid, req_addr, req_write, req_size, req_wdata,
               req_wstrb, req_cacheable, rsp_ready,
        input  req_ready, rsp_valid, rsp_rdata, rsp_error
    );
    modport responder (
        input  req_valid, req_addr, req_write, req_size, req_wdata,
               req_wstrb, req_cacheable, rsp_ready,
        output req_ready, rsp_valid, rsp_rdata, rsp_error
    );
    modport monitor (
        input req_valid, req_ready, req_addr, req_write, req_size,
              req_wdata, req_wstrb, req_cacheable,
              rsp_valid, rsp_ready, rsp_rdata, rsp_error
    );
endinterface
