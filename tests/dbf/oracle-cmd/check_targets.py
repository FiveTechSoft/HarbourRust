#!/usr/bin/env python3
"""D6b2: DBF programs on the Mach-O targets (D6a2/D6b new forms). usage: check_targets.py --compiler ./hbc [--base <older hbc>] [--record]
Every probes/d*.prg is compiled with --target=macho and --target=macho-arm64; the first stderr line (instruction index normalised; or COMPILED) is compared with
targets.expected. With --base, the d1..d5 probes (forms the base already parses) must give the SAME first line with both
compilers: the new work changes nothing on those targets. The d6 probes (new forms) must be rejected (never silently compiled)."""
import argparse, os, re, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); pd = os.path.join(here, 'probes')
ap = argparse.ArgumentParser(); ap.add_argument('--compiler', required=True); ap.add_argument('--base'); ap.add_argument('--record', action='store_true'); a = ap.parse_args()
def first(c, p, t):
    r = subprocess.run([os.path.abspath(c), os.path.join(pd, p), '/tmp/_hbc_target_out', '--target=' + t], capture_output=True)
    l = re.sub(r'item \d+', 'item N', (r.stderr.decode(errors='replace').splitlines() or [''])[0])
    return ('REJECT ' + l[:140]) if r.returncode else 'COMPILED'
rows = []; fail = 0
for p in sorted(f for f in os.listdir(pd) if f.endswith('.prg') and f[:2] in ('d1', 'd2', 'd3', 'd4', 'd5', 'd6', 'd7')):
    for t in ('macho', 'macho-arm64'):
        r = first(a.compiler, p, t); rows.append('%s %s %s' % (p, t, r))
        if p[:2] in ('d6', 'd7') and r == 'COMPILED': print('FAIL new form compiled on', t, p); fail = 1
        if a.base and p[:2] not in ('d6', 'd7') and 'DBF programs are not supported' not in r:  # D8 (Intel) and pkgMac1 (ARM64): the DBF rejection text changed on purpose (named, was an assembler gap)
            b = first(a.base, p, t)
            if b != r: print('FAIL differs from base', p, t, b, '|', r); fail = 1
exp = os.path.join(here, 'targets.expected'); out = '\n'.join(rows) + '\n'
if a.record: open(exp, 'w').write(out); print('RECORDED', len(rows))
else:
    ok = os.path.exists(exp) and open(exp).read() == out; print('PASS' if ok and not fail else 'FAIL', len(rows), 'rows'); fail |= (not ok)
sys.exit(fail)
