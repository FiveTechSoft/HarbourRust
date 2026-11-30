#!/usr/bin/env python3
"""Ours-only DBF checks (D6a2): work-area cap and name errors that the oracle does not have
(the oracle allows 300+ areas), plus a user function named like a core function.
ours-only/<n>.prg is built with hbc, run on fresh synthetic fixtures, and its stdout+stderr+exit code is
compared with ours-only/<n>.expected. --record rewrites the expected files. No oracle needed."""
import argparse, os, shutil, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); d0 = os.path.join(here, 'ours-only')
ap = argparse.ArgumentParser(); ap.add_argument('--compiler', required=True); ap.add_argument('--record', action='store_true'); a = ap.parse_args()
hbc = os.path.abspath(a.compiler); fail = 0
with tempfile.TemporaryDirectory() as t:
    subprocess.run([sys.executable, os.path.join(here, 'mkfix.py'), os.path.join(t, 'fx')], check=True, capture_output=True)
    for n in sorted(f[:-4] for f in os.listdir(d0) if f.endswith('.prg')):
        d = os.path.join(t, n); shutil.copytree(os.path.join(t, 'fx'), d); shutil.copy(os.path.join(d0, n + '.prg'), d)
        r = subprocess.run([hbc, n + '.prg', n + '.s', '--target=linux'], cwd=d, capture_output=True)
        if r.returncode: out = b'COMPILE-FAIL ' + r.stderr
        else:
            subprocess.run(['as', n + '.s', '-o', n + '.o'], cwd=d, check=True); subprocess.run(['ld', n + '.o', '-o', n + '.bin'], cwd=d, check=True)
            p = subprocess.run(['./' + n + '.bin'], cwd=d, capture_output=True, stdin=subprocess.DEVNULL, timeout=20)
            out = p.stdout + b'--stderr--\n' + p.stderr + b'--rc ' + str(p.returncode).encode() + b'\n'
        e = os.path.join(d0, n + '.expected')
        if a.record: open(e, 'wb').write(out); print('RECORDED', n)
        else:
            ok = os.path.exists(e) and open(e, 'rb').read() == out; print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
