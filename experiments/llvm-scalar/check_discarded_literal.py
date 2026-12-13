#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Discarded-literal LOCAL differential with fresh Harbour and direct counters."""
import argparse
import itertools
import re
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
FIXTURES = HERE / 'discarded-literal'
POSITIVES = ('order', 'early', 'int-early', 'two-func')
NEGATIVES = ('capture', 'conditional-store', 'effectful-store', 'escape',
             'prior-read', 'reassign', 'dead-read', 'loop-store', 'redeclare',
             'macro')


def instrument(ir):
    hook = 'define i64 @ll_main()'
    assert ir.count(hook) == 1
    ir = ir.replace(hook, '@hbc_mem_allocs = external dso_local global i64\n'
                    '@hbc_mem_frees = external dso_local global i64\n' + hook, 1)
    labels = itertools.count()

    def mark(_):
        i = next(labels)
        return (f'%ca{i} = load i64, ptr @hbc_mem_allocs\n'
                f'  %cf{i} = load i64, ptr @hbc_mem_frees\n'
                f'  %cd{i} = sub i64 %ca{i}, %cf{i}\n'
                f'  call void @rt_int(i64 %cd{i})\n  ret i64 0')

    ir, count = re.subn(r'\bret i64 0\b', mark, ir)
    assert count > 0
    return ir


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('compiler', 'hbmk2'):
        parser.add_argument('--' + key, required=True, type=Path)
    args = parser.parse_args()
    cc, hb = args.compiler.resolve(), args.hbmk2.resolve()
    with tempfile.TemporaryDirectory(prefix='llvm-discarded-literal-') as directory:
        work = Path(directory)

        def run(*argv, merged=False, check=True):
            result = subprocess.run(argv, cwd=work, stdin=subprocess.DEVNULL,
                                    stdout=subprocess.PIPE, timeout=25,
                                    stderr=subprocess.STDOUT if merged else subprocess.PIPE)
            if check and result.returncode:
                raise RuntimeError((argv, result.returncode, result.stdout, result.stderr))
            return result

        for name in POSITIVES:
            source = FIXTURES / (name + '.prg')
            run(hb, '-q0', '-gtstd', source, '-ooracle')
            oracle = run('./oracle')
            expected_merged = run('./oracle', merged=True).stdout
            for trace in (True, False):
                for balance in (False, True):
                    tag = f'{name}-{trace}-{balance}'
                    ir = work / (tag + '.ll')
                    mode = '--experimental-llvm' if trace else '--experimental-llvm-no-trace'
                    run(cc, source, ir, mode)
                    if balance:
                        ir.write_text(instrument(ir.read_text()))
                    obj, rt = work / (tag + '.o'), work / (tag + '-rt.o')
                    sidecar = str(ir) + '.runtime.s'
                    run('python3', HERE / 'llvm_aot.py', ir, obj)
                    run('python3', HERE / 'link_runtime.py', sidecar)
                    run('as', '-o', rt, sidecar)
                    if balance:
                        run('objcopy', '--globalize-symbol', 'hbc_mem_allocs',
                            '--globalize-symbol', 'hbc_mem_frees', rt)
                    exe = work / tag
                    run('ld', '-o', exe, obj, rt)
                    actual = run(exe)
                    suffix = b'         0' if balance else b''
                    assert actual.stdout == oracle.stdout + suffix, tag
                    assert actual.stderr == oracle.stderr, tag
                    assert run(exe, merged=True).stdout == expected_merged + suffix, tag
            print(f'PASS {name}: exact separate/merged streams and direct balance 0 in both trace modes')

        for name in NEGATIVES:
            for mode in ('--experimental-llvm', '--experimental-llvm-no-trace'):
                ir = work / f'{name}-{mode}.ll'
                result = run(cc, FIXTURES / (name + '.prg'), ir, mode, check=False)
                assert result.returncode == 1 and not ir.exists(), (name, mode, result)
        print('PASS ten rejected forms in both trace modes')

        for name in ('int-only', 'order'):
            ir = work / f'win-{name}.ll'
            result = run(cc, FIXTURES / (name + '.prg'), ir, '--experimental-llvm',
                         '--target=windows', check=False)
            assert result.returncode == 1 and not ir.exists(), (name, result)
        print('PASS no Windows admission for either slot shape')


if __name__ == '__main__':
    main()
