#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
VERILATOR="${VERILATOR:-verilator}"
command -v "$VERILATOR" >/dev/null || { echo 'Verilator 5.x is required.' >&2; exit 127; }
mkdir -p build/soc_foundation
"$VERILATOR" --version
"$VERILATOR" --binary --timing --assert -Wall \
  -Wno-DECLFILENAME -Wno-TIMESCALEMOD -Wno-UNUSEDPARAM -Wno-UNUSEDSIGNAL \
  --top-module tb_soc_foundation --Mdir build/soc_foundation \
  rtl/defines/rv32_memory_pkg.sv rtl/defines/soc_map_pkg.sv \
  rtl/defines/axi_adapter_pkg.sv rtl/SoC/soc_address_decode.sv \
  rtl/data_bus/axi_read_tracker.sv test/sv/tb_soc_foundation.sv
./build/soc_foundation/Vtb_soc_foundation
