#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Compare print-only decimal AOT with fresh pinned Harbour GTSTD."""
import argparse
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
FIXTURES = HERE / 'print-decimal'
POSITIVES = ('pclosed', 'pformat', 'pbranch', 'stress', 'effects',
             'qout-format', 'qout-effects')
NEGATIVES = ('n-alias', 'n-arithmetic', 'n-dead-write', 'n-decimals', 'n-fixed',
             'n-fold', 'n-format', 'n-mutate', 'n-outstd', 'n-ref', 'n-value',
             'n-qout-expression', 'n-qout-arithmetic', 'n-qout-dead-write')
MODES = ('--experimental-llvm', '--experimental-llvm-no-trace')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for flag in ('--compiler', '--hbmk2', '--base-compiler'):
        parser.add_argument(flag, type=Path, required=True)
    args = parser.parse_args()
    cc, hb, base = (p.resolve() for p in (args.compiler, args.hbmk2, args.base_compiler))
    with tempfile.TemporaryDirectory(prefix='llvm-print-decimal-') as directory:
        work = Path(directory)

        def run(*argv, merged=False, check=True):
            result = subprocess.run(argv, cwd=work, stdin=subprocess.DEVNULL,
                                    stdout=subprocess.PIPE, timeout=25,
                                    stderr=subprocess.STDOUT if merged else subprocess.PIPE)
            if check and result.returncode:
                raise RuntimeError((argv, result.returncode, result.stdout, result.stderr))
            return result

        for name in POSITIVES + ('pint',):
            source = FIXTURES / (name + '.prg')
            for compiler, tag in ((base, 'base'), (cc, 'candidate')):
                run(compiler, source, work / (tag + '.s'), '--target=linux')
            assert (work / 'base.s').read_bytes() == (work / 'candidate.s').read_bytes(), name
        print('PASS native assembly unchanged for eight fixtures')

        def rejected(compiler, source, ir, mode, target):
            result = run(compiler, source, ir, mode, '--target=' + target, check=False)
            assert (result.returncode == 1 and not ir.exists()
                    and not Path(str(ir) + '.runtime.s').exists()), (source, mode, target, result)
            return result.stderr

        for name in POSITIVES:
            source = FIXTURES / (name + '.prg')
            run(hb, '-q0', '-gtstd', source, '-o' + name + '-hb')
            oracle = run('./' + name + '-hb')
            merged = run('./' + name + '-hb', merged=True)
            for i, mode in enumerate(MODES):
                tag = f'{name}-{i}'
                ir = work / (tag + '.ll')
                run(cc, source, ir, mode, '--target=linux')
                assert b'call void @rt_print_decimal(' in ir.read_bytes(), tag
                obj, rt = work / (tag + '.o'), work / (tag + '-rt.o')
                sidecar = str(ir) + '.runtime.s'
                run(sys.executable, HERE / 'llvm_aot.py', ir, obj)
                run(sys.executable, HERE / 'link_runtime.py', sidecar)
                run('as', '-o', rt, sidecar)
                exe = work / tag
                run('ld', '-o', exe, obj, rt)
                actual = run(exe)
                assert (actual.stdout, actual.stderr) == (oracle.stdout, oracle.stderr), tag
                assert run(exe, merged=True).stdout == merged.stdout, tag
            print(f'PASS {name}: exact separate and combined streams, both trace modes')
        for name in NEGATIVES:
            for i, mode in enumerate(MODES):
                rejected(cc, FIXTURES / (name + '.prg'), work / f'{name}-{i}.ll', mode, 'linux')
        print(f'PASS {len(NEGATIVES)} denied forms, both trace modes')
        for name in ('pclosed', 'qout-format'):
            for i, mode in enumerate(MODES):
                source = FIXTURES / (name + '.prg')
                assert rejected(cc, source, work / f'win-{name}-{i}.ll', mode, 'windows') == rejected(
                    base, source, work / f'win-base-{name}-{i}.ll', mode, 'windows')
        print('PASS Windows is still rejected with the base diagnostic')


if __name__ == '__main__':
    main()
