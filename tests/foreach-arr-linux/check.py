import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    for n in ('arr_vt_lv', 'arr_base_vtlen', 'arr_base_desc', 'arr_base_break', 'arr_base_strdesc', 'arr_base_trybreak'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15)
        exp = open(os.path.join(here, n + '.expected'), 'rb').read()
        ok = o.stdout == exp and o.returncode == 0 and o.stderr == b''
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    negs = (
        ('arr_rej_hash', '__enumbase on a hash enumerator is not in this increment'),
        ('arr_rej_holder', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_holder_after', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_return', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_store', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_holder_if', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_holder_while', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_holder_case', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_holder_nested', 'can only be printed, compared or used in arithmetic'),
        ('arr_rej_arg', 'must be a dynamic array, got a dynamic value'),
        ('arr_rej_grow', 'cannot be modified, moved or grown inside its own loop'),
    )
    for n, msg in negs:
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), os.path.join(t, 'neg_' + n), '-I', os.path.join(root, 'tests')], capture_output=True)
        ok = r.returncode == 1 and msg.encode() in r.stderr
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
