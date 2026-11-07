// Boundary records for the incremental core/LSU integration example.
// Reuse existing memory-system records; do not introduce another cache protocol.
package core_boundary_pkg;
  import rv32_memory_pkg::*;
  import memory_access_pkg::*;

  // Supplied by future address translation/property checking. In no-MMU tests,
  // paddr is the zero-extended effective address. This record is NOT an MMU.
  typedef struct packed {
    paddr_t paddr;
    memory_attributes_t attributes;
    logic privileged;
    logic nonsecure;
  } lsu_memory_context_t;

  // Preserves the previous TWO-WORD formatter boundary. This is an internal
  // formatting result, not a demand for two external reads on every access.
  typedef struct packed {
    logic [63:0] store_window;
    logic [7:0] byte_mask;
    xlen_data_t load_data;
    logic misaligned;
    logic crossed_word;
    logic illegal;
  } lsu_window_result_t;

  function automatic lsu_window_result_t format_lsu_window(
    lsu_request_t request, logic [63:0] two_word_window
  );
    lsu_window_result_t result;
    logic [63:0] shifted;
    logic [4:0] shift_bits;
    result = '0;
    shift_bits = {request.effective_addr[1:0], 3'b000};
    shifted = two_word_window >> shift_bits;
    result.store_window = {32'b0, request.store_data} << shift_bits;
    result.illegal = !(request.is_load ^ request.is_store);
    case (request.size)
      MEM_SIZE_BYTE: begin
        result.byte_mask = 8'h01 << request.effective_addr[1:0];
        result.load_data = request.load_unsigned ? {24'b0, shifted[7:0]} :
                                                  {{24{shifted[7]}}, shifted[7:0]};
      end
      MEM_SIZE_HALF: begin
        result.byte_mask = 8'h03 << request.effective_addr[1:0];
        result.misaligned = request.effective_addr[0];
        result.load_data = request.load_unsigned ? {16'b0, shifted[15:0]} :
                                                  {{16{shifted[15]}}, shifted[15:0]};
      end
      MEM_SIZE_WORD: begin
        result.byte_mask = 8'h0f << request.effective_addr[1:0];
        result.misaligned = |request.effective_addr[1:0];
        result.load_data = shifted[31:0];
      end
      default: result.illegal = 1'b1;
    endcase
    result.crossed_word = |result.byte_mask[7:4];
    return result;
  endfunction
endpackage
