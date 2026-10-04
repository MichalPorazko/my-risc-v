

// Initial SRAM organization.  This is deliberately independent of
  // CACHE_LINE_BITS.  A 32-byte line is stored as eight 32-bit SRAM rows.
  // Change this only after selecting the actual SRAM macro.
  localparam int unsigned CACHE_SRAM_WORD_BITS = 32;
  localparam int unsigned CACHE_SRAM_WORD_BYTES =
      CACHE_SRAM_WORD_BITS / 8;

  localparam int unsigned CACHE_SRAM_WORDS_PER_LINE =
      LINE_BITS_LENGTH / CACHE_SRAM_WORD_BITS;

localparam CACHE_SRAMLEN = 32'd128;
localparam           NUMSRAM = LINELEN/P.CACHE_SRAMLEN;
  localparam           SRAMLENINBYTES = P.CACHE_SRAMLEN/8;
  


//one of eight 32-bit words in the line CACHE_SRAM_ROW_INDEX_BITS
  localparam int unsigned CACHE_SRAM_WORD_INDEX_BITS =
      $clog2(CACHE_SRAM_WORDS_PER_LINE);

//one of n byte lanes in that word
  localparam int unsigned CACHE_SRAM_BYTE_INDEX_IN_WORD_BITS =
      $clog2(CACHE_SRAM_WORD_BYTES);



typedef logic [CACHE_SRAM_ROW_INDEX_BITS-1:0]
      cache_sram_row_index_t;

  typedef logic [CACHE_SRAM_WORD_BITS-1:0]
      cache_sram_word_t;

  typedef logic [CACHE_SRAM_WORD_BYTES-1:0]
      cache_sram_byte_enable_t;