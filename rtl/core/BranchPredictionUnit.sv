import RISCV_PKG::*;

module BranchPredictionUnit(

    input logic clk, reset, valid,
    input logic [ADDRESS_PORT_WIDTH - 1:0] fetch_pc, 
    input cf_type_t cf_type,
    input logic [31:0] target,
    
    input instr_type

    input logic execution_Taken;
    
    output logic [31:0] nextPC;
    output logic flush_bad_fetch;




);


    assign NCJumpF = IP_JAL | IP_JALR;
    assign NCBranchF = IP_BRANCH;

    assign BPReturnF = (IP_JALR & (instruction.rs1 == RF_X0_ZERO && instruction.rd ==RF_X5_T0) ||
                                           (instruction.rs1 == RF_X0_ZERO && instruction.rd ==RF_X1_RA));  

    assign BPCallF = (IP_JALR & (instruction.rd ==RF_X5_T0 || instruction.rd ==RF_X1_RA)); 
    

    always_ff @(posedge clk) begin

        if (reset)   
            {CallE, ReturnE} <= '0;
        else if (~StallE)
            if (FlushE) 
                {CallE, ReturnE} <= '0;
            else       
                {CallE, ReturnE} <= {CallD, ReturnD};
        
    end

    always_ff @(posedge clk) begin

        if (reset)   
             {CallM, ReturnM, JumpM, BranchM} <= '0;
        else if (~StallM)
            if (FlushM) 
                 {CallM, ReturnM, JumpM, BranchM} <= '0;
            else       
                 {CallM, ReturnM, JumpM, BranchM} <= {CallE, ReturnE, JumpE, BranchE};
        
    end

    always_ff @(posedge clk) begin

        if (reset)   
             {CallW, ReturnW, JumpW, BranchW} <= '0;
        else if (~StallW)
            if (FlushW) 
                 {CallW, ReturnW, JumpW, BranchW} <= '0;
            else       
                 {CallW, ReturnW, JumpW, BranchW} <= {CallM, ReturnM, JumpM, BranchM};
        
    end

    always_ff @(posedge clk) begin

        if (reset)   
             IClassWrongM <= 1'b0;
        else if (~StallM)
            if (FlushM) 
                 IClassWrongM <= '0;
            else       
                 IClassWrongM <= IClassWrongE;
    end

    always_ff @(posedge clk) begin

        if (reset)   
             IClassWrongD <= 1'b0;
        else if (~StallE)
            if (FlushE) 
                 IClassWrongD <= '0;
            else       
                 IClassWrongD <= IClassWrongE;
    end

    always_ff @(posedge clk) begin

        if (reset)   
             {BPCallD, BPReturnD, BPJumpD, BPBranchD} <= 1'b0;
        else if (~StallD)
            if (FlushD) 
                 {BPCallD, BPReturnD, BPJumpD, BPBranchD} <= '0;
            else       
                 {BPCallD, BPReturnD, BPJumpD, BPBranchD} <= {BPCallF, BPReturnF, BPJumpF, BPBranchF};
    end

    assign IClassWrongD = |({BPCallD, BPReturnD, BPJumpD, BPBranchD} ^ {CallD, ReturnD, JumpD, BranchD});
  assign BPReturnWrongD = BPReturnD ^ ReturnD;

  assign PCFIndex = {PCF[Depth+1] ^ PCF[1], PCF[Depth:2]};
  assign PCDIndex = {PCD[Depth+1] ^ PCD[1], PCD[Depth:2]};
  assign PCEIndex = {PCE[Depth+1] ^ PCE[1], PCE[Depth:2]};
  assign PCMIndex = {PCM[Depth+1] ^ PCM[1], PCM[Depth:2]};
  assign PCWIndex = {PCW[Depth+1] ^ PCW[1], PCW[Depth:2]};

  assign PCNextFIndex = {PCNextF[Depth+1] ^ PCNextF[1], PCNextF[Depth:2]};

  assign MatchD = PCFIndex == PCDIndex;
  assign MatchE = PCFIndex == PCEIndex;
  assign MatchM = PCFIndex == PCMIndex;
  assign MatchW = PCFIndex == PCWIndex;
  assign MatchX = MatchD | MatchE | MatchM | MatchW;

  assign ForwardBTBPredF = MatchD ? {IClassD, BPBTAD} :
                           MatchE ? {IClassE, IEUAdrE} :
                           MatchM ? {IClassM, IEUAdrM} :
                                    {IClassW, IEUAdrW} ;

  BTBIClassF = {BTBCallF, BTBReturnF, BTBJumpF, BTBBranchF}                               


  /*
    On the clock edge at the start of the Fetch stage,
     the RAM reads TableBTBPredF, which gives the BTA and IC prediction
  */  
  assign {BTBIClassF, BPBTAF} = MatchX ? ForwardBTBPredF : {TableBTBPredF};

  assign PopF = BPReturnF & ~StallD & ~FlushD;
  assign PushE = CallE & ~StallM & ~FlushM;

  assign WrongPredReturnD = (BPReturnWrongD) & ~StallE & ~FlushE;
  assign FlushedReturnDE = (~StallE & FlushE & ReturnD) | (FlushM & ReturnE); // flushed return


    wire D_predictBranch = BHT[BHT_index(fetch_pc)][1];

    logic [ARCH_WIDTH-1:0] ras [RAS_DEPTH-1:0];

    logic [TAG_WIDTH-1:0] tag;
    logic [INDEX_WIDTH-1:0] index;
    logic [1:0] saturating_counter;
    logic valid;
    logic [ARCH_WIDTH-1:0] target_address;


    if (execution_Taken) begin
        nextPC = ;
        flush_bad_fetch = 1'b0;
    end else begin
        flush_bad_fetch = 1'b1;
        nextPC = fetch_pc + 4;
    end









