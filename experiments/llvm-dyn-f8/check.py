#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import hashlib
import re
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'llvm-dyn-f1'))
from check import MODES, SCALAR, run

FLAG = '--experimental-llvm-dyn-f8'


def build(cc, src, mode, exe, order=(1, 2)):
    ir, obj, runtime = (exe.with_suffix(s) for s in ('.ll', '.o', '.rt.o'))
    asm = Path(str(ir) + '.runtime.s')
    run(cc, src, ir, mode, FLAG)
    text = ir.read_bytes()
    assert text.count(b'define internal %f1_cell') >= 2
    assert b'call %f1_cell @f4_leaf(' in text
    assert text.count(b'call %f1_cell @f8_recur(') >= 3
    rec_body = text.split(b'define internal %f1_cell @f8_recur(', 1)[1]
    args = dict(re.findall(rb'(%.+?) = call %f1_cell @f1_addsub\([^\n]+%f1_cell \{ i64 ([12]), i8 10, i1 false \}, i1 true\)', rec_body))
    calls = re.findall(rb'call %f1_cell @f8_recur\(%f1_cell (%[^)]+)\)', rec_body)
    assert tuple(int(args[arg]) for arg in calls) == order, calls
    run('python3', SCALAR / 'llvm_aot.py', ir, obj)
    run('python3', SCALAR / 'link_runtime.py', asm)
    run('as', '-o', runtime, asm)
    run('ld', '-o', exe, obj, runtime)
    assert not run('nm', '-u', exe).stdout


