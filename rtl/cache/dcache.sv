

module dcache()(

    input logic [WORD_LENGTH-1:0] WriteData,
    input  logic [(WORDLEN-1)/8:0] ByteMask,          // Which bytes to write (D$ only)

    input  logic [1:0]             CacheRWEnable,           // [1] Read, [0] Write



);




endmodule
