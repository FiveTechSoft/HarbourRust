#!/usr/bin/env python3
"""Unit tests for native runner triage and real sleep duration windows.

A row named in EXPECTED_REJ counts as REJ only when the compiler exits
normally (rc 1, never a signal) with the row's registered diagnostic
substring. These probes use fake compiler scripts to distinguish an
exact rejection from a crash, an abnormal rc, a different error and a
successful compile (which must leave the named row to the stale-REJ
guard). With HBC=<path to a real hbc> the five idlesleep rows are
checked to compile for both Mach-O targets.
"""
import importlib.util, os, subprocess, tempfile, unittest, io, contextlib, sys
from unittest.mock import patch

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('run_macho_arm64', os.path.join(HERE, 'run_macho_arm64.py'))
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
ROW = 'tests/synthetic_named_limit.prg'
DIAGNOSTIC = 'synthetic diagnostic'


def run_fake(script):
    d = tempfile.mkdtemp()
    p = os.path.join(d, 'hbc')
    with open(p, 'w') as fh:
        fh.write(script)
    os.chmod(p, 0o755)
    c = subprocess.run([p, 'x.prg', 'x', '--target=macho-arm64'], capture_output=True)
    return c.returncode, c.stderr.decode('latin-1')


class ClassifyCompileFailureTests(unittest.TestCase):
    def setUp(self):
        self.scope = patch.dict(m.EXPECTED_REJ, {ROW: DIAGNOSTIC}, clear=True)
        self.scope.start()
        self.addCleanup(self.scope.stop)

    def test_exact_rejection_is_rej(self):
        rc, err = run_fake("#!/bin/sh\necho 'synthetic diagnostic' >&2\nexit 1\n")
        self.assertEqual(rc, 1)
        self.assertEqual(m.classify_compile_failure(ROW, rc, err)[0], 'REJ')

    def test_crash_is_fail(self):
        rc, err = run_fake('#!/bin/sh\nkill -SEGV $$\n')
        self.assertLess(rc, 0)  # terminated by a signal, not an exit code
        kind, msg = m.classify_compile_failure(ROW, rc, err)
        self.assertEqual(kind, 'FAIL')
        self.assertIn('signal', msg)

    def test_abnormal_rc_is_fail(self):
        rc, err = run_fake('#!/bin/sh\necho "thread panicked" >&2\nexit 101\n')
        self.assertEqual(rc, 101)
        kind, msg = m.classify_compile_failure(ROW, rc, err)
        self.assertEqual(kind, 'FAIL')
        self.assertIn('rc=101', msg)

    def test_wrong_message_is_fail(self):
        rc, err = run_fake('#!/bin/sh\necho "error: line 2: some other named limit" >&2\nexit 1\n')
        kind, msg = m.classify_compile_failure(ROW, rc, err)
        self.assertEqual(kind, 'FAIL')
        self.assertIn('wrong diagnostic', msg)

    def test_unnamed_row_stays_rej(self):
        rc, err = run_fake('#!/bin/sh\necho "error: line 1: anything" >&2\nexit 1\n')
        kind, _ = m.classify_compile_failure('tests/other.prg', rc, err)
        self.assertEqual(kind, 'REJ')  # unexpected REJ: main() fails the battery on it

    def test_success_leaves_row_to_stale_guard(self):
        rc, _ = run_fake('#!/bin/sh\nexit 0\n')
        self.assertEqual(rc, 0)  # classify_compile_failure is never called on rc 0
        res = [('PASS', ROW, '')]  # the named row ran instead of rejecting
        self.assertIn(ROW, m.stale_named_rejections(res))  # main() fails the battery on it

    def test_stale_guard_end_to_end_with_real_dict(self):
        # The exact main() path over the real EXPECTED_REJ dict
        # (run 44039075657 crashed here with TypeError: dict - set).
        rows = sorted(m.EXPECTED_REJ)
        all_rej = [('REJ', f, 'error: line 2: named limit') for f in rows]
        self.assertEqual(m.stale_named_rejections(all_rej), [])
        one_pass = [('REJ', f, 'x') for f in rows[1:]] + [('PASS', rows[0], '')]
        self.assertEqual(m.stale_named_rejections(one_pass), [rows[0]])
        crash_row = [('FAIL', rows[0], 'named-limit row killed by signal 11: ?')] + [('REJ', f, 'x') for f in rows[1:]]
        self.assertEqual(m.stale_named_rejections(crash_row), [rows[0]])
        self.assertEqual(m.stale_named_rejections([]), rows)


@unittest.skipUnless(os.environ.get('HBC'), 'set HBC to a real hbc to classify its actual rejection')
class RealCompilerTest(unittest.TestCase):
    def test_real_idlesleep_compile(self):
        d = tempfile.mkdtemp()
        prg = os.path.join(d, 'idl.prg')
        with open(prg, 'w') as fh:
            fh.write('function main()\n   hb_idleSleep(0.1)\nreturn nil\n')
        c = subprocess.run([os.environ['HBC'], prg, os.path.join(d, 'idl'), '--target=macho-arm64'],
                           capture_output=True)
        self.assertEqual(c.returncode, 0, c.stderr)

    def test_real_both_targets_compile_all_five(self):
        for target in ('--target=macho-arm64', '--target=macho'):
            for row in m.IDLESLEEP_WINDOWS:
                with tempfile.TemporaryDirectory() as d:
                    c = subprocess.run([os.environ['HBC'], row, os.path.join(d, 'probe'), target], capture_output=True)
                    self.assertEqual(c.returncode, 0, (target, row, c.stderr))


