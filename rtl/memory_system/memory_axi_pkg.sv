// Standalone AXI4 signal records for the initial 34-bit-address / 32-bit-data profile.
// No ATOP, exclusives, or coherent ACE extensions. USER is one bit and tied to zero.
package memory_axi_pkg;
  import rv32_memory_pkg::*;
  import memory_access_pkg::*;
  typedef struct packed {
    logic [3:0] id;
    paddr_t addr;
    logic [7:0] len;
    logic [2:0] size;
    logic [1:0] burst;
    logic lock;
    logic [3:0] cache;
    logic [2:0] prot;
    logic [3:0] qos;
    logic [3:0] region;
    logic user;
  } axi4_address_t;
  typedef struct packed {
    xlen_data_t data;
    logic [3:0] strb;
    logic last;
    logic user;
  } axi4_write_data_t;
  typedef struct packed {
    logic [3:0] id;
    logic [1:0] resp;
    logic user;
  } axi4_write_response_t;
  typedef struct packed {
    logic [3:0] id;
    xlen_data_t data;
    logic [1:0] resp;
    logic last;
    logic user;
  } axi4_read_data_t;
  typedef struct packed {
    axi4_address_t aw;
    logic aw_valid;
    axi4_write_data_t w;
    logic w_valid;
    logic b_ready;
    axi4_address_t ar;
    logic ar_valid;
    logic r_ready;
  } axi4_request_t;
  typedef struct packed {
    logic aw_ready;
    logic w_ready;
    axi4_write_response_t b;
    logic b_valid;
    logic ar_ready;
    axi4_read_data_t r;
    logic r_valid;
  } axi4_response_t;

  // Explicit initial mapping. This describes OUTGOING transactions, not whether
  // the local L1 has a hit. AXI4 bit 1 is Modifiable, not a local-cache enable.
  function automatic logic [3:0] encode_axcache(memory_kind_t kind);
    case (kind)
      MEM_DEVICE:          return 4'b0000; // Device Non-bufferable
      MEM_NORMAL_UNCACHED: return 4'b0010; // Normal Non-cacheable Non-bufferable
      MEM_NORMAL_CACHED:   return 4'b1111; // WB Read and Write Allocate
      default:             return 4'b0000; // Invalid accesses must never issue
    endcase
  endfunction
endpackage
