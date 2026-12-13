#!/usr/bin/env python3
"""Read-only local-string Len on Linux x86-64 LLVM, with exact streams."""
import hashlib
import os
from pathlib import Path
import subprocess as sp
import sys

os.chdir(Path(__file__).resolve().parent)


def call(*args):
    return sp.run(args, check=True, capture_output=True, timeout=30)


def run_aot(source, tag, balance=False):
    p = f'run/{tag}'
    call('run/hbc', source, p + '.ll', '--experimental-llvm')
    ir = Path(p + '.ll')
    text = ir.read_text()
    counts = (text.count('call ptr @rt_strcat('), text.count('call ptr @rt_strcpy('))
    if balance:
        text = text.replace('define i64 @ll_main()',
            '@hbc_mem_allocs = external dso_local global i64\n'
            '@hbc_mem_frees = external dso_local global i64\ndefine i64 @ll_main()', 1)
        assert text.count('ret i64 0') == 1
        text = text.replace('ret i64 0',
            '%da = load i64, ptr @hbc_mem_allocs\n'
            '  %df = load i64, ptr @hbc_mem_frees\n'
            '  %delta = sub i64 %da, %df\n'
            '  call void @rt_int(i64 %delta)\n  ret i64 0', 1)
        ir.write_text(text)
    call('python3', 'llvm_aot.py', p + '.ll', p + '.o')
    call('python3', 'link_runtime.py', p + '.ll.runtime.s')
    call('as', '-o', p + '-rt.o', p + '.ll.runtime.s')
    if balance:
        call('objcopy', '--globalize-symbol', 'hbc_mem_allocs',
             '--globalize-symbol', 'hbc_mem_frees', p + '-rt.o')
    call('ld', '-o', p, p + '.o', p + '-rt.o')
    result = call(p)
    return result.stdout, result.stderr, counts


# Captures from Harbour 694428e1, hbmk2 -q0 -gtstd.
CASES = {
    'lenborrowed': (b'\n         4', b'         4', (0, 0)),
    'lenowned': (b'         3          3', b'         3', (1, 1)),
    'lenreplace': (b'\n         2', b'         4         0', (2, 0)),
}
for name, (out, err, counts) in CASES.items():
    assert run_aot(name + '.prg', name) == (out, err, counts), name
    assert run_aot(name + '.prg', name + '-balance', True) == (out + b'         0', err, counts), name
    print(f'PASS {name}: exact streams, no extra string copies, delta=0')

for body, diagnostic in (
    ('LOCAL src := "s", dst\n? Len( dst )\ndst := src', b'expression unsupported: Nil'),
    ('LOCAL s := "q"\ns += "x"\n? Len( s + "x" )', b'len() only on fixed I64 arrays'),
):
    p = Path('run/len-negative.prg')
    p.write_text(f'PROCEDURE Main()\n{body}\nRETURN\n')
    r = sp.run(['run/hbc', str(p), 'run/len-negative.ll', '--experimental-llvm'], capture_output=True)
    assert r.returncode == 1 and diagnostic in r.stderr, r.stderr
print('PASS observable NIL and runtime concat length remain outside this cut')

if len(sys.argv) == 2:
    source = Path(sys.argv[1]).resolve()
    sha = lambda data: hashlib.sha256(data).hexdigest()
    assert sha(source.read_bytes()) == 'e6988e6f3320bfc5ac75b66f7c8e51c4d2868f03a284dfe439976687f5f0504a'
    out, err, counts = run_aot(str(source), 'len-original')
    assert len(out) == 1351762 and sha(out) == 'cb7b9694116886ac1bb5ff04fd6c49619a15fc24efa1c99bc1b08569151c674c'
    assert len(err) == 32 and sha(err) == '1da04e0e83de0cdaad87976273da040fe7e6b4fa635e2a93684cb6bbc96e63a8'
    assert counts == (2, 1), counts
    assert run_aot(str(source), 'len-original-balance', True) == (out + b'         0', err, counts)
    print('PASS intact longstr2: exact stream sizes and hashes, direct delta=0')
