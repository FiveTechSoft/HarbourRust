#!/usr/bin/env python3
"""MIT tests for an ignored FOR EACH closing name."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

p = argparse.ArgumentParser()
for key in ('compiler', 'baseline', 'hbmk2', 'output'):
    p.add_argument('--' + key, required=True, type=Path)
a = p.parse_args()
cc, old, hb, out = map(Path.resolve, (a.compiler, a.baseline, a.hbmk2, a.output))
out.mkdir()
root = Path(__file__).resolve().parent
rows = []


def run(w, label, *cmd):
    r = subprocess.run(cmd, cwd=w, env=dict(os.environ, LC_ALL='C'), capture_output=True, timeout=15)
    for k, v in [('rc', str(r.returncode).encode()), ('stdout', r.stdout), ('stderr', r.stderr)]:
        (w / (label + '.' + k)).write_bytes(v)
    return r.returncode, r.stdout, r.stderr


def test(name, text, oracle=True, new=True, new_already=False):
    w = out / name
    w.mkdir()
    src = w / 'named.prg'
    src.write_text(text)
    bare = w / 'bare.prg'
    bare.write_text(re.sub(r'(?mi)^(\s*)(?:NEXT|END) [a-z_][a-z0-9_]*$', r'\1NEXT', text))
    b = run(w, 'oracle-build', hb, '-q0', '-gtstd', src, '-ooracle')
    assert (b[0] == 0) == oracle, (name, b)
    if oracle:
        expected = run(w, 'oracle-run', './oracle')
        assert expected[0] == 0 and not expected[2] and b'BAD suffix evaluation' not in expected[1]
    for mode, flags in [('elf', []), ('as-ld', ['--external-as'])]:
        before = run(w, mode + '-baseline', old, src, mode + '-old', '--target=linux', *flags)
        after = run(w, mode + '-candidate', cc, src, mode + '-new', '--target=linux', *flags)
        if new:
            assert after[0] == 0 and run(w, mode + '-new-run', './' + mode + '-new') == expected, (name, after)
            if new_already:
                assert before[0] == 0 and run(w, mode + '-old-run', './' + mode + '-old') == expected
            else:
                assert before[0] == 1 and b'`next` takes no expression' in before[2]
            assert run(w, mode + '-bare-build', old, bare, mode + '-bare', '--target=linux', *flags)[0] == 0
            assert run(w, mode + '-bare-run', './' + mode + '-bare') == expected
        else:
            assert before[0] == after[0] == 1 and not after[1] and b'`next` takes no expression' in after[2]
            assert not (w / (mode + '-new')).exists()
        rows.append(dict(case=name, mode=mode, oracle=oracle, candidate=new,
                         source=hashlib.sha256(src.read_bytes()).hexdigest()))
    print(name, 'pass', flush=True)


nested = (root / 'nested.prg').read_text()
test('nested-descending', nested)
test('mixed', (root / 'mixed.prg').read_text())
test('word-is-not-a-call', nested.replace('NEXT outer', 'NEXT ReportUnexpected')
     + 'FUNCTION ReportUnexpected()\n ? "BAD suffix evaluation"\n RETURN 0\n')
test('expression-limit', nested.replace('NEXT outer', 'NEXT ReportUnexpected()')
     + 'FUNCTION ReportUnexpected()\n ? "BAD suffix evaluation"\n RETURN 0\n', new=False)
test('list-rejected', nested.replace('NEXT outer', 'NEXT outer,inner'), oracle=False, new=False)
test('end-name-outside', nested.replace('NEXT outer', 'END outer'), new=False)
test('bare-end', re.sub(r'(?mi)^(\s*)NEXT [a-z_][a-z0-9_]*$', r'\1END', nested), new_already=True)
(out / 'results.json').write_text(json.dumps(dict(compiler=hashlib.sha256(cc.read_bytes()).hexdigest(),
                                                baseline=hashlib.sha256(old.read_bytes()).hexdigest(), rows=rows), indent=2))
print('PASS', len(rows), 'rows')
