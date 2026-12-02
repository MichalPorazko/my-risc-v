


interface cache_mem_if #(
    parameter int unsigned PA_W   = 32,
    parameter int unsigned BEAT_W = 32
) ();


    logic                               req_valid;
    logic                               req_ready;
    logic                               req_cacheable
    logic [WORD_LENGTH-1:0]             req_data;
    logic                               req_last;


    logic                               rsp_valid;
    logic                               rsp_ready;
    logic [LINE_BITS_LENGTH-1:0]        rsp_fetchBuffer;
    logic                               rsp_busWrite;
    logic [PHYSICAL_ADDRESS_LENGTH-1:0] rsp_busAddr;
    logic [WORDS_PER_LINE-1:0]          rsp_beatCount; 
    logic                               rsp_error;
    logic                               rsp_last;
    
    

    modport requester (
        output cmd_valid, cmd_addr, cmd_write, cmd_beats, cmd_size,
               cmd_cacheable, w_valid, w_data, w_strb, w_last, rsp_ready,
        input  cmd_ready, w_ready, rsp_valid, rsp_data, rsp_error, rsp_last
    );
    modport responder (
        input  cmd_valid, cmd_addr, cmd_write, cmd_beats, cmd_size,
               cmd_cacheable, w_valid, w_data, w_strb, w_last, rsp_ready,
        output cmd_ready, w_ready, rsp_valid, rsp_data, rsp_error, rsp_last
    );
    modport monitor (
        input cmd_valid, cmd_ready, cmd_addr, cmd_write, cmd_beats, cmd_size,
              cmd_cacheable, w_valid, w_ready, w_data, w_strb, w_last,
              rsp_valid, rsp_ready, rsp_data, rsp_error, rsp_last
    );
endinterface
