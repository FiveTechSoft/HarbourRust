#!/usr/bin/env python3
"""MIT: paired execution and boundaries for direct module-static Eval."""
from hashlib import sha256
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

native, before, hbmk2, core = [Path(p).resolve(strict=True) for p in sys.argv[1:]]
source = core / 'tests' / 'statinit.prg'
assert sha256(source.read_bytes()).hexdigest() == '5b1ef2ae0cca4d2734a14785e76ac108546193f2736c50dc33d089610854d8db'

public = '''MEMVAR greeting
STATIC delayed := {|| greeting }
PROCEDURE Main() // probe entry point
   PUBLIC greeting := "north"
   ? "read:", Eval(delayed)
   PUBLIC greeting := "south"
   ?? "then:", Eval(delayed)
RETURN
'''
caller = '''STATIC waiter := {|| ShowFrame() }
PROCEDURE Main() // probe entry point
   Eval(waiter)
RETURN
FUNCTION ShowFrame()
   ? ProcName(1)
RETURN NIL
'''
leaf = caller.replace('ProcName(1)', '"chime"')

with TemporaryDirectory() as tmp:
    work = Path(tmp)
    probe = work / 'probe.prg'

    def run(*cmd):
        p = subprocess.run(cmd, cwd=work, stdin=subprocess.DEVNULL, capture_output=True,
                           timeout=12, env=dict(os.environ, LC_ALL='C'))
        return p.returncode, p.stdout, p.stderr

    def oracle(src):
        built = run(hbmk2, '-q0', '-gtstd', '-ooracle', src)
        assert built[0] == 0, built
        return run(work / 'oracle')

    for label, item, expected in (
        ('unchanged upstream', source, None),
        ('PUBLIC observed at each Eval', public, b'\nread: norththen: south'),
        ('deferred output statement', leaf, b'\nchime'),
    ):
        if isinstance(item, str):
            probe.write_text(item)
            item = probe
        old = run(before, item, 'old', '--target=linux')
        assert old[:2] == (1, b'') and b'module STATIC requires' in old[2], old
        actual = oracle(item)
        assert actual[0] == 0 and actual[2] == b'', actual
        if expected is None:
            assert len(actual[1]) == 130 and sha256(actual[1]).hexdigest() == 'a22599f7b6fa4b47d9cc10ec219cacddbdf62389f1b1b7d7668cbf55f70ef3a9', actual
        else:
            assert actual[1] == expected, actual
        for flags in ([], ['--external-as'], ['--instrument'], ['--instrument', '--external-as']):
            built = run(native, item, 'new', '--target=linux', *flags)
            assert built[0] == 0, built
            assert run(work / 'new') == actual, (label, flags)
        print(label, 'four exact executions')

    probe.write_text(caller)
    framed = oracle(probe)
    assert framed[0] == 0 and framed[1].startswith(b'\n(b)(') and not framed[2], framed
    probe.write_text(caller.split('\n', 1)[1].replace('Eval(waiter)', 'ShowFrame()'))
    assert oracle(probe) == (0, b'\nMAIN', b'')
    print('Harbour exposes the skipped frame outside the admitted shape')

    other = work / 'second.prg'
    other.write_text('FUNCTION Secondary()\nRETURN NIL\n')
    for label, text, target, options in (
        ('reflective leaf', caller, 'linux', []),
        ('escape via alias', leaf.replace('Eval(waiter)', 'LOCAL copy := waiter'), 'linux', []),
        ('assignment to block', leaf.replace('Eval(waiter)', 'waiter := NIL\n   Eval(waiter)'), 'linux', []),
        ('parameter', leaf.replace('||', '| x |'), 'linux', []),
        ('Eval argument', leaf.replace('Eval(waiter)', 'Eval(waiter, 7)'), 'linux', []),
        ('unresolved function', leaf.replace('|| ShowFrame()', '|| Missing()'), 'linux', []),
        ('MEMVAR not declared in module', public.split('\n', 1)[1], 'linux', []),
        ('complex file MEMVAR', public.replace('MEMVAR greeting', 'MEMVAR greeting, extra'), 'linux', []),
        ('MEMVAR not yet initialized', public.replace('   PUBLIC greeting := "north"\n', ''), 'linux', []),
        ('PRIVATE shadow', public.replace('   ? "read:"', '   PRIVATE greeting := "shadow"\n   ? "read:"'), 'linux', []),
        ('runtime macro', public.replace('   ? "read:"', '   ? &greeting\n   ? "read:"'), 'linux', []),
        ('local shadow', public.replace('   PUBLIC greeting', '   LOCAL delayed := NIL\n   PUBLIC greeting', 1), 'linux', []),
        ('thread static', leaf.replace('STATIC', 'THREAD STATIC', 1), 'linux', []),
        ('unused block', leaf.replace('   Eval(waiter)\n', ''), 'linux', []),
        ('no explicit Main', leaf.replace('Main()', 'Start()'), 'linux', []),
        ('implicit top-level Main', leaf.replace('PROCEDURE Main() // probe entry point\n', ''), 'linux', []),
        ('nonpublic Main', leaf.replace('PROCEDURE Main', 'STATIC PROCEDURE Main'), 'linux', []),
        ('VM-selected entry', leaf + '\nFUNCTION _AppMain()\n   ? "other entry"\nRETURN NIL\n', 'linux', []),
        ('VM error startup hook', leaf + '\nFUNCTION ErrorSys()\n   ? "startup hook"\nRETURN NIL\n', 'linux', []),
        ('PE profile', leaf, 'windows', []),
        ('Mach-O profile', leaf, 'macho', []),
        ('second unit', leaf, 'linux', [f'--with={other}']),
    ):
        probe.write_text(text)
        dest = work / 'rejected.s'
        rc, stdout, stderr = run(native, probe, dest, f'--target={target}', *options)
        assert rc == 1 and not stdout and not dest.exists() and b'module STATIC' in stderr, (label, rc, stdout, stderr)
        print(label, 'rejected')
