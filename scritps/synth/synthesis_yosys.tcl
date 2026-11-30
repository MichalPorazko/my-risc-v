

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





