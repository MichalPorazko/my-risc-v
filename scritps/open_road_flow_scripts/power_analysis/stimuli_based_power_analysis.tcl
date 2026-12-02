

# Load design and related files
read_verilog out_final/croc.v
link_design croc_chip
read_sdc out_final/croc.sdc
read_spef out_final/croc.spef

# Default for everything not annotated by the VCD
set_power_activity -global -activity 0.01
set_power_activity -input_port rst_ni -activity 0

# Load the VCD file and define the simulation scope
read_vcd -scope tb_croc_soc/i_croc_soc ../vsim/croc.vcd

# Finally, you can generate the VCD-based power report
report_power -corner tt