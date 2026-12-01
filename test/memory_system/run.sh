#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
command -v verilator >/dev/null || { echo 'Install Verilator with --binary/--timing support.' >&2; exit 1; }
rtl=rtl/memory_system
sources=(rtl/defines/rv32_memory_pkg.sv "$rtl/memory_access_pkg.sv" "$rtl/memory_axi_pkg.sv"
 "$rtl/memsys_transfer_shape.sv" "$rtl/memsys_request_router.sv" "$rtl/memsys_uncached_axi.sv"
 "$rtl/memsys_frontend.sv" "$rtl/memsys_refill_buffer.sv" "$rtl/memsys_writeback_buffer.sv"
 "$rtl/memsys_rv_fifo.sv" "$rtl/memsys_instruction_queue.sv")
for top in tb_memsys_access tb_memsys_buffers; do
  out="build/memory_system/$top"
  mkdir -p "$out"
  verilator --binary --timing --assert -Wall -Wno-fatal -j 2 --top-module "$top" \
    --Mdir "$out" "${sources[@]}" "test/memory_system/$top.sv" >"$out/build.log" 2>&1 || {
      cat "$out/build.log"; exit 1;
    }
  "$out/V$top"
done
