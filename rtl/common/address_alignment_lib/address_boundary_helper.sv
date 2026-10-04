

module address_boundary_helper(
    parameter ADDRESS_WIDTH,
)(

    input logic [ADDRESS_WIDTH-1:0]    addr,
    input logic [1:0] number_of_requested_bytes,

    output logic 
Outputs:
    base_o         Byte address of the containing boundary.
    offset_o       Byte offset within that boundary.
    misaligned_o   Address is not naturally aligned to nbytes_i.
    crosses_o      Requested bytes extend beyond this boundary.
    bad_size_o     Unsupported size input.
);




endmodule