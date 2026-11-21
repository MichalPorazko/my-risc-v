


localparam VIRTUAL_ADDR_WIDTH = 32;
localparam PHYSICAL_ADDR_WIDTH = 34;
localparam AXI_WIDTH = 32;
localparam AXI_ID_WIDTH = 2;
localparam OUTSTANDING_READS = 2;
localparam OUTSTANDING_WRITES = 2;

localparam AXI_WORD_LENGTH = 32;
localparam MAX_BURST_BEATS = 8;


localparam BEATSPERLINE,  // Number of AHBW words (beats) in cacheline
parameter AHBWLOGBWPL,   // Log2 of ^
parameter LINELEN,       // Number of bits in cacheline
parameter LLENPOVERAHBW, // Number of AHB beats in a LLEN word. AHBW cannot be larger than LLEN. (implementation limitation)
parameter READ_ONLY_CACHE



/// AXI Transaction Burst Width.
typedef logic [1:0]  burst_t;
/// AXI Transaction Response Type.
typedef logic [1:0]   resp_t;
/// AXI Transaction Cacheability Type.
typedef logic [3:0]  cache_t;
/// AXI Transaction Protection Type.
typedef logic [2:0]   prot_t;
/// AXI Transaction Quality of Service Type.
typedef logic [3:0]    qos_t;
/// AXI Transaction Region Type.
typedef logic [3:0] region_t;

/// AXI Transaction Length Type.
typedef logic [7:0]    len_t;
//its 8 bits wide by definition


/// AXI Transaction Size Type.
typedef logic [2:0]   size_t;
/// AXI5 Atomic Operation Type.
typedef logic [5:0]   atop_t; // atomic operations
/// AXI5 Non-Secure Address Identifier.
typedef logic [3:0]  nsaid_t;

typedef logic [AXI_WIDTH-1:0] addr_t;



typedef struct packed {
        axi_id_t                 id;
        addr_t                   addr;
        logic [7:0]              len;
        logic [2:0]              size;
        logic [1:0]              burst;
} axi_aw_t;

typedef struct packed {
        logic [DATA_WIDTH-1:0]   data;
        logic [DATA_WIDTH/8-1:0] strb;
        logic                    last;
} axi_w_t;    

typedef struct packed {
        axi_id_t                 id;
        logic [1:0]              resp;
} axi_b_t;

typedef struct packed {
        axi_id_t                 id;
        addr_t                   addr;
        logic [7:0]              len;
        logic [2:0]              size;
        logic [1:0]              burst;
        logic                    lock;
} axi_ar_t;

typedef struct packed {
        axi_id_t                 id;
        logic [DATA_WIDTH-1:0]   data;
        logic [1:0]              resp;
        logic                    last;
} axi_r_t;    

struct packed {                            
    logic     aw_ready;                      
    logic     ar_ready;                      
    logic     w_ready;                       
    logic     b_valid;                       
    b_chan_t  b;                             
    logic     r_valid;                       
    r_chan_t  r;                             
} axi_response_t;


struct packed {                                       
    aw_chan_t aw;                                       
    logic     aw_valid;                                 
    w_chan_t  w;                                        
    logic     w_valid;                                  
    logic     b_ready;                                  
    ar_chan_t ar;                                       
    logic     ar_valid;                                 
    logic     r_ready;                                  
} axi_request_t;


