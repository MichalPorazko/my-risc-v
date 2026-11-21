

module Arbiter(parameter number_masters, number_slaves = 0)
(
    input  wire                     clk,
    input  wire                     rst,

    input  wire [number_masters-1:0]         request,
    input  wire [PORTS-1:0]         acknowledge,

    output wire [number_masters-1:0]         grant_o,
    output wire                     grant_valid,
    output wire [$clog2(PORTS)-1:0] grant_encoded
);

logic pointer_reg, next_pointer_reg;

reg [PORTS-1:0] grant_reg = 0, grant_next;
reg grant_valid_reg = 0, grant_valid_next;
reg [$clog2(PORTS)-1:0] grant_encoded_reg = 0, grant_encoded_next;



/*
    some master
    grant[0] = |grant[0] any of the salves

*/




endmodule