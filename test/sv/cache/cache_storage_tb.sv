`timescale 1ns/1ps
module cache_storage_tb;
    import mmu_pkg::*;
    import cache_pkg::*;
    logic clk = 1'b0;
    always #5 clk = ~clk;
    logic rst_n = 1'b0;
    cache_early_addr_t early;
    cache_addr_fields_t physical;
    cache_set_index_t maintenance;
    cache_array_select_t selection;
    cache_storage_cmd_t cmd, icmd;
    cache_dirty_cmd_t dirty_cmd;
    cache_plru_cmd_t plru_cmd;
    cache_array_indices_t indices, iindices;
    cache_storage_read_t result_d, result_i;
    cache_way_mask_t dirty;
    cache_plru_read_t plru_d, plru_i;
    cache_line_data_t expected [NUMBER_OF_WAYS];
    cache_addr_fields_t fields;
    sv32_vaddr_fields_t va_fields;
    sv32_paddr_fields_t pa_fields;
    sv32_pte_t pte;
    sv32_satp_t satp;
    logic [31:0] encoding;
    paddr_t address;
    int checks = 0;

    dcache dut (
        .clk_i(clk), .rst_ni(rst_n), .NextSet(early), .PAdr(physical),
        .MaintenanceSet(maintenance), .select_i(selection), .cmd_i(cmd),
        .dirty_cmd_i(dirty_cmd), .plru_cmd_i(plru_cmd), .array_index_o(indices),
        .read_o(result_d), .dirty_read_o(dirty), .plru_read_o(plru_d)
    );
    icache idut (
        .clk_i(clk), .rst_ni(rst_n), .NextSet(early), .PAdr(physical),
        .MaintenanceSet(maintenance), .select_i(selection), .cmd_i(icmd),
        .plru_cmd_i(plru_cmd), .array_index_o(iindices),
        .read_o(result_i), .plru_read_o(plru_i)
    );
    task automatic tick;
        @(posedge clk);
        #1;
    endtask
    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) $fatal(1, "%s", message);
        checks++;
    endtask
    task automatic idle_commands;
        cmd = '0;
        icmd = '0;
        dirty_cmd = '0;
        plru_cmd = '0;
    endtask
    task automatic install(input int set_number, input int way_number,
                           input cache_tag_t tag, input cache_line_data_t line);
        idle_commands();
        physical.set_index = cache_set_index_t'(set_number);
        selection.tag_source = SET_FROM_CURRENT;
        selection.data_source = SET_FROM_CURRENT;
        cmd.tag_write = cache_way_mask_t'(1 << way_number);
        cmd.data_write = cmd.tag_write;
        cmd.tag_wdata = tag;
        cmd.data_wdata = line;
        cmd.data_byte_enable = '1;
        cmd.valid_write_set = physical.set_index;
        cmd.valid_write = cmd.tag_write;
        cmd.valid_wdata = cmd.tag_write;
        icmd = cmd;
        tick();
        idle_commands();
    endtask

    initial begin
        early = '0; physical = '0; maintenance = '0; selection = '0;
        idle_commands();
        check($bits(sv32_vaddr_fields_t) == 32, "VA encoding width");
        check($bits(sv32_paddr_fields_t) == 34, "PA encoding width");
        check($bits(sv32_pte_t) == 32 && $bits(sv32_satp_t) == 32, "PTE and satp width");
        check($bits(cache_addr_fields_t) == 34, "cache physical view width");
        check(SET_LENGTH == 6 && OFFSET_LENGTH == 5 && TAG_LENGTH == 23, "geometry");
        check(CACHE_SIZE == 8192 && PLRU_STATE_BITS * NUMBER_OF_SETS == 192, "capacity");
        for (int t = 2; t <= 6; t++) begin
            address = (paddr_t'(t) * NUMBER_OF_SETS + 5) * LINE_BYTE_LENGTH;
            fields = cache_addr_fields_t'(address);
            check(fields.set_index == 5 && fields.addr_tag == cache_tag_t'(t), "same-set addresses");
            check(fields.line_offset == '0, "line-aligned offsets");
        end
        va_fields = sv32_vaddr_fields_t'(32'h123450a0);
        pa_fields = sv32_paddr_fields_t'(34'h2123450a0);
        check(va_fields.page_offset == pa_fields.page_offset, "shared page offset");
        pte = '0;
        pte.ppn1 = 12'habc; pte.ppn0 = 10'h155; pte.rsw = 2'b10;
        pte.dirty = 1; pte.accessed = 1; pte.user_page = 1;
        pte.executable = 1; pte.readable = 1; pte.valid = 1;
        encoding = pte;
        check(encoding == 32'habc556db, "Sv32 PTE field positions");
        satp.mode = SATP_SV32; satp.asid = 9'h12f; satp.root_ppn = 22'h2abcde;
        encoding = satp;
        check(encoding[31] && encoding[30:22] == 9'h12f && encoding[21:0] == 22'h2abcde,
              "satp field positions");
        repeat (2) tick();
        rst_n = 1'b1;
        check(result_d.valid == '0 && dirty == '0 && plru_d.state_bits == '0, "reset metadata");

        for (int w = 0; w < NUMBER_OF_WAYS; w++) begin
            for (int b = 0; b < WORDS_PER_LINE; b++)
                expected[w][b*WORD_LENGTH +: WORD_LENGTH] = cache_word_t'(32'h11110000 + w);
            install(5, w, cache_tag_t'(w+2), expected[w]);
        end
        install(9, 1, cache_tag_t'(55), '1);
        selection = '0;
        early.set_index = 5;
        cmd.tag_read = 1; cmd.data_read = 1; icmd = cmd;
        tick();
        check(result_d.tag_set == 5 && result_d.data_set == 5, "lookup row identity");
        check(result_d.valid == '1 && result_i.valid == '1, "four independent ways in set 5");
        for (int w = 0; w < NUMBER_OF_WAYS; w++) begin
            check(result_d.tags[w] == cache_tag_t'(w+2), "tag in selected set/way");
            check(result_d.lines[w] == expected[w], "line in selected set/way");
        end
        // Change SRAM input address without a clock: output still belongs to set 5.
        early.set_index = 9;
        #1;
        check(indices.tag_set == 9 && result_d.tag_set == 5 && result_d.tags[0] == 2,
              "combinational address but clocked result");
        tick();
        check(result_d.tag_set == 9 && result_d.tags[1] == 55 && result_d.valid == 4'b0010,
              "consecutive lookup at next edge");

        // Older store writes DATA set 5; younger request reads TAG set 9.
        idle_commands();
        physical.set_index = 5;
        selection.data_source = SET_FROM_CURRENT;
        cmd.tag_read = 1;
        cmd.data_write = 4'b0001;
        cmd.data_byte_enable[8] = 1;
        cmd.data_wdata[8*8 +: 8] = 8'haa;
        dirty_cmd.write_set = 5;
        dirty_cmd.write_enable = 4'b0001;
        dirty_cmd.write_data = 4'b0001;
        #1;
        check(indices.tag_set == 9 && indices.data_set == 5, "different tag/data array indices");
        tick();
        check(result_d.tag_set == 9 && dirty == '0, "dirty read belongs to younger TAG row");
        check(!result_d.data_read_valid, "a write is not a data lookup result");
        idle_commands();
        early.set_index = 5;
        selection.data_source = SET_FROM_NEXT;
        cmd.tag_read = 1; cmd.data_read = 1; icmd = cmd;
        expected[0][8*8 +: 8] = 8'haa;
        tick();
        check(result_d.lines[0] == expected[0] && dirty == 4'b0001, "byte store and dirty update");
        check(result_i.lines[0][8*8 +: 8] == 8'h00, "I-cache did not receive CPU store");

        // Metadata same-row forwarding: newer lookup must see the update.
        cmd.data_read = 0; icmd = '0;
        cmd.valid_write_set = 5; cmd.valid_write = 4'b0100; cmd.valid_wdata = '0;
        dirty_cmd.write_set = 5; dirty_cmd.write_enable = 4'b0001; dirty_cmd.write_data = '0;
        tick();
        check(result_d.valid == 4'b1011 && dirty == '0, "valid/dirty write forwarding");

        idle_commands();
        early.set_index = 9;
        plru_cmd.read_enable = 1;
        plru_cmd.write_enable = 1; plru_cmd.write_set = 5; plru_cmd.write_state = 3'b101;
        tick();
        check(plru_d.read_set == 9 && plru_d.state_bits == 0, "PLRU independent read/write sets");
        early.set_index = 5;
        plru_cmd.write_state = 3'b110;
        tick();
        check(plru_d.read_valid && plru_d.state_bits == 3'b110, "PLRU same-set forwarding");
        idle_commands(); early.set_index = 9;
        tick();
        check(!plru_d.read_valid && plru_d.read_set == 5 && plru_d.state_bits == 3'b110,
              "PLRU holds its read output when disabled");

        // An invalidate has priority over simultaneous writes, without clearing data RAM.
        cmd.invalidate_all = 1; cmd.valid_write = '1; cmd.valid_wdata = '1;
        cmd.valid_write_set = 5; icmd = cmd;
        dirty_cmd.write_enable = '1; dirty_cmd.write_data = '1; dirty_cmd.write_set = 5;
        plru_cmd.write_enable = 1; plru_cmd.write_set = 5; plru_cmd.write_state = '1;
        tick();
        check(result_d.valid == 0 && dirty == 0 && plru_d.state_bits == 0, "invalidate priority");
        idle_commands(); early.set_index = 5;
        cmd.tag_read = 1; cmd.data_read = 1; icmd = cmd; plru_cmd.read_enable = 1;
        tick();
        check(result_d.valid == 0 && result_i.valid == 0 && dirty == 0, "invalid after reread");
        check(result_d.tags[0] == 2 && result_d.lines[0] == expected[0], "invalidation retains RAM payload");
        check(plru_d.state_bits == 0, "PLRU reset on invalidation");
        $display("PASS: %0d directed storage/address checks", checks);
        $finish;
    end
    initial begin
        #10000;
        $fatal(1, "test timed out");
    end
endmodule
