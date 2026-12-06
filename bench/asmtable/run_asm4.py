#!/usr/bin/env python3
"""ASMTABLE4 baseline: hbc (asm) vs hbc --experimental-llvm vs rustc -O on three own kernels.
usage: run_asm4.py HBC KERNEL_DIR  (env HARBOUR_LLVM_LIB, repo experiments/llvm-scalar in LLVMDIR)
Per kernel: instructions and bytes of the kernel function(s) (objdump of the final binary), whole-process time
(min and median of RUNS runs, ROUNDS interleaved rounds), output equality after stripping spaces/newlines."""
import subprocess,sys,os,re,statistics,time,shutil
hbc,kd=sys.argv[1],sys.argv[2]; E=os.environ['LLVMDIR']; RUNS=int(os.environ.get('RUNS','15')); ROUNDS=int(os.environ.get('ROUNDS','3'))
SYMS={'sum':{'hbc':['hbc_fn_kern'],'llvm':['ll_kern'],'rust':['kern']},
      'calls':{'hbc':['hbc_fn_kern','hbc_fn_f'],'llvm':['ll_kern','ll_f'],'rust':['kern','f']},
      'array16':{'hbc':['hbc_fn_kern'],'llvm':['ll_kern'],'rust':['kern']}}
def sh(c,**k): return subprocess.run(c,shell=True,capture_output=True,text=True,**k)
def build(k):
    d=os.path.join(kd,k); r=[]
    def x(c):
        p=sh(c,cwd=kd);
        if p.returncode: raise SystemExit('FAIL '+c+p.stderr[:300])
    x(f'{hbc} {k}.prg {k}.s && as -o {k}.h.o {k}.s && ld -o {k}.hbc {k}.h.o')
    x(f'{hbc} {k}.prg {k}.ll --experimental-llvm && python3 {E}/llvm_aot.py {k}.ll {k}.l.o && python3 {E}/link_runtime.py {k}.ll.runtime.s && as -o {k}.lr.o {k}.ll.runtime.s && ld -o {k}.llvm {k}.l.o {k}.lr.o')
    x(f'rustc -O -C debuginfo=0 {k}.rs -o {k}.rust')
def sizes(path,syms,kind):
    ni=nb=0
    nm=sh(f'nm {path}').stdout.split('\n')
    for s in syms:
        full=[l.split()[-1] for l in nm if l.split() and (l.split()[-1]==s or (kind=='rust' and re.search(r'\d'+s+r'$',l.split()[-1]) and re.search(r'_RNvC.*\d+'+'(kern|f)$',l.split()[-1])))]
        if not full: raise SystemExit('no symbol '+s+' in '+path)
        out=sh(f'objdump -d --no-show-raw-insn --disassemble={full[0]} {path}').stdout.split('\n')
        ins=[l for l in out if re.match(r'\s+[0-9a-f]+:\t',l)]
        addrs=[int(l.split(':')[0],16) for l in ins]
        ni+=len(ins)
        raw=sh(f'objdump -d --disassemble={full[0]} {path}').stdout.split('\n')
        for l in raw:
            m=re.match(r'\s+[0-9a-f]+:\t((?:[0-9a-f]{2} )+)',l)
            if m: nb+=len(m.group(1).split())
    return ni,nb
def t(path):
    a=time.perf_counter(); p=subprocess.run([path],capture_output=True); b=time.perf_counter(); return (b-a)*1000,p.stdout.replace(b' ',b'').replace(b'\n',b'')
res={}
for k in SYMS:
    build(k)
    paths={b:os.path.join(kd,f'{k}.{b}') for b in ('hbc','llvm','rust')}
    outs={b:t(paths[b])[1] for b in paths}
    eq=len(set(outs.values()))==1
    times={b:[] for b in paths}
    for r in range(ROUNDS):
        for b in paths:
            times[b]+= [t(paths[b])[0] for _ in range(RUNS)]
    row={'eq':eq,'out':outs['rust'].decode()}
    for b in paths:
        ni,nb=sizes(paths[b],SYMS[k][b],b)
        row[b]=(ni,nb,min(times[b]),statistics.median(times[b]))
    res[k]=row
print('kernel   | instructions hbc/LLVM/Rust | bytes hbc/LLVM/Rust | time ms min hbc/LLVM/Rust | median hbc/LLVM/Rust | output equal')
for k,r in res.items():
    f=lambda i,fmt='{}': '/'.join(fmt.format(r[b][i]) for b in ('hbc','llvm','rust'))
    print(f"{k:8} | {f(0)} | {f(1)} | {f(2,'{:.1f}')} | {f(3,'{:.1f}')} | {r['eq']} ({r['out']})")
