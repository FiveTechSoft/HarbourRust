import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    for n in ('enumvalue_read', 'enumvalue_write', 'descend', 'descend_string', 'descend_hash', 'descend_flow', 'descend_empty', 'enumvalue_discard_string', 'enumvalue_hash_writeback', 'enumvalue_hash_string_release', 'enumvalue_hash_tag2_borrowed', 'enumvalue_write_string_array', 'assign_string_rw'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15)
        exp = open(os.path.join(here, n + '.expected'), 'rb').read()
        ok = o.stdout == exp and o.returncode == 0 and o.stderr == b''
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    r = subprocess.run([hbc, os.path.join(here, 'enumvalue_write_string_rejected.prg'), os.path.join(t, 'neg'), '-I', os.path.join(root, 'tests')], capture_output=True)
    ok = r.returncode == 1 and b'write-back supports integer or logical' in r.stderr
    print('PASS' if ok else 'FAIL', 'enumvalue_write_string_rejected'); fail |= (not ok)
    r = subprocess.run([hbc, os.path.join(here, 'enumvalue_write_stringarray_rejected.prg'), os.path.join(t, 'neg2'), '-I', os.path.join(root, 'tests')], capture_output=True)
    ok = r.returncode == 1 and b'takes a string value' in r.stderr
    print('PASS' if ok else 'FAIL', 'enumvalue_write_stringarray_rejected'); fail |= (not ok)
sys.exit(fail)
