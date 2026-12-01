#!/usr/bin/env python3
"""Run standalone memory regressions; does not build the unfinished cache/core."""
from __future__ import annotations
import argparse,json,shutil,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
BUILD=ROOT/'build/memory/tests'
RTL=[ROOT/p for p in (ROOT/'rtl/memory/files.f').read_text().splitlines() if p.strip()]

def run_case(top: str, params: dict[str,int], vendor: Path | None, power: bool=False) -> None:
    label=top+'_'+'_'.join(f'{k}{v}' for k,v in params.items())+('_power' if power else '')
    output=BUILD/(label+'.vvp');log=BUILD/(label+'.log')
    cmd=['iverilog','-g2012','-DFUNCTIONAL','-s',top,'-o',str(output)]
    if power: cmd+=['-DUSE_POWER_PINS']
    cmd += [f'-P{top}.{k}={v}' for k,v in params.items()]
    if vendor: cmd += [str(vendor)]
    cmd += [str(p) for p in RTL]+[str(ROOT/'test/sv/memory'/f'{top}.sv')]
    texts=[]
    for command in (cmd,['vvp',str(output)]):
        proc=subprocess.run(command,cwd=ROOT,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=120)
        texts.append(proc.stdout);log.write_text('\n'.join(texts))
        if proc.returncode:
            print(proc.stdout);raise RuntimeError(f'{label} failed; see {log}')
    passed=[s for s in texts[-1].splitlines() if s.startswith('PASS ')]
    if not passed: raise RuntimeError(f'{label}: no PASS marker')
    print(passed[-1],flush=True)

def main() -> int:
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--vendor',action='store_true');args=p.parse_args()
    for tool in ('iverilog','vvp'):
        if not shutil.which(tool): raise RuntimeError(f'{tool} not installed; no HDL test has run')
    BUILD.mkdir(parents=True,exist_ok=True)
    vendor=None
    if args.vendor:
        srcs=json.loads((ROOT/'tools/memory/sources.lock.json').read_text())
        includes=[]
        for tech,src in srcs.items():
            for name in src['test_models']:
                hits=list((ROOT/'build/memory/vendor'/tech).rglob(name))
                if len(hits)!=1: raise RuntimeError(f'Run catalog.py --test-models first: {name}')
                includes+=['`timescale 1ns/1ps',f'`include "{hits[0]}"']
        vendor=BUILD/'vendor_models.sv';vendor.write_text('\n'.join(includes)+'\n')
    count=0
    def case(top,par,power=False):
        nonlocal count
        run_case(top,par,vendor,power);count+=1
    case('tb_rdw_reference',{})
    for w,d,g in [(1,1,1),(23,64,23),(32,257,8),(56,512,8)]:
        case('tb_mem_1rw',dict(WIDTH=w,DEPTH=d,GRANULE=g))
    for policy in (0,1,2): case('tb_mem_1r1w',dict(RDW_POLICY=policy))
    case('tb_cache_storage',dict(BACKEND=0))
    if args.vendor:
        profiles=[(1,256,32),(1,512,32),(1,64,64),
                  (2,64,8),(2,128,8),(2,256,8),(2,512,8),(3,256,32),(3,1024,8)]
        for backend,td,tw in profiles:
            for w,d,g in [(23,64,23),(56,td+1,8)]:
                case('tb_mem_1rw',dict(BACKEND=backend,TILE_DEPTH=td,TILE_WIDTH=tw,WIDTH=w,DEPTH=d,GRANULE=g))
        for backend,td,tw in [(1,256,32),(1,512,32),(2,256,8),(3,256,32),(3,1024,8)]:
            for policy in (0,1):
                case('tb_mem_1r1w',dict(BACKEND=backend,TILE_DEPTH=td,TILE_WIDTH=tw,
                    WIDTH=56,DEPTH=td+1,RDW_POLICY=policy))
        for backend in (1,2,3):
            case('tb_cache_storage',dict(BACKEND=backend))
            case('tb_mem_1rw',dict(BACKEND=backend,TILE_WIDTH=8 if backend==2 else 32,
                                  WIDTH=32,DEPTH=257,GRANULE=8),power=True)
    (BUILD/'summary.json').write_text(json.dumps({'passed_cases':count,'vendor_models':args.vendor,
        'kind':'Functional simulation; NOT STA, SDF, DRC/LVS, FPGA implementation, or silicon qualification'},indent=2)+'\n')
    print(f'PASS ALL: {count} regression configurations')
    return 0
if __name__=='__main__':
    try:sys.exit(main())
    except (RuntimeError,subprocess.TimeoutExpired) as exc:
        print(f'ERROR: {exc}',file=sys.stderr);sys.exit(1)
