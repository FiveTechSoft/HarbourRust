#!/usr/bin/env python3
"""Runs gen.py's programs through hbc and compares with oracle.tsv (raw Harbour results,
captured once with the real hbmk2; no Harbour is needed to re-run this).
Pass: hbc output equals the recorded Harbour output, or hbc rejects by name when Harbour
fails to compile (COMPILE-ERROR) or when the behavior is a declared limit (i_init, m_init: Harbour
calls Init from :New(), hbc must reject, never compile it silently).
Usage: check.py --compiler ./hbc"""
import argparse, subprocess, sys, tempfile
from pathlib import Path
ap = argparse.ArgumentParser(); ap.add_argument("--compiler", required=True); a = ap.parse_args()
here = Path(__file__).parent
exp = dict(l.rstrip("\n").split("\t", 1) for l in (here / "oracle.tsv").read_text().splitlines())
REJECT_OK = {"i_init", "m_init"}
bad = []; eq = rej = 0
with tempfile.TemporaryDirectory() as d:
    d = Path(d)
    subprocess.run([sys.executable, str(here / "gen.py"), str(d / "src")], check=True)
    for name, want in sorted(exp.items()):
        exe = d / (name + ".exe")
        c = subprocess.run([a.compiler, str(d / "src" / (name + ".prg")), str(exe)], capture_output=True)
        err = c.stderr.decode().strip().splitlines()
        if c.returncode != 0:
            named = bool(err) and err[0].startswith("error: line ") and "panick" not in c.stderr.decode()
            if named and (want == "COMPILE-ERROR" or name in REJECT_OK): rej += 1
            else: bad.append((name, "unexpected rejection: " + (err[0] if err else "?")))
            continue
        if want == "COMPILE-ERROR" or name in REJECT_OK:
            bad.append((name, "hbc compiled, Harbour %s" % want)); continue
        got = subprocess.run([str(exe)], capture_output=True, timeout=20).stdout.decode()
        got = "|".join(t for t in got.replace("\n", " ").split() if t) if False else "|".join(got.split())
        if got == want: eq += 1
        else: bad.append((name, "output %r != Harbour %r" % (got, want)))
for n, m in bad: print("FAIL", n, m)
print("keyword members: %d equal to Harbour, %d named rejections, %d failures" % (eq, rej, len(bad)))
sys.exit(1 if bad else 0)
