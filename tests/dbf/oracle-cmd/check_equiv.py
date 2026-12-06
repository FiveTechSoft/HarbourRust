#!/usr/bin/env python3
"""D1 equivalence gate: the USE command forms in equiv/cmd/use.prg must emit the same assembly as the
literal dbUseArea/dbCloseArea calls in equiv/fn/use.prg (same file name and layout), on every target."""
import os, subprocess, sys, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__)); fail = 0
for t, sub in [(t, sub) for sub in ('equiv', 'equiv2') for t in ('linux', 'windows', 'macho', 'macho-arm64')]:
    out = {}
    for d in ('cmd', 'fn'):
        with tempfile.TemporaryDirectory() as tmp:
            r = subprocess.run([hbc, 'use.prg' if sub == 'equiv' else 'f.prg', os.path.join(tmp, 'o.s'), '--target=' + t], cwd=os.path.join(here, sub, d), capture_output=True)
            out[d] = (r.returncode, open(os.path.join(tmp, 'o.s'), 'rb').read() if r.returncode == 0 else r.stderr)
    ok = out['cmd'][0] == 0 and out['cmd'] == out['fn']
    print('PASS' if ok else 'FAIL', sub + '-equivalence', t); fail |= (not ok)
NEG = (
    ('USE people VIA "DBFCDX"', 'USE VIA is outside this increment'),
    ('USE people SHARED EXCLUSIVE', 'USE cannot combine SHARED and EXCLUSIVE'),
    ('USE people ALIAS a ALIAS b', 'USE ALIAS expects one alias name'),
    ('USE people ALIAS', 'USE ALIAS expects one alias name'),
    ('USE people FOO', 'USE: unknown clause `foo`'),
    ('USE "9x"', 'USE cannot derive an alias from this file name'),
    ('USE people SHARED', 'dbUseArea shared=.T. requires readonly=.T.'),
    ('USE people INDEX a, b', 'USE INDEX takes one index file name'),
    ('USE people INDEX a INDEX b', 'USE INDEX takes one index file name'),
    ('SET INDEX TO a, b', 'SET INDEX TO takes at most one index file name'),
    ('SEEK "a" LAST', 'SEEK ... LAST is outside this increment'),
)
NEG += (
    ('LOCAL qty\n   FIELD qty', 'FIELD `qty` conflicts with a parameter, LOCAL/STATIC, MEMVAR or PRIVATE'),
    ('FIELD qty\n   FIELD QTY', 'duplicate FIELD declaration'),
    ('? 1\n   FIELD qty', 'FIELD declaration follows executable statement'),
    ('FIELD qty IN a, b IN c', 'FIELD ... IN expects one alias name'),
)
for src, msg in NEG:
    with tempfile.TemporaryDirectory() as tmp:
        open(os.path.join(tmp, 'n.prg'), 'w').write('FUNCTION Main()\n   ' + src + '\nRETURN NIL\n')
        r = subprocess.run([hbc, 'n.prg', os.path.join(tmp, 'o.s'), '--target=linux'], cwd=tmp, capture_output=True)
        ok = r.returncode != 0 and msg.encode() in r.stderr
        print('PASS' if ok else 'FAIL', 'use-negative', src, '' if ok else r.stderr[:160]); fail |= (not ok)
sys.exit(fail)
