/* Copyright (c) 2024 Tobias Scheipel, David Beikircher, Florian Riedl
 * Embedded Architectures & Systems Group, Graz University of Technology
 * SPDX-License-Identifier: MIT
 * ---------------------------------------------------------------------
 * File: decode_stage.sv
 */



module decode_stage (
    input logic clk,
    input logic rst,

    input logic MEM_WB_RegWrite, ForwardMemToRegData_RS1, ForwardMemToRegData_RS2, Forward_ID_EX_ALU_To_ID_A, Forward_ID_EX_ALU_To_ID_B, Forward_EX_MEM_ALU_To_ID_A, Forward_EX_MEM_ALU_To_ID_B,
    input logic [ADDRESS_PORT_WIDTH-1:0] prevReadReg1, prevReadReg2, MEM_WB_WriteAddress,

    // Inputs
    input logic [31:0]  instruction_in,
    input logic [31:0]  program_counter_in,
    input forwarding::t exe_forwarding_in,
    input forwarding::t mem_forwarding_in,
    input forwarding::t wb_forwarding_in,

    // Output Registers
    output logic [31:0]   rs1_data_reg_out,
    output logic [31:0]   rs2_data_reg_out,
    output logic [31:0]   program_counter_reg_out,
    output instruction::t instruction_reg_out,

    // Pipeline control
    input  pipeline_status::forwards_t  status_forwards_in,
    output pipeline_status::forwards_t  status_forwards_out,
    input  pipeline_status::backwards_t status_backwards_in,
    output pipeline_status::backwards_t status_backwards_out,
    input  logic [31:0] jump_address_backwards_in,
    output logic [31:0] jump_address_backwards_out
);



    RegisterFile RF(.CLK(CLK), 
                  .Reset(Reset), 
                  .RegWrite(MEM_WB_RegWrite), 
                  .ReadReg1(prevReadReg1), 
                  .ReadReg2(prevReadReg2),
                  .WriteAddress(MEM_WB_WriteAddress),
                  .WriteData(WriteData),
                  .ReadData1(iReadData1),
                  .ReadData2(iReadData2)
                  );

endmodule