endmodule



module branchPredictor #(
    parameter int BTB_ENTRIES    = 64,
    parameter int TARGET_WIDTH   = 32,
    parameter int COUNTER_WIDTH  = 2,
    parameter int INDEX_WIDTH    = $clog2(BTB_ENTRIES),
    parameter int TAG_WIDTH      = 32 - INDEX_WIDTH
  )(
    input  logic                   clk,
    input  logic                   rst,
    input  logic [31:0]            fetchPc,
    output logic                   fetchHit,
    output logic [TARGET_WIDTH-1:0] fetchTarget,
    input  logic                   exTaken,
    input  logic                   exBranch,
    input  logic [31:0]            exPc,
    input  logic [TARGET_WIDTH-1:0] exTarget
  );

  // Memory layout: [TAG | TARGET | COUNTER | VALID]
  localparam int VALID_BIT     = 0;
  localparam int COUNTER_LSB   = VALID_BIT + 1; //1
  localparam int COUNTER_MSB   = COUNTER_LSB + COUNTER_WIDTH - 1; // 1 + 2 -1 = 2
  localparam int TARGET_LSB    = COUNTER_MSB + 1; // 3
  localparam int TARGET_MSB    = TARGET_LSB + TARGET_WIDTH - 1; // 3 + 32 - 1 = 34
  localparam int TAG_LSB       = TARGET_MSB + 1; // 35
  localparam int TAG_MSB       = TAG_LSB + TAG_WIDTH - 1; // 35 + 32 - 7 -1 = 59
  localparam int MEM_WIDTH     = TAG_MSB + 1; // 60

  logic [MEM_WIDTH-1:0] btb_mem [BTB_ENTRIES-1:0];

  logic [INDEX_WIDTH-1:0] fetchIndex, exIndex;
  logic [TAG_WIDTH-1:0] fetchTag, exTag;
  logic [TAG_WIDTH-1:0] fetchTagBtb, exTagBtb;
  logic [COUNTER_WIDTH-1:0] fetchCounter, exCounter;

  logic [MEM_WIDTH-1:0] fetchEntry, exEntry_, exEntryUpdated;
  logic [1:0] count, nextCount;
  logic exHit;

  assign fetchIndex = fetchPc[INDEX_WIDTH+1:2];
  assign exIndex    = exPc[INDEX_WIDTH+1:2];

  assign fetchEntry = btb_mem[fetchIndex];
  assign exEntry_   = btb_mem[exIndex];

  assign fetchTag   = fetchPc[31:INDEX_WIDTH];
  assign exTag      = exPc[31:INDEX_WIDTH];

  assign fetchTagBtb = fetchEntry[TAG_MSB:TAG_LSB];
  assign exTagBtb    = exEntry_[TAG_MSB:TAG_LSB];

  assign fetchCounter = fetchEntry[COUNTER_MSB:COUNTER_LSB];
  assign exCounter    = exEntry_[COUNTER_MSB:COUNTER_LSB];

  assign fetchHit    = fetchEntry[VALID_BIT] && (fetchTagBtb == fetchTag) && (!fetchCounter[0]);
  assign fetchTarget = fetchEntry[TARGET_MSB:TARGET_LSB];
  assign exHit       = exEntry_[VALID_BIT] && (exTagBtb == exTag);
  assign count       = exCounter;

  localparam [1:0]
             sTaken = 2'b10,
             wTaken = 2'b00, //default taken
             wNtaken = 2'b01,
             sNtaken = 2'b11;


  always_comb
  begin
    case (count)
      wTaken:
        nextCount = exTaken ? sTaken : wNtaken;
      sTaken:
        nextCount = exTaken ? sTaken : wTaken;
      wNtaken:
        nextCount = exTaken ? wTaken : sNtaken;
      sNtaken:
        nextCount = exTaken ? wNtaken : sNtaken;
      default:
        nextCount = wTaken;
    endcase
  end

  always_comb
  begin
    exEntryUpdated = '0;
    if (exHit)
    begin
      exEntryUpdated = exEntry_;
      exEntryUpdated[COUNTER_MSB:COUNTER_LSB] = nextCount;
    end
    else if (exTaken)
    begin
      exEntryUpdated[VALID_BIT]               = 1'b1;
      exEntryUpdated[TAG_MSB:TAG_LSB]         = exTag;
      exEntryUpdated[TARGET_MSB:TARGET_LSB]   = exTarget;
      exEntryUpdated[COUNTER_MSB:COUNTER_LSB] = wTaken;
    end
  end

  always_ff @(posedge clk)
  begin
    if (!rst)
    begin
      if (exHit | exTaken)
        btb_mem[exIndex] <= exEntryUpdated;
    end
  end

