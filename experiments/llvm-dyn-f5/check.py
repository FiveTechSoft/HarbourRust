#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import hashlib
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'llvm-dyn-f1'))
from check import MODES, SCALAR, run

F5 = '--experimental-llvm-dyn-f5'


def main():
    compiler, captures = (Path(v).resolve() for v in sys.argv[1:])
    src = HERE / 'f5-fib-function-own.prg'
    assert hashlib.sha256(src.read_bytes()).hexdigest() == '23ad6c6ce629a30db1c0ded4b668de1e756bf1b3ab00078bfbca5428251be768'
    stdout = (captures / 'fib-function.stdout').read_bytes()
    assert hashlib.sha256(stdout).hexdigest() == 'cd56a1cffb5d4a2dd52b58b96e7b8e13ce3be2b410402c0a31ace663060b26f3'
    assert (captures / 'fib-function.stderr').read_bytes() == b''
    with tempfile.TemporaryDirectory(prefix='hbc-f5-') as td:
        w = Path(td)
        for index, mode in enumerate(MODES):
            ir, obj, exe, rt = (w / f'{index}.{ext}' for ext in ('ll', 'o', 'exe', 'rt.o'))
            asm = Path(str(ir) + '.runtime.s')
            run(compiler, src, ir, mode, F5)
            leaf = ir.read_bytes().split(b'define internal %f1_cell @f4_leaf(', 1)[1]
            assert b'label %f3_yes' in leaf and b'label %f2_test' in leaf
            assert leaf.count(b'ret %f1_cell') == 1
            print(mode, 'IR emitted with branch, backedge and sole final return in leaf')
            run('python3', SCALAR / 'llvm_aot.py', ir, obj)
            print(mode, 'LLVM verified and emitted object')
            run('python3', SCALAR / 'link_runtime.py', asm)
            run('as', '-o', rt, asm)
            run('ld', '-o', exe, obj, rt)
            assert run('nm', '-u', exe).stdout == b''
            print(mode, 'ELF linked without undefined symbols')
            r = run(exe)
            assert (r.stdout, r.stderr) == (stdout, b'')
            print(mode, 'execution exact: rc=0, 140 stdout bytes, empty stderr')
            run(compiler, src, w / 'bad.ll', mode, '--experimental-llvm-dyn-f4', expected=1)
            assert not (w / 'bad.ll').exists()
        base = src.read_text()
        for label, text in {
            'recursive': base.replace('n := 0', 'answer := IterProbe(n)', 1),
            'byref': base.replace('IterProbe(input)', 'IterProbe(@input)', 1),
            'array': base.replace('IterProbe(input)', 'IterProbe({input})', 1),
            'for': base.replace('do while i < n', 'for i := 1 to n', 1).replace('enddo', 'next', 1),
            'early-return': base.replace('   answer := n', '   return n', 1),
            'local-in-arm': base.replace('   answer := n', '   local bad := n', 1),
        }.items():
            bad = w / f'{label}.prg'
            bad.write_text(text)
            for mode in MODES:
                run(compiler, bad, w / 'bad.ll', mode, F5, expected=1)
                assert not (w / 'bad.ll').exists() and not (w / 'bad.ll.runtime.s').exists()
            print('reject in both modes:', label)


if __name__ == '__main__':
    main()
