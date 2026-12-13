#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import hashlib
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'llvm-dyn-f1'))
from check import MODES, SCALAR, run

F4 = '--experimental-llvm-dyn-f4'


def main():
    compiler, captures = (Path(v).resolve() for v in sys.argv[1:])
    src = HERE / 'f4-numeric-call-cell.prg'
    assert hashlib.sha256(src.read_bytes()).hexdigest() == 'a5ffc3fdbfbf8939eada608b2aef375586fc5ecebd4ce3c81c97c27154b5bcd4'
    stdout = (captures / 'call.stdout').read_bytes()
    assert hashlib.sha256(stdout).hexdigest() == '9663d2e19f26d07d427cef92c22c9533a223c0ac15df1d170195407ca529ecc0'
    assert (captures / 'call.stderr').read_bytes() == b''
    with tempfile.TemporaryDirectory(prefix='hbc-f4-') as td:
        w = Path(td)
        for index, mode in enumerate(MODES):
            ir, obj, exe, rt = (w / f'{index}.{ext}' for ext in ('ll', 'o', 'exe', 'rt.o'))
            asm = Path(str(ir) + '.runtime.s')
            run(compiler, src, ir, mode, F4)
            assert b'define internal %f1_cell @f4_leaf(%f1_cell %arg)' in ir.read_bytes()
            assert ir.read_bytes().count(b'store volatile ptr %f1_prev, ptr @hbc_trace_top') == (2 if index == 0 else 0)
            print(mode, 'IR emitted')
            run('python3', SCALAR / 'llvm_aot.py', ir, obj)
            print(mode, 'LLVM verified and emitted object')
            run('python3', SCALAR / 'link_runtime.py', asm)
            run('as', '-o', rt, asm)
            run('ld', '-o', exe, obj, rt)
            assert run('nm', '-u', exe).stdout == b''
            print(mode, 'ELF linked without undefined symbols')
            r = run(exe)
            assert (r.stdout, r.stderr) == (stdout, b'')
            print(mode, 'execution exact: rc=0, 197 stdout bytes, empty stderr')
            for slice_num in (1, 2, 3):
                run(compiler, src, w / 'bad.ll', mode, f'--experimental-llvm-dyn-f{slice_num}', expected=1)
                assert not (w / 'bad.ll').exists()
        base = src.read_text()
        for label, text in {
            'unknown': base.replace('EchoCell(a)', 'Unknown(a)', 1),
            'wrong-arity': base.replace('EchoCell(a)', 'EchoCell(a, z)', 1),
            'unknown-local': base.replace('EchoCell(a)', 'EchoCell(missing)', 1),
            'byref': base.replace('EchoCell(a)', 'EchoCell(@a)', 1),
            'array': base.replace('EchoCell(a)', 'EchoCell({a})', 1),
            'recursive': base.replace('value := 0', 'held := EchoCell(value)', 1),
            'for': base.replace('value := 0', 'for value := 0 to 2\nnext', 1),
            'empty-return': base.replace('return held', 'return', 1),
        }.items():
            bad = w / f'{label}.prg'
            bad.write_text(text)
            for mode in MODES:
                run(compiler, bad, w / 'bad.ll', mode, F4, expected=1)
                assert not (w / 'bad.ll').exists() and not (w / 'bad.ll.runtime.s').exists()
            print('reject in both modes:', label)


if __name__ == '__main__':
    main()
