#!/usr/bin/env python3
"""Compile-only Mach-O diagnostic controls. No Mac program is executed."""
import importlib.util
from pathlib import Path
import unittest
import subprocess

ROOT = Path(__file__).resolve().parents[1]
S = importlib.util.spec_from_file_location('macho_checker', ROOT / 'tools/check_macho.py')
M = importlib.util.module_from_spec(S)
S.loader.exec_module(M)


class MachoNegativeDiagnostics(unittest.TestCase):
    def test_import_and_legacy_contract(self):
        script = "import runpy,sys; sys.argv=['import-only']; runpy.run_path('tests/ci/compile_pe.py', run_name='not_main'); runpy.run_path('tools/check_macho.py', run_name='not_main')"
        result = subprocess.run(['python3', '-c', script], cwd=ROOT, capture_output=True)
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, b'', b''))
        for kind in ('neg', 'posneg'):
            for rc in (0, 1, 2, 124):
                self.assertTrue(M.expected_rejection(kind, 'unregistered', 'typed', rc, b'prefix typed suffix'))
                self.assertFalse(M.expected_rejection(kind, 'unregistered', 'typed', rc, b'other'))

    def test_explicit_platform_guards(self):
        self.assertEqual(len(M.PLATFORM_NEGATIVES), 27)
        for source, guard in M.PLATFORM_NEGATIVES.items():
            good = ('error: line 2: ' + guard + '\n').encode()
            self.assertTrue(M.expected_rejection('neg', source, 'typed', 1, good))
            for rc in (0, 2, 124):
                self.assertFalse(M.expected_rejection('neg', source, 'typed', rc, good))
            for bad in (b'', b'error: line 2: typed\n', good + b'extra',
                        ('error: line 2: ' + guard + ' wrong\n').encode()):
                self.assertFalse(M.expected_rejection('neg', source, 'typed', 1, bad))
            self.assertFalse(M.expected_rejection('pos', source, 'typed', 1, good))
        self.assertFalse(M.expected_rejection('neg', 'unregistered', 'typed', 1, good))
        self.assertTrue(M.expected_rejection('neg', 'unregistered', 'typed', 1,
                                             b'error: line 2: typed\n'))


if __name__ == '__main__':
    unittest.main(verbosity=2)