def main():
    cc, cap = (Path(p).resolve() for p in sys.argv[1:])
    src = HERE / 'f8-combined-own.prg'
    assert hashlib.sha256(src.read_bytes()).hexdigest() == '56a4259a9162d88a9189a14512e8b7cb10afd6333c82e8eec8d80f56b42d9983'
    stdout = (cap / 'combined.stdout').read_bytes()
    assert hashlib.sha256(stdout).hexdigest() == 'b1073c9a78d378bf56ded85f275f66995ae689deaf66069e96d30af666c966b5'
    assert not (cap / 'combined.stderr').read_bytes()
    inverse = HERE / 'f8-inverse-own.prg'
    assert hashlib.sha256(inverse.read_bytes()).hexdigest() == '2571a0b0044cc9a969bb68283a99e52951b27945033fab62246c86da920188b7'
    inverse_stdout = (cap / 'inverse.stdout').read_bytes()
    assert inverse_stdout == stdout and not (cap / 'inverse.stderr').read_bytes()
    deferred = HERE / 'f8-deferred-own.prg'
    assert hashlib.sha256(deferred.read_bytes()).hexdigest() == 'ecab7f095de61c6ef4ff3fce7b9b41b69833d66b20cbaf35686d7f94931e75eb'
    deferred_stdout = (cap / 'deferred.stdout').read_bytes()
    assert hashlib.sha256(deferred_stdout).hexdigest() == '2eff0937fa330b08749b65a5067512c302fe6067f8dc09c086d4a1733b088d75'
    assert not (cap / 'deferred.stderr').read_bytes()
    first_trip = HERE / 'f8-first-trip-own.prg'
    trip_text = first_trip.read_text()
    assert hashlib.sha256(first_trip.read_bytes()).hexdigest() == '6f87b982dce350bb25dd83a5451bcdb8d8a15ce271d3a56a99324e071616276e'
    trip_stdout = (cap / 'first-trip.stdout').read_bytes()
    assert hashlib.sha256(trip_stdout).hexdigest() == '954f0a18e24e2202ddbada35a66b971d88aef31621209a202a126f9e6fe1e495'
    assert not (cap / 'first-trip.stderr').read_bytes()
    raw = src.read_text()
    with tempfile.TemporaryDirectory(prefix='f8-') as td:
        w = Path(td)
        # Dispatch by validated roles, not by declaration order or spelling.
        main, helpers = raw.split('\nfunction CountUp(n)', 1)
        leaf, recur = helpers.split('\nfunction SplitSum(n)', 1)
        swapped = w / 'swapped.prg'
        swapped.write_text(main + '\nfunction SplitSum(n)' + recur + '\nfunction CountUp(n)' + leaf)
        for j, mode in enumerate(MODES):
            for name, case, order in [('own', src, (1, 2)), ('swapped', swapped, (1, 2)), ('inverse', inverse, (2, 1)), ('deferred', deferred, (2, 1)), ('first-trip', first_trip, (2, 1))]:
                exe = w / f'{name}-{j}'
                build(cc, case, mode, exe, order)
                r = run('timeout', '5', exe)
                expected = {'inverse': inverse_stdout, 'deferred': deferred_stdout, 'first-trip': trip_stdout}.get(name, stdout)
                assert (r.stdout, r.stderr) == (expected, b'')
                print(mode, name, f'IR verified, ELF linked, {len(expected)} bytes stdout exact, stderr empty, rc 0')
            for name, value in [('high', '25'), ('promoted', '-9223372036854775808')]:
                case = w / f'{name}.prg'
                case.write_text(raw.replace('local x := -1', f'local x := {value}').replace('? CountUp(x)\n? SplitSum(x)', '? SplitSum(x)\n? CountUp(x)', 1))
                exe = w / f'{name}-{j}'
                build(cc, case, mode, exe)
                r = run('timeout', '5', exe, expected=1)
                assert r.stdout.startswith(b'Limit: F7 requires an integer recursive argument no larger than 24\n') and not r.stderr
                assert (b'  at splitsum' in r.stdout and b'  at main' in r.stdout) == (j == 0)
                print(mode, name, 'runtime rejection and trace profile')
            bad = w / 'bad.ll'
            run(cc, src, bad, mode, '--experimental-llvm-dyn-f7', expected=1)
            for name, changed in {
                'unassigned-main': deferred.read_text().replace('local x\n', 'local x\n? x\n'),
                'unassigned-join': deferred.read_text().replace('   r := a\nendif', 'endif', 1),
                'unassigned-other-arm': deferred.read_text().replace('   do while j < n\n', '   ? r\n   do while j < n\n', 1),
                'unassigned-zero-trip': trip_text.replace('j := 1', 'j := 2'),
                'unassigned-weaker-branch': trip_text.replace('if n < 2', 'if n < 1', 1),
                'unassigned-bound-overwritten': trip_text.replace('else\n   do while', 'else\n   n := 1\n   do while', 1),
                'unassigned-counter-overwritten': trip_text.replace('else\n   do while', 'else\n   j := n\n   do while', 1),
                'unassigned-tag-not-proven': trip_text.replace('local x\n', 'local x, v := 9223372036854775807 + 1\n? CountUp(v)\n', 1),
                'unassigned-for-reassigned-argument': trip_text.replace('local x\n', 'local x, v := 3\n', 1).replace('? CountUp(x)', '? CountUp(v)\n   v := 9223372036854775807 + 1', 1),
                'unassigned-for-body': deferred.read_text().replace('local x', 'local x, t', 1).replace('   ? CountUp(x)', '   t := x\n   ? CountUp(x)', 1).replace('next\n? x', 'next\n? t', 1),
                'wrong-arity': raw.replace('CountUp(x)', 'CountUp(x, x)', 1),
                'byref': raw.replace('CountUp(x)', 'CountUp(@x)', 1),
                'array': raw.replace('CountUp(x)', 'CountUp({x})', 1),
                'missing-target': raw.replace('CountUp(x)', 'Missing(x)', 1),
                'cross-call': raw.replace('SplitSum(n - 2)', 'CountUp(n - 2)'),
                'duplicate-two': inverse.read_text().replace('SplitSum(n - 1)', 'SplitSum(n - 2)'),
                'wrong-decrement': raw.replace('SplitSum(n - 2)', 'SplitSum(n - 1)'),
                'nonleaf-call': raw.replace('r := a', 'r := SplitSum(n)'),
                'duplicate-helper': raw.replace('function CountUp(n)', 'function SplitSum(n)'),
            }.items():
                case = w / f'{name}.prg'
                case.write_text(changed)
                r = run(cc, case, bad, mode, FLAG, expected=1)
                if name.startswith('unassigned-'):
                    assert b'read before guaranteed assignment' in r.stderr, r.stderr
                assert not bad.exists() and not Path(str(bad) + '.runtime.s').exists()
                print(mode, name, 'compile-time rejection')


if __name__ == '__main__':
    main()
