

source synth/synthesis_env.tcl




#Front-end Preprocessing
yosys plugin -i slang.so

yosys read_slang --top $top_design -f $sv_flist 



#Design Elaboration
yosys hierarchy -top $top_design
yosys check
yosys proc



#Coarse-grain Synthesis







#Technology Mapping


#Cell Substitution





#Gate-level Technology Mapping

# first map flip-flops
yosys dfflibmap {*}$tech_cells_args



#map combinational logic
set clock_period_ns 10.0

set abc_delay_ps [expr {int($clock_period_ns * 1000)}]







#rest
yosys hilomap -singleton -hicell {*}$tech_cell_tiehi -locell {*}$tech_cell_tielo









# ============================================================
# 1. Configuration
# ============================================================

# TODO: Source synthesis_env.tcl.
#
# TODO: Source the technology configuration corresponding
#       to the selected PDK.
#
# TODO: Determine the appropriate ABC constraints file.


# ============================================================
# 2. Frontend
# ============================================================

yosys plugin -i slang.so

yosys read_slang --top $top_design -f $sv_flist


# ============================================================
# 3. Elaboration
# ============================================================

yosys hierarchy -check -top $top_design
yosys proc
yosys check

# TODO: Generate elaboration statistics.
# TODO: Save the elaborated RTLIL representation.


# ============================================================
# 4. Coarse-grained synthesis
# ============================================================

# TODO: Construct the coarse synthesis recipe.
#
# Investigate:
#   opt_expr
#   opt
#   fsm
#   wreduce
#   peepopt
#   alumacc
#   share
#   memory -nomap
#   memory_map
#
# Reference:
#   help synth
#   Croc yosys_synthesis.tcl
#
# Do not introduce custom arithmetic mapping yet.


# ============================================================
# 5. Generic technology mapping
# ============================================================

yosys techmap
yosys opt -fast
yosys clean

# TODO: Decide where flatten should be performed.
#       Keep this decision identical for all corner runs.
#
# TODO: Save generic.il using write_rtlil.
#
# TODO: Generate generic statistics.


# ============================================================
# 6. Standard-cell mapping
# ============================================================

# TODO: Load the selected standard-cell Liberty file.
#       Investigate read_liberty -lib.

yosys dfflibmap -liberty $synth_lib


# ============================================================
# 7. ABC mapping
# ============================================================

set clock_period_ns 10.0

set abc_delay_ps [expr {int($clock_period_ns * 1000)}]

# TODO: Construct the ABC argument list.
#
# Required arguments:
#   -liberty
#   -constr
#   -D
#
# Useful debugging option:
#   -showtmp
#
# Do not specify -script initially.
# Use the default ABC optimization recipe.


# ============================================================
# 8. Finalization
# ============================================================

yosys clean -purge

yosys hilomap -singleton \
    -hicell {*}$tech_cell_tiehi \
    -locell {*}$tech_cell_tielo

# TODO: Verify the final technology-mapped design.
#       Investigate check -assert -mapped.
#
# TODO: Generate area and cell statistics.
#       Investigate stat -liberty.
#
# TODO: Write the final Verilog netlist.
#
# TODO: Store the synthesis settings alongside the results.