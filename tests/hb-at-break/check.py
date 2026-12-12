#!/usr/bin/env python3
"""MIT: prove hb_At frees committed snapshots on a break-only sequence."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

ap = argparse.ArgumentParser()
for name in ('compiler', 'baseline', 'hbmk2', 'output'):
    ap.add_argument('--' + name, required=True, type=Path)
a = ap.parse_args()
cc, old, oracle, out = map(Path.resolve, (a.compiler, a.baseline, a.hbmk2, a.output))
out.mkdir()
root = Path(__file__).resolve().parent
rows = []
modes = [('elf', []), ('as-ld', ['--external-as'])]


def run(w, label, *cmd):
    r = subprocess.run(cmd, cwd=w, capture_output=True, timeout=20, env=dict(os.environ, LC_ALL='C'))
    for typ, val in [('rc', str(r.returncode).encode()), ('stdout', r.stdout), ('stderr', r.stderr)]:
        (w / (label + '.' + typ)).write_bytes(val)
    return r.returncode, r.stdout, r.stderr


def build(w, label, *cmd):
    r = run(w, label, *cmd)
    assert r[0] == 0, (label, r)


def digest(b):
    return hashlib.sha256(b).hexdigest()


def sequence(kind, operands, instrument):
    decl = 'LOCAL i, total:=0' + (', before' if instrument else '')
    begin, recover, end = {
        'bare': ('BEGIN SEQUENCE', 'RECOVER USING caught', 'END SEQUENCE'),
        'nested': ('BEGIN SEQUENCE', 'RECOVER USING caught', 'END SEQUENCE'),
        'with': ('BEGIN SEQUENCE WITH {|searchError| Break(searchError)}', 'RECOVER USING caught', 'END SEQUENCE'),
        'try': ('TRY', 'CATCH caught', 'END'),
    }[kind]
    inner = ('    BEGIN SEQUENCE\n', '    RECOVER USING innerCaught\n'
             '       BREAK innerCaught\n    END SEQUENCE\n    ? "BAD nested continuation"\n'
             ) if kind == 'nested' else ('', '')
    return ('FUNCTION RunAtBreakCase()\n ' + decl + '\n total:=AtBreakWork()\n'
            + (' before:=hb_memcheck()\n' if instrument else '')
            + ' FOR i:=1 TO 100\n   total+=AtBreakWork()\n NEXT\n ? total'
            + (',hb_memcheck()-before' if instrument else '')
            + '\n RETURN NIL\nFUNCTION AtBreakWork()\n LOCAL i, caught, count:=0'
            + (', innerCaught' if kind == 'nested' else '') + '\n'
            + ' FOR i:=1 TO 10\n   ' + begin + '\n' + inner[0]
            + '     ? hb_At(' + operands + ')\n' + inner[1] + '   ' + recover + '\n'
            + '     IF caught == "at-break-control"\n       count+=1\n'
            + '     ELSE\n       ? "BAD exception payload"\n     ENDIF\n   '
            + end + '\n NEXT\n RETURN count\n'
            + 'FUNCTION StopAtBound()\n BREAK "at-break-control"\n RETURN 1\n'
            + 'FUNCTION StopAtText()\n BREAK "at-break-control"\n RETURN "unused"\n')


cases = [('bare-end', 'bare', 'Replicate("Y",2),Replicate("Y",6),1,StopAtBound()', 2000, True),
         ('bare-text', 'bare', 'Replicate("Y",2),StopAtText()', 1000, True),
         ('nested-end', 'nested', 'Replicate("Y",2),Replicate("Y",6),1,StopAtBound()', 2000, True),
         ('with-end', 'with', 'Replicate("Y",2),Replicate("Y",6),1,StopAtBound()', 0, True),
         ('try-end', 'try', 'Replicate("Y",2),Replicate("Y",6),1,StopAtBound()', 0, False)]
for name, kind, operands, prior, use_oracle in cases:
    w = out / name
    w.mkdir()
    for instrument in (False, True):
        if not instrument and not use_oracle:
            continue
        src = w / ('instrumented.prg' if instrument else 'observable.prg')
        src.write_text(sequence(kind, operands, instrument))
        if not instrument:
            ow = w / 'oracle'
            ow.mkdir()
            build(ow, 'build', oracle, '-q0', '-gtstd', src, '-op')
            ref = run(ow, 'run', './p')
            assert ref == (0, b'\n      1010', b'')
        for mode, flags in modes:
            d = w / (src.stem + '-' + mode)
            d.mkdir()
            if instrument:
                flags = flags + ['--instrument']
            for tag, compiler in [('base', old), ('next', cc)]:
                build(d, tag + '-build', compiler, src, tag, '--target=linux', *flags)
                actual = run(d, tag + '-run', './' + tag)
                if instrument:
                    expected = (0, ('\n      1010%11d' % (prior if tag == 'base' else 0)).encode(), b'')
                else:
                    expected = ref
                assert actual == expected, (name, mode, tag, actual, expected)
            rows.append(dict(case=name, mode=mode, instrument=instrument, sha=digest(src.read_bytes()), previous_delta=prior if instrument else None))
    print(name, 'exact control', flush=True)

for mode, flags in modes:
    d = out / ('fatal-' + mode)
    d.mkdir()
    for tag, compiler in [('base', old), ('next', cc)]:
        build(d, tag + '-build', compiler, root / 'fatal.prg', tag, '--target=linux', *flags)
    before = run(d, 'base-run', './base')
    after = run(d, 'next-run', './next')
    assert before == after and before[0] == 1 and not before[2]
    assert before[1].startswith(b'Bound error: array access\nCallstack:\n') and b'UNEXPECTED' not in before[1]
    rows.append(dict(case='fatal', mode=mode, stdout=digest(after[1])))
print('ordinary runtime fault still fatal; no RECOVER', flush=True)

# Replay the pre-existing search cases as a three-way execution check. Their
# historical driver requires a much older baseline that did not have hb_At.
controls = json.loads((root.parent / 'hb-at' / 'cases.json').read_text())
for name, source in controls.items():
    w = out / ('existing-' + name)
    w.mkdir()
    src = w / 'source.prg'
    src.write_text(source)
    build(w, 'oracle-build', oracle, '-q0', '-gtstd', src, '-oporacle')
    ref = run(w, 'oracle-run', './poracle')
    assert ref[0] == 0 and not ref[2]
    for mode, flags in modes:
        for tag, compiler in [('base', old), ('next', cc)]:
            label = mode + '-' + tag
            build(w, label + '-build', compiler, src, label, '--target=linux', *flags)
            assert run(w, label + '-run', './' + label) == ref, (name, mode, tag)
        rows.append(dict(case='existing-' + name, mode=mode, sha=digest(src.read_bytes())))
print(len(controls), 'existing search fixtures exact in both ELF', flush=True)

w = out / 'reverse-identity'
w.mkdir()
src = w / 'reverse.prg'
src.write_text('PROCEDURE ReverseIdentity()\n ? hb_RAt("A","ABA",NIL,NIL)\n RETURN\n')
for tag, compiler in [('base', old), ('next', cc)]:
    build(w, tag, compiler, src, tag + '.s', '--target=linux')
assert (w / 'base.s').read_bytes() == (w / 'next.s').read_bytes()
rows.append(dict(case='hb_RAt assembly identity', sha=digest((w / 'next.s').read_bytes())))
(out / 'results.json').write_text(json.dumps(dict(compiler=digest(cc.read_bytes()), baseline=digest(old.read_bytes()), rows=rows), indent=2))
print('PASS', len(rows), 'rows')
