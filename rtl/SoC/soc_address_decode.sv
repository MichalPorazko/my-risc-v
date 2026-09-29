// Combinational region/PMA lookup for ONE naturally aligned access.
// Not an AXI crossbar, burst validator, MMU, PMP, or device register decoder.
module soc_address_decode (
  input  rv32_memory_pkg::paddr_t address_i,
  input  rv32_memory_pkg::mem_size_t size_i,
  input  soc_map_pkg::access_t access_i,
  output soc_map_pkg::decode_t decoded_o
);
  import rv32_memory_pkg::*;
  import soc_map_pkg::*;

  logic [PADDR_WIDTH:0] byte_count, access_end;
  logic aligned, size_allowed, permission_ok;

  always_comb begin
    byte_count = '0;
    aligned = 1'b0;
    case (size_i)
      MEM_SIZE_BYTE: begin byte_count = 1; aligned = 1'b1; end
      MEM_SIZE_HALF: begin byte_count = 2; aligned = !address_i[0]; end
      MEM_SIZE_WORD: begin byte_count = 4; aligned = !(|address_i[1:0]); end
      default: ;
    endcase
    // Extra bit prevents an address at the top of physical space wrapping.
    access_end = {1'b0, address_i} + byte_count;
    decoded_o = '0;
    decoded_o.target = TARGET_UNMAPPED;
    size_allowed = 1'b0;
    permission_ok = 1'b0;

    for (int unsigned n = 0; n < REGION_COUNT; n++) begin
      if (!decoded_o.hit && address_i >= REGIONS[n].start_addr &&
          address_i < REGIONS[n].end_addr) begin
        decoded_o.hit = 1'b1;
        decoded_o.target = REGIONS[n].target;
        decoded_o.offset = address_i - REGIONS[n].start_addr;
        decoded_o.pma = REGIONS[n].pma;
        case (size_i)
          MEM_SIZE_BYTE: size_allowed = REGIONS[n].pma.allowed_sizes[0];
          MEM_SIZE_HALF: size_allowed = REGIONS[n].pma.allowed_sizes[1];
          MEM_SIZE_WORD: size_allowed = REGIONS[n].pma.allowed_sizes[2];
          default: size_allowed = 1'b0;
        endcase
        case (access_i)
          ACCESS_READ:    permission_ok = REGIONS[n].pma.readable;
          ACCESS_WRITE:   permission_ok = REGIONS[n].pma.writable;
          ACCESS_EXECUTE: permission_ok = REGIONS[n].pma.executable;
          default: permission_ok = 1'b0;
        endcase
        decoded_o.access_ok = aligned && size_allowed && permission_ok &&
                             access_end <= {1'b0, REGIONS[n].end_addr};
      end
    end
  end
endmodule
