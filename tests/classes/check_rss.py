#!/usr/bin/env python3
"""Memory regression gate (Linux only). p123: object-DATA chain reads/writes, owners built
and discarded (R3 build: 25 MB). p127: DATA reads through fresh call-result receivers
(`Mk():n`, `a:Mk2():n`; public main: 47 MB). Each must print the oracle output and
stay below LIMIT_KB peak RSS (compiler child included; flat is about 11.7 MB)."""
import argparse, resource, subprocess, sys, tempfile
from pathlib import Path
LIMIT_KB = 16000
ap = argparse.ArgumentParser(); ap.add_argument("--compiler", required=True)
a = ap.parse_args()
cases = [("p123_object_data_owner_discard_chain_ops_200000", "11800000"),
         ("p127_fresh_receiver_data_read_no_leak_300000", "5400000          7     300000 ab"),
         ("p148_init_new_loop_no_leak_300000", "2100000")]
bad = 0
for name, want in cases:
    src = Path(__file__).parent / "programs" / (name + ".prg")
    with tempfile.TemporaryDirectory() as d:
        exe = Path(d) / name
        c = subprocess.run([a.compiler, str(src), str(exe)], capture_output=True)
        if c.returncode: print("compile failed", c.stderr.decode()); sys.exit(1)
        r = subprocess.run([str(exe)], capture_output=True, timeout=120)
        kb = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
        out = r.stdout.decode().strip()
        ok = out == want and kb < LIMIT_KB
        bad += 0 if ok else 1
        print("rss gate %s: output %s, peak RSS %d KB (limit %d): %s" % (name[:4], out, kb, LIMIT_KB, "PASS" if ok else "FAIL"))
sys.exit(1 if bad else 0)
