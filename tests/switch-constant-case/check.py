#!/usr/bin/env python3
"""Own MIT: compare simple CASE label joins against live Harbour."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import tempfile

args = argparse.ArgumentParser(description=__doc__)
for item in ('candidate', 'baseline', 'hbmk2', 'core'):
    args.add_argument(item, type=lambda value: Path(value).resolve(strict=True))
a = args.parse_args()

def program(label, prior=''):
    return f'''PROCEDURE Main()
   LOCAL prefix := "jade"
   SWITCH "jade tile"
{prior}   CASE {label}
      ? "matched"
      EXIT
   OTHERWISE
      ? "different"
   ENDSWITCH
RETURN
'''

cases = {
    'join': (program('"ja" + "de " + "tile"'), None, b'\nmatched'),
    'space': (program('"jade " + " tile"'), None, b'\ndifferent'),
    'empty': (program('"jade " + "" + "tile"'), None, b'\nmatched'),
    'duplicate': (program('"jad" + "e tile"', '   CASE "jade tile"\n      EXIT\n'), b'E0070', None),
    'variable': (program('prefix + " tile"'), b'E0055', None),
    'length-255': (program('"' + 'x' * 128 + '" + "' + 'y' * 127 + '"'), None, b'\ndifferent'),
    'length-256': (program('"' + 'x' * 128 + '" + "' + 'y' * 128 + '"'), b'E0056', None),
    'macro-at-boundary': (program('"jade&" + "tile"'), b'E0055', None),
}

def run(argv, cwd):
    return subprocess.run(argv, cwd=cwd, env=dict(os.environ, LC_ALL='C'),
                          capture_output=True, stdin=subprocess.DEVNULL, timeout=10)

def streams(result):
    return result.returncode, result.stdout, result.stderr

with tempfile.TemporaryDirectory() as name:
    work = Path(name)
    for case, (source, error, stdout) in cases.items():
        path = work / (case + '.prg')
        path.write_text(source)
        ref = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', path], work)
        candidate = run([a.candidate, path, 'candidate', '--target=linux'], work)
        if error:
            assert ref.returncode and candidate.returncode, case
            assert error in ref.stderr and error in candidate.stderr, (case, ref.stderr, candidate.stderr)
        else:
            assert ref.returncode == candidate.returncode == 0, (case, ref.stderr, candidate.stderr)
            assert streams(run([work / 'oracle'], work)) == streams(run([work / 'candidate'], work)) == (0, stdout, b''), case
        print(case, 'PASS')
    original = a.core / 'tests' / 'switch.prg'
    assert hashlib.sha256(original.read_bytes()).hexdigest() == 'e408d8cf1d9558e6e69f59dd55cde8a0c6d94efe71363623d40bc0d853b57c26'
    ref = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', original], work)
    assert ref.returncode == 0, ref.stderr
    actual = streams(run([work / 'oracle'], work))
    assert actual[0] == 0 and not actual[2], actual
    before = run([a.baseline, original, 'baseline', '--target=linux'], work)
    after = run([a.candidate, original, 'candidate', '--target=linux'], work)
    assert before.returncode == after.returncode == 1 and b'`case` takes' in before.stderr and b'`case` takes' in after.stderr
    # The pinned original's physical line 69 is the literal-array CASE.
    # Preprocessing removes nine lines before it. The preceding integer
    # CASE (diagnostic 59) is now admitted; the array access still is not.
    assert b"error: line 54:" in before.stderr and b"error: line 60:" in after.stderr, (before.stderr, after.stderr)
    print('intact: Harbour rc=0, stdout bytes=', len(actual[1]), ', stderr empty; hbc first rejection advances:', before.stderr.decode().strip(), '=>', after.stderr.decode().strip())
