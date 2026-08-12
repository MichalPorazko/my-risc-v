/***************************************************************************
* Copyright (c) 2022 Hariesh Anbalagan
* This code is licensed under MIT license (see LICENSE.txt for details)
* 
* Module: RegisterFile.sv
*
* Description:
*
* This holds the architectural register file, which contains the registers
* associated with processor to store data
***************************************************************************/

module RegisterFile
(
    output logic [XLEN-1:0]             ReadDataPort1,
    output logic [XLEN-1:0]             ReadDataPort2,
    input  logic                        clk,
    input  logic                        reset;
    input  logic                        wb_enable,
    input  logic [XLEN-1:0]             WriteDataPort,
    input  logic [ADDRESS_PORT_WIDTH-1:0]   wbRBId,
    input  logic [ADDRESS_PORT_WIDTH-1:0]   read_address_1,
    input  logic [ADDRESS_PORT_WIDTH-1:0]   read_address_2
);

    logic [XLEN-1:0]register [XLEN-1:0];

    if (wbEnable && wbRdId == rs1Id(FD_instr))
    DE_rs1 <= wbData;
else
    DE_rs1 <= RegisterBank[rs1Id(FD_instr)];

    always_comb begin: read
        if (reset) begin
            ReadDataPort1 = XLEN{1'b0};
            ReadDataPort2 = XLEN{1'b0};
        end else begin
            ReadDataPort1 = (read_address_1 == {REG_ADDR_WIDTH{1'b0}}) ? 0 : register[read_address_1];
            ReadDataPort1 = (read_address_2 == {REG_ADDR_WIDTH{1'b0}}) ? 0 : register[read_address_2];
        end
    end


    always_ff @(negedge clk_i)
    begin
        if (wb_enable == 1 && write_address_i != {REG_ADDR_WIDTH{1'b0}})
        begin
            register[write_address_i] <= write_data_i;
        end
    end

endmodule
