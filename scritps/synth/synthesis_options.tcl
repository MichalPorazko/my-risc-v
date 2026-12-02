

#Legalize internal sequential cell types without performing final physical-cell mapping
dfflibmap -prepare	



#Map internal types already compatible with physical cells
dfflibmap -map-only



abc -dff


dfflegalize




procedure use_vedic_mult{

    # TODO: Read and elaborate the original multiplier RTL.

    # Inspect the inferred multiplier cells.
    yosys select -list {t:$mul}
    yosys stat -width

    # Substitute supported multipliers.
    yosys techmap -map vedic_mul_map.v

    # TODO: Make sure the Vedic multiplier implementation and
    #       all its submodules are loaded into the design.
    #       Use read_verilog, hierarchy, proc and flatten
    #       where appropriate.

    # Map the remaining generic cells normally.
    yosys techmap

    # TODO: Save the generic netlist and continue to ABC.

}