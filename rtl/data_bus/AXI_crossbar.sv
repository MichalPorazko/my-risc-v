

module AXI_crossbar()(

    input  logic                                                          clk_i,
    /// Asynchronous reset, active low.
    input  logic                                                          rst_ni,
    /// AXI4+ATOP requests to the slave ports.
    input  slv_req_t  [Cfg.NoSlvPorts-1:0]                                slv_ports_req_i,
    /// AXI4+ATOP responses of the slave ports.
    output slv_resp_t [Cfg.NoSlvPorts-1:0]                                slv_ports_resp_o,
    /// AXI4+ATOP requests of the master ports.
    output mst_req_t  [Cfg.NoMstPorts-1:0]                                mst_ports_req_o,
    /// AXI4+ATOP responses to the master ports.
    input  mst_resp_t [Cfg.NoMstPorts-1:0]                                mst_ports_resp_i,


);

    reg	[NSFULL-1:0]	wrequest		[0:NM-1];
	reg	[NSFULL-1:0]	rrequest		[0:NM-1];
	reg	[NSFULL-1:0]	wrequested		[0:NM];
	reg	[NSFULL-1:0]	rrequested		[0:NM];
	reg	[NS:0]		wgrant			[0:NM-1];
	reg	[NS:0]		rgrant			[0:NM-1];
	reg	[NM-1:0]	swgrant;
	reg	[NM-1:0]	srgrant;
	reg	[NS-1:0]	mwgrant;
	reg	[NS-1:0]	mrgrant;

    


endmodule