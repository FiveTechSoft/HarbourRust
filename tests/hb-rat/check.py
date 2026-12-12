#!/usr/bin/env python3
"""MIT differential gate for the fixed Linux EN hb_RAt byte profile."""
import argparse
import hashlib
import itertools
import json
import os
from pathlib import Path
import subprocess

parser = argparse.ArgumentParser()
for name in ('compiler', 'baseline', 'reverse-baseline', 'hbmk2', 'output'):
    parser.add_argument('--' + name, required=True, type=Path)
a = parser.parse_args()
cc, baseline, reverse_base, hbmk, out = map(
    Path.resolve, (a.compiler, a.baseline, a.reverse_baseline, a.hbmk2, a.output))
out.mkdir()
gate = Path(__file__).resolve().parent
repo = gate.parents[1]
modes = [('elf', []), ('as-ld', ['--external-as'])]
rows = []
env = dict(os.environ, LC_ALL='C')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(w, label, *args):
    r = subprocess.run(args, cwd=w, env=env, capture_output=True, timeout=30)
    for k, v in [('rc', str(r.returncode).encode()), ('stdout', r.stdout), ('stderr', r.stderr)]:
        (w / (label + '.' + k)).write_bytes(v)
    return r.returncode, r.stdout, r.stderr


def step(w, label, *args):
    r = run(w, label, *args)
    assert r[0] == 0, (label, r)
    return r


def differential(name, src, new=True):
    w = out / name
    w.mkdir()
    (w / 'oracle').mkdir()
    step(w / 'oracle', 'build', hbmk, '-q0', '-gtstd', src, '-op')
    ref = step(w / 'oracle', 'run', './p')
    assert not ref[2]
    for mode, flags in modes:
        d = w / mode
        d.mkdir()
        step(d, 'build', cc, src, 'p', '--target=linux', *flags)
        assert step(d, 'run', './p') == ref, (name, mode)
        b = run(d, 'baseline', baseline, src, 'base', '--target=linux', *flags)
        if new:
            assert b[0] == 1 and b'unknown function `hb_rat`' in b[2] and not (d / 'base').exists()
        else:
            assert b[0] == 0 and step(d, 'baseline-run', './base') == ref
        rows.append(dict(name=name, mode=mode, sha=sha(src), stdout=sha(d / 'run.stdout')))
    print(name, 'exact on both ELF', flush=True)


differential('effects', gate / 'effects.prg')
differential('shadow', gate / 'shadow.prg', new=False)
bounds = ['NIL', '-9223372036854775807-1', '-9223372036854775807', '-9', '-1',
          '0', '1', '2', '4', '6', '7', '9', '9223372036854775807']
pairs = list(itertools.product(['"X"', '"Xa"', '"XX"', '""'], ['"aXaXaX"', '"XXaXXX"', '""'], bounds, bounds))
for i in range(0, len(pairs), 256):
    src = out / ('bounds-%d.prg' % i)
    src.write_text('PROCEDURE Main()\n' + ''.join('   ? hb_RAt(%s,%s,%s,%s)\n' % p for p in pairs[i:i+256]) + '   RETURN\n')
    differential(src.stem, src)

w = out / 'external-symbol'
w.mkdir()
src, c = gate / 'external.prg', gate / 'extension.c'
step(w, 'hbmk', hbmk, '-q0', '-gtstd', '-cflag=-DORACLE_WRAP', '-cflag=-include', '-cflag=hbapi.h',
     '-ldflag=-Wl,--wrap=HB_FUN_HB_RAT', src, c, '-oporacle')
ref = step(w, 'oracle', './poracle')
step(w, 'extension', 'gcc', '-O2', '-I' + str(repo / 'extend'), '-c', c, '-o', 'extension.o')
step(w, 'bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', '-I' + str(repo / 'extend'),
     '-c', repo / 'extend' / 'hbhbr.c', '-o', 'bridge.o')
for label, compiler in [('baseline', baseline), ('candidate', cc)]:
    step(w, label + '-compile', compiler, src, label + '.s', '--target=linux')
    step(w, label + '-assemble', 'as', '-o', label + '.o', label + '.s')
    step(w, label + '-link', 'ld', '-o', label + '-p', label + '.o', 'extension.o', 'bridge.o')
    assert step(w, label + '-run', './' + label + '-p') == ref == (0, b'\n       417', b'')
    rows.append(dict(name='external-symbol', mode=label, sha=sha(src)))
print('external-symbol exact on linked ELF', flush=True)

