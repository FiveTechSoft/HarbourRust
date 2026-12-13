#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Verify duplicate entry trace mark removal against the base compiler."""
import argparse
import subprocess as sp
import sys
import tempfile
from pathlib import Path
G=Path(__file__).resolve().parent
D=G
P=G/'trace-entry'
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--base-compiler',type=Path,required=True)
parser.add_argument('--compiler',type=Path,required=True)
args=parser.parse_args()
BASE,CAND=args.base_compiler.resolve(),args.compiler.resolve()
def r(*args,**kw):return sp.run(args,timeout=60,**kw)
def check(*args):return r(*args,capture_output=True,check=True)
def capture(exe,join=False):
    p=r(exe,stdout=sp.PIPE,stderr=sp.STDOUT if join else sp.PIPE);return p.returncode,p.stdout,p.stderr
flag='--experimental-llvm'; nt='--experimental-llvm-no-trace'; tracecases=['raw','formatted','owned','recursive','closed-eval','discarded-literal','trace-first-error','trace-recursive-error']
with tempfile.TemporaryDirectory() as tmp:
 w=Path(tmp)
 sources=[(x,P/f'{x}.prg') for x in tracecases]+[(p.stem,p) for p in sorted(D.glob('error-*.prg'))]+[(x,D/f'{x}.prg') for x in ('procline','loopcontrol','discardeffects')]
 for c,src in sources:
    ir=w/'same.ll'; prev=None
    for h in (BASE,CAND):
        check(h,src,ir,nt); parts=(ir.read_bytes(),Path(str(ir)+'.runtime.s').read_bytes())
        if prev is not None: assert parts==prev,c
        prev=parts
    if c in ('recursive','formatted','trace-first-error','trace-recursive-error'):
        asm=w/'native.s'; check(BASE,src,asm); original=asm.read_bytes(); check(CAND,src,asm); assert original==asm.read_bytes(),c
    pair={};counts=[]
    for side,h in [('base',BASE),('candidate',CAND)]:
        ir=w/f'{c}-{side}.ll'; check(h,src,ir,flag); counts.append(ir.read_text().count('store volatile ptr @str'))
        if c in ('raw','formatted','owned','closed-eval','discarded-literal') and side=='candidate':
            assert ir.read_bytes()==(w/f'{c}-base.ll').read_bytes(),c
        rt=Path(str(ir)+'.runtime.s'); obj=ir.with_suffix('.o'); rto=ir.with_suffix('.rt.o'); exe=ir.with_suffix('.exe')
        check(sys.executable,D/'llvm_aot.py',ir,obj);check(sys.executable,D/'link_runtime.py',rt);check('as','-o',rto,rt);check('ld','-o',exe,obj,rto);pair[side]=exe
    a,b=(capture(x) for x in pair.values()); assert a==b and a[0]==int('error' in c),(c,a,b)
    assert capture(pair['base'],True)==capture(pair['candidate'],True),c
    assert counts[0]>=counts[1],(c,counts)
    if c in ('recursive','trace-first-error','trace-recursive-error'): assert counts[0]-counts[1]==1,(c,counts)
    if c == 'trace-first-error':
        assert b'at first (' in a[1] and b'trace-first-error.prg:2)' in a[1], a
    if c == 'trace-recursive-error':
        assert a[1].count(b'at dive (') == 4 and b'at main (' in a[1], a
    print('PASS',c,'rc',a[0],f'marks {counts[0]} -> {counts[1]} exact channels+combined; no-trace IR/sidecar unchanged',flush=True)
 src=G/'probes/trace-empty.prg'; ir=w/'rej.ll'; a=r(BASE,src,ir,flag,capture_output=True);b=r(CAND,src,ir,flag,capture_output=True)
 assert a.returncode==b.returncode==1 and a.stderr==b.stderr
 assert not ir.exists() and not Path(str(ir)+'.runtime.s').exists()
 print('PASS empty source function still rejects',flush=True)
 for src in (P/'recursive.prg', D/'error-include.prg', D/'error-recursive.prg', D/'procline.prg'):
    for mode in (flag,nt):
        sidecars=[]
        plain=None
        for h in (BASE,CAND):
            ir=w/'windows.ll'
            check(h,src,ir,mode,'--target=windows')
            sidecars.append(Path(str(ir)+'.runtime.s').read_bytes())
            if mode==nt:
                if plain is None: plain=ir.read_bytes()
                else: assert ir.read_bytes()==plain, src.name
            obj=w/'windows.o'
            check(sys.executable,D/'llvm_aot.py',ir,obj,'windows')
            assert obj.read_bytes().startswith(b'\x64\x86'),src.name
        assert sidecars[0]==sidecars[1],src.name
    print('PASS Windows',src.stem,'COFF + unchanged sidecar, no execution')
