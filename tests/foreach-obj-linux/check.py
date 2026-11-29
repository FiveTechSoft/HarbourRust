import subprocess, sys, os, tempfile
hbc = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here)); fail = 0
with tempfile.TemporaryDirectory() as t:
    for n in ('obj_basic', 'obj_descend_exit', 'obj_enumvalue', 'obj_empty', 'obj_strings', 'obj_nested_array', 'obj_values', 'obj_break', 'obj_inherit', 'obj_override', 'obj_writeback', 'obj_array', 'obj_restore_array', 'obj_break_str', 'obj_break_value', 'obj_break_inner', 'obj_break_recover', 'obj_default', 'obj_default_descend', 'obj_default_start', 'obj_default_startgate', 'obj_default_stop', 'obj_default_break', 'obj_default_empty', 'obj_default_writeback', 'obj_default_inherit', 'obj_custom_nostop', 'obj_default_noproto', 'obj_default_payloads', 'obj_default_wbtypes', 'obj_isfirst_default', 'obj_isfirst_descend', 'obj_isfirst_startgate', 'obj_isfirst_custom', 'obj_isfirst_custom_desc', 'obj_isfirst_custom_single', 'obj_base', 'obj_base_assign', 'obj_base_arg', 'obj_base_twice', 'obj_base_reassign', 'obj_base_twoenum', 'obj_isfirst_startgate_fx'):
        exe = os.path.join(t, n)
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), exe, '-I', os.path.join(root, 'tests')], capture_output=True)
        if r.returncode: print('FAIL', n, 'compile', r.stderr[:200]); fail = 1; continue
        o = subprocess.run([exe], capture_output=True, stdin=subprocess.DEVNULL, timeout=15)
        exp = open(os.path.join(here, n + '.expected'), 'rb').read()
        ok = o.stdout == exp and o.returncode == 0 and o.stderr == b''
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
    negs = (
        ('obj_rej_nested', 'nested object `for each` is not in this increment'),
        ('obj_rej_return', '`return` inside an object `for each` body is not in this increment'),
        ('obj_rej_wbshape', '__enumValue write-back on an object enumerator takes a scalar, string, float or all-scalar-literal array value'),
        ('obj_rej_wbcallret', '__enumValue write-back on an object enumerator takes a scalar, string, float or all-scalar-literal array value'),
        ('obj_rej_enumkey', 'on an object enumerator is not in this increment'),
        ('obj_rej_object', 'an object written into the enumerator variable'),
        ('obj_rej_subclass', 'whose subclass `kid` overrides `__enumstart` is not in this increment'),
        ('obj_rej_arity', 'to declare exactly (x, lDescend) in this increment'),
        ('obj_rej_skiponly', 'object `for each` with a custom __enumSkip but no custom __enumStart is not in this increment'),
        ('obj_rej_wbarr', 'write-back of an array on the DEFAULT object enumerator is not in this increment'),
        ('obj_rej_subclass_default', 'adds DATA or overrides a protocol method is not in this increment (the default enumerator binds to the declared class)'),
        ('obj_rej_classdata', 'class member line not in the subset'),
        ('obj_rej_accessassign', 'class member line not in the subset'),
    )
    for n, msg in negs:
        r = subprocess.run([hbc, os.path.join(here, n + '.prg'), os.path.join(t, 'neg_' + n), '-I', os.path.join(root, 'tests')], capture_output=True)
        ok = r.returncode == 1 and msg.encode() in r.stderr
        print('PASS' if ok else 'FAIL', n); fail |= (not ok)
sys.exit(fail)
