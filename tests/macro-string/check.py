#!/usr/bin/env python3
"""Macro text inside string literals: differential (ms01) and named rejections (ms02-ms04).

Usage: check.py --compiler ./hbc --hbmk2 /path/to/hbmk2
ms01, ms11 : compile; output equals Harbour's (text that Harbour leaves literal).
ms02, ms03, ms05-ms10, ms16 : Harbour output differs from hbc's literal text or the text stays literal; hbc rejects by name. Declared limits
              (ms03 and ms16 are false rejects: Harbour leaves the text literal).
ms04, ms12-ms15 : a LOCAL, FIELD, block parameter, FOR EACH variable or parameter of the same name: Harbour E0042; hbc rejects by name.
ms17  : PARAMETERS: Harbour substitutes; hbc rejects PARAMETERS in this position for another reason.
ms18  : block parameter without any PRIVATE: Harbour E0042; hbc rejects the block body shape first (other named cause).
ms19  : file-level STATIC of the same name: Harbour E0042; hbc rejects by name (was accepted before MAc).
ms20  : TRY/CATCH e is an hbc extension (Harbour core: syntax error E0020); the catch variable is a bound name here.
The Harbour captures in expected/ are compared with a fresh oracle run for ms01-ms03.
"""
import argparse, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
MSG = "string literal with macro text"
DIFF = ("ms01", "ms11")
E0042 = ("ms04", "ms12", "ms13", "ms14", "ms15", "ms19")
OTHER = {"ms17": "statement not in the subset", "ms18": "codeblock bodies"}
HBONLY = ("ms20",)

def run(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, timeout=60, **kw)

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
    tmp = tempfile.mkdtemp(prefix="macro-string-")
    fails = 0
    names = sorted(f[:-4] for f in os.listdir(os.path.join(HERE, "programs")) if f.endswith(".prg"))
    for n in names:
        prg = os.path.join(HERE, "programs", n + ".prg")
        cap = open(os.path.join(HERE, "expected", n + ".harbour-capture.txt")).read()
        h = run([a.compiler, prg, os.path.join(tmp, n + ".hbc")])
        both = h.stdout + h.stderr
        k = n[:4]
        if k in DIFF:
            ok = h.returncode == 0
            got = ""
            if ok:
                got = subprocess.run([os.path.join(tmp, n + ".hbc")], capture_output=True, text=True, timeout=5, stdin=subprocess.DEVNULL).stdout
            fresh, _ = oracle(a.hbmk2, prg, os.path.join(tmp, n + ".hb"))
            ok = ok and got == cap and fresh == cap
            print(("PASS " if ok else "FAIL ") + n + " (equal to Harbour)")
        elif k in E0042:
            fresh, err = oracle(a.hbmk2, prg, os.path.join(tmp, n + ".hb"))
            ok = h.returncode != 0 and MSG in both and fresh is None and "E0042" in err and "E0042" in cap
            print(("PASS " if ok else "FAIL ") + n + " (Harbour E0042, hbc named rejection)")
        elif k in OTHER:
            fresh, _ = oracle(a.hbmk2, prg, os.path.join(tmp, n + ".hb"))
            ok = h.returncode != 0 and OTHER[k] in both and (fresh == cap or (fresh is None and "E0042" in cap))
            print(("PASS " if ok else "FAIL ") + n + " (hbc rejects for another named cause)")
        elif k in HBONLY:
            fresh, err = oracle(a.hbmk2, prg, os.path.join(tmp, n + ".hb"))
            ok = h.returncode != 0 and MSG in both and fresh is None and "E0020" in err and "E0020" in cap
            print(("PASS " if ok else "FAIL ") + n + " (hbc extension syntax, Harbour syntax error; hbc rejects by name)")
        else:
            fresh, _ = oracle(a.hbmk2, prg, os.path.join(tmp, n + ".hb"))
            ok = h.returncode != 0 and MSG in both and fresh == cap
            print(("PASS " if ok else "FAIL ") + n + " (named rejection)")
        fails += 0 if ok else 1
    print("macro-string: %d/%d pass" % (len(names) - fails, len(names)))
    return 1 if fails else 0

sys.exit(main())
