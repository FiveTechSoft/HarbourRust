#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import argparse
from pathlib import Path
import subprocess

cli = argparse.ArgumentParser()
for key in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    cli.add_argument('--' + key, required=True, type=Path)
a = cli.parse_args()
cc, old, hb, core, w = (getattr(a, k).resolve() for k in ('compiler','baseline','hbmk2','core','output'))
w.mkdir()
checks = 0
modes = [('elf', ()), ('gas', ('--external-as',))]


def run(tag, *args):
    p = subprocess.run(args, cwd=w, capture_output=True, timeout=10)
    for ext, data in [('out',p.stdout), ('err',p.stderr), ('rc',str(p.returncode).encode())]:
        (w / (tag + '.' + ext)).write_bytes(data)
    return p.returncode, p.stdout, p.stderr


def write(tag, lines):
    p = w / (tag + '.prg')
    p.write_text('PROCEDURE EntryPoint()\n' + '\n'.join(lines) + '\nRETURN\n')
    return p


def escaped(bs):
    return 'e"' + ''.join(f'\\{b:03o}' for b in bs) + '"'


def oracle(tag, src):
    exe = tag + '-hb'
    assert run(exe+'-build', hb, '-q0', '-gtstd', src, '-o'+exe)[0] == 0, tag
    return run(exe, './'+exe)


# Every ASCII code, including NUL, DEL, &, delimiter and comment bytes.
# Keep the ampersand isolated from a name, so it is not macro text.
ascii_parts = [bytes(range(n, min(128, n+16))) for n in range(0, 128, 16)]
utf = 'ąÁΩ中Ɒ🙂\U0010ffff'.encode()
positive = {
    'ascii': ([f'OutStd({escaped(part)})' for part in ascii_parts], b''.join(ascii_parts)),
    'utf8': ([f'OutStd({escaped(utf)})'], utf),
    'mixed': ([r'OutStd( e"\n\101\00042\"\\F" )'], b'\nA\x0042"\\F'),
    'len': ([f'? Len( {escaped(bytes([0, 65]) + utf)} )'], None),
    'delimiter': ([r'OutStd( e"\042\047\073\057\057" ) ; OutStd( "ok" )'], b'"\';//ok'),
}
for name, (body, raw) in positive.items():
    src = write(name, body)
    want = oracle(name, src)
    assert want[0] == 0 and not want[2] and (raw is None or want[1] == raw), (name, want)
    for mode, opts in modes:
        prior = run(name + '-old-'+mode, old, src, 'old-unused', *opts)
        assert prior[:2] == (1,b'') and b'numeric string escapes are outside' in prior[2], prior
        exe = name + '-' + mode
        assert run(exe+'-build', cc, src, exe, *opts)[0] == 0, exe
        assert run(exe, './'+exe) == want, exe
        checks += 1

neg = {
    'utf-invalid': ([r'OutStd( e"\377" )'], b'not valid UTF-8'),
    'utf-truncated': ([r'OutStd( e"\303" )'], b'not valid UTF-8'),
    'short': ([r'OutStd( e"\12" )'], b'numeric string escapes'),
    'short-then-text': ([r'OutStd( e"\38" )'], b'numeric string escapes'),
    'overflow': ([r'OutStd( e"\400" )'], b'numeric string escapes'),
    'hex': ([r'OutStd( e"\x41" )'], b'numeric string escapes'),
    'amp': (['PRIVATE word := "expanded"', r'? e"\046word"'], b'string literal with macro text'),
}
for name, (body, why) in neg.items():
    src = write(name, body)
    if name == 'amp': src.write_text(src.read_text().replace('EntryPoint()', 'Main()'))
    for mode, opts in modes:
        q = run(name+'-'+mode, cc, src, 'negative-unused', *opts)
        assert q[:2] == (1,b'') and why in q[2], (name,q)
        checks += 1
for name, marker in [('smart', '<(x)>'), ('text', '<"x">')]:
    src = write(name, [r'TESTESC e"\101"'])
    src.write_text('#command TESTESC <x> => ? ' + marker + '\n' + src.read_text())
    for mode, opts in modes:
        q = run(name+'-old-'+mode, old, src, 'negative-unused', *opts)
        r = run(name+'-new-'+mode, cc, src, 'negative-unused', *opts)
        assert q == r and r[:2] == (1,b'') and b'numeric string escapes' in r[2], (name,q,r)
        checks += 1
original = core / 'contrib/hbamf/tests/test.prg'
for mode, opts in modes:
    q = run('amf-'+mode, cc, original, 'negative-unused', '-I', core/'include', *opts)
    assert q[:2] == (1,b'') and b'not valid UTF-8' in q[2], q
    checks += 1
print('PASS', checks)
