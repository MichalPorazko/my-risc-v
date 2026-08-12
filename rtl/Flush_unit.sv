// flush_unit.v — Inserts NOP bubbles on branch taken
// When branch_taken is asserted, the two instructions that entered
// IF and ID after the branch must be flushed.
module flush_unit (
    input  branch_taken,
    output flush_if_id,   // flush IF/ID register (the instr after branch)
    output flush_id_ex    // flush ID/EX register (two after branch)
);
    // Both stages get a bubble simultaneously when branch is taken
    assign flush_if_id = branch_taken;
    assign flush_id_ex = branch_taken;
endmodule