#!/usr/bin/env python3
"""Compare the five measured hb_gtInfo forms with Harbour's Linux text GTs."""
import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path


def check_profile_order(run, compiler, hbmk2, output, symbol, result, diagnostic):
    # Harbour supports both orders; the limited native profile supports neither.
    members = [f'   DATA selected INIT {symbol}',
               '   DATA memvarFound INIT __mvExist("profile_probe_missing")']
    for reverse in (False, True):
        label = 'memvar-first' if reverse else 'literal-first'
        declarations = members[::-1] if reverse else members
        source = output / f'{label}.prg'
        source.write_text('\n'.join(['#include "hbclass.ch"',
            'PROCEDURE ProbeLiteralProfileOrder()',
            '   LOCAL card := ProfileOrderCard():New()',
            '   ? card:selected, card:memvarFound', 'RETURN',
            'CREATE CLASS ProfileOrderCard', *declarations, 'ENDCLASS', '']))
        assert run(label + '-hb-build', hbmk2, '-q0', '-gtstd', source.name, '-o' + label)[0] == 0
        assert run(label + '-hb', './' + label) == (0, b'\n' + result + b' .F.', b'')
        destination = label + '-native.s'
        rc, stdout, stderr = run(label + '-native', compiler, source.name, destination, '--target=linux')
        assert (rc, stdout) == (1, b'') and diagnostic in stderr and b'macro or MEMVAR runtime' in stderr, stderr
        assert not (output / destination).exists()
    print('PASS both INIT orders rejected by native profile; Harbour runs both (known scope gap)')
    (output / 'str-dyn.prg').write_text('PROCEDURE ProbeLateStringProfile()\n'
        '   LOCAL cell\n   cell := 1\n' + f'   {symbol}\n'
        '   ? Str(cell)\nRETURN NIL\n')
    rc, stdout, stderr = run('str-dyn-native', compiler, 'str-dyn.prg', 'str-dyn.s', '--target=linux')
    assert (rc, stdout) == (1, b'') and diagnostic in stderr and b'macro or MEMVAR runtime' in stderr, stderr
    assert not (output / 'str-dyn.s').exists()
    print('PASS excludes the macro runtime also when selected by Str(Dyn)')


