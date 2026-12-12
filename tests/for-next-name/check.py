#!/usr/bin/env python3
"""MIT gate for an ignored single identifier on a numeric FOR closer."""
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
cc, old, hb, core, out = map(Path.resolve, (a.compiler, a.baseline, a.hbmk2, a.core, a.output))
out.mkdir()
root = Path(__file__).resolve().parents[2]
rows = []
base = '''PROCEDURE ForClosingNameProbe()
 LOCAL outer, bEgin, total:=0
 FOR outer:=1 TO 2
   FOR bEgin:=3 TO 1 STEP -1
     IF bEgin==2
       LOOP
     ENDIF
     total+=outer*10+bEgin
   NEXT@INNER@
 NEXT@OUTER@
 ? total,outer,bEgin
 RETURN
'''
each = '''PROCEDURE FindEachClosingBoundary()
 LOCAL elm, values:={2,3,5}
 FOR EACH elm IN values
   ? elm
 NEXT elm
 RETURN
'''


def sha(b):
    return hashlib.sha256(b).hexdigest()


def run(w, tag, *cmd):
    r = subprocess.run(cmd, cwd=w, env=dict(os.environ, LC_ALL='C'), capture_output=True, timeout=15)
    for n, v in [('rc', str(r.returncode).encode()), ('stdout', r.stdout), ('stderr', r.stderr)]:
        (w / (tag + '.' + n)).write_bytes(v)
    return r.returncode, r.stdout, r.stderr


def suite(name, source, oracle_ok, candidate_ok, original_bare=False):
    w = out / name
    w.mkdir()
    src = w / ('named-' + name + '.prg')
    src.write_text(source)
    ob = run(w, 'oracle-build', hb, '-q0', '-gtstd', src, '-ooracle')
    assert (ob[0] == 0) == oracle_ok, (name, ob)
    if oracle_ok:
        ref = run(w, 'oracle-run', './oracle')
        assert ref[0] == 0 and not ref[2]
        if name == 'expressions':
            assert b'BAD' not in ref[1]
    for mode, flags in [('elf', []), ('as-ld', ['--external-as'])]:
        old_build = run(w, mode + '-baseline', old, src, mode + '-old', '--target=linux', *flags)
        actual = run(w, mode + '-build', cc, src, mode, '--target=linux', *flags)
        if original_bare:
            assert old_build[0] == 0 and run(w, mode + '-old-run', './' + mode + '-old') == ref
        else:
            assert old_build[0] == 1 and b'`next` takes no expression' in old_build[2]
        if candidate_ok:
            assert actual[0] == 0 and run(w, mode + '-run', './' + mode) == ref, (name, mode, actual)
            neutral_source = bare if name != 'each-named' else out / 'each-bare.prg'
            neutral = run(w, mode + '-bare-build', old, neutral_source, mode + '-bare', '--target=linux', *flags)
            assert neutral[0] == 0 and run(w, mode + '-bare-run', './' + mode + '-bare') == ref
        else:
            assert actual[0] == 1 and b'`next` takes no expression' in actual[2] and not (w / mode).exists()
        rows.append(dict(name=name, mode=mode, oracle=oracle_ok, admission=candidate_ok, sha=sha(src.read_bytes())))
    print(name, 'pass', flush=True)


bare = out / 'bare.prg'
bare.write_text(base.replace('@INNER@', '').replace('@OUTER@', ''))
for name, inner, outer, ok, accepted in [
        ('bare', '', '', True, True),
        ('matching', ' bEgin', ' outer', True, True),
        ('misleading', ' outer', ' notDeclared', True, True),
        ('keyword', ' FoR', ' _closing', True, True),
        ('list', ' outer,bEgin', '', False, False),
        ('expressions', ' SideEffect()', '', True, False),
        ('arithmetic', ' outer+1', '', True, False)]:
    source = base.replace('@INNER@', inner).replace('@OUTER@', outer)
    if name == 'expressions':
        source += 'FUNCTION SideEffect()\n ? "BAD ignored suffix ran"\n RETURN 9\n'
    suite(name, source, ok, accepted, original_bare=name == 'bare')
(out / 'each-bare.prg').write_text(each.replace('NEXT elm', 'NEXT'))
suite('each-named', each, True, True)

# No execution or new admission claim for the broad original.
w = out / 'keywords-compile-only'
w.mkdir()
src = core / 'tests' / 'keywords.prg'
inv = json.loads((root / 'corpus/harbour-694428e1-inventory.json').read_text())
assert sha(src.read_bytes()) == next(x['sha256'] for x in inv['files'] if x['path'] == 'tests/keywords.prg')
b = run(w, 'baseline', old, src, 'before.s', '--target=linux', '-I', core / 'include')
c = run(w, 'candidate', cc, src, 'after.s', '--target=linux', '-I', core / 'include')
assert b == c and c[0] == 1 and b'unterminated dotted word' in c[2]
rows.append(dict(name='keywords', mode='compile-only', sha=sha(src.read_bytes())))
(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc.read_bytes()), baseline=sha(old.read_bytes()),
                                                oracle=sha(hb.read_bytes()), rows=rows), indent=2))
print('PASS', len(rows), 'rows')
