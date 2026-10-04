module cache#() (

  /*
    input logic in_Set_Tag;
    input logic in_Set_Data;
    input logic in_Set_Valid;
    input logic in_Set_Dirty;

    ???
  */  

    input cache_addr_fields_t physical_addr;



    input  logic [LINELEN-1:0]     FetchBuffer,       // Buffer long enough to hold entire cache line arriving from bus


    output logic [WORD_LENGTH-1:0] ReadDataWord

    
);


 logic [CACHE_NUM_SETS] [LINELEN-1:0] 


// initialize the cache to zero
initial
begin
	
end



/*  #TODO

if (memory read)
, if (address_tag == set_tag) && V = 1
    cache hits
    returns the selected data word from the cache line. 
  else
    cache miss
    clear dirty bit
    if V == 1
      cache must first evict the old line to make room for the new one. 
      Read-only caches simply replace the old line with the new one.
    else
          
      cache controller request
      cache fetch line
      cache write data and tag from fetch line, set valid bit to 1
else
  if (address_tag == set_tag) && V = 1
    cache hits
    returns the selected data word from the cache line. 
  else
    cache miss
    data arrives from the next level of the memory hierarchy,
    the cache then merges the new write data into the line at the correct word offset before writing the line into the cache memory.
    set dirty bit
    if V == 1
      cache must first evict the old line to make room for the new one. 
      write a line that has been changed (called a dirty line) to the higher level of the memory hierarchy
      pLRU logic
    else
          
      cache controller request
      cache fetch line
      cache write data and tag from fetch line, set valid bit to 1

    


Select word from cache line
  subcachelineread #(LINELEN, WORDLEN, MUXINTERVAL) subcachelineread(
    .PAdr(WordOffsetAddr), .ReadDataLine, .ReadDataWord);

 */   




/*
  if (reset)
    cache invalidated(valid bit V = 0 for all cache lines)

  if (enter sleep mode)
    write-back caches flushed
  if (wake up)  
    cache invalidated   


  if (invalidate)
    walks through cache lines 
    clears the valid bits
  if (flush)
   walks through all data cache lines
   if D = 1
    write the dirty lines to memory
    clears the dirty bits
    
   
*/







endmodule;