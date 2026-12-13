#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import hashlib
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'llvm-dyn-f1'))
from check import MODES, SCALAR, run

F7 = '--experimental-llvm-dyn-f7'


def build(cc, source, mode, dest):
    ir, obj, rt = (dest.with_suffix(s) for s in ('.ll', '.o', '.rt.o'))
    asm = Path(str(ir) + '.runtime.s')
    run(cc, source, ir, mode, F7)
    assert ir.read_bytes().count(b'call %f1_cell @f4_leaf') >= 3
    run('python3', SCALAR / 'llvm_aot.py', ir, obj)
    run('python3', SCALAR / 'link_runtime.py', asm)
    run('as', '-o', rt, asm)
    run('ld', '-o', dest, obj, rt)
    assert run('nm', '-u', dest).stdout == b''


def main():
    cc, cap = (Path(p).resolve() for p in sys.argv[1:])
    source = HERE / 'f7-binary-recursion.prg'
    assert hashlib.sha256(source.read_bytes()).hexdigest() == '7ba9199cfbf79ccd2ded0b9c561b2b5d44e1456f86ddaeba7c008026e1fb0e16'
    stdout = (cap / 'recursion.stdout').read_bytes()
    assert hashlib.sha256(stdout).hexdigest() == 'a1f318d5f1e8bfab2beae33a6c1f8cbcb57be60e93babc53f03b1555800cf143'
    assert (cap / 'recursion.stderr').read_bytes() == b''
    with tempfile.TemporaryDirectory(prefix='f7-') as td:
        w = Path(td)
        original = source.read_text()
        for j, mode in enumerate(MODES):
            exe = w / f'recur-{j}'
            build(cc, source, mode, exe)
            r = run('timeout', '5', exe)
            assert (r.stdout, r.stderr) == (stdout, b'')
            print(mode, 'IR verified, ELF linked, 165 bytes stdout exact, stderr empty, rc 0')
            run(cc, source, w / 'reject.ll', mode, '--experimental-llvm-dyn-f6', expected=1)
            for label, value in [('high', '25'), ('promoted', '-9223372036854775808')]:
                bad = w / f'{label}.prg'
                bad.write_text(original.replace('n := -3', f'n := {value}', 1))
                exe = w / f'{label}-{j}'
                build(cc, bad, mode, exe)
                r = run('timeout', '5', exe, expected=1)
                assert r.stdout.startswith(b'Limit: F7 requires an integer recursive argument no larger than 24\n') and r.stderr == b''
                assert (b'  at recur' in r.stdout and b'  at main' in r.stdout) == (j == 0)
                print(mode, label, 'bounded runtime rejection and trace profile exact')
            for label, text in {
                'nondecreasing': original.replace('Recur(n - 1)', 'Recur(n)'),
                'wrong-decrement': original.replace('Recur(n - 2)', 'Recur(n - 1)'),
                'arity': original.replace('Recur(n - 1)', 'Recur(n, n)'),
                'byref': original.replace('Recur(n - 1)', 'Recur(@n)'),
                'array': original.replace('Recur(n - 1)', 'Recur({n})'),
                'wrong-callee': original.replace('Recur(n - 1)', 'Main(n - 1)'),
                'changed-parameter': original.replace('left := Recur', 'n := 0\n   left := Recur'),
            }.items():
                bad = w / f'{label}.prg'
                bad.write_text(text)
                ir = w / 'reject.ll'
                run(cc, bad, ir, mode, F7, expected=1)
                assert not ir.exists() and not Path(str(ir) + '.runtime.s').exists()
                print(mode, label, 'compile-time rejection')


if __name__ == '__main__':
    main()
