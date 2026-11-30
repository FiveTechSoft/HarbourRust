#!/usr/bin/env python3
"""Memory regression: the object-DATA chain read/write loop must not grow.
Compiles tests/classes/programs/p123 (200000 owners built, used through
`::peer:n op= e`, `Self:peer:n -= e`, `b:peer:n` reads, then discarded) and
checks that peak RSS stays below LIMIT_KB. A leaked reference per read made it
25 MB; the flat figure is about 9.5 MB. Linux only."""
import argparse, resource, subprocess, sys, tempfile
from pathlib import Path
LIMIT_KB = 16000
ap = argparse.ArgumentParser(); ap.add_argument("--compiler", required=True)
a = ap.parse_args()
src = Path(__file__).parent / "programs" / "p123_object_data_owner_discard_chain_ops_200000.prg"
with tempfile.TemporaryDirectory() as d:
    exe = Path(d) / "p123"
    c = subprocess.run([a.compiler, str(src), str(exe)], capture_output=True)
    if c.returncode: print("compile failed", c.stderr.decode()); sys.exit(1)
    r = subprocess.run([str(exe)], capture_output=True, timeout=120)
    kb = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
    out = r.stdout.decode().strip()
    ok = out == "11800000" and kb < LIMIT_KB
    print("rss gate: output %s, peak RSS %d KB (limit %d): %s" % (out, kb, LIMIT_KB, "PASS" if ok else "FAIL"))
    sys.exit(0 if ok else 1)