class TimingTests(unittest.TestCase):
    def test_dyn_increment_is_named_on_either_mac_target(self):
        try:
            for target in ('macho', 'macho-arm64'):
                m.configure_target(target)
                self.assertEqual(m.EXPECTED_REJ, dict(m.DYN_INC_REJ, **m.DYNAMIC_STEP_REJ, **m.MODULE_NIL_REJ, **m.SCALAR_EMPTY_REJ, **m.CONVERTED_LINUX_REJ, **m.DBF_REJ))
                self.assertEqual(m.TARGET, '--target=' + target)
        finally:
            m.configure_target('macho-arm64')

    def test_converted_linux_named_rejections_are_target_scoped(self):
        diags = {
            'tests/t436_neg_darrs_arg_moved.prg': 'error: line 8: use of moved value `a` (heap values - strings and dynamic arrays - move on assignment, call or return; they do not copy)',
            'tests/t793_barefor_mention_neg.prg': 'error: line 4: `for` loop variable `i` reuses a non-integer or read-only slot in this PoC',
            'tests/t795_barefor_nested_neg.prg': 'error: line 6: `for` loop variable `i` reuses a non-integer or read-only slot in this PoC',
            'tests/t813_set_callstmt_neg.prg': 'error: line 2: unknown function `set` (only literal epoch5 or checked standard dateformat4 on ordinary Linux is measured in this increment)',
            'tests/t897_inc_elem_neg.prg': 'error: line 3: expression ++/-- requires a variable lvalue in this increment (cell update needs ordinary Linux without macros)',
            'tests/t988_inline_if_dyn_limit_neg.prg': 'error: line 3: `iif` branches must share a scalar type (float absorbs an int side), got Dyn and Dyn',
            'tests/t1043_original_longstr2_move_neg.prg': 'error: line 18: use of moved value `short` (heap values - strings and dynamic arrays - move on assignment, call or return; they do not copy)',
            'tests/t1068_minmax_mixed_neg.prg': 'error: line 2: `min` needs matching integer, float or logical arguments; mixed numeric/Dyn/other types are not in this increment',
            'tests/t1691_iif_mixed_neg_dynvar.prg': 'error: line 4: `iif` branches must share a scalar type (float absorbs an int side), got Dyn and I64',
        }
        self.assertEqual(set(diags), set(m.CONVERTED_LINUX_REJ))
        try:
            m.configure_target('linux')
            for row in diags:
                self.assertNotIn(row, m.EXPECTED_REJ)
            for target in ('macho', 'macho-arm64'):
                m.configure_target(target)
                for row, diag in diags.items():
                    self.assertEqual(m.classify_compile_failure(row, 1, diag)[0], 'REJ')
                    self.assertEqual(m.classify_compile_failure(row, 1, 'wrong')[0], 'FAIL')
                    self.assertEqual(m.classify_compile_failure(row, 101, diag)[0], 'FAIL')
        finally:
            m.configure_target('macho-arm64')

    def test_empty_map_has_no_stale_names(self):
        with patch.object(m,'EXPECTED_REJ',{}):
            self.assertEqual(m.stale_named_rejections([]), [])

    def test_all_native_windows_and_noop_guard(self):
        for row, window in m.IDLESLEEP_WINDOWS.items():
            line = next(l.strip() for l in open(os.path.join(HERE,'manifest.txt')) if l.startswith('pos2 '+row+' '))
            want = open(line.split()[2],'rb').read()
            compiled = subprocess.CompletedProcess([],0,b'',b'')
            ran = subprocess.CompletedProcess([],0,want,b'')
            for elapsed, status in [(sum(window)/2,'PASS'), (window[1]+0.01,'FAIL')]:
                with self.subTest(row=row,elapsed=elapsed), patch.object(m.subprocess,'run',side_effect=[compiled,ran]), patch.object(m.time,'monotonic',side_effect=[100,100+elapsed]):
                    self.assertEqual(m.run_case(line,'fake','/tmp')[0],status)
            if window[0] > 0:
                with self.subTest(row=row,noop=True), patch.object(m.subprocess,'run',side_effect=[compiled,ran]), patch.object(m.time,'monotonic',side_effect=[100,100.001]):
                    self.assertEqual(m.run_case(line,'fake','/tmp')[0],'FAIL')




