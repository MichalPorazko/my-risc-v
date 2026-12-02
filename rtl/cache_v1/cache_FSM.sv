

module cache_FSM#(

)(

);

    cache_state_t CurrentState, NextState;

    process(Clk) is
        begin
            if rising_edge(Clk) then
                if (nRst | req_pipeline_flush) then
                    State <= S0;
        
                else
                    State <= NextState;
        
                end if;
            end if;
    end process;
    
    
    
    process(State, Condition0, Condition1) is
        begin
            NextState <= State;
        
            case State is
        
                STATE_ACCESS =>
                    if (~Hit) 
                        NextState <= STATE_FETCH;
                    elseif (~Hit && anyDirty); 
                        NextState <= STATE_WRITEBACK;
                    else
                        NextState <= STATE_FLUSH;    

                STATE_WRITEBACK =>
                    if rsp_valid 
                        NextState <= STATE_FETCH;

                STATE_FETCH => 
                    if rsp_valid
                        NextState <= STATE_WRITE_LINE;

                STATE_WRITE_LINE => 
                        NextState <= STATE_ACCESS; 



        
            end case;
    end process;

    assign CacheCommitted = (CurrState != STATE_ACCESS) & ~(READ_ONLY_CACHE & (CurrState == STATE_ADDRESS_SETUP));
    assign StallConditions = FlushCache | AnyMiss | (|CMOpM);                            // exclusion-tag: icache FlushCache
    assign CacheStall = (CurrState == STATE_ACCESS & StallConditions) | // exclusion-tag: icache StallStates
                        (CurrState == STATE_FETCH) |
                        (CurrState == STATE_WRITEBACK) |
                        (CurrState == STATE_WRITE_LINE) |  // this cycle writes the sram, must keep stalling so the next cycle can read the next hit/miss unless it's a write.
                        (CurrState == STATE_FLUSH) |
                        (CurrState == STATE_FLUSH_WRITEBACK);
    // write enables internal to cache
    assign SetValid = CurrState == STATE_WRITE_LINE |
                        (CurrState == STATE_ACCESS & CMOZeroNoEviction) |
                        (CurrState == STATE_WRITEBACK & CacheBusAck & CMOpM[CMO_ZERO]);
    assign ClearValid = (CurrState == STATE_ACCESS & (CMOpM[CMO_INVAL] | (CMOpM[CMO_FLUSH] & ~HitLineDirty))) |
                        (CurrState == STATE_WRITEBACK & CMOpM[CMO_FLUSH] & CacheBusAck);
    assign LRUWriteEn = (((CurrState == STATE_ACCESS & (AnyHit | CMOZeroNoEviction)) |
                        (CurrState == STATE_WRITE_LINE)) & ~FlushStage) |
                        (CurrState == STATE_WRITEBACK & CMOpM[CMO_ZERO] & CacheBusAck);
    // exclusion-tag-start: icache flushdirtycontrols
    assign SetDirty = (CurrState == STATE_ACCESS & (AnyUpdateHit | CMOZeroNoEviction)) |         // exclusion-tag: icache SetDirty
                        (CurrState == STATE_WRITE_LINE & (CacheRW[0])) |
                        (CurrState == STATE_WRITEBACK & (CMOpM[CMO_ZERO] & CacheBusAck));
    assign ClearDirty = (CurrState == STATE_WRITE_LINE & ~(CacheRW[0])) |   // exclusion-tag: icache ClearDirty
                        (CurrState == STATE_FLUSH & LineDirty) | // This is wrong in a multicore snoop cache protocol.  Dirty must be cleared concurrently and atomically with writeback.  For single core cannot clear after writeback on bus ack and change flushadr.  Clears the wrong set.
    // Flush and eviction controls
                        CurrState == STATE_WRITEBACK & (CMOpM[CMO_CLEAN] | CMOpM[CMO_FLUSH]) & CacheBusAck;
    assign SelVictim = (CurrState == STATE_WRITEBACK & ((~CacheBusAck & ~(CMOpM[CMO_CLEAN] | CMOpM[CMO_FLUSH])) | (CacheBusAck & CMOpM[CMO_ZERO]))) |
                        (CurrState == STATE_ACCESS & ((AnyMiss & LineDirty) | (CMOZeroNoEviction & ~Hit))) |
                        (CurrState == STATE_WRITE_LINE);
    assign SelWriteback = (CurrState == STATE_WRITEBACK & (CMOpM[CMO_CLEAN] | CMOpM[CMO_FLUSH] | ~CacheBusAck)) | // exclusion-tag: cachefsm-sel-writeback
                            (CurrState == STATE_ACCESS & AnyMiss & LineDirty);
    // coverage off -item e 1 -fecexprrow 1
    // (state is always FLUSH_WRITEBACK when FlushWayFlag & CacheBusAck)
    assign FlushAdrCntEn = (CurrState == STATE_FLUSH_WRITEBACK & FlushWayFlag & CacheBusAck) |
                            (CurrState == STATE_FLUSH & FlushWayFlag & ~LineDirty);
    assign FlushWayCntEn = (CurrState == STATE_FLUSH & ~LineDirty) |
                            (CurrState == STATE_FLUSH_WRITEBACK & CacheBusAck);
    assign FlushCntRst = (CurrState == STATE_FLUSH & FlushFlag & ~LineDirty) |
                        (CurrState == STATE_FLUSH_WRITEBACK & FlushFlag & CacheBusAck);
    // exclusion-tag-end: icache flushdirtycontrols
    // Bus interface controls
    assign CacheBusRW[1] = (CurrState == STATE_ACCESS & AnyMiss & ~LineDirty) | // exclusion-tag: icache CacheBusRCauses
                            (CurrState == STATE_FETCH & ~CacheBusAck) |
                            (CurrState == STATE_WRITEBACK & CacheBusAck & ~(|CMOpM));

    logic LoadMiss;
    assign LoadMiss = (CacheRW[1]) & ~Hit & ~InvalidateCache; // exclusion-tag: cache AnyMiss

    assign CacheBusRW[0] = (CurrState == STATE_ACCESS & LoadMiss & LineDirty) | // exclusion-tag: icache CacheBusW
                            (CurrState == STATE_WRITEBACK & ~CacheBusAck) |
                            (CurrState == STATE_FLUSH_WRITEBACK & ~CacheBusAck) |
                            (CurrState == STATE_WRITEBACK & (CMOpM[CMO_CLEAN] | CMOpM[CMO_FLUSH]) & ~CacheBusAck);

    assign SelAdrData = (CurrState == STATE_ACCESS & (CacheRW[0] | AnyMiss | (|CMOpM))) | // exclusion-tag: icache SelAdrCauses // changes if store delay hazard removed
                        (CurrState == STATE_FETCH) |
                        (CurrState == STATE_WRITEBACK) |
                        (CurrState == STATE_WRITE_LINE) |
                        resetDelay;
    assign SelAdrTag = (CurrState == STATE_ACCESS & (AnyMiss | (|CMOpM))) | // exclusion-tag: icache SelAdrTag // changes if store delay hazard removed
                        (CurrState == STATE_FETCH) |
                        (CurrState == STATE_WRITEBACK) |
                        (CurrState == STATE_WRITE_LINE) |
                        resetDelay;
    assign SelFetchBuffer = CurrState == STATE_WRITE_LINE | CurrState == STATE_ADDRESS_SETUP;
    assign CacheEn = (~Stall | StallConditions) | (CurrState != STATE_ACCESS) | reset | InvalidateCache; // exclusion-tag: dcache CacheEn


    assign tagWriteEn = (CurrentState == STATE_WRITE_LINE);
    assign dataWriteEn = (CurrentState == STATE_WRITE_LINE);

    assign setValid = (CurrentState == STATE_ACCESS & ~HitWay) |
                        (CurrentState == )

endmodule