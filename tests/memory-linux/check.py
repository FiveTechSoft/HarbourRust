import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    for n in ('memory_table', 'memory_edge', 'memory_user', 'memory_method', 'memory_both'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15)
        exp = open(os.path.join(here, n + '.expected'), 'rb').read()
        ok = o.stdout == exp and o.returncode == 0 and o.stderr == b''
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    negs = (
        ('memory_rej_args', 'takes 5 argument(s), got 6'),
        ('memory_rej_array', 'the element type of the argument is unknown until its first `AAdd`'),
    )
    for n, msg in negs:
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), os.path.join(t, 'neg_' + n), '-I', os.path.join(root, 'tests')], capture_output=True)
        ok = r.returncode == 1 and msg.encode() in r.stderr
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
