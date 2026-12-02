

module cacheway import cvw::*; #(parameter cvw_t P,
                                 parameter PA_BITS, NUMSETS = 512, LINELEN = 256, TAGLEN = 26,
                                           OFFSETLEN = 5, INDEXLEN = 9, READ_ONLY_CACHE = 0) (
  input  logic                        clk,
  input  logic                        reset,
  input  logic                        pipelineFlushStage,     // Pipeline flush of second stage (prevent writes and bus operations)
  input  logic                        InvalidateFlushStage, // Flush of the stage issuing InvalidateCache (suppresses the invalidate)
  input  logic                        CacheEn,        // Enable the cache memory arrays.  Disable hold read data constant
  input  logic [$clog2(NUMSETS)-1:0]  CacheSetData,   // Data array set, the output of the address select mux: NextSet, PAdr, or FlushAdr
  input  logic [$clog2(NUMSETS)-1:0]  CacheSetTag,    // Tag array set, the output of the address select mux: NextSet, PAdr, or FlushAdr
  input  logic [PA_BITS-1:0]          PAdr,           // Physical address
  input  logic [LINELEN-1:0]          LineWriteData,  // Final data written to cache (D$ only)
  input  logic                        SetValid,       // Set the valid bit in the selected way and set
  input  logic                        ClearValid,     // Clear the valid bit in the selected way and set
  input  logic                        SetDirty,       // Set the dirty bit in the selected way and set
  input  logic                        SelVictim,      // Overrides HitWay Tag matching.  Selects the victim tag/data regardless of hit
  input  logic                        ClearDirty,     // Clear the dirty bit in the selected way and set
  input  logic                        FlushCache,     // [0] Use SelAdr, [1] SRAM reads/writes from FlushAdr
  input  logic                        VictimWay,      // LRU selected this way as victim to evict
  input  logic                        FlushWay,       // This way is selected for flush and possible writeback if dirty
  input  logic                        InvalidateCache, // Clear all valid bits
  input  logic [LINELEN/8-1:0]        LineByteMask,   // Final byte enables to cache (D$ only)

  output logic [LINELEN-1:0]          ReadDataLineWay, // This way's read data if valid
  output logic                        HitWay,         // This way hits
  output logic                        ValidWay,       // This way is valid
  output logic                        HitDirtyWay,    // The hit way is dirty
  output logic                        DirtyWay,       // The selected way is dirty
  output logic [TAGLEN-1:0]           TagWay);        // This way's tag if valid

  logic [NUMSETS-1:0]                 ValidBits;
  logic [NUMSETS-1:0]                 DirtyBits;
  logic [LINELEN-1:0]                 ReadDataLine;
  logic [TAGLEN-1:0]                  ReadTag;
  logic                               Dirty;
  logic                               SelectedDirty;
  logic                               SelectedWriteWordEn;
  logic [LINELEN/8-1:0]               FinalByteMask;
  logic                               SetValidEN, ClearValidEN;
  logic                               SetValidWay;
  logic                               ClearValidWay;
  logic                               SetDirtyWay;
  logic                               ClearDirtyWay;
  logic                               SelectedWay;
  logic                               InvalidateCacheDelay;



ram1p1rwe #(
        .USE_SRAM(P.USE_SRAM),
        .DEPTH(NUMSETS), 
        .WIDTH(TAGLEN))
    CacheTagMem(
        .clk, 
        .ce(CacheEn),
        .addr(CacheSetTag),
        .dout(ReadTag),
        .din(core.req_addr),
        .we(SetValidEN));


ram1p1rwbe #(.USE_SRAM(P.USE_SRAM), .DEPTH(NUMSETS), .WIDTH(P.CACHE_SRAMLEN)) 
    CacheDataMem(.clk, .ce(CacheEn), .addr(CacheSetData),
        .dout(ReadDataLine[P.CACHE_SRAMLEN*(words+1)-1:P.CACHE_SRAMLEN*words]),
        .din(LineWriteData[P.CACHE_SRAMLEN*(words+1)-1:P.CACHE_SRAMLEN*words]),
        .we(SelectedWriteWordEn), .bwe(FinalByteMask[SRAMLENINBYTES*(words+1)-1:SRAMLENINBYTES*words]));
    

    assign HitWay = ValidWay & (ReadTag == PAdr[PA_BITS-1:OFFSETLEN+INDEXLEN]);
    
    


    always_ff @(posedge clk) begin // Valid bit array,
        if (reset) ValidBits <= '0;
        if (CacheEn) begin

            ValidWay <= ValidBits[CacheSetTag];
            if (InvalidateCache) 
                ValidBits <= '0; // exclusion-tag: dcache invalidateway
            
            else if (SetValidEN)
                ValidBits[CacheSetData] <= SetValidWay;

            else if (ClearValidEN)
                ValidBits[CacheSetData] <= '0; // exclusion-tag: icache ClearValidBits

        end
    end


    always_ff @(posedge clk) begin
        
      if (CacheEn) begin
        Dirty <= DirtyBits[CacheSetTag];
        
        if ((SetDirtyWay | ClearDirtyWay) & ~FlushStage) begin
          DirtyBits[CacheSetData] <= SetDirtyWay; // exclusion-tag: cache UpdateDirty
          
          if (CacheSetData == CacheSetTag)
            Dirty <= SetDirtyWay;
          else 
            Dirty <= DirtyBits[CacheSetTag];
        end
      end
    end


endmodule