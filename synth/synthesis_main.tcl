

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

# https://yosyshq.readthedocs.io/projects/yosys/en/stable/using_yosys/synthesis/abc.html