typedef struct packed {
  
  


} mst_aw_chan_t;



  `AXI_TYPEDEF_AW_CHAN_T(mst_aw_chan_t, addr_t, id_mst_t, user_t)
  `AXI_TYPEDEF_AW_CHAN_T(slv_aw_chan_t, addr_t, id_slv_t, user_t)
  `AXI_TYPEDEF_W_CHAN_T(w_chan_t, data_t, strb_t, user_t)
  `AXI_TYPEDEF_B_CHAN_T(mst_b_chan_t, id_mst_t, user_t)
  `AXI_TYPEDEF_B_CHAN_T(slv_b_chan_t, id_slv_t, user_t)
  `AXI_TYPEDEF_AR_CHAN_T(mst_ar_chan_t, addr_t, id_mst_t, user_t)
  `AXI_TYPEDEF_AR_CHAN_T(slv_ar_chan_t, addr_t, id_slv_t, user_t)
  `AXI_TYPEDEF_R_CHAN_T(mst_r_chan_t, data_t, id_mst_t, user_t)
  `AXI_TYPEDEF_R_CHAN_T(slv_r_chan_t, data_t, id_slv_t, user_t)
  `AXI_TYPEDEF_REQ_T(mst_req_t, mst_aw_chan_t, w_chan_t, mst_ar_chan_t)
  `AXI_TYPEDEF_REQ_T(slv_req_t, slv_aw_chan_t, w_chan_t, slv_ar_chan_t)
  `AXI_TYPEDEF_RESP_T(mst_resp_t, mst_b_chan_t, mst_r_chan_t)
  `AXI_TYPEDEF_RESP_T(slv_resp_t, slv_b_chan_t, slv_r_chan_t)


typedef struct packed {
    int unsigned idx;
     axi_addr_t   start_addr;
   axi_addr_t   end_addr;
 } rule_t;


typedef struct packed {
  aw_bt dbg;
  aw_bt reg_demux;
  aw_bt llc;
  aw_bt spm;
  aw_bt dma;
  aw_bt slink;
  aw_bt ext_base;
  aw_bt num_out;
  aw_bt num_rules;
  arul_t [aw_bt'(-1):0] map;
} axi_out_t;



function automatic axi_out_t gen_axi_out(cheshire_cfg_t cfg);
  doub_bt SizeSpm = get_llc_size(cfg);
  axi_out_t ret = '{dbg: 0, reg_demux: 1, default: '0};
  int unsigned i = 1, r = 1;
  ret.map[0] = '{0, EXTROM_BASE_ADDR,   EXTROM_BASE_ADDR   + EXTROM_SIZE};
  ret.map[1] = '{1, BOOTROM_BASE_ADDR,  'h0C00_0000};
  // Whether we have an LLC or a bypass, the output port is has its
  // own Xbar output with the specified region iff it is connected.
  if (cfg.LlcOutConnect) begin i++; r++; ret.llc = i;
      ret.map[r] = '{i, cfg.LlcOutRegionStart, cfg.LlcOutRegionEnd}; end
  // We can only internally map the SPM region if an LLC exists.
  // Otherwise, we assume external ports map and back the SPM region.
  // We map both the cached and uncached regions.
  if (cfg.LlcNotBypass) begin
    ret.spm = i;
    r++; ret.map[r] = '{i, SPM_BASE_ADDR,     SPM_BASE_ADDR     + SizeSpm};
    r++; ret.map[r] = '{i, SPM_UNC_BASE_ADDR, SPM_UNC_BASE_ADDR + SizeSpm};
  end
  if (cfg.Dma)          begin i++; r++; ret.dma = i; ret.map[r] = '{i, DMA_BASE_ADDR, DMA_BASE_ADDR + DMA_SIZE}; end
  if (cfg.SerialLink)   begin i++; r++; ret.slink = i;
      ret.map[r] = '{i, cfg.SlinkRegionStart, cfg.SlinkRegionEnd}; end
  // External port indices start after internal ones
  i++; r++;
  ret.ext_base  = i;
  ret.num_out   = i + cfg.AxiExtNumSlv;
  ret.num_rules = r + cfg.AxiExtNumRules + cfg.RegExtNumRules;
  // Append external AXI rules to map
  for (int k = 0; k < cfg.AxiExtNumRules; ++k) begin
    ret.map[r] = '{ret.ext_base + cfg.AxiExtRegionIdx[k],
        cfg.AxiExtRegionStart[k], cfg.AxiExtRegionEnd[k]};
    r++;
  end
  // Append external reg rules to map; these are directed to the reg demux
  for (int j = 0; j < cfg.RegExtNumRules; ++j) begin
    ret.map[r] = '{1, cfg.RegExtRegionStart[j], cfg.RegExtRegionEnd[j]};
    r++;
  end
  return ret;
endfunction


function automatic int unsigned get_llc_size(cheshire_cfg_t cfg);
  return cfg.LlcSetAssoc * cfg.LlcNumLines * cfg.LlcNumBlocks * cfg.AxiDataWidth / 8;
endfunction


shrt_bt LlcSetAssoc;
  shrt_bt LlcNumLines;
  shrt_bt LlcNumBlocks;


typedef bit [15:0] shrt_bt;
typedef bit [31:0] word_bt;
typedef bit [63:0] doub_bt;
typedef bit [ 9:0] dw_bt;   // data widths
typedef bit [ 5:0] aw_bt;


bit     [MaxExtAxiMstWidth-1:0]     AxiExtNumMst;
  bit     [MaxExtAxiSlvWidth-1:0]     AxiExtNumSlv;
  bit     [MaxExtAxiSlvWidth-1:0]     AxiExtNumRules;

  bit     [MaxExtRegSlvWidth-1:0]     RegExtNumSlv;
  bit     [MaxExtRegSlvWidth-1:0]     RegExtNumRules;
  byte_bt [2**MaxExtRegSlvWidth-1:0]  RegExtRegionIdx;
  doub_bt [2**MaxExtRegSlvWidth-1:0]  RegExtRegionStart;
  doub_bt [2**MaxExtRegSlvWidth-1:0]  RegExtRegionEnd;  