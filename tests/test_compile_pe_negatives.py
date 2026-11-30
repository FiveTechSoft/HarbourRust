#!/usr/bin/env python3
"""PE diagnostic matcher controls, using the same table as the local battery."""
import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('compile_pe', ROOT / 'tests/ci/compile_pe.py')
PE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(PE)


class PeNegatives(unittest.TestCase):
    def test_stale_table_id(self):
        self.assertEqual(PE.stale_windows_negatives({'missing': 'guard'}, {('neg', 'present')}), ['missing'])
        self.assertEqual(PE.stale_windows_negatives({'present': 'guard'}, {('neg', 'present')}), [])

    def test_target_diagnostics_and_sensitivity(self):
        rows = PE.load_windows_negatives(ROOT / 'tests/battery_neg_windows.tsv')
        manifest = {}
        for line in (ROOT / 'tests/manifest.txt').read_text().splitlines():
            p = line.split(maxsplit=2)
            if len(p) == 3 and p[0] == 'neg':
                manifest[p[1]] = p[2]
        self.assertEqual(len(rows), 27)
        for source, guard in rows.items():
            with self.subTest(source=source):
                expected = manifest[source]
                good = ('error: line 3: ' + guard + '\n').encode()
                self.assertTrue(PE.negative_matches(source, expected, 1, good, rows))
                for bad in (b'', b'error: wrong diagnostic\n',
                            ('error: line 3: ' + expected + '\n').encode(),
                            good + b'extra\n',
                            ('error: line 3: ' + guard + ' changed\n').encode()):
                    self.assertFalse(PE.negative_matches(source, expected, 1, bad, rows))
                for rc in (0, 2, 124):
                    self.assertFalse(PE.negative_matches(source, expected, rc, good, rows))
        self.assertFalse(PE.negative_matches('unregistered', 'typed error', 1,
                                             good, rows))
        self.assertTrue(PE.negative_matches('unregistered', 'typed error', 1,
                                            b'error: line 3: typed error\n', rows))


if __name__ == '__main__':
    unittest.main(verbosity=2)
