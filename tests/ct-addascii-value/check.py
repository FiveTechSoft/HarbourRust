#!/usr/bin/env python3
"""Fresh differential for the AddAscii value-copy differential and retained reference boundaries."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

cli = argparse.ArgumentParser()
for key in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    cli.add_argument('--' + key, type=Path, required=True)
args = cli.parse_args()
cc, baseline, hbmk2, core, out = [getattr(args, k).resolve() for k in
                                ('compiler', 'baseline', 'hbmk2', 'core', 'output')]
here = Path(__file__).resolve().parent
repo = here.parents[1]
sys.path.insert(0, str(here.parent / 'trycatch-linux'))
from memdelta_guard import emit_delta

out.mkdir()
ct = core / 'contrib/hbct'
env = dict(os.environ, LC_ALL='C')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(work, task, *argv):
    cmd = [str(v) for v in argv]
    (work / (task + '.command.json')).write_text(json.dumps(cmd) + '\n')
    result = subprocess.run(cmd, cwd=work, env=env, capture_output=True,
                            timeout=30, stdin=subprocess.DEVNULL)
    record = (result.returncode, result.stdout, result.stderr)
    for field, value in zip(('rc', 'stdout', 'stderr'), (str(record[0]).encode(), *record[1:])):
        (work / (task + '.' + field)).write_bytes(value)
    return record


originals = [(name, ct / 'tests' / (name + '.prg')) for name in ('addascii',)]
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for _, original in originals:
    assert sha(original) == next(row['sha256'] for row in inv['files']
                                 if row['path'] == str(original.relative_to(core)))
rows = []
for name, src in [*originals, *[(p.stem, p) for p in sorted(here.glob('*.prg'))]]:
    work = out / name
    work.mkdir()
    oracle = run(work, 'oracle-build', hbmk2, '-q0', '-gtstd', src,
                 '-L' + str(ct), ct / 'hbct.hbc', '-ooracle')
    assert oracle[0] == 0, (name, oracle)
    want = run(work, 'oracle-run', './oracle')
    assert want[0] == 0 and want[2] == b'', (name, want)
    for label, flags in [('direct', []), ('gas', ['--external-as'])]:
        compiled = {}
        observed = {}
        for version, binary in [('baseline', baseline), ('candidate', cc)]:
            exe = label + '-' + version
            built = run(work, exe + '-build', binary, src, exe, '--target=linux', *flags)
            compiled[version] = built
            if built[0] == 0:
                observed[version] = run(work, exe + '-run', './' + exe)
            else:
                assert built[:2] == (1, b'') and not (work / exe).exists(), (name, built)
        if name == 'addascii':
            assert compiled['baseline'] == compiled['candidate']
            assert b'use of moved value' in compiled['candidate'][2]
            outcome = 'original-still-rejected'
        elif name == 'ref-modes':
            assert observed['baseline'] == observed['candidate'] == (0, b'\nC Lite\nC Kite', b'')
            assert want == (0, b'\nC Lite\nL Kite', b'')
            outcome = 'existing-reference-divergence-unchanged'
        elif name == 'typed':
            assert observed['baseline'] == observed['candidate'] == want
            outcome = 'typed-reference-parity-preserved'
        else:
            assert b'use of moved value' in compiled['baseline'][2]
            assert observed['candidate'] == want
            outcome = 'value-copy-oracle-parity'
        rows.append((name, label, outcome))
    if name in ('value', 'value-loop'):
        memory = work / 'balance'
        memory.mkdir()
        b = emit_delta(cc, env, src, memory, want[1])
        assert b['state_ok'] and b['delta'] == 0, b
        rows.append((name, 'instrumented', 'final-balance-zero'))
(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline),
    hbmk2=sha(hbmk2), library=sha(ct / 'libhbct.a'), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
