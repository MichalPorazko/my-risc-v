

module axi_lite_crossbar#(
    NUMBER_OF_MASTERS, 
    NUMBER_OF_SLAVES
)(

    input  logic                                                    clk_i,
  input  logic                                                    rst_ni,
  input  logic                                                    test_i,
  AXI_LITE.Slave                                                  slv_ports [Cfg.NoSlvPorts-1:0],
  AXI_LITE.Master                                                 mst_ports [Cfg.NoMstPorts-1:0],
  input  rule_t [Cfg.NoAddrRules-1:0]                             addr_map_i,



);

	reg	[NUMBER_OF_SLAVES:0] [0:NUMBER_OF_MASTERS-1]    write_grant;
	reg	[NUMBER_OF_SLAVES:0] [0:NUMBER_OF_MASTERS-1]    read_grant;
	reg	[NUMBER_OF_MASTERS-1:0]	                        slave_write_grant;
	reg	[NUMBER_OF_MASTERS]	                            slave_read_grant;
	reg	[NUMBER_OF_SLAVES-1:0]	                        master_write_grant;
	reg	[NUMBER_OF_SLAVES-1:0]	                        master_read_grant;

    wire	[$clog2(NUMBER_OF_SLAVES)-1:0] [0:NUMBER_OF_MASTERS-1]  slave_write_index;
	wire	[$clog2(NUMBER_OF_SLAVES)-1:0] [0:NUMBER_OF_MASTERS-1]	slave_read_index;
	wire	[$clog2(NUMBER_OF_SLAVES)-1:0] [0:NUMBER_OF_MASTERS-1]  master_write_index;
	wire	[$clog2(NUMBER_OF_SLAVES)-1:0] [0:NUMBER_OF_MASTERS-1]  master_read_index;


    axi_req_t   [Cfg.NoMstPorts-1:0]  mst_reqs;
  axi_resp_t  [Cfg.NoMstPorts-1:0]  mst_resps;
  axi_req_t   [Cfg.NoSlvPorts-1:0]  slv_reqs;
  axi_resp_t  [Cfg.NoSlvPorts-1:0]  slv_resps;

  for (genvar i = 0; i < Cfg.NoMstPorts; i++) begin : gen_assign_mst
    `AXI_LITE_ASSIGN_FROM_REQ(mst_ports[i], mst_reqs[i])
    `AXI_LITE_ASSIGN_TO_RESP(mst_resps[i], mst_ports[i])
  end

  for (genvar i = 0; i < Cfg.NoSlvPorts; i++) begin : gen_assign_slv
    `AXI_LITE_ASSIGN_TO_REQ(slv_reqs[i], slv_ports[i])
    `AXI_LITE_ASSIGN_FROM_RESP(slv_ports[i], slv_resps[i])
  end






    // signals from the axi_lite_demuxes, one index more for decode error routing
    axi_req_t  [Cfg.NoSlvPorts-1:0][Cfg.NoMstPorts:0] slv_reqs;
    axi_resp_t [Cfg.NoSlvPorts-1:0][Cfg.NoMstPorts:0] slv_resps;

    // signals into the axi_lite_muxes, are of type slave as the multiplexer extends the ID
    axi_req_t  [Cfg.NoMstPorts-1:0][Cfg.NoSlvPorts-1:0] mst_reqs;
    axi_resp_t [Cfg.NoMstPorts-1:0][Cfg.NoSlvPorts-1:0] mst_resps;

    


endmodule