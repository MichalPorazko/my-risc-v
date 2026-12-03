#!/usr/bin/env python3
"""Run only the AXI-Lite control foundation, independently of existing drafts."""
import os
from pathlib import Path
import resource
import subprocess

ROOT = Path(__file__).resolve().parents[4]
BUILD = ROOT / "build" / "axil_control"
VERILATOR = os.environ.get("VERILATOR", "verilator")
SOURCES = ROOT / "rtl/data_bus/axil/files.f"
TEST_DIR = Path(__file__).resolve().parent


def run(command, log, *, expected_error=None):
    result = subprocess.run(command, cwd=ROOT, text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT)
    log.write_text(result.stdout)
    if expected_error is None:
        if result.returncode:
            raise RuntimeError(f"Command failed; see {log}\n{result.stdout[-7000:]}")
    elif result.returncode == 0 or expected_error not in result.stdout:
        raise RuntimeError(f"Expected '{expected_error}'; see {log}\n{result.stdout}")
    return result.stdout


def compile_test(top, name, parameters=()):
    directory = BUILD / name
    directory.mkdir(parents=True, exist_ok=True)
    command = [VERILATOR, "--binary", "--timing", "--assert", "-Wall", "-Wno-fatal",
               "--timescale-override", "1ns/1ps", "-CFLAGS", "-std=c++20", "--top-module", top,
               "--Mdir", str(directory), "-f", str(SOURCES),
               str(TEST_DIR / f"{top}.sv"), *parameters]
    run(command, directory / "build.log")
    return directory / f"V{top}"


def main():
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    for sources, targets in [(1, 1), (3, 2), (2, 3), (5, 3)]:
        name = f"{sources}x{targets}"
        executable = compile_test("tb_axil_control", name,
                                  [f"-GNUM_SOURCES={sources}", f"-GNUM_TARGETS={targets}"])
        output = run([str(executable)], BUILD / name / "run.log")
        if "PASS control" not in output:
            raise RuntimeError(f"Simulation ended without PASS: {name}")
        print(next(line for line in output.splitlines() if line.startswith("PASS")), flush=True)

    executable = compile_test("tb_axil_counter_invalid", "negative_counter")
    for mode, message in [("underflow", "completion at empty"), ("overflow", "admission at full")]:
        run([str(executable), f"+{mode}"], BUILD / "negative_counter" / f"{mode}.log",
            expected_error=message)
        print(f"PASS negative counter: {mode} detected", flush=True)


if __name__ == "__main__":
    main()
