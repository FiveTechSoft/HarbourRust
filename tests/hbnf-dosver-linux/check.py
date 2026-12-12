#!/usr/bin/env python3
"""Fresh differential for the Linux hbnf DOS version fallback with pinned unmodified Harbour dependency."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

cli = argparse.ArgumentParser()
for key in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    cli.add_argument('--' + key, type=Path, required=True)
args = cli.parse_args()
cc, baseline, hbmk2, core, out = [getattr(args, k).resolve() for k in
                                ('compiler', 'baseline', 'hbmk2', 'core', 'output')]
here = Path(__file__).resolve().parent
repo = here.parents[1]

out.mkdir()
ct = core / 'contrib/hbnf'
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


originals = [(name, ct / 'tests' / (name + '.prg')) for name in ('dosver',)]
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for original in [originals[0][1]]:
    assert sha(original) == next(row['sha256'] for row in inv['files']
                                 if row['path'] == str(original.relative_to(core)))
assert sha(ct / 'dosver.c') == 'cc1bb7ad1a4333ddd7ae22bc3f8d87f32babae4f1a67f7398d5bd4bfeab7d115'
rows = []
for name, src in [*originals, *[(p.stem, p) for p in sorted(here.glob('*.prg'))]]:
    work = out / name
    work.mkdir()
    (work / 'input.sha256').write_text(sha(src) + '\n')
    if name.startswith('limit-'):
        check = run(work, 'candidate-boundary', cc, src, 'rejected')
        assert check[:2] == (1, b'') and not (work / 'rejected').exists(), (name, check)
        rows.append((name, 'outside-contract'))
        continue
    source = src
    if name == 'dosver':
        # Distinct basenames avoid the C and PRG object-name collision.
        source = work / 'version_driver.prg'
        source.write_bytes(src.read_bytes())
        assert sha(source) == sha(src)
    linked = [] if name == 'shadow' else [ct / 'dosver.c']
    build = run(work, 'oracle-build', hbmk2, '-q0', '-gtstd', source, *linked, '-ooracle')
    assert build[0] == 0, (name, build)
    want = run(work, 'oracle-run', './oracle')
    assert want[0] == 0 and not want[2], (name, want)
    for backend, flags in [('direct', []), ('gas', ['--external-as'])]:
        result = run(work, backend + '-build', cc, src, backend, '--target=linux', *flags)
        assert result[0] == 0, (name, result)
        assert run(work, backend + '-run', './' + backend) == want, (name, backend)
        rows.append((name, backend, 'oracle-exact'))
        control = run(work, backend + '-base-build', baseline, src, 'base-' + backend, '--target=linux', *flags)
        if name == 'shadow':
            assert control[0] == 0
            assert run(work, backend + '-base-run', './base-' + backend) == want
        else:
            assert control[:2] == (1, b'') and b'unknown function `ft_dosver`' in control[2], (name, control)
            assert not (work / ('base-' + backend)).exists()
        rows.append((name, backend, 'baseline-control'))
    if name == 'status':
        for label, flag in [('windows', '--target=windows'), ('llvm', '--experimental-llvm')]:
            rt = run(work, label + '-build', cc, src, label + '.s', flag)
            assert rt[:2] == (1, b'') and not (work / (label + '.s')).exists(), (label, rt)
            rows.append((name, label, 'profile-excluded'))
(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    harbour_dependency=sha(ct / 'dosver.c'), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
