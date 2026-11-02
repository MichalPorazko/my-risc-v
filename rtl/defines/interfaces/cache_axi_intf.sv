


interface cache_axi_if #(
    parameter int unsigned PA_W   = 32,
    parameter int unsigned BEAT_W = 32
) ();
    logic                   cmd_valid;
    logic                   cmd_ready;
    logic [PA_W-1:0]        cmd_addr;
    logic                   cmd_write;
    logic [8:0]             cmd_beats;       // ACTUAL count, 1..256, not AXI LEN encoding.
    logic [2:0]             cmd_size;        // log2(bytes per beat), <= log2(BEAT_W/8).
    logic                   cmd_cacheable;         // Native memory attribute, bridge maps policy.

    logic                   w_valid;
    logic                   w_ready;
    logic [BEAT_W-1:0]      w_data;
    logic [BEAT_W/8-1:0]    w_strb;
    logic w_last;

    logic rsp_valid, rsp_ready;
    logic [BEAT_W-1:0] rsp_data;
    logic rsp_error, rsp_last;
    // Read: one response per beat, last on final beat, error for that beat.
    // Write: ONE completion response after AXI B, last=1, data ignored.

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
