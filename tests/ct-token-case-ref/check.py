#!/usr/bin/env python3
"""Fresh differential for the CT token casing through a string reference."""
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


originals = [(name, ct / 'tests' / (name + '.prg')) for name in ('tokenlow', 'tokenupp')]
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for _, original in originals:
    assert sha(original) == next(row['sha256'] for row in inv['files']
                                 if row['path'] == str(original.relative_to(core)))
rows = []
for name, src in [*originals, *[(p.stem, p) for p in sorted(here.glob('*.prg'))]]:
    work = out / name
    work.mkdir()
    (work / 'input.sha256').write_text(sha(src) + '\n')
    flags = ['-L' + str(ct), ct / 'hbct.hbc']
    if not name.startswith('limit-'):
        ref = run(work, 'oracle-build', hbmk2, '-q0', '-gtstd', src, *flags, '-ooracle')
        assert ref[0] == 0, (name, ref)
        want = run(work, 'oracle-run', './oracle')
        assert want[0] == 0 and want[2] == b'', (name, want)
    for mode, opts in [('direct', []), ('gas', ['--external-as'])]:
        built = run(work, mode + '-build', cc, src, mode, '--target=linux', *opts)
        if name.startswith('limit-'):
            base = run(work, mode + '-base-build', baseline, src, mode + '-base', '--target=linux', *opts)
            assert base[0] == built[0], (name, base, built)
            if base[0] == 1:
                assert base == built and not (work / mode).exists(), (name, base, built)
            else:
                assert base[0] == 0
                assert run(work, mode + '-base-run', './' + mode + '-base') == run(work, mode + '-run', './' + mode)
            rows.append((name, mode, 'unchanged-boundary'))
            continue
        assert built[0] == 0, (name, built)
        got = run(work, mode + '-run', './' + mode)
        assert got == want, (name, mode, want, got)
        rows.append((name, mode, 'exact'))
        if name in ('tokenlow', 'tokenupp', 'shadow'):
            base = run(work, mode + '-base-build', baseline, src, mode + '-base', '--target=linux', *opts)
            if name != 'shadow':
                assert base[:2] == (1, b'') and b'TokenLower/TokenUpper with a by-reference string' in base[2], base
                assert not (work / (mode + '-base')).exists()
            else:
                assert base[0] == 0, base
                assert run(work, mode + '-base-run', './' + mode + '-base') == want
            rows.append((name, mode, 'baseline'))
    if name == 'repeat':
        delta = work / 'balance'
        delta.mkdir()
        balance = emit_delta(cc, env, src, delta, want[1])
        assert balance['state_ok'] and balance['delta'] == 0, balance
        rows.append((name, 'instrumented', 'final-balance-zero'))
(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline),
    hbmk2=sha(hbmk2), oracle_hbc=sha(ct / 'hbct.hbc'), oracle_library=sha(ct / 'libhbct.a'), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
