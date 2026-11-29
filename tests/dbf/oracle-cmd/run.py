#!/usr/bin/env python3
"""Command-form DBF oracle harness (D0). Builds synthetic fixtures with mkfix.py, runs each
probes/*.prg through the pinned Harbour oracle (hbmk2 -gtstd, binary only) and compares with
probes/<name>.expected. --record rewrites the expected files from the oracle (explicit).
--compiler also builds each probe with hbc and reports MATCH / DIFF / REJECT (named rejection).
No compiler change, no network. Fixtures are invented data."""
import argparse, os, subprocess, sys, tempfile, shutil
here = os.path.dirname(os.path.abspath(__file__))
ap = argparse.ArgumentParser()
ap.add_argument('--hbmk2', required=True)
ap.add_argument('--compiler')
ap.add_argument('--record', action='store_true')
ap.add_argument('--only')
a = ap.parse_args()
fail = 0
with tempfile.TemporaryDirectory() as t:
    subprocess.run([sys.executable, os.path.join(here, 'mkfix.py'), os.path.join(t, 'fx')], check=True)
    probes = sorted(f[:-4] for f in os.listdir(os.path.join(here, 'probes')) if f.endswith('.prg'))
    for n in probes:
        if a.only and n != a.only: continue
        d = os.path.join(t, n); shutil.copytree(os.path.join(t, 'fx'), d)
        shutil.copy(os.path.join(here, 'probes', n + '.prg'), d)
        b = subprocess.run([a.hbmk2, '-gtstd', n + '.prg', '-o' + n], cwd=d, capture_output=True)
        if b.returncode: print('FAIL oracle-build', n, b.stdout[-200:]); fail = 1; continue
        o = subprocess.run(['./' + n], cwd=d, input=b'q', capture_output=True, timeout=20)
        exp = os.path.join(here, 'probes', n + '.expected')
        if a.record:
            open(exp, 'wb').write(o.stdout); print('RECORDED', n, len(o.stdout));
        else:
            ok = os.path.exists(exp) and open(exp, 'rb').read() == o.stdout
            print('PASS' if ok else 'FAIL', 'oracle-stable', n); fail |= (not ok)
        if a.compiler:
            c = os.path.abspath(a.compiler)
            r = subprocess.run([c, os.path.join(d, n + '.prg'), os.path.join(d, n + '.s'), '--target=linux'], cwd=d, capture_output=True)
            if r.returncode:
                print('  ours REJECT', n, (r.stderr.decode(errors='replace').splitlines() or [''])[0][:150]); continue
            for cmd in (['as', n + '.s', '-o', n + '.o'], ['ld', n + '.o', '-o', n + '.ours']):
                if subprocess.run(cmd, cwd=d, capture_output=True).returncode: print('  ours TOOLCHAIN-FAIL', n); break
            else:
                q = subprocess.run(['./' + n + '.ours'], cwd=d, input=b'q', capture_output=True, timeout=20)
                print('  ours', 'MATCH' if q.stdout == o.stdout else 'DIFF', n)
sys.exit(fail)
