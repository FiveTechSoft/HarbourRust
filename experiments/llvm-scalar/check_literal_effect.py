#!/usr/bin/env python3
"""Closed literal calls on Linux x86-64, with unchanged external ABI."""
import hashlib
import os
from pathlib import Path
import subprocess as sp
import sys

os.chdir(Path(__file__).resolve().parent)

def call(*args):
    return sp.run(args, capture_output=True, check=True, timeout=20)

def aot(src, name, trace=True):
    p = f'run/{name}'
    flag = '--experimental-llvm' if trace else '--experimental-llvm-no-trace'
    call('run/hbc', str(src), p + '.ll', flag)
    ir = Path(p + '.ll').read_text()
    call('python3', 'llvm_aot.py', p + '.ll', p + '.o')
    call('python3', 'link_runtime.py', p + '.ll.runtime.s')
    call('as', '-o', p + '-rt.o', p + '.ll.runtime.s')
    call('ld', '-o', p, p + '.o', p + '-rt.o')
    return call(p), ir, call('nm', '-g', p).stdout

def program(name, main, callee, extra=b''):
    path = Path('run', name + '.prg')
    path.write_bytes(b'PROCEDURE Main()\n' + main + b'\nRETURN\n\nPROCEDURE Report( text )\n'
                     + callee + b'\nRETURN\n' + extra)
    return path

# Each expected stream was captured from Harbour 694428e1 with GTSTD.
for name, main, body, extra, out in (
    ('direct', b'Report( "hello" )', b'OutStd( text, Len( text ) )', b'', b'hello          5'),
    ('do-with', b'DO Report WITH "hello"', b'OutStd( text, Len( text ) )', b'', b'hello          5'),
    ('nested', b'Wrapper()', b'OutStd( text, Len( text ) )', b'\nPROCEDURE Wrapper()\nReport( "hello" )\nRETURN\n', b'hello          5'),
    ('nul-raw', b'Report( "a\x00b" )', b'OutStd( text, Len( text ) )', b'', b'a\x00b          3'),
    ('nul-gtstd', b'Report( "a\x00b" )', b'? text', b'', b'\na.b'),
    ('empty', b'Report( "" )', b'OutStd( text, Len( text ) )', b'', b'          0'),
    ('line', b'DO Report WITH "tag"', b'? ProcLine(), text', b'', b'\n         6 tag'),
):
    source = program('literal-' + name, main, body, extra)
    for traced in (True, False):
        r, ir, names = aot(source, 'literal-' + name + ('-nt' if not traced else ''), traced)
        assert (r.stdout, r.stderr) == (out, b''), (name, r.stdout, r.stderr)
        assert 'define internal void @ll_report()' in ir and 'call void @ll_report()' in ir
        assert b'll_report' not in names
        assert 'call ptr @rt_strcpy(' not in ir and 'call ptr @rt_strcat(' not in ir
        assert ('store volatile ptr' in ir) == traced
    print('PASS', name, 'traced/no-trace, private symbol')

for main, body, extra in (
    (b'Report()', b'? text', b''),
    (b'Report( "s", Mark() )', b'? text', b'\nFUNCTION Mark()\nOutStd( "effect" )\nRETURN 7\n'),
    (b'Report( "s" )\nReport( "t" )', b'? text', b''),
    (b'DO Report WITH "s"\nDo( "Report", "t" )', b'? text', b''),
    (b'Report( "s" )\nEval( {|| Report( "t" ) } )', b'? text', b''),
    (b'Report( "s" )\n? @Report()', b'? text', b''),
    (b'Report( "s" )\nLOCAL name := "Report"\n&name.( "t" )', b'? text', b''),
    (b'Report( "s" )', b'text := "t"\n? text', b''),
    (b'Report( "s" )', b'IF .F.\ntext := "t"\nENDIF\n? text', b''),
    (b'Report( "s" )', b'Sink( text )', b'\nPROCEDURE Sink( other )\n? other\nRETURN\n'),
    (b'Report( "s" )', b'Sink( @text )', b'\nPROCEDURE Sink( other )\nother := "t"\nRETURN\n'),
    (b'Report( "s" )', b'RETURN text', b''),
):
    source = program('literal-negative', main, body, extra)
    r = sp.run(['run/hbc', str(source), 'run/literal-negative.ll', '--experimental-llvm'], capture_output=True)
    assert r.returncode == 1, (main, body, r.stderr)
print('PASS twelve non-closed/effect/arity/escape controls reject')

if len(sys.argv) == 2:
    source = Path(sys.argv[1]).resolve()
    assert hashlib.sha256(source.read_bytes()).hexdigest() == '2bc92508ea35cd18d06ebbeaa82afdf7c8894495fe31cec77cb8968246032de5'
    for traced in (True, False):
        r, ir, names = aot(source, 'calling-intact' + ('-nt' if not traced else ''), traced)
        assert len(r.stdout) == 121 and hashlib.sha256(r.stdout).hexdigest() == '7434087d042fcc6c066a8f2086f96a47c4f59d73f0f6b9ec83b7290757afbf89'
        assert not r.stderr and b'll_fourth' not in names
        assert 'define internal void @ll_fourth()' in ir
    print('PASS calling.prg intact, both trace modes')
