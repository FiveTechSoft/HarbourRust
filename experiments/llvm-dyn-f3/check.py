#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import hashlib
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'llvm-dyn-f1'))
from check import F1, MODES, SCALAR, run

F2 = '--experimental-llvm-dyn-f2'
F3 = '--experimental-llvm-dyn-f3'


def main():
    cc, captures = map(lambda v: Path(v).resolve(), sys.argv[1:])
    src = HERE / 'f3-fib-base-case.prg'
    assert hashlib.sha256(src.read_bytes()).hexdigest() == '445a37573bad15b1d60d616ef58ead9fae8c6239ce670aaea5426ff059df0330'
    stdout = (captures / 'fib.stdout').read_bytes()
    assert hashlib.sha256(stdout).hexdigest() == 'ab277f84b94affe6ef744ede06e7429c4a63f1bddb46389539799898cb9f488f'
    assert (captures / 'fib.stderr').read_bytes() == b''
    with tempfile.TemporaryDirectory(prefix='hbc-f3-') as td:
        work = Path(td)
        for j, mode in enumerate(MODES):
            dest = work / f'fib-{j}'
            ir = dest.with_suffix('.ll')
            obj = dest.with_suffix('.o')
            asm = Path(str(ir) + '.runtime.s')
            rt = dest.with_suffix('.rt.o')
            run(cc, src, ir, mode, F3)
            text = ir.read_bytes()
            assert b'label %f3_yes' in text and b'label %f2_test' in text
            assert (b'store volatile ptr %f1_frame' in text) == (j == 0)
            print(mode, 'IR emitted')
            run('python3', SCALAR / 'llvm_aot.py', ir, obj)
            print(mode, 'LLVM verified and emitted object')
            run('python3', SCALAR / 'link_runtime.py', asm)
            run('as', '-o', rt, asm)
            run('ld', '-o', dest, obj, rt)
            assert run('nm', '-u', dest).stdout == b''
            print(mode, 'ELF linked without undefined symbols')
            r = run(dest)
            assert (r.stdout, r.stderr) == (stdout, b'')
            print(mode, 'execution exact: rc=0, 98 stdout bytes, empty stderr')
            for flag in (F1, F2):
                r = run(cc, src, work / 'rejected.ll', mode, flag, expected=1)
                assert not (work / 'rejected.ll').exists()
            print(mode, 'base-case probe still rejected under F1 and F2')
        for name, body in {
            'nested-if': 'if n < 2\nif n < 1\nendif\nendif',
            'if-in-loop': 'while n < 0\nif n < 2\nendif\nenddo',
            'elseif': 'if n < 1\nelseif n < 2\nendif',
            'return-value': 'if n < 2\nreturn n\nendif',
            'local-in-arm': 'if n < 2\nlocal r := 1\nendif',
            'call': 'if n < 2\n? f(n)\nendif',
            'byref': 'if n < 2\n? @n\nendif',
            'array': 'if n < 2\nn := {1}\nendif',
            'for': 'for n := 1 to 2\nnext',
        }.items():
            bad = work / f'{name}.prg'
            bad.write_text(f'procedure Main()\nlocal n := 0\n{body}\nreturn\n')
            for mode in MODES:
                out = work / f'{name}.ll'
                run(cc, bad, out, mode, F3, expected=1)
                assert not out.exists() and not Path(str(out) + '.runtime.s').exists()
            print('rejected in both F3 modes:', name)


if __name__ == '__main__':
    main()
