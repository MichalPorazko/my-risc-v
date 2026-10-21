package cache_pkg;
    // Architectural geometry. Physical SRAM macro mapping is a separate choice.
    localparam int unsigned NUMBER_OF_WAYS      = 4;
    localparam int unsigned NUMBER_OF_SETS      = 64;
    localparam int unsigned WORD_LENGTH         = 32; // bits
    localparam int unsigned WORD_BYTES          = WORD_LENGTH / 8;
    localparam int unsigned LINE_BYTE_LENGTH    = 32; // bytes, one source of truth
    localparam int unsigned LINE_BITS_LENGTH    = LINE_BYTE_LENGTH * 8;
    localparam int unsigned WORDS_PER_LINE      = LINE_BYTE_LENGTH / WORD_BYTES;
    localparam int unsigned WAY_SIZE            = NUMBER_OF_SETS * LINE_BYTE_LENGTH;
    localparam int unsigned CACHE_SIZE          = NUMBER_OF_WAYS * WAY_SIZE;
    localparam int unsigned PHYSICAL_ADDRESS_LENGTH = mmu_pkg::PHYSICAL_ADDRESS_WIDTH;
    localparam int unsigned SET_LENGTH          = $clog2(NUMBER_OF_SETS);
    localparam int unsigned WAY_INDEX_LENGTH    = $clog2(NUMBER_OF_WAYS);
    localparam int unsigned BYTE_OFFSET_LENGTH  = $clog2(WORD_BYTES);
    localparam int unsigned WORD_OFFSET_LENGTH  = $clog2(WORDS_PER_LINE);
    localparam int unsigned OFFSET_LENGTH       = $clog2(LINE_BYTE_LENGTH);
    localparam int unsigned TAG_LENGTH          = PHYSICAL_ADDRESS_LENGTH - SET_LENGTH - OFFSET_LENGTH;
    localparam int unsigned EARLY_ADDRESS_LENGTH = SET_LENGTH + OFFSET_LENGTH;
    localparam int unsigned PLRU_STATE_BITS     = NUMBER_OF_WAYS - 1;

    typedef logic [TAG_LENGTH-1:0]         cache_tag_t;
    typedef logic [SET_LENGTH-1:0]         cache_set_index_t;
    typedef logic [WAY_INDEX_LENGTH-1:0]   cache_way_index_t;
    typedef logic [NUMBER_OF_WAYS-1:0]     cache_way_mask_t;
    typedef cache_way_mask_t               cache_way_onehot_t; // producer must enforce one-hot
    typedef logic [WORD_OFFSET_LENGTH-1:0] cache_word_offset_t;
    typedef logic [BYTE_OFFSET_LENGTH-1:0] cache_byte_offset_t;
    typedef logic [WORD_LENGTH-1:0]        cache_word_t;
    typedef logic [LINE_BITS_LENGTH-1:0]   cache_line_data_t;
    typedef logic [LINE_BYTE_LENGTH-1:0]   cache_line_byte_mask_t;
    typedef logic [PLRU_STATE_BITS-1:0]    cache_plru_state_t;

    typedef struct packed {
        cache_word_offset_t word_offset;
        cache_byte_offset_t byte_offset;
    } cache_line_offset_t;
    typedef struct packed {
        cache_tag_t         addr_tag;    // PA[33:11]
        cache_set_index_t   set_index;   // PA[10:5]
        cache_line_offset_t line_offset; // PA[4:0]
    } cache_addr_fields_t;
    // Wally-like NextSet: only the untranslated low bits, not a physical tag.
    // VA and PA have identical low 12 bits with 4 KiB Sv32 pages.
    typedef struct packed {
        cache_set_index_t   set_index;
        cache_line_offset_t line_offset;
    } cache_early_addr_t;

    // Logical organization for reasoning/reference models. A set has N ways;
    // one line occupies one (set,way) slot. These types do NOT instantiate SRAMs.
    typedef struct packed {
        logic valid;
        cache_tag_t tag;
        cache_line_data_t data;
    } icache_line_t;
    typedef struct packed {
        logic valid;
        logic dirty;
        cache_tag_t tag;
        cache_line_data_t data;
    } dcache_line_t;
    typedef struct packed {
        icache_line_t [NUMBER_OF_WAYS-1:0] ways;
        cache_plru_state_t replacement;
    } icache_set_t;
    typedef struct packed {
        dcache_line_t [NUMBER_OF_WAYS-1:0] ways;
        cache_plru_state_t replacement;
    } dcache_set_t;
    typedef icache_set_t icache_contents_t [NUMBER_OF_SETS];
    typedef dcache_set_t dcache_contents_t [NUMBER_OF_SETS];

    // Array addressing, not an FSM. Different arrays may serve different requests.
    typedef enum logic [1:0] { SET_FROM_NEXT, SET_FROM_CURRENT, SET_FROM_MAINTENANCE } cache_set_source_t;
    typedef struct packed {
        cache_set_source_t tag_source;
        cache_set_source_t data_source;
        cache_set_source_t plru_source;
    } cache_array_select_t;
    typedef struct packed {
        cache_set_index_t tag_set;
        cache_set_index_t data_set;
        cache_set_index_t plru_set;
    } cache_array_indices_t;

    // Low-level storage commands, NOT a CPU request/response protocol.
    // For each tag/data SRAM bank, read and write are mutually exclusive.
    typedef struct packed {
        logic tag_read;
        logic data_read;
        cache_way_mask_t tag_write;
        cache_way_mask_t data_write;
        cache_tag_t tag_wdata;
        cache_line_data_t data_wdata;
        cache_line_byte_mask_t data_byte_enable;
        logic invalidate_all;
        cache_set_index_t valid_write_set;
        cache_way_mask_t valid_write;
        cache_way_mask_t valid_wdata;
    } cache_storage_cmd_t;
    typedef struct packed {
        logic tag_read_valid;
        logic data_read_valid;
        cache_set_index_t tag_set;
        cache_set_index_t data_set;
        cache_tag_t [NUMBER_OF_WAYS-1:0] tags;
        cache_line_data_t [NUMBER_OF_WAYS-1:0] lines;
        cache_way_mask_t valid;
    } cache_storage_read_t;
    typedef struct packed {
        cache_set_index_t write_set;
        cache_way_mask_t write_enable;
        cache_way_mask_t write_data;
    } cache_dirty_cmd_t;
    typedef struct packed {
        logic read_enable;
        logic write_enable;
        logic clear_all;
        cache_set_index_t write_set;
        cache_plru_state_t write_state;
    } cache_plru_cmd_t;
    typedef struct packed {
        logic read_valid;
        cache_set_index_t read_set;
        cache_plru_state_t state_bits;
    } cache_plru_read_t;
    // No cache FSM enum or tree algorithm in this storage/addressing increment.
endpackage
