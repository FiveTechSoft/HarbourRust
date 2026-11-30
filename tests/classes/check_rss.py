#!/usr/bin/env python3
"""Memory regression gate (Linux only). Every program is compiled, then run alone by a tiny
helper interpreter (python -I -S, floor about 4.3 MB) that reports the peak RSS of THAT
program only (wait4 rusage; the compiler and the other programs are not in the figure, which
the first version of this gate got wrong: it printed one shared 11.8 MB maximum for every case).
A program passes when its output equals the expected one and its peak RSS is below LIMIT_KB.
Control cases must EXCEED the limit: a gate that cannot fail proves nothing. The control is
p157 (Init stores Self in DATA: a reference cycle, which this compiler does not free, a declared
limit); `--compiler` of the public main build also fails p127 (47 MB), see the logs."""
import argparse, subprocess, sys, tempfile
from pathlib import Path
LIMIT_KB = 8000
HELPER = ("import os,sys\n"
          "pid=os.fork()\n"
          "if pid==0:\n"
          " os.dup2(os.open('/dev/null',os.O_RDONLY),0); os.dup2(os.open(sys.argv[2],os.O_WRONLY|os.O_CREAT|os.O_TRUNC),1); os.execv(sys.argv[1],[sys.argv[1]])\n"
          "_,st,ru=os.wait4(pid,0)\nprint(ru.ru_maxrss)\n")
ap = argparse.ArgumentParser(); ap.add_argument("--compiler", required=True)
ap.add_argument("--only", default="", help="run only cases whose name starts with this prefix (negative control: --only p127 with the public main build must FAIL)")
a = ap.parse_args()
cases = [("p123_object_data_owner_discard_chain_ops_200000", "11800000", False),
         ("p127_fresh_receiver_data_read_no_leak_300000", "5400000          7     300000 ab", False),
         ("p148_init_new_loop_no_leak_300000", "2100000", False),
         ("p154_init_inherited_new_loop_no_leak_300000", "600000", False),
         ("p155_init_string_arg_loop_no_leak_300000", "300000", False),
         ("p156_init_returns_self_loop_no_leak_300000", "300000", False),
         ("p158_method_object_param_loop_no_leak_300000", "1800000", False),
         ("p168_object_param_put_loop_no_leak_300000", "45000150000", False),
         ("p170_new_object_arg_loop_no_leak_300000", "600000", False),
         ("p157_init_stores_self_cycle_leak_declared_300000", "300000", True),
         ("p171_object_param_self_cycle_leak_declared_300000", "45000150000", True)]
bad = 0
for name, want, control in cases:
    if not name.startswith(a.only): continue
    src = Path(__file__).parent / "programs" / (name + ".prg")
    with tempfile.TemporaryDirectory() as d:
        exe = Path(d) / name; outf = Path(d) / "out.txt"
        c = subprocess.run([a.compiler, str(src), str(exe)], capture_output=True)
        if c.returncode: print("compile failed", c.stderr.decode()); sys.exit(1)
        r = subprocess.run([sys.executable, "-I", "-S", "-c", HELPER, str(exe), str(outf)], capture_output=True, timeout=120)
        kb = int(r.stdout.decode().strip()); out = outf.read_text().strip()
        if control: ok = out == want and kb >= LIMIT_KB
        else: ok = out == want and kb < LIMIT_KB
        bad += 0 if ok else 1
        print("rss gate %s: output %s, peak RSS %d KB (%s %d): %s" % (name[:4], out, kb, "control must be >=" if control else "limit", LIMIT_KB, "PASS" if ok else "FAIL"))
sys.exit(1 if bad else 0)
