package instruction

typedef logic [2:0] fn3_t;  // funct3
typedef logic [6:0] fn7_t;  // funct7
typedef logic [11:7] rd_t;
typedef logic [4:0] rs1_t;
typedef logic [4:0] rs2_t;



typedef enum logic [4:0] {
    IP_LOAD     = 5'b00000,
    IP_ALU_IMM  = 5'b00100,
    IP_AUIPC    = 5'b00101,
    IP_MISC_MEM = 5'b00011,
    IP_STORE    = 5'b01000,
    IP_ALU_REG  = 5'b01100,
    IP_LUI      = 5'b01101,
    IP_BRANCH   = 5'b11000,
    IP_JALR     = 5'b11001,
    IP_JAL      = 5'b11011,
    IP_SYSTEM   = 5'b11100
} instr_type;

typedef enum logic funct3 {
    ADD   = 3'b000,  // funct7[5] ? SUB : ADD
    SL    = 3'b001,  //
    SLT   = 3'b010,  //
    SLTU  = 3'b011,  //
    XOR   = 3'b100,  //
    SR    = 3'b101,  // funct7[5] ? SRA : SRL
    OR    = 3'b110,  //
    AND   = 3'b111   //
} fn3_alu_et;


typedef enum logic funct3 {
  LB  = 3'b000,  // RV32I RV64I RV128I
  LH  = 3'b001,  // RV32I RV64I RV128I
  LW  = 3'b010,  // RV32I RV64I RV128I
  LBU = 3'b100,  // RV32I RV64I RV128I
  LHU = 3'b101,  // RV32I RV64I RV128I
} fn3_ld_itype;

typedef enum logic funct3 {
  SB  = 3'b000,  // RV32I RV64I RV128I
  SH  = 3'b001,  // RV32I RV64I RV128I
  SW  = 3'b010,  // RV32I RV64I RV128I
} fn3_st;

typedef enum logic funct3 {
  BEQ  = 3'b000,  //     equal
  BNE  = 3'b001,  // not equal
  BLT  = 3'b100,  // less    then            signed
  BGE  = 3'b101,  // greater then or equal   signed
  BLTU = 3'b110,  // less    then          unsigned
  BGEU = 3'b111   // greater then or equal unsigned
} fn3_bran;

typedef enum logic funct3 {
  CSRRW  = 3'b001,  //
  CSRRS  = 3'b010,  //
  CSRRC  = 3'b011,  //
  CSRRWI = 3'b101,  //
  CSRRSI = 3'b110,  //
  CSRRCI = 3'b111   //
} fn3_csr_et;




typedef struct packed {
    register_type_t register_type;
} csr_imm;

typedef enum logic[31:30]{
    standard_read_register = 2'b00,
    standard_write_register = 2'b01,
    read_only_register = 2'b11
} register_type_t; 

typedef enum logic[29:28] {
    U_mode = 2'b00,
    S_mode = 2'b01,
    M_mode = 2'b11
} mode_type_t;



typedef instruction;
typedef struct packed instruction {                               fn7_t funct7; rs2_t rs2; rs1_t rs1; fn3_t funct3; rd_t rd     ; instr_type i_type;} instrction_r ;  // Register
typedef struct packed instruction {logic [11:00] imm_11_0;                                       rs1_t rs1; fn3_t funct3; rd_t rd     ; instr_type i_type;} instrction_i ;  // Immediate
typedef struct packed instruction {logic [11:05] imm_11_5;                      rs2_t rs2; rs1_t rs1; fn3_t funct3; logic [4:0] imm_4_0; instr_type i_type;} instrction_s ;  // Store
typedef struct packed instruction {logic [12:12] imm_12; logic [10:5] imm_10_5; rs2_t rs2; rs1_t rs1; fn3_t funct3; logic [4:1] imm_4_1; logic [11:11] imm_11; instr_type i_type;} instrction_b ;  // Branch
typedef struct packed instruction {logic [31:12] imm_31_12;                                                                     rd_t rd     ; instr_type i_type;} instrction_u ;  // Upper immediate
typedef struct packed instruction {logic [20:20] imm_20; logic [10:1] imm_10_1; logic [11:11] imm_11; logic [19:12] imm_19_12;  rd_t rd     ; instr_type i_type;} instrction_j ;  // Jump

typedef struct packed instruction {logic [31:20] csr; rs1_t rs1; fn3_t funct3;  rd_t rd     ; instr_type i_type;} instrction_csr ;  

typedef logic signed [31:0] imm_t;
typedef logic unsigned [31:0] immu_t;

  // I-immediate (ALU, load offset)
typedef enum imm_t{
    imm_i_f = imm_t'($signed({instruction_i.op.imm_11_0}));
 } imm_i_f;

  // S-immediate (store offset)
  typedef enum imm_t {
    imm_s_f = imm_t'($signed({instrction_s.op.imm_11_5, instrction_s.op.imm_4_0}));
  } imm_s_f;

  // B-immediate (branch offset)
  typedef enum imm_t {
    imm_b_f = imm_t'($signed({instruction_b.op.imm_12, instruction_b.op.imm_11, instruction_b.op.imm_10_5, instruction_b.op.imm_4_1, 1'b0}));
  } imm_b_f;

  // U-immediate (ALU upper)
  typedef enum imm_t {
    imm_u_f = imm_t'($signed({instruction_u.op.imm_31_12, 12'h000}));
  } imm_u_f;

  // J-immediate (ALU jump)
  typedef enum imm_t {
    imm_j_f = imm_t'($signed({instruction_j.op.imm_20, instruction_j.op.imm_19_12, instruction_j.op.imm_11, instruction_j.op.imm_10_1, 1'b0}));
  } imm_u_j;

