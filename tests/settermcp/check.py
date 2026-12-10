#!/usr/bin/env python3
"""Byte-stream parity and whole-program guards for the literal EN terminal call."""
import argparse
import os
import shutil
import subprocess
from pathlib import Path


def check(compiler, hbmk2, evidence):
    here = Path(__file__).resolve().parent
    bridge = here.parents[1] / 'extend'
    evidence.mkdir(parents=True)

    def run(label, *args, locale='C'):
        p = subprocess.run(args, cwd=evidence, stdin=subprocess.DEVNULL, capture_output=True,
                           env={**os.environ, 'LC_ALL': locale, 'TERM': 'xterm'}, timeout=30)
        for part, data in [('stdout', p.stdout), ('stderr', p.stderr), ('rc', f'{p.returncode}\n'.encode())]:
            (evidence / f'{label}.{part}').write_bytes(data)
        return p.returncode, p.stdout, p.stderr

    def build(label, *args):
        rc, _, err = run(label, *args)
        assert rc == 0, (label, err)

    def reject(label, source, expected, *flags):
        rc, out, err = run(label, compiler, source, 'rejected.s', *flags)
        assert (rc, out) == (1, b'') and expected in err, (label, rc, out, err)
        assert not (evidence / 'rejected.s').exists()

    for name in ('probe.prg', 'shadow.prg', 'bridge.c'):
        shutil.copyfile(here / name, evidence / name)
    shadow = evidence / 'shadow.prg'
    shadow.write_text('#include "hbclass.ch"\n' + shadow.read_text())
    payload = bytes.fromhex('41 82 a4 b0 db ff')
    expected = (0, b'host:EN\nbefore:' + payload + b'\nresult:U:\nNIL\nafter:' + payload + b'\n', b'')
    for driver in ('std', 'cgi'):
        build(driver + '-build', hbmk2, '-q0', '-gt' + driver, 'probe.prg', '-o' + driver)
        for locale in ('C', 'C.UTF-8'):
            assert run(driver + '-' + locale, './' + driver, locale=locale) == expected
    for mode, flags in [('elf', []), ('as-ld', ['--external-as'])]:
        build(mode + '-build', compiler, 'probe.prg', mode, '--target=linux', *flags)
        for locale in ('C', 'C.UTF-8'):
            assert run(mode + '-' + locale, './' + mode, locale=locale) == expected
    print('PASS real NIL and unchanged high bytes (GTSTD/GTCGI, ELF and as/ld, C/C.UTF-8)')

    profile = b'hb_setTermCP requires native Linux raw output with fixed EN'
    (evidence / 'minimal.prg').write_text('PROCEDURE ProbeTerminalLiteral()\n   hb_setTermCP("EN")\nRETURN NIL\n')
    build('discard-hb-build', hbmk2, '-q0', '-gtstd', 'minimal.prg', '-odiscard-hb')
    build('discard-hbc-build', compiler, 'minimal.prg', 'discard-hbc', '--target=linux')
    assert run('discard-hbc', './discard-hbc') == run('discard-hb', './discard-hb') == (0, b'', b'')
    for target, flags in [('windows', ['--target=windows']), ('macho', ['--target=macho']),
                          ('arm64', ['--target=macho-arm64']), ('llvm', ['--target=linux', '--experimental-llvm'])]:
        reject(target, 'minimal.prg', profile, *flags)
    for label, args in [('getter', ''), ('utf8', '"UTF8"'), ('lowercase', '"en"'), ('expr', '"E"+"N"'),
                        ('variable', 'key'), ('nil', 'NIL'), ('two', '"EN", "EN"')]:
        (evidence / 'bad.prg').write_text('PROCEDURE ProbeTerminalArgs()\n   LOCAL key := "EN"\n'
                                           f'   hb_setTermCP({args})\nRETURN NIL\n')
        reject(label, 'bad.prg', b'supports only a single literal EN argument', '--target=linux')
    declarations = ['   DATA chosen INIT hb_setTermCP("EN")', '   DATA present INIT __mvExist("profile_probe_missing")']
    for reverse in (False, True):
        label = 'memvar-first' if reverse else 'literal-first'
        members = declarations[::-1] if reverse else declarations
        source = label + '.prg'
        (evidence / source).write_text('\n'.join(['#include "hbclass.ch"', 'PROCEDURE ProbeTermOrder()',
            '   LOCAL card := TermOrderCard():New()', '   ? card:chosen, card:present', 'RETURN NIL',
            'CREATE CLASS TermOrderCard', *members, 'ENDCLASS', '']))
        build(label + '-hb-build', hbmk2, '-q0', '-gtstd', source, '-o' + label)
        assert run(label + '-hb', './' + label) == (0, b'\nNIL .F.', b'')
        reject(label, source, b'the program uses the macro or MEMVAR runtime', '--target=linux')
    routes = [('str-dyn', '   LOCAL cell\n   cell := 1\n   hb_setTermCP("EN")\n   ? Str(cell)',
               b'the program uses the macro or MEMVAR runtime'),
              ('other-external', '   hb_setTermCP("EN")\n   OtherCallback()', b'or an external runtime'),
              ('host-set', '   hb_setTermCP("EN")\n   Set(114, "UTF8")', b'unknown function `set`'),
              ('host-select', '   hb_setTermCP("EN")\n   hb_cdpSelect("UTF8")', b'only a single literal EN'),
              ('display-set', '   hb_setTermCP("EN")\n   hb_setDispCP("UTF8")', b'unknown function `hb_setdispcp`'),
              ('keyboard-set', '   hb_setTermCP("EN")\n   hb_setKeyCP("UTF8")', b'unknown function `hb_setkeycp`'),
              ('driver', '   hb_setTermCP("EN")', b'cannot be honored'),
              ('codepage', '   hb_setTermCP("EN")', b'cannot be honored')]
    directives = {'other-external': 'EXTERNAL OtherCallback\n', 'driver': 'REQUEST HB_GT_TRM\n', 'codepage': 'REQUEST HB_CODEPAGE_UTF8\n'}
    for label, body, err in routes:
        (evidence / 'route.prg').write_text(directives.get(label, '') + 'PROCEDURE ProbeTermClosedRoute()\n' + body + '\nRETURN NIL\n')
        reject(label, 'route.prg', err, '--target=linux')
    print('PASS shape and backend limits; macro (either INIT order or Str(Dyn)), external and alternate setting/driver routes rejected')

    build('shadow-hb-build', hbmk2, '-q0', '-gtstd', 'shadow.prg', '-oshadow-hb')
    build('shadow-hbc-build', compiler, 'shadow.prg', 'shadow-hbc', '--target=linux')
    assert run('shadow-hbc', './shadow-hbc') == run('shadow-hb', './shadow-hb') == (0, b'\n.F.\nEN-local EN-local EN-local', b'')
    (evidence / 'link.prg').write_text('EXTERNAL hb_setTermCP\nPROCEDURE ProbeLinkedTerminalName()\n'
                                     '   ? __mvExist("profile_probe_missing")\n   ? hb_setTermCP("EN")\nRETURN NIL\n')
    build('link-hb-build', hbmk2, '-q0', '-gtstd', '-cflag=-DTERMCP_ORACLE', '-cflag=-include', '-cflag=hbapi.h',
          '-ldflag=-Wl,--wrap=HB_FUN_HB_SETTERMCP', 'link.prg', 'bridge.c', '-olink-hb')
    build('link-code', compiler, 'link.prg', 'link.s', '--target=linux')
    build('link-as', 'as', '-o', 'link.o', 'link.s')
    build('link-gcc', 'gcc', '-O2', '-I' + str(bridge), '-c', 'bridge.c', '-ooverride.o')
    build('link-bridge', 'gcc', '-O2', '-ffreestanding', '-I' + str(bridge), '-c', bridge / 'hbhbr.c', '-obridge.o')
    build('link-ld', 'ld', '-o', 'link-hbc', 'link.o', 'override.o', 'bridge.o')
    assert run('link-hbc', './link-hbc') == run('link-hb', './link-hb') == (0, b'\n.F.\n       492', b'')
    print('PASS local and linked EXTERNAL homonyms keep dispatch even with MEMVAR')


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    for flag in ('compiler', 'hbmk2', 'output'):
        cli.add_argument('--' + flag, type=Path, required=True)
    arg = cli.parse_args()
    check(arg.compiler.resolve(), arg.hbmk2.resolve(), arg.output.resolve())
