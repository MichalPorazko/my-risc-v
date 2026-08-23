module fifo #(
    parameter bit          FallThrough = 1'b0, // fifo is in fall-through mode
    parameter int unsigned DataWidth   = 32,   
    parameter int unsigned Depth       = 8,    
)(

);

    reg [$clog2(DEPTH)-1:0]   wptr;
    reg [$clog2(DEPTH)-1:0]   rptr;

    


endmodule  