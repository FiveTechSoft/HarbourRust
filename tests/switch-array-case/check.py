#!/usr/bin/env python3
"""Own MIT: live Harbour differential for flat literal integer-array CASE labels."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import tempfile

cli = argparse.ArgumentParser(description=__doc__)
for field in ('candidate', 'arithmetic_only', 'hbmk2', 'core'):
    cli.add_argument(field, type=lambda p: Path(p).resolve(strict=True))
a = cli.parse_args()


def run(argv, cwd):
    return subprocess.run(argv, cwd=cwd, capture_output=True, stdin=subprocess.DEVNULL,
                          env=dict(os.environ, LC_ALL='C'), timeout=8)


def streams(result):
    return result.returncode, result.stdout, result.stderr


cases = [
    ('single', '{ 17 }[1]', '17', None, None),
    ('middle', '{ 13, 17, 21 }[2]', '17', None, None),
    ('wide', '{ 4294967296, 13 }[1]', '4294967296', None, None),
    ('duplicate', '{ 21, 17 }[2]', '17', '17', b'E0070'),
    ('zero-index', '{ 13, 17 }[0]', '17', None, b'E0041'),
    ('past-end', '{ 13, 17 }[3]', '17', None, b'E0041'),
    ('float-selected', '{ 17.0, 21 }[1]', '17', None, b'E0055'),
    ('computed-index', '{ 13, 17 }[1 + 1]', '17', None, b'outside'),
    ('nested', '{{ 13, 17 }}[1][2]', '17', None, b'outside'),
    ('unselected-variable', '{ 17, seed }[1]', '17', None, b'outside'),
    ('unselected-call', '{ 17, Observe() }[1]', '17', None, b'outside'),
]

with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    for name, label, selector, duplicate, error in cases:
        path = work / (name + '.prg')
        previous = f'   CASE {duplicate}\n      EXIT\n' if duplicate else ''
        path.write_text(f'''PROCEDURE Main()
   LOCAL seed := 4
   SWITCH {selector}
{previous}   CASE {label}
      ? "matched"
      EXIT
   OTHERWISE
      ? "different"
   ENDSWITCH
RETURN

FUNCTION Observe()
   ? "unexpected side effect"
RETURN 29
''')
        oracle = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', path], work)
        before = run([a.arithmetic_only, path, 'arithmetic-only', '--target=linux'], work)
        after = run([a.candidate, path, 'candidate', '--target=linux'], work)
        assert before.returncode == 1 and b'E0055' in before.stderr, (name, before.stderr)
        if error is None:
            assert oracle.returncode == after.returncode == 0, (name, oracle.stderr, after.stderr)
            assert streams(run([work / 'oracle'], work)) == streams(run([work / 'candidate'], work)) == (0, b'\nmatched', b''), name
        elif error == b'outside':
            assert oracle.returncode == 0 and streams(run([work / 'oracle'], work)) == (0, b'\nmatched', b''), name
            assert streams(before) == streams(after), (name, before.stderr, after.stderr)
        else:
            assert oracle.returncode and after.returncode == 1, (name, oracle.stderr, after.stderr)
            assert error in oracle.stderr and error in after.stderr, (name, oracle.stderr, after.stderr)
            if error == b'E0055':
                assert streams(before) == streams(after), (name, before.stderr, after.stderr)
        print(name, 'PASS')
    source = a.core / 'tests' / 'switch.prg'
    assert hashlib.sha256(source.read_bytes()).hexdigest() == 'e408d8cf1d9558e6e69f59dd55cde8a0c6d94efe71363623d40bc0d853b57c26'
    reference = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', source], work)
    assert reference.returncode == 0, reference.stderr
    rc, out, err = streams(run([work / 'oracle'], work))
    assert (rc, len(out), err) == (0, 364, b''), (rc, out, err)
    before = run([a.arithmetic_only, source, 'arithmetic-only', '--target=linux'], work)
    after = run([a.candidate, source, 'candidate', '--target=linux'], work)
    assert before.returncode == 1 and b'error: line 60:' in before.stderr and b'E0055' in before.stderr, before.stderr
    # The pinned original now reaches the integer local's type-changing assignment.
    assert after.returncode == 1 and b"line 48: type mismatch in assignment to `a`" in after.stderr, after.stderr
    print('intact: Harbour rc=0, stderr empty; hbc now reaches the assignment type check')
