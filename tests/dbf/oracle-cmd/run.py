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
    # ordsrc_n.ntx: an order on NAME built by the oracle from the synthetic ordsrc.dbf (derived data, never stored in the repo)
    shutil.copy(os.path.join(here, 'fixture_index.prg'), os.path.join(t, 'fx'))
    if subprocess.run([a.hbmk2, '-gtstd', 'fixture_index.prg', '-ofixture_index'], cwd=os.path.join(t, 'fx'), capture_output=True).returncode or subprocess.run(['./fixture_index'], cwd=os.path.join(t, 'fx'), capture_output=True).returncode:
        print('FAIL fixture-index'); sys.exit(1)
    for junk in ('fixture_index', 'fixture_index.prg'): os.remove(os.path.join(t, 'fx', junk))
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
            for fn in os.listdir(os.path.join(t, 'fx')): shutil.copy(os.path.join(t, 'fx', fn), os.path.join(d, fn))  # fresh fixtures: the oracle run may have written them
            r = subprocess.run([c, os.path.join(d, n + '.prg'), os.path.join(d, n + '.s'), '--target=linux'], cwd=d, capture_output=True)
            if r.returncode:
                print('  ours REJECT', n, (r.stderr.decode(errors='replace').splitlines() or [''])[0][:150]); continue
            for cmd in (['as', n + '.s', '-o', n + '.o'], ['ld', n + '.o', '-o', n + '.ours']):
                if subprocess.run(cmd, cwd=d, capture_output=True).returncode: print('  ours TOOLCHAIN-FAIL', n); break
            else:
                q = subprocess.run(['./' + n + '.ours'], cwd=d, input=b'q', capture_output=True, timeout=20)
                print('  ours', 'MATCH' if q.stdout == o.stdout else 'DIFF', n)
    # negative/: programs the oracle refuses at compile time. <name>.code holds the Harbour error code.
    negdir = os.path.join(here, 'negative')
    for f in sorted(os.listdir(negdir)) if os.path.isdir(negdir) else []:
        if not f.endswith('.prg'): continue
        n = f[:-4]
        if a.only and n != a.only: continue
        code = open(os.path.join(negdir, n + '.code')).read().strip()
        d = os.path.join(t, 'neg_' + n); os.makedirs(d); shutil.copy(os.path.join(negdir, f), d)
        b = subprocess.run([a.hbmk2, '-gtstd', f, '-o' + n], cwd=d, capture_output=True)
        text = (b.stdout + b.stderr).decode(errors='replace')
        needle = 'undefined reference' if code == 'LINK' else 'Error ' + code
        ok = b.returncode != 0 and needle in text
        print('PASS' if ok else 'FAIL', 'oracle-rejects', n, code); fail |= (not ok)
        if a.compiler:
            r = subprocess.run([os.path.abspath(a.compiler), f, os.path.join(d, n + '.s'), '--target=linux'], cwd=d, capture_output=True)
            ok2 = r.returncode != 0
            print('  ours', 'REJECTS' if ok2 else 'ACCEPTS', n, (r.stderr.decode(errors='replace').splitlines() or [''])[0][:130]); fail |= (not ok2)
sys.exit(fail)
