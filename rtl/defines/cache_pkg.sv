package cache_pkg;



    localparam int unsigned NUMBER_OF_WAYS          = 4;
    localparam int unsigned NUMBER_OF_SETS          = 64;
    localparam int unsigned WORD_BITS_LENGTH        = 32;
    localparam int unsigned LINE_BITS_LENGTH        = 256; 
    localparam int unsigned PHYSICAL_ADDRESS_LENGTH = 34; 
    localparam int unsigned WORD_BYTE_LENGTH        = WORD_BITS_LENGTH / 8;
    localparam int unsigned LINE_BYTE_LENGTH        = LINE_BITS_LENGTH / 8;


    localparam int unsigned WORDS_PER_LINE   = LINE_BYTE_LENGTH / WORD_BYTE_LENGTH;
    localparam int unsigned WAY_SIZE         = NUMBER_OF_SETS * LINE_BYTE_LENGTH;
    localparam int unsigned CACHE_SIZE       = NUMBER_OF_WAYS * WAY_SIZE; // data bytes


    localparam WAY_INDEX_LENGTH     = $clog2(NUMBER_OF_WAYS);

    localparam SET_LENGTH           = $clog2(NUMBER_OF_SETS);
    localparam SETLEN               = $clog2(P.DCACHE_WAYSIZEINBYTES*8/LINELEN);  // Number of set bits
    
    localparam WORD_OFFSET_LENGTH   = $clog2(WORDS_PER_LINE);    // Number of bits in offset field
    localparam BYTE_OFFSET_LENGTH   = $clog2(WORD_BYTE_LENGTH);
    localparam OFFSET_LENGTH        = WORD_OFFSET_LENGTH + BYTE_OFFSET_LENGTH;
    localparam TAG_LENGTH           = PHYSICAL_ADDRESS_LENGTH - SET_LENGTH - OFFSET_LENGTH;


    localparam int unsigned PLRU_BITS = NUMBER_OF_WAYS - 1;

    typedef logic [PHYSICAL_ADDRESS_LENGTH-1:0] cache_paddr_t;
    typedef logic [TAG_LENGTH-1:0]         cache_tag_t;
    typedef logic [SET_LENGTH-1:0]         cache_set_index_t;
    typedef logic [WORD_OFFSET_LENGTH-1:0] cache_word_offset_t;
    typedef logic [BYTE_OFFSET_LENGTH-1:0] cache_byte_offset_t;
    typedef struct packed{
        cache_word_offset_t word_offset;
        cache_byte_offset_t byte_offset;
    } cache_line_offset_t;


    typedef logic [WAY_INDEX_LENGTH-1:0]        cache_way_index_t;
    typedef logic [NUMBER_OF_WAYS-1:0]          cache_way_mask_t;
    // This alias conveys intent; the type system does NOT enforce one-hotness.
    typedef cache_way_mask_t                    cache_way_onehot_t;


    typedef struct packed {
        cache_set_index_t   set_index;
        cache_line_offset_t line_offset;
    } set_offset_t;

    typedef struct packed {
        cache_tag_t addr_tag;
        set_offset_t set_offset;
    } cache_addr_fields_t;

    

    // A cache STORAGE location, not a physical memory address.
    // The way number is selected by tag lookup or allocation; it is not an
    // extra field cut out of the physical address.
    typedef struct packed {
        cache_set_index_t set_index;
        cache_way_index_t way_index;
    } cache_location_t;



    // Three row selectors can address different requests in overlapping stages.
    // All three are SET INDICES. None is the physical address's tag field.
    typedef struct packed {
        cache_set_index_t tag_set;
        cache_set_index_t data_set;
        cache_set_index_t replacement_set;
    } cache_array_addresses_t;

    // Only for the optional one-word-per-SRAM-row organization.
    typedef struct packed {
        cache_set_index_t   set_index;
        cache_word_offset_t word_offset;
    } cache_data_word_row_t;





    typedef logic [WORD_LENGTH-1:0]      cache_word_data_t;
    typedef logic [LINE_BITS_LENGTH-1:0] cache_line_data_t;
    typedef logic [WORD_BYTE_LENGTH-1:0] cache_word_byte_mask_t;
    typedef logic [LINE_BYTE_LENGTH-1:0] cache_line_byte_mask_t;


    typedef struct packed {
        logic       valid; // meaningful resident tag/data at this (set,way)
        cache_tag_t tag;   // identity of the memory block currently occupying it
    } cache_line_meta_t;

    // No dirty storage is required in a conventional read-only instruction cache.
    typedef cache_line_meta_t icache_line_meta_t;

    typedef struct packed {
        cache_line_meta_t common;
        logic             dirty; // outstanding write-back obligation when valid
    } dcache_line_meta_t;

    // Internal tree positions are breadth-first: root is bit 0.
    typedef logic [PLRU_BITS-1:0] cache_plru_state_t;


    // Logical snapshots, useful for descriptions, waveforms, or reference models.
    // These types DO NOT require tag/data/status to share one physical SRAM.
    typedef struct packed {
        icache_line_meta_t meta;
        cache_line_data_t  data;
    } icache_set_t;

    typedef struct packed {
        dcache_line_meta_t meta;
        cache_line_data_t  data;
    } dcache_set_t;

    // A SET has one entry in EVERY way, but only ONE replacement state.
    typedef struct packed {
        cache_plru_state_t replacement;
        icache_set_t [clog2(NUMBER_OF_SETS)-1:0] sets;
    } icache_way_t;

    typedef struct packed {
        cache_plru_state_t replacement;
        dcache_set_t [clog2(NUMBER_OF_SETS)-1:0] sets;
    } dcache_way_t;    


 /*   
    typedef cache_tag_t       cache_tag_array_t  [0:NUMBER_OF_SETS-1];
    typedef cache_line_data_t cache_data_array_t [0:NUMBER_OF_SETS-1];
    typedef logic [NUMBER_OF_SETS-1:0] cache_valid_array_t;
    typedef logic [NUMBER_OF_SETS-1:0] cache_dirty_array_t;
    typedef cache_plru_state_t cache_replacement_array_t [0:NUMBER_OF_SETS-1];

I dont really understand the purpose of these data types
typedef cache_tag_t       cache_tag_array_t  [0:NUMBER_OF_SETS-1];
    typedef cache_line_data_t cache_data_array_t [0:NUMBER_OF_SETS-1];
    typedef logic [NUMBER_OF_SETS-1:0] cache_valid_array_t;
    typedef logic [NUMBER_OF_SETS-1:0] cache_dirty_array_t;
    typedef cache_plru_state_t cache_replacement_array_t [0:NUMBER_OF_SETS-1];
To my mind the final data cache or instruction cache structure is created by the number of sets xcache_set_t, which already contain valid, dirty, plru_state
I also don't understand the difference between [NUMBER_OF_SETS-1:0]   and [0:NUMBER_OF_SETS-1];



*/


    typedef enum logic {
        CACHE_REQ_READ  = 1'b0,
        CACHE_REQ_WRITE = 1'b1
    } cache_request_op_t;

    // Contract for the initial ordinary cached-access path:
    // - addr identifies the physical byte address within the requested word;
    // - reads return the complete word; the LSU uses addr's byte offset;
    // - write_data and byte_mask are already positioned within word byte lanes;
    // - requests spanning words are split or trapped upstream;
    // - MMIO, translation, permissions, and atomic sequencing are outside this
    //   elementary payload contract. No AMO support is implied by this typedef.
    typedef struct packed {
        cache_request_op_t     op;
        cache_addr_fields_t    addr;
        cache_word_data_t      write_data;
        cache_word_byte_mask_t byte_mask;
    } cache_request_t;

    // A store response is still needed for completion/error acknowledgement.
    // read_data is meaningful only for a successful read response.
    typedef struct packed {
        cache_word_data_t read_data;
        logic             error;
    } cache_response_t;

    // These are internal, RESOLVED operations: their way is already known.
    // They are not CPU-side requests that somehow know the way before lookup.
    typedef struct packed {
        cache_location_t    location;
        cache_word_offset_t word_offset;
    } cache_load_access_t;

    typedef struct packed {
        cache_location_t       location;
        cache_word_offset_t    word_offset;
        cache_word_data_t      write_data;
        cache_word_byte_mask_t byte_mask;
    } cache_store_access_t;

    // Capture the OLD line's identity before installing a new line.
    // dirty is forced to 0 when supplied by an I-cache wrapper.
    typedef struct packed {
        cache_location_t location;
        cache_tag_t      stored_tag;
        logic            valid;
        logic            dirty;
    } cache_victim_t;

    // Single outstanding miss: remember BOTH the new request and old victim.
    typedef struct packed {
        cache_request_t request;
        cache_victim_t  victim;
    } cache_miss_context_t;

    typedef struct packed {
        cache_location_t  location;
        cache_tag_t       new_tag;
        cache_line_data_t line_data;
    } cache_refill_t;




  // ------------------------------------------------------------------------
    // 7. Maintenance commands and provisional controller-state labels.
    // ------------------------------------------------------------------------
    // INVALIDATE_ALL is destructive: do not issue it on dirty data that must
    // survive. CLEAN_INVALIDATE_ALL preserves such data before invalidation.
    // These internal commands are NOT an implementation of RISC-V Zicbom.
    typedef enum logic [1:0] {
        CACHE_MAINT_INVALIDATE_ALL       = 2'd0,
        CACHE_MAINT_CLEAN_ALL            = 2'd1,
        CACHE_MAINT_CLEAN_INVALIDATE_ALL = 2'd2
    } cache_maintenance_op_t;

    // One enum with sufficient encoding width, not nested enums. Labels only:
    // no transition/output logic or cycle count is prescribed in this package.
    // Address/Data pipeline phases are NOT mutually exclusive FSM states.
    // STATE_FLUSH here names a scan phase for a maintenance operation; its
    // exact clean/invalidate behavior comes from cache_maintenance_op_t.
    typedef enum logic [2:0] {
        STATE_ACCESS          = 3'd0,
        STATE_WRITEBACK       = 3'd1,
        STATE_FETCH           = 3'd2,
        STATE_WRITE_LINE      = 3'd3,
        STATE_ADDRESS_SETUP   = 3'd4,
        STATE_FLUSH           = 3'd5,
        STATE_FLUSH_WRITEBACK = 3'd6,
        STATE_ERROR           = 3'd7
    } cache_state_t;




 typedef enum logic [1:0] {
    MAINT_FLUSH = 2'd0,
    MAINT_INVALIDATE = 2'd1,
    MAINT_FLUSH_INVALIDATE = 2'd2
  } maint_cmd_e;

  typedef enum logic [4:0] {
    ST_IDLE, ST_LOOKUP, ST_WB_AW, ST_WB_W, ST_WB_B,
    ST_REFILL_AR, ST_REFILL_R, ST_REFILL_FINISH, ST_REPLAY,
    ST_RESPONSE, ST_MAINT_SCAN, ST_MAINT_WB_AW, ST_MAINT_WB_W,
    ST_MAINT_WB_B
  } dcache_state_e;

  

endpackage
