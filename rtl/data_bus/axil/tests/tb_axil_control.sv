`timescale 1ns/1ps
module tb_axil_control #(
    parameter int unsigned NUM_SOURCES = 3,
    parameter int unsigned NUM_TARGETS = 2
);
    localparam int unsigned IW = (NUM_SOURCES > 1) ? $clog2(NUM_SOURCES) : 1;
    localparam int unsigned SECOND_SOURCE = (NUM_SOURCES > 1) ? 1 : 0;
    localparam int unsigned SECOND_TARGET = (NUM_TARGETS > 1) ? 1 : 0;
    function automatic logic [NUM_TARGETS-1:0][31:0] make_bases();
        for (int i = 0; i < NUM_TARGETS; i++)
            make_bases[i] = 32'h1000_0000 + 32'(i * 4096);
    endfunction
    localparam logic [NUM_TARGETS-1:0][31:0] BASES = make_bases();
    localparam logic [NUM_TARGETS-1:0][31:0] MASKS = {NUM_TARGETS{32'hffff_f000}};

    logic clk = 0;
    always #5 clk = !clk;
    logic rst;
    logic [NUM_SOURCES-1:0] rd_valid, wr_valid;
    logic [NUM_SOURCES-1:0][31:0] rd_addr, wr_addr;
    logic [NUM_TARGETS-1:0] rd_complete, wr_complete;
    logic [NUM_SOURCES-1:0][NUM_TARGETS-1:0] rd_grant, wr_grant;
    logic [NUM_SOURCES-1:0] rd_source_owned, wr_source_owned;
    logic [NUM_TARGETS-1:0] rd_target_owned, wr_target_owned;
    logic [NUM_TARGETS-1:0][IW-1:0] rd_owner, wr_owner;
    logic [NUM_SOURCES-1:0] rd_miss, wr_miss, rd_overlap, wr_overlap;
    logic [NUM_TARGETS-1:0][IW-1:0] saved_rd_owner, saved_wr_owner;
    logic [NUM_TARGETS-1:0] saved_rd_owned, saved_wr_owned;
    logic [NUM_SOURCES-1:0][NUM_TARGETS-1:0] saved_rd_grant, saved_wr_grant;
    logic [2:0] counter_done;
    logic decode_done, interface_done;
    int unsigned random_state = 32'h31415926;

    function automatic int unsigned next_random();
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction

    axil_xbar_control #(
        .NUM_SOURCES(NUM_SOURCES), .NUM_TARGETS(NUM_TARGETS),
        .BASE_ADDR(BASES), .ADDR_MASK(MASKS)
    ) dut (
        .clk_i(clk), .rst_i(rst),
        .read_candidate_i(rd_valid), .read_addr_i(rd_addr),
        .write_candidate_i(wr_valid), .write_addr_i(wr_addr),
        .read_complete_i(rd_complete), .write_complete_i(wr_complete),
        .read_grant_o(rd_grant), .write_grant_o(wr_grant),
        .read_source_owned_o(rd_source_owned), .write_source_owned_o(wr_source_owned),
        .read_target_owned_o(rd_target_owned), .write_target_owned_o(wr_target_owned),
        .read_owner_o(rd_owner), .write_owner_o(wr_owner),
        .read_miss_o(rd_miss), .write_miss_o(wr_miss),
        .read_overlap_o(rd_overlap), .write_overlap_o(wr_overlap)
    );
    axil_counter_case #(.CAPACITY(1)) c1 (.clk_i(clk), .done_o(counter_done[0]));
    axil_counter_case #(.CAPACITY(3)) c3 (.clk_i(clk), .done_o(counter_done[1]));
    axil_counter_case #(.CAPACITY(7)) c7 (.clk_i(clk), .done_o(counter_done[2]));
    axil_decode_case dec (.done_o(decode_done));
    axil_interface_case intf (.done_o(interface_done));

    task automatic tick();
        @(posedge clk);
        #1;
    endtask
    task automatic reset_control();
        @(negedge clk);
        rst = 1;
        rd_valid = '0; wr_valid = '0;
        rd_addr = '0; wr_addr = '0;
        rd_complete = '0; wr_complete = '0;
        tick();
        assert (rd_grant == '0 && wr_grant == '0) else $fatal(1, "Reset ownership");
        @(negedge clk);
        rst = 0;
    endtask
    task automatic wait_for_read_owner();
        for (int tries = 0; tries < 4; tries++) begin
            if (rd_target_owned[0]) return;
            tick();
        end
        $fatal(1, "A persistent request was not granted");
    endtask

    initial begin
        rst = 1; rd_valid = '0; wr_valid = '0;
        rd_addr = '0; wr_addr = '0; rd_complete = '0; wr_complete = '0;
        reset_control();

        // Independent targets can serve requests in parallel. Read and write
        // ownership is independent, even for the same source and target.
        rd_valid[0] = 1; rd_addr[0] = BASES[0];
        wr_valid[0] = 1; wr_addr[0] = BASES[0];
        if (NUM_SOURCES > 1 && NUM_TARGETS > 1) begin
            rd_valid[SECOND_SOURCE] = 1; rd_addr[SECOND_SOURCE] = BASES[SECOND_TARGET];
        end
        tick();
        assert (rd_grant[0][0] && wr_grant[0][0]) else $fatal(1, "Read/write independence");
        if (NUM_SOURCES > 1 && NUM_TARGETS > 1)
            assert (rd_grant[SECOND_SOURCE][SECOND_TARGET]) else $fatal(1, "Independent targets serialized");
        saved_rd_grant = rd_grant; saved_wr_grant = wr_grant;
        @(negedge clk);
        // These are internal candidates: withdrawing them after acquisition
        // must not cancel the owned transactions.
        rd_valid = '0; wr_valid = '0;
        repeat (5) begin
            tick();
            assert (rd_grant == saved_rd_grant && wr_grant == saved_wr_grant)
                else $fatal(1, "Ownership changed without completion");
        end
        if (NUM_TARGETS > 1) begin
            @(negedge clk);
            rd_valid[0] = 1; rd_addr[0] = BASES[SECOND_TARGET];
            repeat (3) begin
                tick();
                assert (rd_grant[0] == saved_rd_grant[0])
                    else $fatal(1, "Busy source acquired another target");
            end
        end
        @(negedge clk);
        rd_valid = '0; wr_valid = '0;
        rd_complete = rd_target_owned; wr_complete = wr_target_owned;
        tick();
        assert (rd_grant == '0 && wr_grant == '0) else $fatal(1, "Routes did not release");
        @(negedge clk);
        rd_complete = '0; wr_complete = '0;

        // Repeated complete transactions under persistent contention visit
        // each source in order. Several stall cycles must not rotate the grant.
        reset_control();
        rd_valid = '1;
        for (int src = 0; src < NUM_SOURCES; src++) rd_addr[src] = BASES[0];
        for (int turn = 0; turn < NUM_SOURCES*3; turn++) begin
            wait_for_read_owner();
            assert (int'(rd_owner[0]) == turn % NUM_SOURCES)
                else $fatal(1, "Round-robin service order at turn %0d", turn);
            saved_rd_owner = rd_owner;
            repeat (3) begin
                tick();
                assert (rd_owner[0] == saved_rd_owner[0]) else $fatal(1, "Rotated during stall");
            end
            @(negedge clk);
            rd_complete[0] = 1;
            tick();
            @(negedge clk);
            rd_complete[0] = 0;
        end

        // No real target may be allocated for an unmapped address.
        reset_control();
        rd_valid[0] = 1; rd_addr[0] = 32'h3000_0000;
        wr_valid[0] = 1; wr_addr[0] = 32'h3000_0000;
        #1;
        assert (rd_miss[0] && wr_miss[0]) else $fatal(1, "Miss not reported");
        tick();
        assert (rd_grant == '0 && wr_grant == '0) else $fatal(1, "Miss granted target");

        // Deterministic traffic stress: waiting candidates stay stable; owned
        // sources can queue their next internal candidate. Responses stall
        // independently. Check both row/column exclusivity and owner retention.
        reset_control();
        for (int cycle = 0; cycle < 400; cycle++) begin
            @(negedge clk);
            for (int src = 0; src < NUM_SOURCES; src++) begin
                if (!rd_valid[src] || rd_source_owned[src]) begin
                    rd_valid[src] = (next_random() % 4 != 0);
                    rd_addr[src] = BASES[next_random() % NUM_TARGETS];
                end
                if (!wr_valid[src] || wr_source_owned[src]) begin
                    wr_valid[src] = (next_random() % 4 != 0);
                    wr_addr[src] = BASES[next_random() % NUM_TARGETS];
                end
            end
            for (int dst = 0; dst < NUM_TARGETS; dst++) begin
                rd_complete[dst] = rd_target_owned[dst] && (next_random() % 3 == 0);
                wr_complete[dst] = wr_target_owned[dst] && (next_random() % 3 == 0);
            end
            saved_rd_owner = rd_owner; saved_wr_owner = wr_owner;
            saved_rd_owned = rd_target_owned; saved_wr_owned = wr_target_owned;
            tick();
            for (int src = 0; src < NUM_SOURCES; src++) begin
                assert ($onehot0(rd_grant[src]) && $onehot0(wr_grant[src]))
                    else $fatal(1, "One source owns multiple targets");
            end
            for (int dst = 0; dst < NUM_TARGETS; dst++) begin
                int reads, writes;
                reads = 0; writes = 0;
                for (int src = 0; src < NUM_SOURCES; src++) begin
                    reads += int'(rd_grant[src][dst]);
                    writes += int'(wr_grant[src][dst]);
                end
                assert (reads <= 1 && writes <= 1) else $fatal(1, "Target has multiple owners");
                if (saved_rd_owned[dst] && !rd_complete[dst])
                    assert (rd_target_owned[dst] && rd_owner[dst] == saved_rd_owner[dst])
                        else $fatal(1, "Read owner lost under stall");
                if (saved_wr_owned[dst] && !wr_complete[dst])
                    assert (wr_target_owned[dst] && wr_owner[dst] == saved_wr_owner[dst])
                        else $fatal(1, "Write owner lost under stall");
            end
        end
        wait (&counter_done && decode_done && interface_done);
        $display("PASS control %0dx%0d; arbitration, hold/release, concurrency, decoding, counters, interfaces", NUM_SOURCES, NUM_TARGETS);
        $finish;
    end
    initial begin
        #100000;
        $fatal(1, "Test watchdog expired");
    end
endmodule

module axil_counter_case #(parameter int unsigned CAPACITY = 3) (
    input logic clk_i, output logic done_o
);
    localparam int unsigned CW = (CAPACITY > 1) ? $clog2(CAPACITY+1) : 1;
    logic rst, inc, dec, full, empty, can_accept;
    logic [CW-1:0] count;
    axil_pending_counter #(.MAX_PENDING(CAPACITY)) dut (
        .clk_i(clk_i), .rst_i(rst), .inc_i(inc), .dec_i(dec),
        .count_o(count), .full_o(full), .empty_o(empty), .can_accept_o(can_accept)
    );
    task automatic event_cycle(input logic add, sub, input int unsigned expected);
        @(negedge clk_i); inc = add; dec = sub;
        @(posedge clk_i); #1;
        assert (int'(count) == expected) else $fatal(1, "Counter capacity %0d", CAPACITY);
        assert (full == (expected == CAPACITY) && empty == (expected == 0) && can_accept == !full)
            else $fatal(1, "Capacity flags");
    endtask
    initial begin
        rst = 1; inc = 0; dec = 0; done_o = 0;
        @(posedge clk_i); #1;
        assert (count == 0 && empty && !full) else $fatal(1, "Counter reset");
        @(negedge clk_i); rst = 0;
        for (int i = 1; i <= CAPACITY; i++) event_cycle(1, 0, i);
        event_cycle(0, 0, CAPACITY);
        event_cycle(1, 1, CAPACITY);
        for (int i = CAPACITY-1; i >= 0; i--) event_cycle(0, 1, i);
        event_cycle(0, 0, 0);
        event_cycle(1, 0, 1);
        event_cycle(1, 1, 1);
        event_cycle(0, 1, 0);
        @(negedge clk_i); inc = 0; dec = 0; done_o = 1;
    end
endmodule

module axil_decode_case(output logic done_o);
    logic valid;
    logic [31:0] addr;
    logic [1:0] raw_matches, selected, overlap_matches, overlap_select;
    logic hit, miss, overlap, idx, overlap_hit, overlap_miss, duplicate;
    axil_addr_decode #(
        .NUM_TARGETS(2), .BASE_ADDR({32'h1000_1000,32'h1000_0000}),
        .ADDR_MASK({2{32'hffff_f000}})
    ) dut (
        .valid_i(valid), .addr_i(addr), .match_o(raw_matches), .select_o(selected),
        .hit_o(hit), .miss_o(miss), .overlap_o(overlap), .select_index_o(idx)
    );
    axil_addr_decode #(
        .NUM_TARGETS(2), .BASE_ADDR({2{32'h1000_0000}}),
        .ADDR_MASK({2{32'hffff_f000}})
    ) duplicate_map (
        .valid_i(valid), .addr_i(addr), .match_o(overlap_matches), .select_o(overlap_select),
        .hit_o(overlap_hit), .miss_o(overlap_miss), .overlap_o(duplicate), .select_index_o()
    );
    initial begin
        done_o = 0; valid = 0; addr = 32'h1000_0044; #1;
        assert (!hit && !miss && !overlap && selected == 0) else $fatal(1, "Inactive decoder");
        valid = 1; #1;
        assert (hit && selected == 2'b01 && idx == 0) else $fatal(1, "First region");
        assert (duplicate && !overlap_hit && !overlap_miss && overlap_select == 0 && overlap_matches == 3)
            else $fatal(1, "Overlapping map issued a selection");
        addr = 32'h1000_0fff; #1;
        assert (selected == 1) else $fatal(1, "Last byte of region");
        addr = 32'h1000_1000; #1;
        assert (selected == 2 && idx == 1) else $fatal(1, "First byte of next region");
        addr = 32'h1000_2000; #1;
        assert (miss && !hit && selected == 0) else $fatal(1, "Unmapped address");
        done_o = 1;
    end
endmodule

// Compilation and a signal-direction smoke check for separate read/write views
// of a single underlying bundle. These are test drivers, not AXI peripherals.
module axil_interface_case(output logic done_o);
    AXI_LITE #(.ADDR_WIDTH(34), .DATA_WIDTH(64)) bus();
    axil_if_read_driver  read_driver(bus);
    axil_if_write_driver write_driver(bus);
    axil_if_read_sink    read_sink(bus);
    axil_if_write_sink   write_sink(bus);
    initial begin
        done_o = 0; #1;
        assert (bus.ar_valid && bus.ar_ready && bus.r_valid && bus.r_ready)
            else $fatal(1, "Read interface views");
        assert (bus.aw_valid && bus.aw_ready && bus.w_valid && bus.w_ready && bus.b_valid && bus.b_ready)
            else $fatal(1, "Write interface views");
        done_o = 1;
    end
endmodule
module axil_if_read_driver(AXI_LITE.Master_read bus);
    assign bus.ar_addr = '0;
    assign bus.ar_prot = '0;
    assign bus.ar_valid = 1;
    assign bus.r_ready = 1;
endmodule
module axil_if_write_driver(AXI_LITE.Master_write bus);
    assign bus.aw_addr = '0;
    assign bus.aw_prot = '0;
    assign bus.aw_valid = 1;
    assign bus.w_data = '0;
    assign bus.w_strb = '1;
    assign bus.w_valid = 1;
    assign bus.b_ready = 1;
endmodule
module axil_if_read_sink(AXI_LITE.Slave_read bus);
    assign bus.ar_ready = 1;
    assign bus.r_data = '0;
    assign bus.r_resp = '0;
    assign bus.r_valid = 1;
endmodule
module axil_if_write_sink(AXI_LITE.Slave_write bus);
    assign bus.aw_ready = 1;
    assign bus.w_ready = 1;
    assign bus.b_resp = '0;
    assign bus.b_valid = 1;
endmodule
