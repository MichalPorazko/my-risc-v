// Native access semantics. This package contains no RISC-V instruction encodings.
// The initial integration profile reuses the project's RV32 / 34-bit PA widths.
package memory_access_pkg;
  import rv32_memory_pkg::*;

  typedef enum logic [1:0] {
    MEM_NORMAL_CACHED, MEM_NORMAL_UNCACHED, MEM_DEVICE, MEM_INVALID
  } memory_kind_t;

  // Effective attributes supplied by the SoC's region/property logic.
  // These are not inferred from the data value and are not AXI AxCACHE bits.
  typedef struct packed {
    memory_kind_t kind;
    logic readable;
    logic writable;
    logic executable;
    logic [2:0] size_supported;  // [0]: byte, [1]: halfword, [2]: word
    logic speculative_read_ok;
  } memory_attributes_t;

  typedef enum logic [1:0] {MEM_LOAD, MEM_STORE, MEM_FETCH} memory_operation_t;

  typedef struct packed {
    memory_operation_t operation;
    paddr_t paddr;             // ORIGINAL physical byte address, not rounded down
    mem_size_t size;
    xlen_data_t wdata;         // Store data already positioned in its byte lanes
    logic [3:0] wstrb;         // Exactly the lanes selected by paddr and size
    memory_attributes_t attributes;
    logic privileged;
    logic nonsecure;          // AXI security integration choice, not RISC-V privilege
  } memory_access_t;

  typedef enum logic [1:0] {
    MEM_OK, MEM_MISALIGNED, MEM_ACCESS_FAULT, MEM_BUS_ERROR
  } memory_status_t;
  typedef enum logic [1:0] {
    COMPLETE_LOCAL_CACHE, COMPLETE_EXTERNAL_ACCESS, COMPLETE_REJECTED
  } memory_completion_source_t;
  typedef struct packed {
    xlen_data_t rdata;         // Lane-positioned raw data; LSU extracts/sign-extends
    memory_status_t status;
    memory_completion_source_t source;
  } memory_response_t;

  typedef enum logic [1:0] {ROUTE_CACHE, ROUTE_BYPASS, ROUTE_REJECT} memory_route_t;
  typedef struct packed {
    memory_route_t route;
    memory_status_t status;
    logic requires_safe_issue;
  } memory_access_decision_t;

  // Independent pulses, NOT consecutive states of one universal machine.
  typedef struct packed {
    logic request_accepted;
    logic bus_transaction_completed;
    logic response_accepted;
  } memory_events_t;

  typedef enum logic [1:0] {
    TRANSFER_UNCACHED, TRANSFER_REFILL, TRANSFER_WRITEBACK
  } memory_transfer_purpose_t;
  typedef struct packed {
    paddr_t address;
    logic [8:0] beats;         // Actual count, not AXI's beats-minus-one
    mem_size_t beat_size;
  } memory_transfer_shape_t;

  // Architectural ordering request. This is NOT a cache-clean command.
  typedef struct packed {
    logic device_input;
    logic device_output;
    logic memory_read;
    logic memory_write;
  } fence_access_set_t;
  typedef struct packed {
    fence_access_set_t predecessor;
    fence_access_set_t successor;
  } fence_request_t;

  typedef enum logic [1:0] {CACHE_CLEAN, CACHE_INVALIDATE, CACHE_CLEAN_INVALIDATE}
    cache_maintenance_operation_t;
  typedef struct packed {
    cache_maintenance_operation_t operation;
    paddr_t line_address;
  } cache_maintenance_request_t;
  typedef struct packed {
    paddr_t line_address;
    logic [1:0] bus_response;
  } writeback_fault_t;

  typedef struct packed {
    effective_addr_t pc;
    xlen_data_t instruction;
    logic fetch_error;
  } instruction_queue_entry_t;

  function automatic logic [3:0] access_byte_mask(mem_size_t size, logic [1:0] lane);
    case (size)
      MEM_SIZE_BYTE: return 4'b0001 << lane;
      MEM_SIZE_HALF: return 4'b0011 << lane;
      MEM_SIZE_WORD: return 4'b1111;
      default:       return 4'b0000;
    endcase
  endfunction

  function automatic memory_access_decision_t classify_access(memory_access_t req);
    memory_access_decision_t result;
    logic size_ok, alignment_ok, operation_ok;
    result = '0;
    result.route = ROUTE_REJECT;
    result.status = MEM_ACCESS_FAULT;
    result.requires_safe_issue = (req.operation == MEM_STORE) ||
      (req.attributes.kind == MEM_DEVICE) || !req.attributes.speculative_read_ok;
    size_ok = 1'b0;
    alignment_ok = 1'b0;
    case (req.size)
      MEM_SIZE_BYTE: begin
        size_ok = req.attributes.size_supported[0]; alignment_ok = 1'b1;
      end
      MEM_SIZE_HALF: begin
        size_ok = req.attributes.size_supported[1]; alignment_ok = !req.paddr[0];
      end
      MEM_SIZE_WORD: begin
        size_ok = req.attributes.size_supported[2]; alignment_ok = (req.paddr[1:0] == 0);
      end
      default: ;
    endcase
    operation_ok = 1'b0;
    case (req.operation)
      MEM_LOAD:  operation_ok = req.attributes.readable;
      MEM_STORE: operation_ok = req.attributes.writable &&
        (req.wstrb == access_byte_mask(req.size, req.paddr[1:0]));
      MEM_FETCH: operation_ok = req.attributes.executable &&
        (req.attributes.kind != MEM_DEVICE) && (req.size == MEM_SIZE_WORD);
      default: ;
    endcase
    if (size_ok && operation_ok && req.attributes.kind != MEM_INVALID) begin
      if (!alignment_ok) result.status = MEM_MISALIGNED;
      else begin
        result.status = MEM_OK;
        result.route = (req.attributes.kind == MEM_NORMAL_CACHED) ? ROUTE_CACHE : ROUTE_BYPASS;
      end
    end
    return result;
  endfunction
endpackage
