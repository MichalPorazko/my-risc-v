

module lsu_adapter#(parameter WORD_LENGTH,)(

  input logic                     clk,
  input logic                     reset,


  input  wire        req_valid_i,
  output wire        req_ready_o,
  input  wire [31:0] req_addr_i,
  input  wire        req_unsigned_i,    // LBU/LHU; ignored for stores and LW
  input  wire [31:0] req_wdata_i,

  // Architectural response side
  output wire        rsp_valid_o,
  input  wire        rsp_ready_i,
  output wire [31:0] rsp_rdata_o,
  output wire        rsp_err_o,
  output wire        rsp_misaligned_o,
  output wire        rsp_split_o,
  output wire        rsp_cross_line_o,


  output wire        mem_req_valid_o,
  input  wire        mem_req_ready_i,
  output wire [31:0] mem_req_addr_o,
  output wire        mem_req_write_o,
  output wire [31:0] mem_req_wdata_o,
  output wire [3:0]  mem_req_wstrb_o,
  input  wire        mem_rsp_valid_i,
  input  wire        mem_rsp_err_i,



  input logic [2*WORD_LENGTH - 1:0] two_word_window,


  output logic [(P.LLEN*2-1)/8:0] OutputByteMask,

  input  logic                  is_load_i,
  input logic [XLEN-1:0]        address,
  input  logic [ADDR_WIDTH-1:0] byte_addr_i,

  input  logic [2:0]            funct3,
  input  logic                  load_unsigned_i,

  output wire        busy_o,
    output wire        stall_o,
    output wire [2:0]  state_o
);


  localparam [2:0] ST_IDLE   = 3'd0;
    localparam [2:0] ST_ISSUE0 = 3'd1;
    localparam [2:0] ST_WAIT0  = 3'd2;
    localparam [2:0] ST_ISSUE1 = 3'd3;
    localparam [2:0] ST_WAIT1  = 3'd4;
    localparam [2:0] ST_RESP   = 3'd5;

  logic isMisaligned;
  logic [(P.LLEN*2-1)/8:0] byteMask;
  logic is_crossed;
  wire [63:0] shifted_words;

  always_comb begin
      case (Funct3M &  3'b011)

        3'b000: isMisaligned = 0; // byte access
        3'b001: isMisaligned = address[0] != 0; // half access
        3'b010: isMisaligned = address[1:0] !=0; // word access
        default: AccessByteOffsetM = '0; 

      endcase
  end

  bytemask#(TWO_WORD_WINDOW_LENGTH, CACHE_SRAM_BYTE_OFFSET_BITS) bytemasking(
    funct3(funct3),
    Adr(address[CACHE_SRAM_BYTE_OFFSET_BITS-1:0]),
    ByteMask(byteMask)
  );
  assign is_crossed = byteMask[CACHE_SRAM_WORD_BYTES] ? 1'b1 : 1'b0;

  if (is_load_i) begin

    assign shifted_words = two_word_window >> Adr[CACHE_SRAM_BYTE_OFFSET_BITS-1:0];

    assign selected_byte     = shifted_words[7:0];
    assign selected_halfword = shifted_words[15:0];
    assign selected_word     = shifted_words[31:0];

    always @* begin
        case (size_i)
            2'b00: begin
                if (unsigned_i)
                    load_data_o = {24'b0, selected_byte};
                else
                    load_data_o = {{24{selected_byte[7]}}, selected_byte};
            end

            2'b01: begin
                if (unsigned_i)
                    load_data_o = {16'b0, selected_halfword};
                else
                    load_data_o = {{16{selected_halfword[15]}}, selected_halfword};
            end

            2'b10: load_data_o = selected_word;
            default: load_data_o = 32'b0;
        endcase
    end

  

  end else begin // store

    assign shifted_words = two_word_window << Adr[CACHE_SRAM_BYTE_OFFSET_BITS-1:0];

  end





  


endmodule

module bytemask #(
  parameter CACHE_SRAM_WORD_BYTES = 4, 
  parameter CACHE_SRAM_BYTE_OFFSET_BITS = 2

  )(
    input logic  [2:0]                   funt3,
    input logic  [CACHE_SRAM_BYTE_OFFSET_BITS-1:0]  Adr,
    output logic [(CACHE_SRAM_WORD_BYTES*2)-1:0]         ByteMask
  );

    assign ByteMask = 1'd2**1'd2**size-1'd1 << Adr; 

endmodule


