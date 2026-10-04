package cache_pkg;



    localparam int unsigned NUMBER_OF_WAYS      = 4;
    localparam              LINE_LENGTH = 32'd(256/8);
    localparam int unsigned WORD_LENGTH = 32;

    localparam int unsigned LINE_BYTE_LENGTH = 64;
    localparam int unsigned LINE_BITS_LENGTH  = CACHE_LINE_BYTES * 8;

    localparam NUMBER_OF_SETS = 64;

    localparam WAY_SIZE = NUMBER_OF_SETS * LINE_LENGTH;

    localparam int unsigned CACHE_SIZE =
        NUMBER_OF_WAYS * NUMBER_OF_SETS * LINE_LENGTH;

    localparam PHYSICAL_ADDRESS_LENGTH     = 32'd34;   
    localparam SET_LENGTH = $clog2(NUMBER_OF_SETS);
    localparam WORD_OFFSET_LENGTH = $clog2(LINE_BYTE_LENGTH/WORD_LENGTH);    // Number of bits in offset field
    localparam BYTE_OFFSET_LENGTH = $clog2(WORD_LENGTH);
    localparam OFFSET_LENGTH = WORD_OFFSET_LENGTH + BYTE_OFFSET_LENGTH;
    localparam TAG_LENGTH = PHYSICAL_ADDRESS_LENGTH - SET_LENGTH - OFFSET_LENGTH;



    typedef logic [TAG_LENGTH-1:0]         cache_tag_t;
    typedef logic [SET_LENGTH-1:0]         cache_set_index_t;
    typedef logic [WORD_OFFSET_LENGTH-1:0] cache_word_offset_t;
    typedef logic [BYTE_OFFSET_LENGTH-1:0] cache_byte_offset_t;

    typedef struct packed{
        cache_word_offset_t word_offset;
        cache_byte_offset_t byte_offset;
    } cache_line_offset_t;

    typedef logic [LINE_BITS_LENGTH-1:0]        cache_line_data_t;



    typedef logic [CACHE_NUM_WAYS-1:0]
        cache_way_onehot_t;

    // A packed cast from paddr_t to this type is valid because:
    // tag is the most-significant field and line_offset the least-significant.
    typedef struct packed {
        cache_tag_t addr_tag;
        cache_set_index_t   set_index;
        cache_line_offset_t line_offset;
    } cache_addr_fields_t;

    typedef struct packed {
        logic       LRU_bit;
        logic       dirty;
        logic       valid;
        cache_tag_t         tag;
        cache_line_data_t cache_line;
    } cache_set_t;

    typedef struct packed {
        cache_set_t [CACHE_NUM_SETS-1:0] sets;
    } cache_way_t;

    typedef struct packed {
        Cache_way_t [NUMBER_OF_WAYS-1 : 0] cache_ways;
    } Cache_t;




    typedef enum logic { 
        CACHE_ACCESS
    } cache_state_hit_t;

    typedef enum logic { 
        STATE_FETCH,
        STATE_WRITEBACK,
        STATE_WRITE_LINE,
        STATE_ADDRESS_SETUP  // required for back to back reads. structural hazard on writing SRAM
    } cache_state_miss_t;

    typedef enum logic { 
        STATE_FLUSH,
        STATE_FLUSH_WRITEBACK
    } cache_state_flush_t;

    typedef enum logic { 
        cache_state_flush_t flush_state,
        cache_state_miss_t miss_state,
        cache_state_hit_t hit_state
    } cache_state_t;  
      

    typedef struct packed {
        logic req_valid_i,
        logic req_ready_o,
        logic [PHYSICAL_ADDRESS_LENGTH-1:0] req_addr_i,
        logic req_write_i,
        logic [WORD_LENGTH-1:0] word_i,
        logic [(WORD_LENGTH/8)-1:0] byte_mask       

    } cache_request_t;


    typedef struct packed {
        logic res_valid_o,
        logic res_ready_i,
        logic res_write_o    

    } cache_response;




  typedef enum logic { 
    CACHE_INAVLIDATE,
    CACHE_FLUSH,
    localparam STATE_RESET       = 4'd0;
    localparam STATE_FLUSH_ADDR  = 4'd1;
    localparam STATE_FLUSH       = 4'd2;
    localparam STATE_LOOKUP      = 4'd3;
    localparam STATE_READ        = 4'd4;
    localparam STATE_WRITE       = 4'd5;
    localparam STATE_REFILL      = 4'd6;
    localparam STATE_EVICT       = 4'd7;
    localparam STATE_EVICT_WAIT  = 4'd8;
    localparam STATE_INVALIDATE  = 4'd9;
    localparam STATE_WRITEBACK   = 4'd10;
  } cache_state_t;  




  logic [7:0]  ByteM;
logic [15:0] HalfwordM;
logic [31:0] WordM;
logic [63:0] DblWordM;



endpackage
