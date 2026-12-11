#!/usr/bin/env python3
"""Original MIT; live Harbour differential, with synthetic guard cases."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

p = argparse.ArgumentParser(description=__doc__)
for arg in ('compiler', 'baseline', 'hbmk2', 'core'):
    p.add_argument(arg, type=lambda value: Path(value).resolve(strict=True))
a = p.parse_args()
original = a.core / 'tests' / 'arrindex.prg'
assert hashlib.sha256(original.read_bytes()).hexdigest() == 'b5b8c547480d330440064602e4a48d49fd70c59079da3c42bb21871f67b26d1d'
base = '''PROCEDURE P()
   LOCAL board, slots, picked
   board := {{,}}
   board[1,1] := "wrong"
   board[1,2] := "amber"
'''
tail = '''   ? picked
RETURN NIL
'''
slots = '   slots := { 1 }\n'
read = '   picked := board[slots[1]][Val("2")]\n'
synthetic = {
    'pair': base + slots + read + tail,
    'first-alone': base + slots + read.replace('Val("2")', '2') + tail,
    'second-alone': base + slots + read.replace('slots[1]', '1') + tail,
    'decimal-val': base + slots + read.replace('"2"', '"2.0"') + tail,
    'computed-val': base + slots + read.replace('"2"', '"2" + ""') + tail,
    'shadowed-val': base + slots + read + tail + '\nFUNCTION Val(msg)\nRETURN 1\n',
    'float-write': base + slots + '   slots[1] := 1.5\n' + read + tail,
    'float-literal': base + slots.replace('{ 1 }', '{ 1.5 }') + read + tail,
    'alias-before-read': base + slots + '   LOCAL other\n   other := slots\n   other[1] := 1.5\n' + read + tail,
}

def run(args, cwd):
    return subprocess.run(list(map(str, args)), cwd=cwd, env=dict(os.environ, LC_ALL='C'),
                          capture_output=True, stdin=subprocess.DEVNULL, timeout=8)

def streams(result):
    return result.returncode, result.stdout, result.stderr

with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    for name, text in synthetic.items():
        (work / (name + '.prg')).write_text(text)
    for name in ['original', *synthetic]:
        src = original if name == 'original' else work / (name + '.prg')
        def build(hbc, dest):
            return run([hbc, src, dest, '--target=linux'], work)
        before = build(a.baseline, 'baseline')
        after = build(a.compiler, 'candidate')
        if name in {'original', 'pair', 'first-alone', 'second-alone'}:
            ref = run([a.hbmk2, '-q0', '-gtstd', '-ooracle', src], work)
            assert ref.returncode == after.returncode == 0, (name, ref.stderr, after.stderr)
            oracle = streams(run([work / 'oracle'], work))
            candidate = streams(run([work / 'candidate'], work))
            assert oracle == candidate and oracle[0] == 0 and not oracle[2], (name, oracle, candidate)
            if name in {'original', 'pair'}:
                assert before.returncode != 0 and b'(FD2c)' in before.stderr, (name, before.stderr)
            else:
                assert before.returncode == 0 and streams(run([work / 'baseline'], work)) == oracle
            print(name, json.dumps({'rc': candidate[0], 'stdout_hex': candidate[1].hex(), 'stderr_hex': candidate[2].hex()}))
        else:
            assert streams(before) == streams(after), (name, streams(before), streams(after))
            if not before.returncode:
                assert streams(run([work / 'baseline'], work)) == streams(run([work / 'candidate'], work)), name
            print(name, 'unchanged', after.returncode, after.stderr.decode().strip())
