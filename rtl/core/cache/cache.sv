module cache#() (

    input logic in_Set_Tag;
    input logic in_Set_Data;
    input logic in_Set_Valid;
    input logic in_Set_Dirty;
    input logic [PHYSICAL_ADDRESS_LENGTH -1 :0] physical_addr;



    input  logic [LINELEN-1:0]     FetchBuffer,       // Buffer long enough to hold entire cache line arriving from bus
    
);


 logic [CACHE_NUM_SETS] [LINELEN-1:0] 


/*  #TODO

Select word from cache line
  subcachelineread #(LINELEN, WORDLEN, MUXINTERVAL) subcachelineread(
    .PAdr(WordOffsetAddr), .ReadDataLine, .ReadDataWord);

 */   


endmodule;