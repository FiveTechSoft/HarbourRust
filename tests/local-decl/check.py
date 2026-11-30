#!/usr/bin/env python3
"""LOCAL/STATIC declarations after an executable statement or inside a nested block (M-B).

Usage: check.py --compiler ./hbc --hbmk2 /path/to/hbmk2
*_false_accept : Harbour refuses with E0004 (LOCAL/STATIC after an executable statement, LOCAL inside IF or a loop body);
  hbc compiles and runs it. Declared false accept (no rule): expected/*.hbc-output.txt pins hbc's output.
ld06, ld07 : declarations Harbour accepts (FIELD between locals, all declarations first); hbc output equals Harbour's.
The Harbour captures in expected/ are compared with a fresh oracle run.
"""
import argparse, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
MSG = "declaration follows executable statement"

def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True, timeout=60)

def oracle(hbmk2, prg, out):
    r = run([hbmk2, "-quiet", "-gtstd", "-w0", "-o" + out, prg])
    if not os.path.exists(out):
        return None, r.stdout + r.stderr
    p = subprocess.run([out], capture_output=True, text=True, timeout=5, stdin=subprocess.DEVNULL)
    return p.stdout, ""

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--compiler", required=True)
    ap.add_argument("--hbmk2", required=True)
    a = ap.parse_args()
    tmp = tempfile.mkdtemp(prefix="local-decl-")
    fails = 0
    names = sorted(f[:-4] for f in os.listdir(os.path.join(HERE, "programs")) if f.endswith(".prg"))
    for n in names:
        prg = os.path.join(HERE, "programs", n + ".prg")
        cap = open(os.path.join(HERE, "expected", n + ".harbour-capture.txt")).read()
        h = run([a.compiler, prg, os.path.join(tmp, n + ".hbc")])
        fresh, err = oracle(a.hbmk2, prg, os.path.join(tmp, n + ".hb"))
        if n.endswith("_false_accept"):
            want = open(os.path.join(HERE, "expected", n + ".hbc-output.txt")).read()
            ok = h.returncode == 0
            got = ""
            if ok:
                got = subprocess.run([os.path.join(tmp, n + ".hbc")], capture_output=True, text=True, timeout=5, stdin=subprocess.DEVNULL).stdout
            ok = ok and got == want and fresh is None and "E0004" in err and "E0004" in cap
            print(("PASS " if ok else "FAIL ") + n + " (declared false accept: Harbour E0004, hbc compiles and runs)")
        elif n[:4] in ("ld06", "ld07"):
            ok = h.returncode == 0
            got = ""
            if ok:
                got = subprocess.run([os.path.join(tmp, n + ".hbc")], capture_output=True, text=True, timeout=5, stdin=subprocess.DEVNULL).stdout
            ok = ok and got == cap and fresh == cap
            print(("PASS " if ok else "FAIL ") + n + " (equal to Harbour)")
        else:
            ok = h.returncode != 0 and MSG in (h.stdout + h.stderr) and fresh is None and "E0004" in err and "E0004" in cap
            print(("PASS " if ok else "FAIL ") + n + " (Harbour E0004, hbc named rejection)")
        fails += 0 if ok else 1
    print("local-decl: %d/%d pass" % (len(names) - fails, len(names)))
    return 1 if fails else 0

sys.exit(main())
