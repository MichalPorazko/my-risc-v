#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
V=${VERILATOR:-verilator}
mkdir -p build/core_boundary
common=(rtl/defines/rv32_memory_pkg.sv rtl/memory_system/memory_access_pkg.sv rtl/memory_system/memory_axi_pkg.sv rtl/core_boundary/core_boundary_pkg.sv rtl/core_boundary/riscv_lsu_frame.sv)
# Check hierarchy/port compatibility. Placeholders are intentionally inactive.
"$V" --lint-only -Wno-fatal --top-module riscv_top_frame "${common[@]}" rtl/core_boundary/riscv_pipeline_frame.sv rtl/core_boundary/riscv_core_frame.sv rtl/core_boundary/riscv_top_frame.sv > build/core_boundary/lint.log 2>&1
# Exercise the LSU against a native responder, not against an invented real cache.
"$V" --binary --timing --assert -Wno-fatal --top-module tb_lsu_boundary --Mdir build/core_boundary/obj "${common[@]}" test/core_boundary/tb_lsu_boundary.sv > build/core_boundary/compile.log 2>&1
build/core_boundary/obj/Vtb_lsu_boundary
