package rv32_memory_pkg;

  // RV32 architectural widths.
  localparam int unsigned XLEN = 32;

  // Sv32 can produce a 34-bit physical address.  A no-MMU implementation
  // can zero-extend its 32-bit effective address into this type.
  localparam int unsigned PADDR_WIDTH = 34;

  typedef logic [XLEN-1:0]        xlen_data_t;
  typedef logic [XLEN-1:0]        effective_addr_t;
  typedef logic [PADDR_WIDTH-1:0] paddr_t;

  typedef enum logic [1:0] {
    MEM_SIZE_BYTE = 2'b00,
    MEM_SIZE_HALF = 2'b01,
    MEM_SIZE_WORD = 2'b10
  } mem_size_t;

  // Semantic request produced by the core/decoder.
  // effective_addr is rs1 + the sign-extended load/store immediate.
  typedef struct packed {
    logic            is_load;
    logic            is_store;
    mem_size_t       size;
    logic            load_unsigned;
    effective_addr_t effective_addr;
    xlen_data_t      store_data;
  } lsu_request_t;

  // One aligned 32-bit physical memory operation.
  // The LSU alignment/split controller converts one architectural
  // request into one or two of these beats.
  typedef struct packed {
    paddr_t      paddr;
    logic        write;
    xlen_data_t  wdata;
    logic [3:0]  wstrb;
  } memory_beat_request_t;

  typedef struct packed {
    xlen_data_t rdata;
    logic       error;
  } memory_beat_response_t;

  typedef struct packed {
    xlen_data_t load_data;
    logic       error;
    logic       misaligned;
    logic       crossed_word;
  } lsu_response_t;

endpackage
