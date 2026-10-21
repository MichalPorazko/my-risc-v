// Common tag/data/valid storage for ONE WAY, across ALL sets.
// Behavioral single-port SRAM-compatible read timing; not a PDK macro mapping.
// There is deliberately no I-cache/D-cache mode switch and no dirty array here.
module cache_way import cache_pkg::*; (
    input logic clk_i, rst_ni,
    input cache_set_index_t tag_set_i, data_set_i,
    input logic tag_read_i, data_read_i,
    input logic tag_write_i, data_write_i,
    input cache_tag_t tag_wdata_i,
    input cache_line_data_t data_wdata_i,
    input cache_line_byte_mask_t data_byte_enable_i,
    input logic invalidate_all_i,
    input cache_set_index_t valid_write_set_i,
    input logic valid_write_i, valid_wdata_i,
    output cache_tag_t tag_rdata_o,
    output cache_line_data_t data_rdata_o,
    output logic valid_rdata_o
);
    cache_tag_t       tag_array  [NUMBER_OF_SETS];
    cache_line_data_t data_array [NUMBER_OF_SETS];
    logic [NUMBER_OF_SETS-1:0] valid_bits_q;

    // The clock boundary lives HERE, not in the combinational tag_set_i mux.
    // No reset loop over tag/data arrays: reset invalidates their metadata.
    // Read outputs hold when not read, including on a write edge.
    always_ff @(posedge clk_i) begin
        if (rst_ni && !invalidate_all_i) begin
            if (tag_write_i) tag_array[tag_set_i] <= tag_wdata_i;
            else if (tag_read_i) tag_rdata_o <= tag_array[tag_set_i];
            if (data_write_i) begin
                for (int b = 0; b < LINE_BYTE_LENGTH; b++) begin
                    if (data_byte_enable_i[b])
                        data_array[data_set_i][8*b +: 8] <= data_wdata_i[8*b +: 8];
                end
            end else if (data_read_i) data_rdata_o <= data_array[data_set_i];
        end
    end

    // One bit per set in this way, selected by a SET_LENGTH-bit address.
    // Separate metadata read/write indices permit an older update and a newer
    // lookup. Same-edge same-row read observes the NEW status (explicit bypass).
    always_ff @(posedge clk_i) begin
        if (!rst_ni || invalidate_all_i) begin
            valid_bits_q  <= '0;
            valid_rdata_o <= 1'b0;
        end else begin
            if (valid_write_i) valid_bits_q[valid_write_set_i] <= valid_wdata_i;
            if (tag_read_i) begin
                if (valid_write_i && valid_write_set_i == tag_set_i)
                    valid_rdata_o <= valid_wdata_i;
                else valid_rdata_o <= valid_bits_q[tag_set_i];
            end
        end
    end

`ifndef SYNTHESIS
    always @(posedge clk_i) begin
        if (rst_ni && !invalidate_all_i) begin
            assert (!(tag_read_i && tag_write_i)) else $fatal(1, "tag SRAM port conflict");
            assert (!(data_read_i && data_write_i)) else $fatal(1, "data SRAM port conflict");
        end
    end
`endif
endmodule