endmodule



`include "ama_riscv_defines.svh"

module ama_riscv_bp #(
    parameter unsigned PC_BITS = 5,
    parameter unsigned CNT_BITS = 3,
    parameter unsigned GHR_BITS = 5,
    parameter bp_t BP_TYPE_SEL = BP_BIMODAL
)(
    input  logic clk,
    input  logic rst,
    input  bp_pipe_t pipe_in,
    /* verilator lint_off UNUSEDSIGNAL */
    input  bp_comp_t bp_comp_pred, // component predictors, only for combined
    /* verilator lint_on UNUSEDSIGNAL */
    output branch_t pred
);

    //------------------------------------------------------------------------------
    // params
    localparam unsigned IDX_BITS =
        ((BP_TYPE_SEL == BP_BIMODAL) || (BP_TYPE_SEL == BP_COMBINED)) ? PC_BITS :
        (BP_TYPE_SEL == BP_GLOBAL) ? GHR_BITS :
        (BP_TYPE_SEL == BP_GSELECT) ? (GHR_BITS + PC_BITS) :
        (BP_TYPE_SEL == BP_GSHARE) ? `MAX(GHR_BITS, PC_BITS) : 'h0; //5
    localparam unsigned CNT_MAX = ((1 << CNT_BITS) - 1); //7
    localparam unsigned CNT_THR = (CNT_MAX == 1) ? CNT_MAX : (CNT_MAX >> 1); // 3

    //------------------------------------------------------------------------------
    // PHT indexing (per BP type)
    logic taken;
    assign taken = (pipe_in.br_res == B_T);

    // due to parametrization, pc or ghr might not be used for a given config
    /* verilator lint_off UNUSEDSIGNAL */
    logic [PC_BITS-1:0] pc_dec_part, pc_mem_part;
    logic [GHR_BITS-1:0] ghr;
    /* verilator lint_on UNUSEDSIGNAL */

    assign pc_dec_part = pipe_in.pc_dec[PC_BITS-1+2:0+2]; // 2 LSBs not used
    assign pc_mem_part = pipe_in.pc_mem[PC_BITS-1+2:0+2]; // 2 LSBs not used

    always_ff @(posedge clk) begin
        if (rst) ghr <= 'h0;
        else if (pipe_in.spec.resolve) ghr <= {ghr[GHR_BITS-2:0], taken};
    end

    logic [IDX_BITS-1:0] pht_idx, pht_idx_up;

    if (BP_TYPE_SEL == BP_GLOBAL) begin: gen_global_idx
    assign pht_idx = ghr;
    assign pht_idx_up = ghr; // ghr updated in the same clk as pht

    /*
    // FIXME: perf bug
    // back to back branches update late, but this adds logic on critical path
    assign pht_idx = pipe_in.spec.resolve ? {ghr[GHR_BITS-2:0], taken} : ghr;
    always_ff @(posedge clk) begin
        if (rst) pht_idx_up <= 'h0;
        else if (pipe_in.spec.enter) pht_idx_up <= pht_idx;
    end
    */

    end

    if (BP_TYPE_SEL == BP_GSHARE) begin: gen_gshare_idx
    localparam GHR_OFF = (PC_BITS > GHR_BITS) ? (PC_BITS - GHR_BITS) : 0;
    assign pht_idx = (pc_dec_part ^ (ghr << GHR_OFF));
    assign pht_idx_up = (pc_mem_part ^ (ghr << GHR_OFF));
    end

    //------------------------------------------------------------------------------
    // PHT structure & update
    logic [CNT_BITS-1:0] inc, dec;
    logic [CNT_BITS-1:0] pht_read, pht_read_up, pht_update_val;
    logic pht_update_en;

    ama_riscv_pht #(
        .IDX_BITS (IDX_BITS),
        .CNT_BITS (CNT_BITS),
        .CNT_THR (CNT_THR)
    ) pht_i(
        .clk (clk),
        .rst (rst),
        // inputs
        .idx (pht_idx),
        .idx_up (pht_idx_up),
        .update_en (pht_update_en),
        .update_val (pht_update_val),
        // outputs
        .read (pht_read),
        .read_up (pht_read_up)
    );

    if (CNT_BITS == 1) begin: gen_cnt_toggle_id
    assign inc = (!pht_read_up); // inc if 0
    assign dec = pht_read_up; // dec if 1
    end else begin: gen_cnt_wide_id
    assign inc = {{CNT_BITS-1{1'b0}}, (pht_read_up != CNT_MAX)};
    assign dec = {{CNT_BITS-1{1'b0}}, (pht_read_up != 'h0)};
    end

    if (BP_TYPE_SEL != BP_COMBINED) begin: gen_pht_up

    assign pht_update_val = taken ? (pht_read_up + inc) : (pht_read_up - dec);
    assign pht_update_en = pipe_in.spec.resolve;
    assign pred = branch_t'(pht_read >= CNT_THR);

    end else begin: gen_pht_up_comb

    bp_comp_t pred_made;
    always_ff @(posedge clk) begin
        if (rst) pred_made <= '{B_NT, B_NT};
        else if (pipe_in.spec.enter) pred_made <= bp_comp_pred;
        else if (pipe_in.spec.resolve) pred_made <= '{B_NT, B_NT};
    end

    logic bp_comp_1_hit, bp_comp_diff;
    assign bp_comp_1_hit = (pred_made.bp_1_p == pipe_in.br_res);
    assign bp_comp_diff = (pred_made.bp_1_p != pred_made.bp_2_p);
    // inc on bp1 hit, dec on bp2 hit, no change if both predict the same
    assign pht_update_val = bp_comp_1_hit ? (pht_read_up+inc) : (pht_read_up-dec);
    assign pht_update_en = (pipe_in.spec.resolve && bp_comp_diff);

    logic meta;
    assign meta = (pht_read >= CNT_THR);
    assign pred = meta ? bp_comp_pred.bp_1_p : bp_comp_pred.bp_2_p;

    end

endmodule