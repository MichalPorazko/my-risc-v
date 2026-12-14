// AXI4-Lite signals shared by the read and write halves of a crossbar.
// A modport describes the role of the module that uses it. Thus the crossbar
// uses Slave_read/Slave_write toward initiators, and Master_read/Master_write
// toward targets. These views share wires; they do not insert registers.
interface AXI_LITE #(
    parameter int unsigned ADDR_WIDTH = 32,
    parameter int unsigned DATA_WIDTH = 32
) ();
    localparam int unsigned STRB_WIDTH = DATA_WIDTH / 8;

    logic [ADDR_WIDTH-1:0] aw_addr;
    logic [2:0]            aw_prot;
    logic                  aw_valid;
    logic                  aw_ready;

    logic [DATA_WIDTH-1:0] w_data;
    logic [STRB_WIDTH-1:0] w_strb;
    logic                  w_valid;
    logic                  w_ready;

    logic [1:0] b_resp;
    logic       b_valid;
    logic       b_ready;

    logic [ADDR_WIDTH-1:0] ar_addr;
    logic [2:0]            ar_prot;
    logic                  ar_valid;
    logic                  ar_ready;

    logic [DATA_WIDTH-1:0] r_data;
    logic [1:0]            r_resp;
    logic                  r_valid;
    logic                  r_ready;

    modport Master_read (
        output ar_addr, ar_prot, ar_valid, r_ready,
        input  ar_ready, r_data, r_resp, r_valid
    );
    modport Slave_read (
        input  ar_addr, ar_prot, ar_valid, r_ready,
        output ar_ready, r_data, r_resp, r_valid
    );
    modport Master_write (
        output aw_addr, aw_prot, aw_valid, w_data, w_strb, w_valid, b_ready,
        input  aw_ready, w_ready, b_resp, b_valid
    );
    modport Slave_write (
        input  aw_addr, aw_prot, aw_valid, w_data, w_strb, w_valid, b_ready,
        output aw_ready, w_ready, b_resp, b_valid
    );

    modport Master (
        output aw_addr, aw_prot, aw_valid, w_data, w_strb, w_valid, b_ready,
               ar_addr, ar_prot, ar_valid, r_ready,
        input  aw_ready, w_ready, b_resp, b_valid,
               ar_ready, r_data, r_resp, r_valid
    );
    modport Slave (
        input  aw_addr, aw_prot, aw_valid, w_data, w_strb, w_valid, b_ready,
               ar_addr, ar_prot, ar_valid, r_ready,
        output aw_ready, w_ready, b_resp, b_valid,
               ar_ready, r_data, r_resp, r_valid
    );
    modport Monitor (
        input aw_addr, aw_prot, aw_valid, aw_ready,
              w_data, w_strb, w_valid, w_ready,
              b_resp, b_valid, b_ready,
              ar_addr, ar_prot, ar_valid, ar_ready,
              r_data, r_resp, r_valid, r_ready
    );

`ifndef SYNTHESIS
    initial begin
        if (ADDR_WIDTH < 1)
            $fatal(1, "AXI_LITE: ADDR_WIDTH must be positive");
        if (DATA_WIDTH != 32 && DATA_WIDTH != 64)
            $fatal(1, "AXI_LITE: AXI4-Lite DATA_WIDTH must be 32 or 64");
    end
`endif
endinterface
