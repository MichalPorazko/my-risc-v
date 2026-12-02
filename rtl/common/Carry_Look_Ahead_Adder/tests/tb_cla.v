`timescale 1ns/1ps
module tb_cla;

    initial begin
        $dumpfile("build/traces/tb_cla.fst");
        $dumpvars(0, tb_cla);
        #1;
    end

    parameter BIT_WIDTH = 8;
    parameter GROUP_SIZE = 4;
    localparam LIMIT = (1 << BIT_WIDTH);

    reg [BIT_WIDTH-1:0] a, b;
    reg cin;
    wire [BIT_WIDTH-1:0] sum;
    wire carry;
    reg [BIT_WIDTH:0] expected;
    integer ai, bi, ci, errors;

    CLA_grouped #(.BIT_WIDTH(BIT_WIDTH), .GROUP_SIZE(GROUP_SIZE)) dut (
        .a(a), .b(b), .cin(cin), .sum(sum), .carry(carry)
    );

    initial begin
        errors = 0;
        for (ai = 0; ai < LIMIT; ai = ai + 1)
            for (bi = 0; bi < LIMIT; bi = bi + 1)
                for (ci = 0; ci < 2; ci = ci + 1) begin
                    a = ai; b = bi; cin = ci; #1;
                    expected = {1'b0, a} + {1'b0, b} + cin;
                    if ({carry, sum} !== expected) begin
                        $display("CLA mismatch a=%h b=%h cin=%b got=%h expected=%h",
                                 a, b, cin, {carry,sum}, expected);
                        errors = errors + 1;
                    end
                end
        if (errors != 0) $fatal(1, "tb_cla failed: %0d errors", errors);
        $display("tb_cla PASS: %0d exhaustive cases", LIMIT*LIMIT*2);
        $finish;
    end
endmodule
