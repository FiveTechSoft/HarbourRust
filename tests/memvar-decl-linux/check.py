import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
POSITIVE = ('memvar_decl', 'memvar_public_read', 'memvar_public_born_false', 'memvar_ident', 'memvar_isolation', 'memvar_isolation_rev', 'memvar_caller_read', 'memvar_caller_write')
REJECTED = (
    ('memvar_init_rejected', b'MEMVAR declaration expects an identifier'),
    ('memvar_late_rejected', b'MEMVAR declaration follows executable statement (Harbour E0004'),
    ('memvar_after_private_rejected', b'MEMVAR declaration follows executable statement (Harbour E0004'),
    ('memvar_recover_rejected', b'RECOVER variable `m_r` is a PRIVATE/PUBLIC (MEMVAR) binding'),
)
# Compiles, then raises Harbour's BASE/1003 at runtime (oracle mm6:
# Harbour shows the same error as an interactive dialog; hbc prints the
# error line and exits 1 - the pinned evidence is code + name + rc).
RUNTIME_ERROR = (
    ('memvar_never_created', b'BASE/1003', b'M_Y'),
)
with tempfile.TemporaryDirectory() as t:
    for n in POSITIVE:
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, n + '.prg', exe, '-I', os.path.join(root, 'tests')], capture_output=True, cwd=here)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15, cwd=here)
        exp = open(os.path.join(here, n + '.expected'), 'rb').read()
        ok = o.returncode == 0 and o.stdout == exp
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    for n, msg in REJECTED:
        r = subprocess.run([hbc, n + '.prg', os.path.join(t, 'neg'), '-I', os.path.join(root, 'tests')], capture_output=True, cwd=here)
        ok = r.returncode == 1 and msg in r.stderr
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    for n, code, name in RUNTIME_ERROR:
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, n + '.prg', exe, '-I', os.path.join(root, 'tests')], capture_output=True, cwd=here)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15, cwd=here)
        blob = o.stdout + o.stderr
        ok = o.returncode == 1 and code in blob and name in blob
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
