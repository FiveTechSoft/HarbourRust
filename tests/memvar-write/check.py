#!/usr/bin/env python3
"""Oracle and ownership gate for explicit scalar MEMVAR statements."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'trycatch-linux'))
from memdelta_guard import emit_delta

POSITIVE = ('explicit-write', 'cross-shadow', 'lifespan', 'values', 'string-slot', 'materialized-once', 'balance')
NEGATIVE = {'index-destination': b'literal scalar destination', 'dynamic-destination': b'literal scalar destination',
            'array-value': b'needs a direct scalar RHS', 'dyn-value': b'needs a direct scalar RHS'}
NEGATIVE.update({name: b'needs a direct scalar RHS' for name in (
    'limit-owned-call', 'limit-call-break', 'limit-unwind-string', 'limit-unwind-int', 'limit-snapshot')})
VARS_SHA = '631c56be9a003b2219c8c9d8cab6fefbe0ec7807965b630c1f3b5f9e71a637dd'


def run(work, *args):
    proc = subprocess.run(args, cwd=work, stdin=subprocess.DEVNULL, capture_output=True, timeout=30)
    return (proc.returncode, proc.stdout, proc.stderr)


def rejected(got, out, diag):
    assert got[:2] == (1, b'') and diag in got[2] and not out.exists(), got


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('harbour_source', type=Path)
    parser.add_argument('compiler', type=Path)
    parser.add_argument('baseline', type=Path)
    args = parser.parse_args()
    hb = args.harbour_source.resolve()
    cc, base = args.compiler.resolve(), args.baseline.resolve()
    hbmk2 = hb / 'bin/linux/gcc/hbmk2'
    original = hb / 'tests/vars.prg'
    assert hashlib.sha256(original.read_bytes()).hexdigest() == VARS_SHA
    with TemporaryDirectory() as td:
        work = Path(td)
        captures = {}
        for name in (*POSITIVE, 'original'):
            source = original if name == 'original' else HERE / (name + '.prg')
            out = work / (name + '.oracle')
            got = run(work, hbmk2, '-q0', '-gtstd', source, '-o' + str(out))
            assert got[0] == 0, (name, got)
            captures[name] = run(work, out)
            assert captures[name][0] == 0 and not captures[name][2], (name, captures[name])
        assert captures['original'][1].split() == [b'3']
        for flags in ((), ('--external-as',)):
            for name in POSITIVE:
                source = HERE / (name + '.prg')
                out = work / (name + '.candidate')
                got = run(work, cc, source, out, '--instrument', *flags)
                assert got[0] == 0, (name, got)
                assert run(work, out) == captures[name], (name, flags, captures[name])
                rejected(run(work, base, source, work / 'base', *flags), work / 'base', b'identifier-led line')
                out.unlink()
                print(flags, name, 'exact', len(captures[name][1]), 'bytes')
            for name, diag in NEGATIVE.items():
                out = work / (name + '.candidate')
                rejected(run(work, cc, HERE / (name + '.prg'), out, *flags), out, diag)
                print(flags, name, 'rejected')
            out = work / 'vars.candidate'
            rejected(run(work, base, original, out, *flags), out, b'identifier-led line')
            rejected(run(work, cc, original, out, *flags), out, b'assignment to undeclared variable `i`')
            print(flags, 'vars: oracle exit 0; new first diagnostic is file MEMVAR array store')
        for target in ('--target=windows', '--target=macho', '--target=macho-arm64', '--experimental-llvm'):
            out = work / 'limit'
            rejected(run(work, cc, HERE / 'lifespan.prg', out, target), out, b'explicit MEMVAR writes require ordinary Linux native')
            print(target, 'rejected')
        for name in ('balance', 'string-slot', 'materialized-once'):
            dest = work / ('delta-' + name)
            dest.mkdir()
            got = emit_delta(str(cc), os.environ, HERE / (name + '.prg'), dest, captures[name][1])
            assert got['state_ok'] and got['delta'] == 0, (name, got)
            print(name, 'strict final allocation balance 0')
    assert hashlib.sha256(original.read_bytes()).hexdigest() == VARS_SHA


if __name__ == '__main__':
    main()
