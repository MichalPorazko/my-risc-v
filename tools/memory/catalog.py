#!/usr/bin/env python3
"""Inventory pinned public macro libraries; optionally fetch models or ALL views.
No SRAM is generated. Every downloaded file is verified against its Git blob SHA.
Catalogued availability is not electrical/physical qualification.
"""
from __future__ import annotations
import argparse, hashlib, json, re, sys, time
from pathlib import Path, PurePosixPath
from urllib.request import Request, urlopen
from urllib.error import HTTPError, URLError
ROOT=Path(__file__).resolve().parents[2]

def get(url: str) -> bytes:
    for attempt in range(3):
        try:
            with urlopen(Request(url,headers={"User-Agent":"cache-memory-catalog/1.0"}),timeout=90) as r:
                return r.read()
        except (HTTPError,URLError,TimeoutError):
            if attempt==2: raise
            time.sleep(2**attempt)
    raise RuntimeError("unreachable")

def git_hash(data: bytes) -> str:
    return hashlib.sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest()

def macro_shape(name: str) -> dict | None:
    m=re.fullmatch(r"RM_IHPSG13_([12])P_(\d+)x(\d+)_c\d+(?:_bm_bist)?",name)
    if m: return {"depth":int(m[2]),"width":int(m[3]),"ports":"1RW" if m[1]=="1" else "2RW"}
    m=re.fullmatch(r"gf180mcu_fd_ip_sram__sram(\d+)x(\d+)m\d+wm\d+",name)
    if m: return {"depth":int(m[1]),"width":int(m[2]),"ports":"1RW"}
    m=re.fullmatch(r"sky130_sram_\d+kbyte_(1rw1r|1rw|1r1w|2rw)_(\d+)x(\d+)_(\d+)",name)
    if m: return {"depth":int(m[3]),"width":int(m[2]),"ports":m[1].upper(),"write_granule":int(m[4])}
    return None

def main() -> int:
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--test-models',action='store_true',help='Fetch selected regression models, documents and licenses')
    p.add_argument('--all',action='store_true',help='Fetch every file under all three library prefixes (can be large)')
    p.add_argument('--output',type=Path,default=ROOT/'build/memory/catalog.json')
    p.add_argument('--vendor-dir',type=Path,default=ROOT/'build/memory/vendor')
    args=p.parse_args()
    sources=json.loads((ROOT/'tools/memory/sources.lock.json').read_text())
    catalog={"sources":sources,"macros":[],"files":[],"scope":"Pinned IHP SRAM, GF180 SRAM, and RISu064 SKY130 directory only"}
    for tech,src in sources.items():
        rev=src['revision'];repo=src['repo']
        if not re.fullmatch('[0-9a-f]{40}',rev): raise ValueError('Expected an immutable commit SHA')
        tree=json.loads(get(f'https://api.github.com/repos/{repo}/git/trees/{rev}?recursive=1'))
        if tree.get('truncated'): raise RuntimeError(f'{repo}: truncated tree, refusing incomplete inventory')
        files=[e for e in tree['tree'] if e['type']=='blob' and
               (e['path'].startswith(src['prefix']) or e['path'] in ('LICENSE','LICENSE.txt','LICENSE.md','COPYING','AUTHORS'))]
        names={}
        for e in files:
            name=PurePosixPath(e['path']).name
            if name.endswith('.v') and not name.endswith('.bb.v'):
                base=name[:-2];shape=macro_shape(base)
                if shape: names[base]=shape
        # Longest match prevents a non-BIST name from stealing BIST views.
        owned={name:[] for name in names}
        for e in files:
            base=PurePosixPath(e['path']).name
            matches=[n for n in names if base.startswith((n+'.',n+'_'))]
            if matches: owned[max(matches,key=len)].append(e['path'])
        for name,shape in sorted(names.items()):
            views=owned[name]
            catalog['macros'].append(dict(technology=tech,name=name,**shape,views=views,
                audited_adapter=name+'.v' in src['test_models']))
        wanted=set(src['test_models'])
        found={PurePosixPath(e['path']).name for e in files}
        if wanted-found: raise RuntimeError(f'Missing pinned test models: {wanted-found}')
        for e in files:
            path=e['path'];name=PurePosixPath(path).name
            record={"technology":tech,"path":path,"git_blob_sha":e['sha'],"bytes":e.get('size'),
                    "url":f'https://raw.githubusercontent.com/{repo}/{rev}/{path}'}
            catalog['files'].append(record)
            doc_model=name.endswith('.txt') and name[:-4]+'.v' in wanted
            license_file=path in ('LICENSE','LICENSE.txt','LICENSE.md','COPYING','AUTHORS')
            if not (args.all or (args.test_models and (name in wanted or doc_model or license_file))): continue
            relative=PurePosixPath(path)
            if relative.is_absolute() or '..' in relative.parts: raise ValueError('Unsafe repository path')
            dest=args.vendor_dir/tech/path
            if dest.exists() and git_hash(dest.read_bytes())==e['sha']: continue
            data=get(record['url'])
            if git_hash(data)!=e['sha']: raise RuntimeError(f'Blob hash mismatch: {path}')
            dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(data)
        print(f'{tech}: {len(names)} macro types, {len(files)} source files, {sum(e.get("size",0) for e in files)} bytes',flush=True)
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(json.dumps(catalog,indent=2)+'\n')
    lines=['# Pinned SRAM catalogue', '', '| Library | Macro | Depth x width | Ports | GDS | LEF | LIB | Adapter tested by suite |',
           '|---|---|---|---|---|---|---|---|']
    for m in catalog['macros']:
        flags=['yes' if any('.'+ext in p for p in m['views']) else 'NO' for ext in ('gds','lef','lib')]
        line=f"| {m['technology']} | {m['name']} | {m['depth']} x {m['width']} | {m['ports']} | {' | '.join(flags)} | {'yes' if m['audited_adapter'] else 'no'} |"
        lines.append(line); print(line,flush=True)
    lines+=['', 'Ports/dimensions are inventory metadata, not a collision or timing guarantee.',
            'Presence of a view does not establish that its internal cell name or technology revision matches.',
            'The 2 KiB RISu064 SKY130 black-box declaration drops the _8 suffix: not enabled as a backend.',
            'Full immutable revisions, file hashes and view paths are in catalog.json.']
    args.output.with_suffix('.md').write_text('\n'.join(lines)+'\n')
    print(f'Wrote {args.output}; availability does NOT imply signoff readiness')
    return 0
if __name__=='__main__':
    try: sys.exit(main())
    except (HTTPError,URLError,TimeoutError,ValueError,RuntimeError,KeyError) as exc:
        print(f'ERROR: {exc}',file=sys.stderr);sys.exit(1)
