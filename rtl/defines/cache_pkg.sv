package cache_pkg;

  import rv32_memory_pkg::*;

  // Initial D-cache geometry:
  //   2 ways * 64 sets * 32 bytes/line = 4096 data bytes.
  localparam int unsigned CACHE_NUM_WAYS      = 2;
  localparam int unsigned CACHE_BYTES_PER_WAY = 2048;
  localparam int unsigned CACHE_LINE_BYTES    = 32;

  localparam int unsigned WORD_LENGTH = 32;

  localparam int unsigned CACHE_LINE_BITS =
      CACHE_LINE_BYTES * 8;

  localparam int unsigned CACHE_NUM_SETS =
      CACHE_BYTES_PER_WAY / CACHE_LINE_BYTES;

  localparam int unsigned CACHE_TOTAL_DATA_BYTES =
      CACHE_NUM_WAYS * CACHE_BYTES_PER_WAY;

  localparam int unsigned CACHE_LINE_OFFSET_BIT_POS =
      $clog2(CACHE_LINE_BYTES);

  localparam int unsigned CACHE_SET_BITS =
      $clog2(CACHE_NUM_SETS);

  localparam int unsigned CACHE_TAG_BITS =
      PADDR_WIDTH - CACHE_SET_BITS - CACHE_LINE_OFFSET_BITS;

  // Initial SRAM organization.  This is deliberately independent of
  // CACHE_LINE_BITS.  A 32-byte line is stored as eight 32-bit SRAM rows.
  // Change this only after selecting the actual SRAM macro.
  localparam int unsigned CACHE_SRAM_WORD_BITS = 32;
  localparam int unsigned CACHE_SRAM_WORD_BYTES =
      CACHE_SRAM_WORD_BITS / 8;

  localparam int unsigned CACHE_SRAM_ROWS_PER_LINE =
      CACHE_LINE_BITS / CACHE_SRAM_WORD_BITS;

//one of eight 32-bit words in the line
  localparam int unsigned CACHE_SRAM_ROW_INDEX_BITS =
      $clog2(CACHE_SRAM_ROWS_PER_LINE);

//one of n byte lanes in that word
  localparam int unsigned CACHE_SRAM_BYTE_OFFSET_BITS =
      $clog2(CACHE_SRAM_WORD_BYTES);

  localparam int unsigned CACHE_CPU_WORD_BYTES =
      XLEN / 8;

  localparam int unsigned CACHE_WORDS_PER_LINE =
      CACHE_LINE_BYTES / CACHE_CPU_WORD_BYTES;

  localparam int unsigned CACHE_WORD_INDEX_BITS =
      $clog2(CACHE_WORDS_PER_LINE);

  localparam int unsigned CACHE_BYTE_LANE_BITS =
      $clog2(CACHE_CPU_WORD_BYTES);

  typedef logic [CACHE_TAG_BITS-1:0]         cache_tag_t;
  typedef logic [CACHE_SET_BITS-1:0]         cache_set_index_t;
  typedef logic [CACHE_LINE_OFFSET_BITS-1:0] cache_line_offset_t;
  typedef logic [CACHE_LINE_BITS-1:0]        cache_line_data_t;

  typedef logic [CACHE_WORD_INDEX_BITS-1:0]  cache_word_index_t;
  typedef logic [CACHE_BYTE_LANE_BITS-1:0]   cache_byte_lane_t;

  typedef logic [CACHE_SRAM_ROW_INDEX_BITS-1:0]
      cache_sram_row_index_t;

  typedef logic [CACHE_SRAM_WORD_BITS-1:0]
      cache_sram_word_t;

  typedef logic [CACHE_SRAM_WORD_BYTES-1:0]
      cache_sram_byte_enable_t;

  typedef logic [CACHE_NUM_WAYS-1:0]
      cache_way_onehot_t;

  // A packed cast from paddr_t to this type is valid because:
  // tag is the most-significant field and line_offset the least-significant.
  typedef struct packed {
    cache_tag_t         tag;
    cache_set_index_t   set;
    cache_line_offset_t line_offset;
  } cache_addr_fields_t;

  typedef struct packed {
    logic       dirty;
    logic       valid;
    cache_tag_t tag;
  } cache_meta_t;



  logic [7:0]  ByteM;
logic [15:0] HalfwordM;
logic [31:0] WordM;
logic [63:0] DblWordM;

endpackage
