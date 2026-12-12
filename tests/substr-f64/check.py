#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Compare the typed F64 slice with a fresh pinned Harbour executable."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

here = Path(__file__).resolve().parent
sys.path.insert(0, str(here.parent / 'trycatch-linux'))
from memdelta_guard import emit_delta

p = argparse.ArgumentParser(description=__doc__)
for key in ('compiler', 'baseline', 'hbmk2', 'output'):
    p.add_argument('--' + key, required=True, type=Path)
a = p.parse_args()
cc, base, hb, root = [getattr(a, key).resolve() for key in ('compiler', 'baseline', 'hbmk2', 'output')]
root.mkdir(parents=True, exist_ok=False)
rows = []


def run(work, label, *argv):
    result = subprocess.run(list(map(str, argv)), cwd=work, capture_output=True,
                            stdin=subprocess.DEVNULL, timeout=45)
    for key, v in [('stdout', result.stdout), ('stderr', result.stderr), ('rc', str(result.returncode).encode())]:
        (work / (label + '.' + key)).write_bytes(v)
    return result.returncode, result.stdout, result.stderr


for src in sorted(here.glob('*.prg')):
    w = root / src.stem
    w.mkdir()
    if src.stem.startswith('limit-'):
        rc, out, err = run(w, 'reject', cc, src, 'bad')
        assert (rc, out) == (1, b'') and b'SubStr' in err and not (w / 'bad').exists(), (src, err)
        rows.append((src.stem, 'named-rejection'))
        continue
    result = run(w, 'harbour-build', hb, '-q0', '-gtstd', src, '-ooracle')
    assert result[0] == 0, (src, result)
    rc, expected, stderr = run(w, 'harbour', './oracle')
    assert (rc, stderr) == (0, b''), (src, rc, stderr)
    reject = run(w, 'baseline', base, src, 'bad')
    assert reject[:2] == (1, b'') and b'expects integer position/length' in reject[2], (src, reject)
    assert not (w / 'bad').exists()
    rows.append((src.stem, 'baseline-limit'))
    for mode, flags in [('direct', []), ('external', ['--external-as']),
                        ('direct-instrumented', ['--instrument']),
                        ('external-instrumented', ['--external-as', '--instrument'])]:
        result = run(w, mode + '-compile', cc, src, mode, *flags)
        assert result[0] == 0, (src, result)
        actual = run(w, mode, './' + mode)
        assert actual == (0, expected, b''), (src, mode, actual, expected)
        rows.append((src.stem, mode))
    d = w / 'delta'
    d.mkdir()
    delta = emit_delta(cc, os.environ, src, d, expected)
    assert delta['state_ok'] and delta['delta'] == 0, (src, delta)
    rows.append((src.stem, 'strict-zero-balance'))

s = here / 'legacy-position.prg'
for target in ('windows', 'macho', 'macho-arm64', 'llvm'):
    flag = '--experimental-llvm' if target == 'llvm' else '--target=' + target
    rc, out, err = run(root, target, cc, s, target + '.s', flag)
    assert (rc, out) == (1, b'') and not (root / (target + '.s')).exists(), (target, rc, err)
    rows.append((target, 'profile-rejection'))

for name in ('basic', 'bytes', 'lifetime', 'order', 'byref-mutate', 'numeric-order',
             'source-dyn', 'position-dyn', 'length-nil'):
    w = root / ('old-' + name)
    w.mkdir()
    src = here.parent / 'substr' / (name + '.prg')
    for mode, flags in [('default', []), ('instrumented', ['--instrument'])]:
        for key, compiler in [('base', base), ('new', cc)]:
            result = run(w, key + '-' + mode, compiler, src, key + '.s', *flags)
            assert result[0] == 0, (src, key, mode, result)
        assert (w / 'base.s').read_bytes() == (w / 'new.s').read_bytes(), (name, mode)
        rows.append((name, mode + '-assembly-identical'))

identity = {key: hashlib.sha256(f.read_bytes()).hexdigest() for key, f in [('compiler', cc), ('base', base), ('hbmk2', hb)]}
(root / 'results.json').write_text(json.dumps(dict(identity=identity, rows=rows), indent=2) + '\n')
print('PASS', len(rows))