typedef struct packed {
    logic         rd;   // write enable register destination
    logic         rs1;  // read  enable register source 1
    logic         rs2;  // read  enable register source 2
} gpr_ena_t;  


parameter logic [2:0] FN3_PRIV = 3'h0;
parameter logic [2:0] FN3_PRIVM = 3'h4; // hypervisor insts

typedef enum logic [11:0] {
    SYSTEM_FN12_ECALL = 12'h0,
    SYSTEM_FN12_EBREAK = 12'h1,
    SYSTEM_FN12_SRET = 12'h102,
    SYSTEM_FN12_MRET = 12'h302,
    SYSTEM_FN12_WFI = 12'h105
} system_fn12_t;

typedef [31:0] mcause_t;
typedef struct packed {
    logic pend;
    mcause_t cause;
} exception_t;


typedef struct packed {
    instruction_purpose_t purpose;
    op::t op;
    imm_t immediate;
    csr::t csr;

    logic [4:0] rd;
    logic [4:0] rs1;
    logic [4:0] rs2;
    gpr_ena_t gpr;  // GPR read write enable for {rd, rs1, rs2}

    logic illegal_inst;

    exception_t xcpt;

    


} dec_inst_t;

function automatic dec_inst_t dec32(instruction instr);

    case (instr.i_type)

        IP_LOAD: begin

            dec32.gpr = '{'1, '1, '0};
            dec32.rd = instr.rd;
            dec32.rs1 = instr.rs1;
            dec32.op =  fn3_ld_itype(instr.funct3);
            dec32.immediate = imm_i_f;
            illegal_inst = (
                (fn3 == 3'h3) || (fn3 == 3'h6) || (fn3 == 3'h7)
            );


        end

        IP_ALU_IMM: begin
            dec32.gpr = '{'1, '1, '1};
        end

        IP_AUIPC: begin
            dec32.gpr = '{'1, '0, '0};
        
        end

        IP_MISC_MEM:begin

        end

        IP_STORE:begin
            dec32.gpr = '{'0, '1, '1};
        end

        IP_ALU_REG:begin
            dec32.gpr = '{'1, '1, '1};
            illegal_inst = !(
                (fn7 == 7'h0) || // rv32i
                ((fn7 == 7'h20) && ((fn3 == 3'h0) || (fn3 == 3'h5))) || // rv32i
                (fn7 == 7'h1) || // rv32m
                ((fn7 == 7'h5) && fn3[2]) // rv32 zbb partial
            );
            `INST_WARN_ON_ILLEGAL_INST("R_TYPE");
        end

        IP_LUI: begin
            dec32.gpr = '{'1, '0, '0};
        end

        IP_BRANCH: begin
            dec32.gpr = '{'0, '1, '1};
        end

        IP_JALR: begin
            dec32.gpr = '{'1, '1, '0};
        end
            

        IP_JAL: begin
            dec32.gpr = '{'1, '0, '0};
        end
        

        IP_SYSTEM: begin

            dec32.gpr = '{'1, '1, '0};
            if (fn3 == FN3_PRIV) begin
                // privileged: ecall/ebreak/mret/wfi
                case (fn12)
                    SYSTEM_FN12_ECALL: d.xcpt = '{pend: 1'b1, cause: MCAUSE_MACHINE_ECALL};
                    SYSTEM_FN12_EBREAK: d.xcpt = '{pend: 1'b1, cause: MCAUSE_BREAKPOINT};
                    SYSTEM_FN12_MRET: d.mret = 1'b1;
                    SYSTEM_FN12_WFI: d.wfi = 1'b1; // as nop + wfi flag
                    default: begin
                        illegal_inst = 1'b1;
                        `INST_WARN_ON_ILLEGAL_INST("SYSTEM");
                    end
                endcase
            end else if (fn3 == FN3_PRIVM) begin
                illegal_inst = 1'b1;
                `INST_WARN_ON_ILLEGAL_INST("SYSTEM");
            end else begin // zicsr
                d.csr_ctrl.en = 1'b1;
                d.csr_ctrl.re = !((fn3[1:0] == CSR_OP_RW) && !rd_nz);
                d.csr_ctrl.we = (rs1_nz || (fn3[1:0] == CSR_OP_RW));
                d.csr_ctrl.ui = fn3[2];
                d.csr_ctrl.op = csr_op_t'(fn3[1:0]);
                d.ewb_sel = EWB_SEL_CSR;
                d.rd_we = rd_nz;
                d.has_reg = '{rd: 1, rdp: 0 , rs1: !fn3[2], rs2: 0, rs3: 0};
            end
        
            
        end

    endcase    
} instruction_purpose_t;


    

endfunction







endpackage