module cache#() (

    input logic in_Set_Tag;
    input logic in_Set_Data;
    input logic in_Set_Valid;
    input logic in_Set_Dirty;
    input logic [PHYSICAL_ADDRESS_LENGTH -1 :0] physical_addr;
    
);




/*  #TODO

Select word from cache line
  subcachelineread #(LINELEN, WORDLEN, MUXINTERVAL) subcachelineread(
    .PAdr(WordOffsetAddr), .ReadDataLine, .ReadDataWord);

 */   


endmodule;