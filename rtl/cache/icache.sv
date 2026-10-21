// Instruction-cache storage shell. Writes are full-line installations only.
// This is not yet the CPU-facing instruction cache controller.
module icache import cache_pkg::*; (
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
    cache_storage_cmd_t install_cmd;
    always_comb begin
        install_cmd = cmd_i;
        install_cmd.data_byte_enable = '1;
    end
    cache storage_i (
        .clk_i(clk_i), .rst_ni(rst_ni), .NextSet(NextSet), .PAdr(PAdr),
        .MaintenanceSet(MaintenanceSet), .select_i(select_i), .cmd_i(install_cmd),
        .plru_cmd_i(plru_cmd_i), .array_index_o(array_index_o),
        .read_o(read_o), .plru_read_o(plru_read_o)
    );
    // No dirty bits: instruction fetches do not modify the cached line.
endmodule
