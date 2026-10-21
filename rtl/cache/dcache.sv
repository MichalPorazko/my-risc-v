// Data-cache storage shell: common arrays plus D-cache-only dirty bits.
// The future controller must coordinate data/tag/status updates and clean dirty
// lines before a destructive invalidate. No writeback or CPU store protocol here.
module dcache import cache_pkg::*; (
    input logic clk_i, rst_ni,
    input cache_early_addr_t NextSet,
    input cache_addr_fields_t PAdr,
    input cache_set_index_t MaintenanceSet,
    input cache_array_select_t select_i,
    input cache_storage_cmd_t cmd_i,
    input cache_dirty_cmd_t dirty_cmd_i,
    input cache_plru_cmd_t plru_cmd_i,
    output cache_array_indices_t array_index_o,
    output cache_storage_read_t read_o,
    output cache_way_mask_t dirty_read_o,
    output cache_plru_read_t plru_read_o
);
    // [way][set]: 4 x 64 bits, not four 6-bit addresses.
    logic [NUMBER_OF_WAYS-1:0][NUMBER_OF_SETS-1:0] dirty_bits_q;
    cache storage_i (
        .clk_i(clk_i), .rst_ni(rst_ni), .NextSet(NextSet), .PAdr(PAdr),
        .MaintenanceSet(MaintenanceSet), .select_i(select_i), .cmd_i(cmd_i),
        .plru_cmd_i(plru_cmd_i), .array_index_o(array_index_o),
        .read_o(read_o), .plru_read_o(plru_read_o)
    );
    // Read dirty state with the TAG row, even when the DATA row serves an older
    // store. Its registered output is aligned with read_o.tags/read_o.valid.
    always_ff @(posedge clk_i) begin
        if (!rst_ni || cmd_i.invalidate_all) begin
            dirty_bits_q <= '0;
            dirty_read_o <= '0;
        end else begin
            for (int w = 0; w < NUMBER_OF_WAYS; w++) begin
                if (dirty_cmd_i.write_enable[w])
                    dirty_bits_q[w][dirty_cmd_i.write_set] <= dirty_cmd_i.write_data[w];
                if (cmd_i.tag_read) begin
                    if (dirty_cmd_i.write_enable[w] && dirty_cmd_i.write_set == array_index_o.tag_set)
                        dirty_read_o[w] <= dirty_cmd_i.write_data[w];
                    else dirty_read_o[w] <= dirty_bits_q[w][array_index_o.tag_set];
                end
            end
        end
    end
endmodule
