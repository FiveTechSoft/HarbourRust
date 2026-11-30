import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    for n in ('multi_basic', 'multi_shortest', 'multi_descend', 'multi_isfirst_islast', 'multi_mixed', 'multi_write', 'assign_writeback', 'multi_empty', 'multi_flow', 'multi_same_collection', 'multi_three', 'multi_hash_writeback', 'assign_string_array'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15)
        exp = open(os.path.join(here, n + '.expected'), 'rb').read()
        ok = o.stdout == exp and o.returncode == 0 and o.stderr == b''
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    r = subprocess.run([hbc, os.path.join(here, 'multi_count_mismatch_rejected.prg'), os.path.join(t, 'neg'), '-I', os.path.join(root, 'tests')], capture_output=True)
    ok = r.returncode == 1 and b'E0054' in r.stderr
    print('PASS' if ok else 'FAIL', 'multi_count_mismatch_rejected'); fail |= (not ok)
    r = subprocess.run([hbc, os.path.join(here, 'assign_string_scalar_rejected.prg'), os.path.join(t, 'neg3'), '-I', os.path.join(root, 'tests')], capture_output=True)
    ok = r.returncode == 1 and b'cannot assign to the `for` loop variable' in r.stderr
    print('PASS' if ok else 'FAIL', 'assign_string_scalar_rejected'); fail |= (not ok)
sys.exit(fail)
