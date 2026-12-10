#!/usr/bin/env python3
"""Check the fixed-EN builtin and independently linked name resolution."""
import argparse
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'gtinfo'))
from check import check_profile_order


def check(compiler, hbmk2, output):
    def run(label, *command):
        result = subprocess.run(command, cwd=output, stdin=subprocess.DEVNULL,
                                capture_output=True, timeout=30)
        for ending, data in (('stdout', result.stdout), ('stderr', result.stderr),
                             ('rc', f'{result.returncode}\n'.encode())):
            (output / f'{label}.{ending}').write_bytes(data)
        return result.returncode, result.stdout, result.stderr

    def build(label, *command):
        rc, _, error = run(label, *command)
        assert rc == 0, (label, rc, error)

    here = Path(__file__).resolve().parent
    for name in ('probe.prg', 'bridge.c'):
        shutil.copyfile(here / name, output / name)
    expected = (0, b'\nprevious C EN\nstill running', b'')
    for gt in ('std', 'cgi'):
        build(f'{gt}-compile', hbmk2, '-q0', f'-gt{gt}', 'probe.prg', f'-o{gt}')
        assert run(gt, f'./{gt}') == expected
    for mode, flags in (('native', []), ('external-as', ['--external-as'])):
        build(f'{mode}-compile', compiler, 'probe.prg', mode, '--target=linux', *flags)
        assert run(mode, f'./{mode}') == expected
    # Execute a second case whose result is discarded, as in the original.
    (output / 'statement.prg').write_text('PROCEDURE ProbeCdpStatement()\n'
                                         '   hb_cdpSelect("EN")\n   ? "discarded"\nRETURN NIL\n')
    build('statement-hb-compile', hbmk2, '-q0', '-gtstd', 'statement.prg', '-ostatement-hb')
    build('statement-hbc-compile', compiler, 'statement.prg', 'statement-hbc', '--target=linux')
    assert run('statement-hbc', './statement-hbc') == run('statement-hb', './statement-hb') == (
        0, b'\ndiscarded', b'')
    print('PASS fixed EN returns the previous string and runs as a statement')

    (output / 'shadow.prg').write_text('#include "hbclass.ch"\n' + (here / 'shadow.prg').read_text())
    build('shadow-hb-compile', hbmk2, '-q0', '-gtstd', 'shadow.prg', '-oshadow-hb')
    build('shadow-hbc-compile', compiler, 'shadow.prg', 'shadow-hbc', '--target=linux')
    assert run('shadow-hbc', './shadow-hbc') == run('shadow-hb', './shadow-hb') == (
        0, b'\nEN-local EN-local EN-local', b'')
    (output / 'linked.prg').write_text('EXTERNAL hb_cdpSelect\nPROCEDURE ProbeCdpFromC()\n'
                                      '   ? hb_cdpSelect("EN")\nRETURN NIL\n')
    build('c-hb-compile', hbmk2, '-q0', '-gtstd', '-cflag=-DCDP_ORACLE', '-cflag=-include',
          '-cflag=hbapi.h', '-ldflag=-Wl,--wrap=HB_FUN_HB_CDPSELECT', 'linked.prg', 'bridge.c', '-olinked-hb')
    bridge = here.parents[1] / 'extend'
    build('c-addon', 'gcc', '-O2', '-I' + str(bridge), '-c', 'bridge.c', '-oaddon.o')
    build('c-runtime', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector',
          '-I' + str(bridge), '-c', bridge / 'hbhbr.c', '-ohbhbr.o')
    build('c-hbc-compile', compiler, 'linked.prg', 'linked.s', '--target=linux')
    build('c-assemble', 'as', '-o', 'linked.o', 'linked.s')
    build('c-link', 'ld', '-o', 'linked-hbc', 'linked.o', 'addon.o', 'hbhbr.o')
    assert run('c-hbc', './linked-hbc') == run('c-hb', './linked-hb') == (0, b'\nEN-from-C', b'')
    print('PASS local function, method, class INIT and linked EXTERNAL keep the homonym')
    check_profile_order(run, compiler, hbmk2, output, 'hb_cdpSelect("EN")', b'EN',
                        b'hb_cdpSelect requires the native Linux fixed-EN profile')
    for case in ('shadow', 'linked'):
        mixed = f'{case}-with-memvar.prg'
        source = (output / f'{case}.prg').read_text()
        first_output = source.index('   ? ')
        (output / mixed).write_text(source[:first_output] + '   ? __mvExist("profile_probe_missing")\n' + source[first_output:])
        if case == 'shadow':
            build('mixed-local-hb-build', hbmk2, '-q0', '-gtstd', mixed, '-omixed-local-hb')
            build('mixed-local-hbc-build', compiler, mixed, 'mixed-local-hbc', '--target=linux')
            assert run('mixed-local-hbc', './mixed-local-hbc') == run('mixed-local-hb', './mixed-local-hb') == (0, b'\n.F.\nEN-local EN-local EN-local', b'')
        else:
            build('mixed-c-hb-build', hbmk2, '-q0', '-gtstd', '-cflag=-DCDP_ORACLE', '-cflag=-include',
                  '-cflag=hbapi.h', '-ldflag=-Wl,--wrap=HB_FUN_HB_CDPSELECT', mixed, 'bridge.c', '-omixed-c-hb')
            build('mixed-c-hbc-build', compiler, mixed, 'mixed-c.s', '--target=linux')
            build('mixed-c-as', 'as', '-o', 'mixed-c.o', 'mixed-c.s')
            build('mixed-c-ld', 'ld', '-o', 'mixed-c-hbc', 'mixed-c.o', 'addon.o', 'hbhbr.o')
            assert run('mixed-c-hbc', './mixed-c-hbc') == run('mixed-c-hb', './mixed-c-hb') == (0, b'\n.F.\nEN-from-C', b'')
    print('PASS normal local and EXTERNAL dispatch when the MEMVAR runtime is present')

    invalid = {'getter': '', 'different-id': '"UTF8"', 'lowercase': '"en"',
               'variable': 'key', 'computed': '"E" + "N"', 'nil': 'NIL',
               'two': '"EN", NIL'}
    for name, argument in invalid.items():
        (output / 'negative.prg').write_text('PROCEDURE ProbeCdpReject()\n   LOCAL key := "EN"\n'
                                             f'   hb_cdpSelect({argument})\nRETURN NIL\n')
        rc, stdout, error = run(name, compiler, 'negative.prg', 'reject.s', '--target=linux')
        assert (rc, stdout) == (1, b'') and b'only a single literal EN argument' in error
        assert not (output / 'reject.s').exists()
    for name, flags in (('windows', ['--target=windows']), ('macho', ['--target=macho']),
                        ('macho-arm64', ['--target=macho-arm64']),
                        ('llvm', ['--target=linux', '--experimental-llvm'])):
        rc, stdout, error = run(name, compiler, 'probe.prg', 'reject.s', *flags)
        assert (rc, stdout) == (1, b'') and b'requires the native Linux fixed-EN profile' in error
    print(f'PASS {len(invalid)} out-of-scope argument shapes and four excluded modes')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--compiler', type=Path, required=True)
    parser.add_argument('--hbmk2', type=Path, required=True)
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    out = args.output.resolve() if args.output else Path(tempfile.mkdtemp(prefix='hbc-cdpselect-'))
    if args.output:
        out.mkdir(parents=True, exist_ok=False)
    check(args.compiler.resolve(), args.hbmk2.resolve(), out)


if __name__ == '__main__':
    main()
