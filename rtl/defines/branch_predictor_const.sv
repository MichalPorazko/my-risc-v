
typedef enum logic {
    Branch_Not_Taken = 1'b0,
    Branch_Taken = 1'b1
} branch_t;

typedef struct packed {
    logic enter;
    logic exec_n;
    logic resolve;
    logic wrong;
    logic active;
} spec_exec_t; 

typedef struct packed {
    arch_width_t pc_dec;
    arch_width_t pc_mem;
    spec_exec_t spec;
    branch_t br_res;
} bp_pipe_t; // pipeline signals to branch predictor

typedef struct packed {
    branch_t bp_1_p;
    branch_t bp_2_p;
} bp_comp_t;


parameter int BHT_ENTRIES = 64;
parameter int INDEX_WIDTH    = $clog2(BHT_ENTRIES);
parameter int RAS_DEPTH   = 4;
parameter int TAG_WIDTH      = ARCH_WIDTH - INDEX_WIDTH;

typedef enum logic [1:0] {
    CF_BRANCH,
    CF_JAL,
    CF_JALR,
    CF_RETURN
} cf_type_t;


`define BP_TWOBIT       (32'd0)
`define BP_GSHARE       (32'd1)
`define BP_GLOBAL       (32'd2)
`define BP_GSHARE_BASIC (32'd3)
`define BP_GLOBAL_BASIC (32'd4)
`define BP_LOCAL_BASIC  (32'd5)
`define BP_LOCAL_AHEAD  (32'd6)
`define BP_LOCAL_REPAIR (32'd7)


 function [INDEX_WIDTH-1:0] BHT_index;
      input [ARCH_WIDTH:0] PC;
      BHT_index = PC[INDEX_WIDTH+1:2];
   endfunction

   function [1:0] incdec_sat;
      input [1:0] prev;
      input dir;
      incdec_sat = 
 	   {dir, prev} == 3'b000 ? 2'b00 :
           {dir, prev} == 3'b001 ? 2'b00 :
	   {dir, prev} == 3'b010 ? 2'b01 :
	   {dir, prev} == 3'b011 ? 2'b10 :		
	   {dir, prev} == 3'b100 ? 2'b01 :
	   {dir, prev} == 3'b101 ? 2'b10 :
	   {dir, prev} == 3'b110 ? 2'b11 :
	                           2'b11 ;
   endfunction;


BranchD, BranchE,
  input  logic             JumpD, JumpE,
  output logic             BranchM, BranchW,
  output logic             JumpM, JumpW,
  output logic             CallD, CallE, CallM, CallW,
  output logic             ReturnD, ReturnE, ReturnM, ReturnW,
  input  logic             BTBCallF, BTBReturnF, BTBJumpF, BTBBranchF,
  output logic             BPCallF, BPReturnF, BPJumpF, BPBranchF,
