#!/usr/bin/env python3
"""Own MIT: live Harbour differential for ASCII Chr SWITCH labels."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import tempfile

cli = argparse.ArgumentParser(description=__doc__)
for key in ('candidate', 'baseline', 'hbmk2', 'core'):
    cli.add_argument(key, type=lambda p: Path(p).resolve(strict=True))
a = cli.parse_args()


def run(args, work):
    return subprocess.run(args, cwd=work, env=dict(os.environ, LC_ALL='C'),
                          stdin=subprocess.DEVNULL, capture_output=True, timeout=8)


def streams(r):
    return r.returncode, r.stdout, r.stderr


def source(selector, label, prefix='', suffix='', prior=''):
    return prefix + f'''PROCEDURE Main()
   LOCAL n := 65
   SWITCH {selector}
{prior}   CASE {label}
      ? "hit"
      EXIT
   OTHERWISE
      ? "miss"
   ENDSWITCH
   OutStd(hb_StrToHex(Chr(12) + Chr(15)), Chr(10))
RETURN
''' + suffix


cases = [
    ('single', source('"A"', 'ChR(65)'), b'\nhit0C0F \n', None, None),
    ('join', source('Chr(12) + Chr(15)', 'Chr(12) + Chr(15)'), b'\nhit0C0F \n', None, None),
    ('nul-match', source('Chr(0) + "B"', 'Chr(0) + Chr(66)'), b'\nhit0C0F \n', None, None),
    ('nul-miss', source('Chr(0) + "B"', 'Chr(0) + Chr(67)'), b'\nmiss0C0F \n', None, None),
    ('length-255', source('"short"', ' + '.join(['Chr(65)'] * 255)), b'\nmiss0C0F \n', None, None),
    ('length-256', source('"short"', ' + '.join(['Chr(65)'] * 256)), None, b'E0056', b'E0056'),
    ('duplicate', source('"A"', 'Chr(65)', prior='   CASE "A"\n      EXIT\n'), None, b'E0070', b'E0070'),
    ('dynamic', source('"A"', 'Chr(n)'), None, b'E0055', b'E0055'),
    ('amp-formed', source('"A"', 'Chr(38) + "name"'), None, b'E0055', b'E0055'),
    ('high-byte', source('Chr(255)', 'Chr(255)'), b'\nhit0C0F \n', None, b'E0055'),
    ('external-late', source('"A"', 'Chr(65)', suffix='\nEXTERNAL Chr\n'), b'\nhit0C0F \n', None, b'EXTERNAL declaration of Chr'),
    ('homonym', source('"A"', 'Chr(65)', suffix='\nFUNCTION Chr(n)\nRETURN "Z"\n'), None, b'E0008', b'reserved by the code generator'),
    ('static-homonym', source('"A"', 'Chr(65)', suffix='\nSTATIC FUNCTION Chr(n)\nRETURN "Z"\n'), None, b'E0008', b'reserved by the code generator'),
]

with tempfile.TemporaryDirectory() as tmp:
    w = Path(tmp)
    for name, text, expected, ref_error, native_error in cases:
        path = w / (name + '.prg')
        path.write_text(text)
        o = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', path], w)
        n = run([a.candidate, path, 'native', '--target=linux'], w)
        if ref_error:
            assert o.returncode and ref_error in o.stderr, (name, o.stderr)
        else:
            assert o.returncode == 0 and streams(run([w / 'oracle'], w)) == (0, expected, b''), (name, o.stderr)
        if native_error:
            assert n.returncode == 1 and native_error in n.stderr, (name, n.stderr)
        else:
            assert n.returncode == 0 and streams(run([w / 'native'], w)) == (0, expected, b''), (name, n.stderr)
        print(name, 'PASS')
    original = a.core / 'tests' / 'switch.prg'
    assert hashlib.sha256(original.read_bytes()).hexdigest() == 'e408d8cf1d9558e6e69f59dd55cde8a0c6d94efe71363623d40bc0d853b57c26'
    o = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', original], w)
    assert o.returncode == 0, o.stderr
    rc, out, err = streams(run([w / 'oracle'], w))
    assert (rc, len(out), err) == (0, 364, b'')
    b = run([a.baseline, original, 'baseline', '--target=linux'], w)
    n = run([a.candidate, original, 'native', '--target=linux'], w)
    assert b.returncode == 1 and b'line 77:' in b.stderr, b.stderr
    # The pinned original now reaches the integer local's type-changing assignment.
    assert n.returncode == 1 and b"line 48: type mismatch in assignment to `a`" in n.stderr, n.stderr
    print('intact: Harbour rc=0, stderr empty; hbc now reaches the assignment type check')
