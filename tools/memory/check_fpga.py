#!/usr/bin/env python3
"""Check actual BRAM inference for two reference shapes on Yosys xc7.
This is synthesis evidence only, not a placed/routed FPGA or timing signoff.
"""
from pathlib import Path
from collections import Counter
import json, shutil, subprocess, sys
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'build/memory/fpga'

def main() -> int:
    if not shutil.which('yosys'): raise RuntimeError('yosys is not installed')
    OUT.mkdir(parents=True,exist_ok=True)
    version=subprocess.check_output(['yosys','-V'],text=True).strip()
    results={'tool':version,'target':'Xilinx 7-series (xc7)', 'physical_signoff':False, 'cases':[]}
    for top in ('mem_1rw','mem_1r1w'):
        netlist=OUT/(top+'.json'); log=OUT/(top+'.log')
        script=(f'read_verilog -sv -DSYNTHESIS rtl/memory/mem_1rw.sv rtl/memory/mem_1r1w.sv; '
                f'chparam -set WIDTH 32 -set DEPTH 512 -set BACKEND 0 {top}; '
                f'synth_xilinx -family xc7 -top {top} -noiopad; '
                f'write_json {netlist}; stat')
        process=subprocess.run(['yosys','-p',script],cwd=ROOT,text=True,
            stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
        log.write_text(process.stdout)
        if process.returncode: raise RuntimeError(f'{top}: synthesis failed; see {log}')
        data=json.loads(netlist.read_text())
        cells=Counter(c['type'] for c in data['modules'][top]['cells'].values())
        brams={k:v for k,v in cells.items() if k.startswith('RAMB')}
        if not brams: raise RuntimeError(f'{top}: expected block RAM, got {dict(cells)}')
        results['cases'].append({'module':top,'shape':'512x32','block_ram_cells':brams})
        print(f'PASS FPGA {top} 512x32: {brams}',flush=True)
    (OUT/'summary.json').write_text(json.dumps(results,indent=2)+'\n')
    return 0
if __name__=='__main__':
    try:sys.exit(main())
    except (RuntimeError,subprocess.TimeoutExpired) as exc:
        print(f'ERROR: {exc}',file=sys.stderr);sys.exit(1)
