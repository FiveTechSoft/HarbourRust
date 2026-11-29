import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    exe = os.path.join(t, 'member_compound')
    r = subprocess.run([hbc, 'member_compound.prg', exe, '-I', os.path.join(root, 'tests')], capture_output=True, cwd=here)
    if r.returncode: print('FAIL member_compound compile', r.stderr[:200]); fail = 1
    else:
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15, cwd=here)
        exp = open(os.path.join(here, 'member_compound.expected'), 'rb').read()
        ok = o.returncode == 0 and o.stderr == b'' and o.stdout == exp
        print('PASS' if ok else 'FAIL', 'member_compound'); fail |= (not ok)
    r = subprocess.run([hbc, 'member_slash_assign_rejected.prg', os.path.join(t, 'neg'), '-I', os.path.join(root, 'tests')], capture_output=True, cwd=here)
    ok = r.returncode == 1 and b'`::name /= e` is not in this increment' in r.stderr
    print('PASS' if ok else 'FAIL', 'member_slash_assign_rejected'); fail |= (not ok)
sys.exit(fail)
