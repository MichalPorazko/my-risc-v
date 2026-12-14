`timescale 1ns/1ps
// Negative tests must terminate at the named contract assertion.
module tb_axil_counter_invalid;
    logic clk = 0;
    always #5 clk = !clk;
    logic rst = 1, inc = 0, dec = 0;
    logic count, full, empty, capacity;
    axil_pending_counter #(.MAX_PENDING(1)) dut (
        .clk_i(clk), .rst_i(rst), .inc_i(inc), .dec_i(dec),
        .count_o(count), .full_o(full), .empty_o(empty), .can_accept_o(capacity)
    );
    initial begin
        @(negedge clk); rst = 0;
        if ($test$plusargs("overflow")) begin
            inc = 1;
            repeat (2) @(posedge clk);
        end else begin
            dec = 1;
            @(posedge clk);
        end
        #1;
        $fatal(1, "Expected contract assertion did not fire");
    end
endmodule
