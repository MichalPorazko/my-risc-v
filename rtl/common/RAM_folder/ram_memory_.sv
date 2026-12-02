

module ram_memory import cvw::* ; #(parameter USE_SRAM=0, DEPTH=64, WIDTH=44) (
  
  input logic                     clk,
  input logic                     ce,
  input logic [$clog2(DEPTH)-1:0] addr,
  input logic [WIDTH-1:0]         din,
  input logic                     we,
  output logic [WIDTH-1:0]        dout
);

    initial begin
        if (NUM_LINES != 512 && NUM_LINES != 256 && NUM_LINES != 64)
            $fatal(1, "cache_sram_D$: NUM_LINES (%0d) must be 64, 256 or 512.", NUM_LINES);
        if ((LINE_BYTES * 8) != DATA_WIDTH)
      $fatal(
          1,
          "cache_sram_D$: LINE_BYTES*8 (%0d) must equal DATA_WIDTH (%0d).",
          LINE_BYTES * 8,
          DATA_WIDTH
      );
    end


    if (USE_SRAM == 1) begin
        generate
            if (NUM_LINES == 64) begin : gen_sram64
            sram_sp_64x56 #(
                .ASIC(ASIC)
            ) u_mem (
                .clk (clk),
                .we  (we),
                .re  (re),
                .addr(idx),
                .din ({{PAD_BITS{1'b0}}, tag, wdata}),
                .dout(packed_out)
            );
            end

            if (NUM_LINES == 256) begin : gen_sram256
            sram_sp_256x56 #(
                .ASIC(ASIC)
            ) u_mem (
                .clk (clk),
                .we  (we),
                .re  (re),
                .addr(idx),
                .din ({{PAD_BITS{1'b0}}, tag, wdata}),
                .dout(packed_out)
            );
            end

            if (NUM_LINES == 512) begin : gen_sram512
            sram_sp_512x56 #(
                .ASIC(ASIC)
            ) u_mem (
                .clk (clk),
                .we  (we),
                .re  (re),
                .addr(idx),
                .din ({{PAD_BITS{1'b0}}, tag, wdata}),
                .dout(packed_out)
            );
            end  




        endgenerate

    end else begin

        logic we_q, ce_q;
        logic [$clog2(DEPTH)-1:0] addr_q;

        always @(posedge i_clk) begin
	        we_q <= we;
            addr_q <= addr;
            
            if (we_q & ce)
                mem[addr_q] <= din;
            else
                dout <= mem[addr];
        end


    end






endmodule