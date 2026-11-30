#!/usr/bin/env python3
"""D8: every DBF probe built with the DIRECT ELF assembler (no .s, no as/ld) must give the same stdout as
the .s + as + ld build of the same compiler. Also lists probes that do not compile direct. Own fixtures, no oracle needed
(probes/*.expected are the oracle recordings; the .s build is compared to them by run.py)."""
import argparse, os, shutil, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__))
ap = argparse.ArgumentParser(); ap.add_argument('--compiler', required=True); a = ap.parse_args()
hbc = os.path.abspath(a.compiler); fail = 0; same = 0; rej = 0
with tempfile.TemporaryDirectory() as t:
    subprocess.run([sys.executable, os.path.join(here, 'mkfix.py'), os.path.join(t, 'fx')], check=True, capture_output=True)
    for src in ('probes', 'ours-only'):
        for n in sorted(f[:-4] for f in os.listdir(os.path.join(here, src)) if f.endswith('.prg')):
            outs = []
            for mode in ('s', 'elf'):
                d = os.path.join(t, src + n + mode); shutil.copytree(os.path.join(t, 'fx'), d); shutil.copy(os.path.join(here, src, n + '.prg'), d)
                if mode == 's':
                    r = subprocess.run([hbc, n + '.prg', n + '.s', '--target=linux'], cwd=d, capture_output=True)
                    if r.returncode: outs.append(None); continue
                    subprocess.run(['as', n + '.s', '-o', n + '.o'], cwd=d, check=True); subprocess.run(['ld', n + '.o', '-o', n + '.bin'], cwd=d, check=True)
                else:
                    r = subprocess.run([hbc, n + '.prg', n + '.bin', '--target=linux'], cwd=d, capture_output=True)
                    if r.returncode: outs.append(('REJ', r.stderr)); continue
                p = subprocess.run(['./' + n + '.bin'], cwd=d, capture_output=True, stdin=subprocess.DEVNULL, timeout=20)
                outs.append((p.stdout, p.stderr, p.returncode, sorted((f, open(os.path.join(d, f), 'rb').read()) for f in os.listdir(d) if f.endswith('.dbf'))))
            if outs[0] is None: rej += 1; continue
            if outs[0] == outs[1]: same += 1
            else: print('DIFF', src, n, (outs[1] or '')[:1] if outs[1] and outs[1][0] == 'REJ' else ''); fail = 1
print('direct-ELF vs as/ld: same', same, 'named-rejected-by-both', rej, 'DIFF' if fail else 'OK')
sys.exit(fail)
