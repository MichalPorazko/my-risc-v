// Small transaction metadata types; no RISC-V opcodes cross this boundary.
package axi_adapter_pkg;
  import rv32_memory_pkg::*;
  localparam int unsigned READ_SLOTS = 2;
  typedef logic [1:0] axi_id_t;  // Reserve the full 2-bit interface width.
  typedef logic [2:0] beat_index_t; // Up to eight beats (32-byte cache line).
  typedef logic [3:0] request_token_t;
  typedef enum logic [1:0] {
    OWNER_IFETCH, OWNER_DATA, OWNER_PAGE_WALK, OWNER_DMA
  } request_owner_t;

  typedef struct packed {
    paddr_t address;
    request_owner_t owner;
    request_token_t token;
    beat_index_t last_beat; // Number of beats minus one, not a byte count.
  } read_metadata_t;

  typedef struct packed {
    logic valid;
    logic issued;
    read_metadata_t metadata;
    beat_index_t beat;
    logic error_seen;
  } read_slot_t;
endpackage
