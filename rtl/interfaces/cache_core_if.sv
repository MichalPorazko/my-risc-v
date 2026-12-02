// Native CPU-to-memory transaction port, NOT AXI.
// Illustrative ordinary, naturally aligned accesses. No IDs or cancellation.
// PA_W is independent of the CPU's XLEN.
interface cache_core_if #(
    parameter int unsigned PA_W   = 32,
    parameter int unsigned DATA_W = 32
) ();
    
    
    
    logic [PHYSICAL_ADDRESS_LENGTH-1:0]         req_addr;    // Physical BYTE address; retain low address bits.
    logic [OFFSETLEN+SETLEN-1:0]                NextSet,      // Set and offset bits of the virtual address
    logic                                       req_write;
    logic [2:0]             req_size;        // log2(bytes accessed): 0=byte, 1=halfword, 2=word.
    logic [DATA_W-1:0]      req_wdata; // Byte-lane positioned, not an ISA operand.
    logic [DATA_W/8-1:0]    req_byte_mask;
    logic                   req_pipeline_flush,        // Flush all dirty lines back to memory
    logic                   InvalidateCache,   // Clear all valid bits


    logic                   rsp_CacheBusOperation,    // Cache has started bus operation that shouldn't be interrupted
    logic                   rsp_CacheStall,        // Cache stalls pipeline during multicycle operation
    logic                    rsp_CacheMiss,         // Cache miss
    logic                    rsp_CacheHitAccess       // Cache access
    logic                   rsp_valid;
    logic                   rsp_ready;
    logic [DATA_W-1:0]      rsp_data; // Raw lane-positioned data; LSU formats a load.
    logic                   rsp_error;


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
