


proc determine_corner {corner, } {


    # TODO: Implement the determine_corner procedure.
#
# The procedure should:
#   - Accept a corner name as an argument.
#   - Have access to lib_tt, lib_ss and lib_ff.
#   - Select the appropriate library using switch.
#   - Reject unsupported corner names.
#   - Return the selected library path.
#
# Tcl concepts:
#   proc, switch, global, return, error

    switch -- $corner {
        tt { set synth_lib $lib_tt }
        ss { set synth_lib $lib_ss }
        ff { set synth_lib $lib_ff }

    default {
        error "Unsupported synthesis corner: $corner"
    }
    
    }
}


# TODO: Call determine_corner with the selected corner.
#       Store the result in synth_lib.

# TODO: Check whether the selected library exists.
#       Use "file isfile".

# TODO: Construct tech_cells_args as a Tcl list.
#       Each library should be preceded by -liberty.


# pre-formated for easier use in yosys commands
# all liberty files
set lib_list [concat [split $tech_cells] [split $tech_macros] ]
set liberty_args_list [lmap lib $lib_list {concat "-liberty" $lib}]
set liberty_args [concat {*}$liberty_args_list]
# only the standard cells
set tech_cells_args_list [lmap lib $tech_cells {concat "-liberty" $lib}]
set tech_cells_args [concat {*}$tech_cells_args_list]




