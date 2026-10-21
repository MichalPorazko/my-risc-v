// Shared cache STORAGE and ADDRESS SELECTION only. Not a functioning cache yet.
// No hit/miss FSM, CPU handshake, translator, replacement policy or AXI engine.
// The caller owns NextSet/PAdr timing, request validity, permissions and kills.
module cache import cache_pkg::*; (
    input logic clk_i, rst_ni,
    input cache_early_addr_t NextSet,
    input cache_addr_fields_t PAdr,
    input cache_set_index_t MaintenanceSet,
    input cache_array_select_t select_i,
    input cache_storage_cmd_t cmd_i,
    input cache_plru_cmd_t plru_cmd_i,
    output cache_array_indices_t array_index_o,
    output cache_storage_read_t read_o,
    output cache_plru_read_t plru_read_o
);
    cache_set_index_t CacheSetTag, CacheSetData, CacheSetLRU;
    cache_plru_cmd_t effective_plru_cmd;

    // These are addresses driven *before* an edge, not pipeline registers.
    always_comb begin
        case (select_i.tag_source)
            SET_FROM_NEXT:        CacheSetTag = NextSet.set_index;
            SET_FROM_CURRENT:     CacheSetTag = PAdr.set_index;
            SET_FROM_MAINTENANCE: CacheSetTag = MaintenanceSet;
            default:              CacheSetTag = '0;
        endcase
        case (select_i.data_source)
            SET_FROM_NEXT:        CacheSetData = NextSet.set_index;
            SET_FROM_CURRENT:     CacheSetData = PAdr.set_index;
            SET_FROM_MAINTENANCE: CacheSetData = MaintenanceSet;
            default:              CacheSetData = '0;
        endcase
        case (select_i.plru_source)
            SET_FROM_NEXT:        CacheSetLRU = NextSet.set_index;
            SET_FROM_CURRENT:     CacheSetLRU = PAdr.set_index;
            SET_FROM_MAINTENANCE: CacheSetLRU = MaintenanceSet;
            default:              CacheSetLRU = '0;
        endcase
        effective_plru_cmd = plru_cmd_i;
        effective_plru_cmd.clear_all = plru_cmd_i.clear_all | cmd_i.invalidate_all;
    end
    assign array_index_o.tag_set  = CacheSetTag;
    assign array_index_o.data_set = CacheSetData;
    assign array_index_o.plru_set = CacheSetLRU;

    for (genvar w = 0; w < NUMBER_OF_WAYS; w++) begin : gen_ways
        cache_way way_i (
            .clk_i(clk_i), .rst_ni(rst_ni),
            .tag_set_i(CacheSetTag), .data_set_i(CacheSetData),
            .tag_read_i(cmd_i.tag_read), .data_read_i(cmd_i.data_read),
            .tag_write_i(cmd_i.tag_write[w]), .data_write_i(cmd_i.data_write[w]),
            .tag_wdata_i(cmd_i.tag_wdata), .data_wdata_i(cmd_i.data_wdata),
            .data_byte_enable_i(cmd_i.data_byte_enable),
            .invalidate_all_i(cmd_i.invalidate_all),
            .valid_write_set_i(cmd_i.valid_write_set),
            .valid_write_i(cmd_i.valid_write[w]), .valid_wdata_i(cmd_i.valid_wdata[w]),
            .tag_rdata_o(read_o.tags[w]), .data_rdata_o(read_o.lines[w]),
            .valid_rdata_o(read_o.valid[w])
        );
    end
    cache_plru_array replacement_storage_i (
        .clk_i(clk_i), .rst_ni(rst_ni), .read_set_i(CacheSetLRU),
        .cmd_i(effective_plru_cmd), .read_o(plru_read_o)
    );

    // Row labels and one-cycle read notifications follow the SRAM read boundary.
    // They are NOT CPU response-valid signals. Held data is unchanged on no-read.
    always_ff @(posedge clk_i) begin
        if (!rst_ni || cmd_i.invalidate_all) begin
            read_o.tag_read_valid  <= 1'b0;
            read_o.data_read_valid <= 1'b0;
            read_o.tag_set         <= '0;
            read_o.data_set        <= '0;
        end else begin
            read_o.tag_read_valid  <= cmd_i.tag_read;
            read_o.data_read_valid <= cmd_i.data_read;
            if (cmd_i.tag_read) read_o.tag_set <= CacheSetTag;
            if (cmd_i.data_read) read_o.data_set <= CacheSetData;
        end
    end
`ifndef SYNTHESIS
    initial begin
        assert (NUMBER_OF_SETS >= 2 && (NUMBER_OF_SETS & (NUMBER_OF_SETS-1)) == 0)
            else $fatal(1, "sets must be a power of two >= 2");
        assert (NUMBER_OF_WAYS >= 2 && (NUMBER_OF_WAYS & (NUMBER_OF_WAYS-1)) == 0)
            else $fatal(1, "tree-pLRU geometry requires power-of-two ways >= 2");
        assert (LINE_BYTE_LENGTH >= 2*WORD_BYTES && (LINE_BYTE_LENGTH & (LINE_BYTE_LENGTH-1)) == 0)
            else $fatal(1, "line must be power-of-two bytes with at least two words");
        assert (EARLY_ADDRESS_LENGTH <= mmu_pkg::PAGE_OFFSET_BITS)
            else $fatal(1, "VIPT early index extends outside the untranslated page offset");
        assert ($bits(cache_addr_fields_t) == PHYSICAL_ADDRESS_LENGTH)
            else $fatal(1, "physical address layout width mismatch");
    end
`endif
endmodule
