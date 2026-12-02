

module cache_FSM#(

)(

);

    cache_state_t State, NextState;

    process(Clk) is
        begin
            if rising_edge(Clk) then
                if nRst = '0' then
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


        
            end case;
    end process;


    assign CacheEn = (~Stall | FlushCache | AnyMiss ) | (CurrState != STATE_ACCESS) | reset; // exclusion-tag: dcache CacheEn


endmodule