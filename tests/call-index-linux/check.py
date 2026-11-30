import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    n = 'call_index_basic'
    exe = os.path.join(t, n)
    r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
    if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1
    else:
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=30)
        ok = o.stdout == open(os.path.join(here, n + '.expected'), 'rb').read() and o.returncode == 0 and o.stderr == b''
        # 4M call-result temporaries (2M iterations x 2): the indexed temporary array must be released
        q = subprocess.run([sys.executable, '-c', 'import subprocess,sys,resource;subprocess.run([sys.argv[1]],capture_output=True);print(resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss)', exe], capture_output=True)
        rss = int(q.stdout.strip() or 10**9); ok = ok and rss < 65536
        print('maxrss_kb', rss)
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    for n in ('call_index_class_memory', 'call_index_user_helper'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=30)
        ok = o.stdout == open(os.path.join(here, n + '.expected'), 'rb').read() and o.returncode == 0 and o.stderr == b''
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    negs = (
        ('call_index_rej_strings', 'must be a dynamic array, got an array of strings'),
        ('call_index_rej_nested', 'must be a dynamic array, got an array of arrays'),
        ('call_index_rej_comma', 'must be a dynamic array, got an array of arrays'),
        ('call_index_rej_float', 'array index must be an integer'),
    )
    for n, msg in negs:
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), os.path.join(t, 'neg_' + n), '-I', os.path.join(root, 'tests')], capture_output=True)
        ok = r.returncode == 1 and msg.encode() in r.stderr
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
