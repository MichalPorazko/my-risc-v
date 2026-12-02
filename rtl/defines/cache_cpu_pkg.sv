

package cache_cpu_pkg;

    parameter int PA_W     = 34;
    parameter int CPU_ID_W = 4;

    typedef struct packed {
        logic [PA_W-1:0]      addr;
        logic                 write;
        logic [31:0]          wdata;
        logic [3:0]           wstrb;
        logic [CPU_ID_W-1:0]  id;
    } cache_cpu_req_t;

    typedef struct packed {
        logic [31:0]          rdata;
        logic [CPU_ID_W-1:0]  id;
        logic                 error;
    } cache_cpu_rsp_t;

endpackage