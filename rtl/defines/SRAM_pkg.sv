

// Initial SRAM organization.  This is deliberately independent of
  // CACHE_LINE_BITS.  A 32-byte line is stored as eight 32-bit SRAM rows.
  // Change this only after selecting the actual SRAM macro.
    localparam int unsigned SRAM_WORD_BITS = 32;
    localparam int unsigned SRAM_WORD_BYTES =
        SRAM_WORD_BITS / 8;

    localparam int unsigned SRAM_LINE_LENGTH = 128;

    localparam int unsigned SRAM_WORDS_PER_LINE =
        SRAM_LINE_LENGTH / SRAM_WORD_BITS;

    localparam int unsigned SRAM_DEPTH = 256;    

    localparam int unsigned CACHE_SRAM_ROW_INDEX_BITS = 
        $clog2(SRAM_DEPTH);   

    //one of 32-bit words in the sram line 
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