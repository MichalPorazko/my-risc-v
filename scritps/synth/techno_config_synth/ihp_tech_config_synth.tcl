

set pdk_root "$::env(HOME)/src_AppImage/IHP-Open-PDK"

set lib_dir "$pdk_root/ihp-sg13g2/libs.ref/sg13g2_stdcell/lib"

set lib_tt "$lib_dir/sg13g2_stdcell_typ_1p20V_25C.lib"

set lib_ss "$lib_dir/sg13g2_stdcell_slow_1p08V_125C.lib"

set lib_ff "$lib_dir/sg13g2_stdcell_fast_1p32V_m40C.lib"

set tech_cell_tiehi {sg13g2_tiehi L_HI}
set tech_cell_tielo {sg13g2_tielo L_LO}

set tieHiPin "sg13g2_tiehi/L_HI"
set tieLoPin "sg13g2_tielo/L_LO"


proc determine_corner {corner, } {

    switch -- $corner {
        tt { set synth_lib $lib_tt }
        ss { set synth_lib $lib_ss }
        ff { set synth_lib $lib_ff }

    default {
        error "Unsupported synthesis corner: $corner"
    }
    
    }
}


# pre-formated for easier use in yosys commands
# all liberty files
set lib_list [concat [split $tech_cells] [split $tech_macros] ]
set liberty_args_list [lmap lib $lib_list {concat "-liberty" $lib}]
set liberty_args [concat {*}$liberty_args_list]
# only the standard cells
set tech_cells_args_list [lmap lib $tech_cells {concat "-liberty" $lib}]
set tech_cells_args [concat {*}$tech_cells_args_list]