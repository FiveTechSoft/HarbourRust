#!/usr/bin/env python3
"""MIT controls for narrow negative Abs display width and the intact GCD example."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

p = argparse.ArgumentParser()
for key in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    p.add_argument('--' + key, required=True, type=Path)
a = p.parse_args()
cc, old, hbmk, core, out = map(Path.resolve, (a.compiler, a.baseline, a.hbmk2, a.core, a.output))
out.mkdir()
repo = Path(__file__).resolve().parents[2]
rows = []


def sha(b):
    return hashlib.sha256(b).hexdigest()


def run(w, tag, *args):
    r = subprocess.run(args, cwd=w, capture_output=True, timeout=12, env=dict(os.environ, LC_ALL='C'))
    for k, data in [('rc', str(r.returncode).encode()), ('stdout', r.stdout), ('stderr', r.stderr)]:
        (w / (tag + '.' + k)).write_bytes(data)
    return r.returncode, r.stdout, r.stderr


def build(w, tag, *args):
    r = run(w, tag, *args)
    assert r[0] == 0, (tag, r)


matrix = [('-1', True), ('-7.0', True), ('-07', True), (' -7.00', True), ('-.01', True),
          ('-0.00000001', True), ('-999999998.99', True), ('-999999999', True),
          ('-999999999.0', True), ('-9x', True), ('-5.x', True),
          ('-0000000000000000007', False), ('7', False), ('7.0', False), ('0', False),
          ('-0', False), ('-0.0', False), ('-999999999.1', False), ('-1000000000', False),
          ('-1000000000.0', False), ('-9999999999', False), ('-10000000000', False)]
for shape in ('f64', 'dyn'):
    w = out / shape
    w.mkdir()
    src = w / 'matrix.prg'
    s = 'PROCEDURE Main()\n' + (' PRIVATE temporary\n' if shape == 'dyn' else '')
    for val, narrow in matrix:
        expr = f'Val("{val}")'
        if shape == 'dyn':
            s += f' temporary := {expr}\n'
            expr = 'temporary'
        s += f' ? "["+Str({expr})+"]", "["+Str(Abs({expr}))+ "]", Abs({expr})\n'
    src.write_text(s + ' RETURN\n')
    build(w, 'oracle-build', hbmk, '-q0', '-gtstd', src, '-ooracle')
    ref = run(w, 'oracle-run', './oracle')
    assert ref[0] == 0 and not ref[2]
    want = ref[1].splitlines()[1:]
    for mode, flags in [('elf', []), ('as-ld', ['--external-as'])]:
        for tag, compiler in [('base', old), ('new', cc)]:
            build(w, mode + '-' + tag + '-build', compiler, src, mode + '-' + tag, '--target=linux', *flags)
        b = run(w, mode + '-base-run', './' + mode + '-base')
        c = run(w, mode + '-new-run', './' + mode + '-new')
        assert b[0] == c[0] == 0 and b[2] == c[2] == b''
        before, after = b[1].splitlines()[1:], c[1].splitlines()[1:]
        assert len(before) == len(after) == len(matrix) == len(want)
        improved = 0
        for (val, narrow), prior, got, goal in zip(matrix, before, after, want):
            assert got == (goal if narrow else prior), (shape, mode, val, prior, got, goal)
            improved += int(narrow and prior != got)
        rows.append(dict(name=shape, mode=mode, matrix=len(matrix), improved=improved, sha=sha(src.read_bytes())))
    print(shape, 'matrix exact in band; outside byte-identical to baseline', flush=True)

w = out / 'intact-gcd'
w.mkdir()
case, library = [core / f'contrib/hbnf/{x}' for x in ('tests/gcd.prg', 'gcd.prg')]
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for source in (case, library):
    assert sha(source.read_bytes()) == next(x['sha256'] for x in inv['files'] if x['path'] == str(source.relative_to(core)))
# hbmk2 reuses basenames for generated objects. Avoid the gcd/gcd collision
# with a temporary generated dependency, keeping both inputs intact.
build(w, 'oracle-lib', hbmk.parent / 'harbour', library, '-n2', '-q0', '-ogcd_support.c')
build(w, 'oracle-build', hbmk, '-q0', '-gtstd', case, 'gcd_support.c', '-ooracle')
for mode, flags in [('elf', []), ('as-ld', ['--external-as'])]:
    for tag, compiler in [('base', old), ('new', cc)]:
        build(w, mode + '-' + tag + '-build', compiler, case, mode + '-' + tag, '--with=' + str(library), '--target=linux', *flags)
    for i, (x, y, better) in enumerate([('-7','21', True), ('-07','7', True), ('-7.0','21.0', True),
                                        ('48','18', False), ('0','5', False), ('3.5','1.5', False),
                                        ('1000000000','300000000', False), ('-1000000000','500000000', False)]):
        tag = f'{mode}-{i}'
        ref = run(w, tag + '-oracle', './oracle', x, y)
        b = run(w, tag + '-base', './' + mode + '-base', x, y)
        c = run(w, tag + '-new', './' + mode + '-new', x, y)
        assert c == ref and ref[0] == 0 and not ref[2]
        assert (b != c) == better and b[0] == 0 and not b[2], (x, y, b, c)
        rows.append(dict(name='intact-gcd', mode=mode, argv=[x, y], improved=better, stdout=sha(c[1])))
print('intact gcd exact for eight argv pairs in both ELF', flush=True)
(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc.read_bytes()), baseline=sha(old.read_bytes()), rows=rows), indent=2))
print('PASS', len(rows), 'rows')