class ManifestInventoryTests(unittest.TestCase):
    def manifest_rows(self):
        with open(os.path.join(HERE,'manifest.txt'),encoding='latin-1') as f:
            return [l.rstrip('\n') for l in f if l.split(' ')[0] in m.KINDS]

    def test_committed_manifest_inventory_and_total(self):
        rows=self.manifest_rows()
        self.assertEqual(len(rows),m.EXPECTED_MANIFEST_ROWS)
        self.assertEqual(len({tuple(l.split(' ')[:2]) for l in rows}),len(rows))
        self.assertEqual(len(rows)+m.FILE_POSITIVES+m.DBF_TESTS+m.THREAD_PROGRAMS+m.EXT_DEMOS,m.EXPECTED_INVENTORY_TOTAL)

    def test_dynamic_step_named_rejection_is_target_scoped(self):
        try:
            m.configure_target('linux')
            self.assertNotIn('tests/t44_for_step_expr.prg',m.EXPECTED_REJ)
            for target in ('macho','macho-arm64'):
                m.configure_target(target)
                diagnostic=m.DYNAMIC_STEP_REJ['tests/t44_for_step_expr.prg']
                self.assertEqual(m.classify_compile_failure('tests/t44_for_step_expr.prg',1,diagnostic)[0],'REJ')
                self.assertEqual(m.classify_compile_failure('tests/t44_for_step_expr.prg',1,'other diagnostic')[0],'FAIL')
                self.assertEqual(m.classify_compile_failure('tests/t44_for_step_expr.prg',101,diagnostic)[0],'FAIL')
        finally:
            m.configure_target('macho-arm64')

    def test_module_nil_named_rejection_is_target_scoped(self):
        try:
            m.configure_target('linux')
            for row in m.MODULE_NIL_REJ:
                self.assertNotIn(row,m.EXPECTED_REJ)
            for target in ('macho','macho-arm64'):
                m.configure_target(target)
                for row,diag in m.MODULE_NIL_REJ.items():
                    self.assertEqual(m.classify_compile_failure(row,1,diag)[0],'REJ')
                    self.assertEqual(m.classify_compile_failure(row,1,'wrong')[0],'FAIL')
                    self.assertEqual(m.classify_compile_failure(row,101,diag)[0],'FAIL')
        finally:
            m.configure_target('macho-arm64')

    def test_scalar_empty_named_rejection_is_target_scoped(self):
        try:
            m.configure_target('linux')
            for row in m.SCALAR_EMPTY_REJ:
                self.assertNotIn(row,m.EXPECTED_REJ)
            for target in ('macho','macho-arm64'):
                m.configure_target(target)
                for row,diag in m.SCALAR_EMPTY_REJ.items():
                    self.assertEqual(m.classify_compile_failure(row,1,diag)[0],'REJ')
                    self.assertEqual(m.classify_compile_failure(row,1,'wrong')[0],'FAIL')
                    self.assertEqual(m.classify_compile_failure(row,101,diag)[0],'FAIL')
        finally:
            m.configure_target('macho-arm64')

    def test_dyn_increment_named_rejection_is_target_scoped(self):
        try:
            m.configure_target('linux')
            self.assertNotIn('tests/t896_inc_dyn_neg.prg',m.EXPECTED_REJ)
            for target in ('macho','macho-arm64'):
                m.configure_target(target)
                self.assertEqual(m.EXPECTED_REJ,dict(m.DYN_INC_REJ, **m.DYNAMIC_STEP_REJ, **m.MODULE_NIL_REJ, **m.SCALAR_EMPTY_REJ, **m.CONVERTED_LINUX_REJ, **m.DBF_REJ))
        finally:
            m.configure_target('macho-arm64')

    def test_real_main_preflight_reaches_smoke_for_both_targets(self):
        # Exercise main(), not a second implementation of its count guard.
        # Stop at a deliberate smoke compile failure; this is NOT a native run.
        for target in ['macho-arm64','macho']:
            output=io.StringIO()
            with self.subTest(target=target), patch.object(sys,'argv',['runner','--hbc','fake','--thread-ref','reference','--target',target]), patch.object(m.subprocess,'run',return_value=subprocess.CompletedProcess([],7,b'',b'inventory-test-stop')) as run, contextlib.redirect_stdout(output):
                self.assertEqual(m.main(),1)
                self.assertEqual(run.call_count,1)
                self.assertIn('FAIL smoke: compile rc=7',output.getvalue())
                self.assertNotIn('FAIL runner:',output.getvalue())
                self.assertIn('--target='+target,run.call_args.args[0])
        m.configure_target('macho-arm64')

    def test_real_main_still_rejects_truncated_manifest(self):
        text='\n'.join(self.manifest_rows()[:-1])+'\n'
        for target in ['macho-arm64','macho']:
            output=io.StringIO()
            with self.subTest(target=target), patch.object(sys,'argv',['runner','--hbc','fake','--thread-ref','reference','--target',target]), patch('builtins.open',return_value=io.StringIO(text)), patch.object(m.subprocess,'run') as run, contextlib.redirect_stdout(output):
                self.assertEqual(m.main(),1)
                run.assert_not_called()
                self.assertIn('FAIL runner: manifest has',output.getvalue())
                self.assertIn('expected inventory %d'%m.EXPECTED_MANIFEST_ROWS,output.getvalue())
        m.configure_target('macho-arm64')

if __name__ == '__main__':
    unittest.main()
