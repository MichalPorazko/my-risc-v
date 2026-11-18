# Copyright (c) 2024 Tobias Scheipel, David Beikircher, Florian Riedl
# Embedded Architectures & Systems Group, Graz University of Technology
# SPDX-License-Identifier: MIT
# ---------------------------------------------------------------------
# File: synth.tcl

# Get root directory
set ROOT [file normalize [file dirname [info script]]/..]




# Define source files
set SOURCES {
    defines/csr.sv
    defines/op.sv
    defines/instruction.sv
    defines/pipeline_status.sv
    defines/constants.sv
    defines/forwarding.sv
    defines/clk_params.sv

    lib/*.sv
    lib/peripherals/*.sv
    lib/wishbone/*.sv

    ref/*.sv
    rtl/*.sv

    synth/top.sv
}

foreach source $SOURCES {
    read_verilog -sv [glob -directory $ROOT $source]
}

# Read constraints
read_xdc $ROOT/synth/basys3.xdc

# Read memory file
read_mem $ROOT/build/test/c/bootloader/init.mem

# Synthesize and Optimize
synth_design -top top -part xc7a35tcpg236-1
opt_design

# Synthesis reports
file mkdir reports
report_timing_summary -file reports/timing_syn.rpt
report_power -file reports/power_syn.rpt
report_design_analysis -file reports/design_analysis.rpt

# Place and Route
place_design
phys_opt_design
route_design
phys_opt_design

# PnR Reports
report_timing_summary -file reports/timing_pnr.rpt
report_utilization -file reports/utilization_pnr.rpt
report_power -file reports/power_pnr.rpt

# Generate bitstream
write_bitstream -force -bin hades-v.bit