def check(compiler, hbmk2, output):
    def run(label, *cmd):
        result = subprocess.run(cmd, cwd=output, capture_output=True, timeout=40)
        (output / f'{label}.stdout').write_bytes(result.stdout)
        (output / f'{label}.stderr').write_bytes(result.stderr)
        (output / f'{label}.rc').write_text(f'{result.returncode}\n')
        return result.returncode, result.stdout, result.stderr

    fixture = Path(__file__).with_name('probe.prg').read_text()
    (output / 'probe.prg').write_text('#include "hbgtinfo.ch"\n' + fixture)
    expected = b'codepage U .T.\nfont width U .T.\nfont size U .T.\ndesktop rows U .T.\ndesktop cols U .T.\n'
    for driver in ('std', 'trm', 'cgi', 'nul'):
        assert run(f'{driver}-compile', hbmk2, '-q0', f'-gt{driver}', 'probe.prg', f'-o{driver}')[0] == 0
        # TRM may emit screen control bytes on stdout. The return-value report is stderr.
        rc, _, report = run(driver, f'./{driver}')
        assert (rc, report) == (0, expected), (driver, rc, report)
    for mode, extra in (('native', []), ('external', ['--external-as'])):
        assert run(f'{mode}-compile', compiler, 'probe.prg', mode, '--target=linux', *extra)[0] == 0
        assert run(mode, f'./{mode}') == (0, b'', expected), mode
    (output / 'discard.prg').write_text('#include "hbgtinfo.ch"\nPROCEDURE GtDiscard()\n' +
                                       '   hb_gtInfo(HB_GTI_CODEPAGE, 255)\nRETURN\n')
    assert run('discard-compile', compiler, 'discard.prg', 'discard', '--target=linux')[0] == 0
    assert run('discard', './discard') == (0, b'', b'')
    report = Path(__file__).with_name('shadow.prg').read_text()
    (output / 'shadow.prg').write_text('#include "hbclass.ch"\n' + report)
    assert run('shadow-harbour-compile', hbmk2, '-q0', '-gtstd', 'shadow.prg', '-oshadow-harbour')[0] == 0
    assert run('shadow-native-compile', compiler, 'shadow.prg', 'shadow-native', '--target=linux')[0] == 0
    expected_shadow = (0, b'\nfunction        337\nmethod        337\ninitializer        337', b'')
    assert run('shadow-harbour', './shadow-harbour') == expected_shadow
    assert run('shadow-native', './shadow-native') == expected_shadow

    (output / 'grouped.prg').write_text('PROCEDURE ProbeGroupGtArgs()\n'
                                         '   LOCAL r := hb_gtInfo(((20))), w := hb_gtInfo((5), ((6)))\n'
                                         '   ? ValType(r), ValType(w)\nRETURN\n')
    assert run('grouped-compile', compiler, 'grouped.prg', 'grouped', '--target=linux')[0] == 0
    assert run('grouped-harbour-compile', hbmk2, '-q0', '-gtstd', 'grouped.prg', '-ogrouped-hb')[0] == 0
    assert run('grouped', './grouped') == run('grouped-harbour', './grouped-hb') == (0, b'\nU U', b'')
    repo = Path(__file__).resolve().parents[2]
    shutil.copyfile(Path(__file__).with_name('external.prg'), output / 'external.prg')
    shutil.copyfile(Path(__file__).with_name('custom_gt.c'), output / 'custom_gt.c')
    assert run('c-oracle-build', hbmk2, '-q0', '-gtstd', '-cflag=-DGTINFO_ORACLE',
               '-cflag=-include', '-cflag=hbapi.h', '-ldflag=-Wl,--wrap=HB_FUN_HB_GTINFO', 'external.prg', 'custom_gt.c', '-oexternal-hb')[0] == 0
    bridge = repo / 'extend'
    assert run('c-custom', 'gcc', '-O2', '-I' + str(bridge), '-c', 'custom_gt.c', '-ocustom_gt.o')[0] == 0
    assert run('c-bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', '-I' + str(bridge),
               '-c', bridge / 'hbhbr.c', '-obridge.o')[0] == 0
    assert run('c-compile', compiler, 'external.prg', 'external.s', '--target=linux')[0] == 0
    assert run('c-assemble', 'as', '-o', 'external.o', 'external.s')[0] == 0
    assert run('c-link', 'ld', '-o', 'external-native', 'external.o', 'custom_gt.o', 'bridge.o')[0] == 0
    assert run('c-native', './external-native') == run('c-oracle', './external-hb') == (0, b'\nextension        761', b'')
    check_profile_order(run, compiler, hbmk2, output, 'hb_gtInfo(20)', b'NIL', b'hb_gtInfo literal GT calls require ordinary Linux')
    # Run the homonyms in a genuine MEMVAR program as well.
    for kind, source_name in (('local', 'shadow.prg'), ('external', 'external.prg')):
        source = (output / source_name).read_text()
        point = source.index('\n', source.index('   LOCAL ')) + 1
        mixed = f'mixed-{kind}.prg'
        (output / mixed).write_text(source[:point] + '   ? __mvExist("profile_probe_missing")\n' + source[point:])
        if kind == 'local':
            assert run('mixed-local-hb-build', hbmk2, '-q0', '-gtstd', mixed, '-omixed-local-hb')[0] == 0
            assert run('mixed-local-hbc-build', compiler, mixed, 'mixed-local-hbc', '--target=linux')[0] == 0
            assert run('mixed-local-hbc', './mixed-local-hbc') == run('mixed-local-hb', './mixed-local-hb') == (0, b'\n.F.' + expected_shadow[1], b'')
        else:
            assert run('mixed-external-hb-build', hbmk2, '-q0', '-gtstd', '-cflag=-DGTINFO_ORACLE',
                       '-cflag=-include', '-cflag=hbapi.h', '-ldflag=-Wl,--wrap=HB_FUN_HB_GTINFO',
                       mixed, 'custom_gt.c', '-omixed-external-hb')[0] == 0
            assert run('mixed-external-hbc-build', compiler, mixed, 'mixed-external.s', '--target=linux')[0] == 0
            assert run('mixed-external-as', 'as', '-o', 'mixed-external.o', 'mixed-external.s')[0] == 0
            assert run('mixed-external-ld', 'ld', '-o', 'mixed-external-hbc', 'mixed-external.o', 'custom_gt.o', 'bridge.o')[0] == 0
            assert run('mixed-external-hbc', './mixed-external-hbc') == run('mixed-external-hb', './mixed-external-hb') == (0, b'\n.F.\nextension        761', b'')
    print('PASS ordinary homonyms (local and linked EXTERNAL) in a MEMVAR program')
    print('PASS user shadow in function/method/INIT, linked EXTERNAL and grouped literals match Harbour')
    print('PASS all five NIL results (Linux STD/TRM/CGI/NUL, native ELF and as/ld)')

    invalid = (
        ('zero', 'hb_gtInfo()'),
        ('selector', 'hb_gtInfo(1)'),
        ('dynamic-selector', 'hb_gtInfo(n)'),
        ('calculated-selector', 'hb_gtInfo(18 + 2)'),
        ('arity-three', 'hb_gtInfo(25, 255, 0)'),
        ('setter-query', 'hb_gtInfo(25)'),
        ('desktop-write', 'hb_gtInfo(20, 1)'),
        ('wrong-value', 'hb_gtInfo(25, 254)'),
        ('value-expression', 'hb_gtInfo(25, 254 + 1)'),
        ('nil-value', 'hb_gtInfo(5, NIL)'),
    )
    for name, call in invalid:
        (output / 'bad.prg').write_text(f'PROCEDURE Main()\n   LOCAL n := 20\n   {call}\nRETURN\n')
        rc, stdout, stderr = run(name, compiler, 'bad.prg', name + '.out', '--target=linux')
        assert (rc, stdout) == (1, b'') and b'hb_gtInfo supports only literal' in stderr, (name, rc, stderr)
        assert not (output / (name + '.out')).exists()
    for target in ('windows', 'macho', 'macho-arm64'):
        rc, stdout, stderr = run(target, compiler, 'probe.prg', target + '.s', f'--target={target}')
        assert (rc, stdout) == (1, b'') and b'hb_gtInfo literal GT calls require ordinary Linux' in stderr, (target, rc, stderr)
    print(f'PASS {len(invalid)} rejected forms and three rejected non-Linux targets')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--compiler', type=Path, required=True)
    parser.add_argument('--hbmk2', type=Path, required=True)
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    output = args.output.resolve() if args.output else Path(tempfile.mkdtemp(prefix='hbc-gtinfo-'))
    if args.output:
        output.mkdir(parents=True, exist_ok=False)
    print('Evidence:', output, flush=True)
    check(args.compiler.resolve(), args.hbmk2.resolve(), output)


if __name__ == '__main__':
    main()
