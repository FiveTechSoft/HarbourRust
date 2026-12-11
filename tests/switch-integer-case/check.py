#!/usr/bin/env python3
"""Own MIT: live Harbour differential for checked CASE integer folds."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import tempfile

cli = argparse.ArgumentParser(description=__doc__)
for field in ('candidate', 'text_only', 'hbmk2', 'core'):
    cli.add_argument(field, type=lambda p: Path(p).resolve(strict=True))
a = cli.parse_args()


def run(argv, cwd):
    return subprocess.run(argv, cwd=cwd, capture_output=True, stdin=subprocess.DEVNULL,
                          env=dict(os.environ, LC_ALL='C'), timeout=8)


def streams(result):
    return result.returncode, result.stdout, result.stderr


cases = [
    ('sum-chain', '4 + 5 + 3', '12', None, None),
    ('precedence', '3 + 5 * 6 - 1', '32', None, None),
    ('parentheses', '(5 + 2) * 3', '21', None, None),
    ('negative', '2 - 6', '-4', None, None),
    ('unary', '-9 + +6', '-3', None, None),
    ('wide-mul', '4294967296 * 2', '8589934592', None, None),
    ('signed-max', '9223372036854775806 + 1', '9223372036854775807', None, None),
    ('signed-min', '-9223372036854775807 - 1', '-9223372036854775807 - 1', None, None),
    ('duplicate', '7 + 4', '11', '11', b'E0070'),
    ('overflow-sum', '9223372036854775807 + 1', '1', None, b'E0055'),
    ('overflow-cancellation', '(9223372036854775807 + 1) - 1', '1', None, b'E0055'),
    ('overflow-mul', '4294967296 * 4294967296', '1', None, b'E0055'),
    ('explicit-decimal', '4.0 + 3', '7', None, b'E0055'),
    ('variable', 'seed + 3', '7', None, b'E0055'),
    ('inexact-division', '7 / 2', '3', None, b'E0055'),
    ('exact-division', '6 / 2', '3', None, b'outside'),
    ('modulo', '7 % 3', '1', None, b'outside'),
    ('nested-literal-array', '{{ 71, 54 }}[1][1]', '71', None, b'outside'),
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
''')
        oracle = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', path], work)
        before = run([a.text_only, path, 'text-only', '--target=linux'], work)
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
    before = run([a.text_only, source, 'text-only', '--target=linux'], work)
    after = run([a.candidate, source, 'candidate', '--target=linux'], work)
    assert before.returncode == 1 and b'error: line 59:' in before.stderr and b'E0055' in before.stderr, before.stderr
    # The pinned original now reaches the integer local's type-changing assignment.
    assert after.returncode == 1 and b"line 48: type mismatch in assignment to `a`" in after.stderr, after.stderr
    print('intact: Harbour rc=0, stderr empty; hbc now reaches the assignment type check')
