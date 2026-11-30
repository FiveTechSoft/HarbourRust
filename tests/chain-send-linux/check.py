import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    for n in ('chain_order', 'chain_ctrl', 'chain_self', 'chain_leak'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15)
        exp = open(os.path.join(here, n + '.expected'), 'rb').read()
        ok = o.stdout == exp and o.returncode == 0 and o.stderr == b''
        if n == 'chain_leak':
            # call-result receiver is an owned temporary: 6M temporaries must be released
            # (before the fix this run reached ~517 MB; bound is 64 MB)
            import resource
            q = subprocess.run([sys.executable, '-c', 'import subprocess,sys,resource;subprocess.run([sys.argv[1]],capture_output=True);print(resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss)', exe], capture_output=True)
            rss = int(q.stdout.strip() or 10**9); ok = ok and rss < 65536
            print('maxrss_kb', rss)
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    negs = (
        ('chain_rej_nodata', 'class `in1` has no DATA `n`'),
        ('chain_rej_dynrecv', '`:x :=` on a non-object value (an integer)'),
        ('chain_rej_scalar', '`:x :=` on a Dyn value (its class is not known at compile time)'),
        ('chain_rej_method', 'class `in1` has no DATA `mk`'),
        ('chain_rej_selfchain', 'trailing tokens after expression'),
        ('chain_rej_userfn', 'identifier-led line is not an assignment'),
        ('chain_rej_block', 'expected `,` or `}` in the codeblock body'),
        ('chain_rej_index', 'trailing tokens after expression'),
    )
    for n, msg in negs:
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), os.path.join(t, 'neg_' + n), '-I', os.path.join(root, 'tests')], capture_output=True)
        ok = r.returncode == 1 and msg.encode() in r.stderr
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
