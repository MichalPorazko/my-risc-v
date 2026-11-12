


/*

    POTENTIAL 1RW1R SRAM macro usage !!! 

*/



module dcache()(

    input logic [WORD_LENGTH-1:0] WriteData,
    input  logic [(WORDLEN-1)/8:0] ByteMask,          // Which bytes to write (D$ only)

    input  logic [1:0]             CacheRWEnable,           // [1] Read, [0] Write



);




endmodule

module dcache_core #(
    parameter int unsigned PA_W = 32, DATA_W = 32, BEAT_W = 32,
    parameter int unsigned WAYS = 4, LINE_BYTES = 32
) (
    input logic clk,
    input logic reset,
    cache_cpu_if.responder cpu,
    cache_mem_if.requester mem

    set_offset_t stage1addr;



);
    
    dcache_way_t [clog2(NUMBER_OF_WAYS)-1:0]   cache_ways;
    logic                          hit;

    cache_set_index_t setOfTag, setOfData, setOfLRU, ;


    cache_set_index_t setToRead;


    //Modules
    cache_LRU lru;

    //memo
    ram_memory data_memo;
    ram_memory tag_memo;

    //status bits
    logic [NUMBER_OF_SETS-1:0] dirty_bits;
    logic [NUMBER_OF_SETS-1:0] valid_bits;


    



    //functions
        //automatic is needed??
        //https://chipverify.com/systemverilog/systemverilog-functions
        function automatic () flush_cache_funct

            integer i, j;

            for (i = 0; i< NUMBER_OF_SETS; i++) begin
                for (j = 0; j < NUMBER_OF_WAYS; j++) begin
                    
                    if (dirty_bits[i])
                    //Words read from the bus accumulate in the fetch buffer until the full cache line is ready to write to the cache.
                    // Words are written to the bus one at a time over ReadDataWord.
                
                    mem = {data_memo[i], tag_memo[i]};     

                end

                

            end

        endfunction
 

    ram1p1rwe #(
        .USE_SRAM(P.USE_SRAM),
        .DEPTH(NUMSETS), 
        .WIDTH(TAGLEN))
    CacheTagMem(
        .clk, 
        .ce(CacheEn),
        .addr(CacheSetTag),
        .dout(ReadTag),
        .din(PAdr[PA_BITS-1:OFFSETLEN+INDEXLEN]),
        .we(SetValidEN));

    ram2p1r1wbe #(
        .USE_SRAM(P.USE_SRAM),
        .DEPTH(NUMSETS), 
        .WIDTH(TAGLEN))
    CacheTagMem(    
  input  logic                     clk,
  input  logic                     ce1, ce2,
  input  logic [$clog2(DEPTH)-1:0] ra1,
  input  logic [WIDTH-1:0]         wd2,
  input  logic [$clog2(DEPTH)-1:0] wa2,
  input  logic                     we2,
  input  logic [(WIDTH-1)/8:0]     bwe2,
  output logic [WIDTH-1:0]         rd1
);    
    
    
    always_ff @(posedge clk)
        //cache invalidate
        if (reset)
            cache.lines.meta.common.valid = 0;
        else begin
            if (cpu.req_write) begin

                
            end else begin



            end
        end        


    always_ff @(posedge clk)
        if (cpu.req_addr.addr_tag == line’s tag match and that line is valid)
            hit = 1'b1;
            cpu.rsp_rdata = cache.lines[cpu.req_addr.line_offset.word_offset]
        else
            if (lru.victim.valid && lru.victim.dirty)
                //writeback


        
        if (cpu.InvalidateCache)
            cache.lines.meta.common.valid = 0;
            if (cache.lines.meta.dirty)
                //write content higher level memory



    always_ff@(negedge clk)
        //During the Address stage, the least significant bits of NextAdr (NextSet) set up before the clock edge, indicating which set to read
        AddressStageAddr.set_index = req_addr.set_index;


    always_ff@(posedge clk)
    //During the Data stage, the cache reads the ways
        DataStageAddr.set_index = AddressStageAddr.set_index;
        if (line is walid)
        if (cpu.req_addr.addr_tag == line’s tag)
            hit = 1'b1;
            if(cpu.req_write)
                //cache uses PAdr (Set), WriteData, and ByteMask to write part of a line to the way on the next clock edge
                cache[cpu.req_addr.set_index].lines[]
            else
                cpu.rsp_rdata = cache.lines[cpu.req_addr.line_offset.word_offset]
        else
            cpu.CacheStall = 1'b1;




    always_ff@(posedge clk)
        if(cpu.Stall)
            //When the hazard unit stalls the pipeline, the chip enable is turned off, so the cache retains its output.
            sram_mem.ce = 1'b0;


    /*
        logic choose way
    */        






endmodule