negative = [
    ('arity', 'hb_RAt("a")', [], b'two to four arguments'),
    ('arity-extra', 'hb_RAt("a","b",1,2,3)', [], b'two to four arguments'),
    ('string', 'hb_RAt(1,"b")', [], b'expects typed strings'),
    ('boolean', 'hb_RAt("a","b",.T.)', [], b'bounds require I64'),
    ('float', 'hb_RAt("a","b",1.0)', [], b'bounds require I64'),
    ('string-bound', 'hb_RAt("a","b",1,"2")', [], b'bounds require I64'),
    ('computed-needle', 'hb_RAt(Replicate("x",2),"xx")', [], b'computed operands can unwind'),
    ('windows', 'hb_RAt("a","b")', ['--target=windows'], b'requires ordinary Linux'),
    ('darwin', 'hb_RAt("a","b")', ['--target=macho'], b'requires ordinary Linux'),
    ('llvm', 'hb_RAt("a","b")', ['--experimental-llvm'], b'requires ordinary Linux'),
]
for name, expr, flags, diagnostic in negative:
    w = out / name
    w.mkdir()
    src = w / 'source.prg'
    src.write_text('PROCEDURE Main()\n   ? ' + expr + '\n   RETURN\n')
    r = run(w, 'build', cc, src, 'p', '--target=linux', *flags)
    assert r[0] == 1 and not r[1] and diagnostic in r[2] and not (w / 'p').exists(), (name, r)
    rows.append(dict(name=name, mode='negative', sha=sha(src)))
# At/RAt never changed. hb_RAt needs a baseline that already admits it.
for name, expr, reference in (
        ('at-rat-identity', 'At("b","abc"), RAt("b","abc")', baseline),
        ('hb-rat-identity', 'hb_RAt("b","abc",0,-1)', reverse_base)):
    w = out / name
    w.mkdir()
    control = w / 'source.prg'
    control.write_text('PROCEDURE ReverseAssemblyControl()\n   ? ' + expr + '\n   RETURN\n')
    for label, compiler in [('baseline', reference), ('candidate', cc)]:
        step(w, label, compiler, control, label + '.s', '--target=linux')
    assert (w / 'baseline.s').read_bytes() == (w / 'candidate.s').read_bytes(), name
    rows.append(dict(name=name, mode='assembly-identity', sha=sha(control)))

# Preserve the original mixed-call fixture byte for byte as an execution test.
# hb_At pad routing and recovery are measured in the hb-at-break gate.
control = out / 'existing-search.prg'
control.write_text('PROCEDURE Main()\n   ? At("b","abc"), RAt("b","abc"), hb_At("b","abc",0,-1)\n   RETURN\n')
differential('existing-search', control, new=False)

for name in ('plain', 'nested'):
    src = gate / ('sequence-' + name + '.prg')
    w = out / ('recovery-' + name)
    w.mkdir()
    for mode, flags in modes:
        d = w / mode
        d.mkdir()
        r = run(d, 'reject', cc, src, 'blocked', '--target=linux', '--instrument', *flags)
        assert r[0] == 1 and not r[1] and b'computed operands can unwind' in r[2]
        assert not (d / 'blocked').exists(), (name, mode)
        admitted = d / 'admitted.prg'
        text = src.read_text().replace('LOCAL i, count:=0', 'LOCAL i, count:=0, needle:="", hay:="", lo:=0, hi:=0, pos:=0')
        lines = text.splitlines(keepends=True)
        i = next(i for i, line in enumerate(lines) if '? hb_RAt(' in line)
        lines[i:i+1] = ['     needle := Replicate("X",2)\n', '     hay := Replicate("X",5)\n',
                        '     lo := 1\n', '     hi := 5\n', '     pos := hb_RAt(needle,hay,lo,hi)\n',
                        '     IF pos != 4\n', '       ? "BAD reverse result"\n', '     ENDIF\n',
                        '     StopSequenceSearch()\n']
        admitted.write_text(''.join(lines))
        step(d, 'build', cc, admitted, 'p', '--target=linux', '--instrument', *flags)
        assert step(d, 'run', './p') == (0, b'\n      1010          0', b'')
        rows.append(dict(name='recovery-' + name, mode=mode, rejection=sha(src), admitted=sha(admitted)))
print('search identities and mixed execution pass; both leaky shapes rejected; prebound recovery zero', flush=True)

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), reverse_baseline=sha(reverse_base), oracle=sha(hbmk), matrix_cases=len(pairs), rows=rows), indent=2))
print('PASS', len(rows), 'rows;', len(pairs), 'bound tuples per ELF')
