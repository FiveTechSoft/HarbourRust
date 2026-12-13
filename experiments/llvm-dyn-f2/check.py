#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Verify bounded F2 gates with pinned GTSTD captures."""
import argparse
import hashlib
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'llvm-dyn-f1'))
from check import F1, MODES, SCALAR, run

F2 = '--experimental-llvm-dyn-f2'


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('candidate', type=lambda x: Path(x).resolve())
    p.add_argument('captures', type=Path)
    a = p.parse_args()
    probes = {
        'f2-while-fib-own': '52331800667b89a841669244ac845734d900dced3a7e540be6cf93714f976483',
        'f2-while-fib-prefix': 'ed7951f4559fda9cdb1b6f26bf133aa29ddd088a5c8fc14c12fd1aad55fdda48',
    }
    probes['f2-min-condition'] = '86b4d669cea5fbfc1a8dc1334d09006813c0c8f3db9f2efdbb0d7d0fde6ae657'
    with tempfile.TemporaryDirectory(prefix='hbc-f2-') as td:
        work = Path(td)
        for name, digest in probes.items():
            src = HERE / f'{name}.prg'
            assert hashlib.sha256(src.read_bytes()).hexdigest() == digest
            stdout = (a.captures / (name + '.stdout')).read_bytes()
            stdout_only = name == 'f2-min-condition'
            expected_hash = ('1219e79d3cf1a1b158702484233fcafa8d646f08949ae79ab3fb16a4f9fabf6c'
                             if stdout_only else '15cb093ee175ec110d121369e5419f21891200fd4985d340ab98d67c081c0cf3')
            assert hashlib.sha256(stdout).hexdigest() == expected_hash
            if not stdout_only:
                assert (a.captures / (name + '.stderr')).read_bytes() == b''
            for j, mode in enumerate(MODES):
                prefix = work / f'{name}-{j}'
                ir = prefix.with_suffix('.ll')
                runtime = Path(str(ir) + '.runtime.s')
                obj, rt_obj = prefix.with_suffix('.o'), prefix.with_suffix('.rt.o')
                run(a.candidate, src, ir, mode, F2)
                assert b'br label %f2_test' in ir.read_bytes()
                assert (b'store volatile ptr %f1_frame' in ir.read_bytes()) == (j == 0)
                print(name, mode, 'IR emitted')
                run('python3', SCALAR / 'llvm_aot.py', ir, obj)
                print(name, mode, 'LLVM verified, object emitted')
                run('python3', SCALAR / 'link_runtime.py', runtime)
                run('as', '-o', rt_obj, runtime)
                run('ld', '-o', prefix, obj, rt_obj)
                assert run('nm', '-u', prefix).stdout == b''
                print(name, mode, 'ELF linked, no undefined symbols')
                r = run(prefix)
                assert r.stdout == stdout and r.stderr == b''
                scope = '; oracle stderr not in capture' if stdout_only else '; both streams match'
                print(name, mode, f'execution: rc=0, {len(stdout)} exact stdout bytes{scope}')

        rejected = {
            'for': 'local x := 0\nfor x := 1 to 3\nnext',
            'call': 'local x := abs(1)',
            'array': 'local x := {1}',
            'byref': 'local x := 1\n? @x',
            'return-value': 'return 1',
            'local-in-loop': 'local x := 0\nwhile x < 0\nlocal y := 1\nenddo',
            'nested': 'local x := 0\nwhile x < 0\nwhile x < 0\nenddo\nenddo',
            'expr-inc': 'local x := 0\nwhile ++x < 2\nenddo',
            'postfix': 'local x := 0\nx++',
            'if': 'local x := 0\nif x < 0\nendif',
            'positive-out-of-range-rhs': 'local x := 0\ndo while x < 9223372036854775808\nenddo',
            'other-comparison': 'local x := 0\nwhile x <= 0\nenddo',
        }
        for name, body in rejected.items():
            src = work / f'{name}.prg'
            out = work / f'{name}.ll'
            src.write_text(f'procedure Main()\n{body}\nreturn\n')
            for mode in MODES:
                r = run(a.candidate, src, out, mode, F2, expected=1)
                assert b'LLVM Dyn F2:' in r.stderr and not out.exists()
                assert not Path(str(out) + '.runtime.s').exists()
                if name == 'positive-out-of-range-rhs':
                    assert b'integer outside signed 64-bit range' in r.stderr
            print('rejected in both F2 trace modes:', name)
        src = HERE / 'f2-while-fib-prefix.prg'
        for flags in [(F2,), (MODES[0], F2, F1), (MODES[0], F2, '--target=windows'), (MODES[0], F2, '--instrument')]:
            out = work / 'flags.ll'
            assert run(a.candidate, src, out, *flags, expected=1).stderr and not out.exists()
        print('four incompatible flag profiles rejected')


if __name__ == '__main__':
    main()
