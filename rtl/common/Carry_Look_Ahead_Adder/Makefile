ROOT := $(abspath ../..)
BUILD := $(CURDIR)/build
TESTS := $(CURDIR)/tests
TRACES := $(BUILD)/traces

VERILATOR ?= verilator
GTKWAVE ?= gtkwave
SBY ?= sby

BIT_WIDTH ?= 8
GROUP_SIZE ?= 4

RTL := \
	$(CURDIR)/src/calc_carries.v \
	$(CURDIR)/src/cla_tree.v \
	$(CURDIR)/src/CLA_grouped.v

.PHONY: all lint hdl cpp cocotb formal wave-hdl wave-cpp clean

all: lint hdl cpp cocotb formal

$(BUILD):
	mkdir -p $@

$(TRACES): | $(BUILD)
	mkdir -p $@

lint:
	$(VERILATOR) --lint-only -Wall -Wno-fatal \
		--top-module CLA_grouped \
		-GBIT_WIDTH=$(BIT_WIDTH) -GGROUP_SIZE=$(GROUP_SIZE) \
		$(RTL)

# The generated --binary main reacts to $dumpfile/$dumpvars in tb_cla.v.
# --trace-fst selects FST as the waveform format; the filename is selected
# by $dumpfile, not by a positional runtime argument.
hdl: | $(BUILD) $(TRACES)
	$(VERILATOR) --binary --timing -Wall -Wno-fatal --trace-fst \
		--top-module tb_cla \
		-Mdir $(BUILD)/hdl \
		$(RTL) $(TESTS)/tb_cla.v
	$(BUILD)/hdl/Vtb_cla

cpp: | $(BUILD) $(TRACES)
	$(VERILATOR) --cc --exe --build --trace-fst -Wall -Wno-fatal \
		--top-module CLA_grouped \
		-GBIT_WIDTH=$(BIT_WIDTH) -GGROUP_SIZE=$(GROUP_SIZE) \
		-Mdir $(BUILD)/cpp \
		$(RTL) $(TESTS)/cla_tb.cpp
	$(BUILD)/cpp/VCLA_grouped $(TRACES)/cla_cpp.fst

wave-hdl: hdl
	$(GTKWAVE) $(TRACES)/cla_hdl.fst $(TESTS)/cla_hdl.gtkw

wave-cpp: cpp
	$(GTKWAVE) $(TRACES)/cla_cpp.fst $(TESTS)/cla_cpp.gtkw

cocotb:
	$(MAKE) -f $(TESTS)/cocotb.mk \
		SIM=verilator BIT_WIDTH=$(BIT_WIDTH) GROUP_SIZE=$(GROUP_SIZE)

formal:
	cd $(TESTS) && $(SBY) -f cla.sby

clean:
	rm -rf $(BUILD) $(TESTS)/sim_build $(TESTS)/results.xml $(TESTS)/cla