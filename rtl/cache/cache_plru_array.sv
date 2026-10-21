// Storage ONLY. The separate replacement-policy module must calculate write_state.
// One 3-bit entry per set for four ways. No victim selection or tree updates here.
module cache_plru_array import cache_pkg::*; (
    input logic clk_i, rst_ni,
    input cache_set_index_t read_set_i,
    input cache_plru_cmd_t cmd_i,
    output cache_plru_read_t read_o
);
    cache_plru_state_t state_array_q [NUMBER_OF_SETS];
    always_ff @(posedge clk_i) begin
        if (!rst_ni || cmd_i.clear_all) begin
            for (int s = 0; s < NUMBER_OF_SETS; s++) state_array_q[s] <= '0;
            read_o <= '0;
        end else begin
            read_o.read_valid <= cmd_i.read_enable;
            if (cmd_i.write_enable) state_array_q[cmd_i.write_set] <= cmd_i.write_state;
            if (cmd_i.read_enable) begin
                read_o.read_set <= read_set_i;
                if (cmd_i.write_enable && cmd_i.write_set == read_set_i)
                    read_o.state_bits <= cmd_i.write_state;
                else read_o.state_bits <= state_array_q[read_set_i];
            end
        end
    end
endmodule
