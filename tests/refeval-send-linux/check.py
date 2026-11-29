import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
# Every (@x) send shape compiles and raises the same clean type error at
# runtime (rc=1, no panic). Oracle (pinned harbour/core 694428e1, hbmk2
# -gtstd) gives BASE/1004 "No exported method" for calls and BASE/1005 "No
# exported variable" for the assign; hbc keeps its own type-error text with
# callstack - a registered divergence, not a message match.
with tempfile.TemporaryDirectory() as t:
    for n in ('send_statement', 'send_if', 'send_method_body', 'send_assign', 'send_chained', 'send_print'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, n + '.prg', exe, '-I', os.path.join(root, 'tests')], capture_output=True, cwd=here)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15, cwd=here)
        exp = open(os.path.join(here, n + '.run.expected'), 'rb').read()
        ok = o.returncode == 1 and o.stderr == b'' and o.stdout == exp
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    # S9 (C2): a valid (@o):hits := 5 must not skip the checks that follow
    # it in the block - each trailing offence keeps its normal message.
    for n, msg in (
        ('send_assign_then_undef_rejected', b'undefined variable `nosuchvar`'),
        ('send_assign_then_moved_rejected', b'use of moved value `s`'),
        ('send_assign_then_badtype_rejected', b'type mismatch in assignment to `x`'),
    ):
        r = subprocess.run([hbc, n + '.prg', os.path.join(t, 'neg'), '-I', os.path.join(root, 'tests')], capture_output=True, cwd=here)
        ok = r.returncode == 1 and msg in r.stderr
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
