#!/usr/bin/env python3
"""Sensitivity checks for the battery's per-target negative matcher."""
import pathlib
import tempfile
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
MATCH = 'source tests/battery_neg_expectations.sh; battery_neg_matches "$@"'


def matches(file, expected, linux_rc, windows_rc, linux, windows):
    return subprocess.run(
        ['bash', '-c', MATCH, 'matcher', file, expected, str(linux_rc),
         str(windows_rc), linux, windows], cwd=ROOT,
        stdout=subprocess.PIPE, stderr=subprocess.PIPE).returncode == 0


class NegativeExpectations(unittest.TestCase):
    def test_registered_rows_and_sensitivity(self):
        manifest = {}
        for line in (ROOT / 'tests/manifest.txt').read_text().splitlines():
            parts = line.split(maxsplit=2)
            if len(parts) == 3 and parts[0] == 'neg':
                manifest[parts[1]] = parts[2]
        rows = [line.split('\t') for line in
                (ROOT / 'tests/battery_neg_windows.tsv').read_text().splitlines()]
        self.assertEqual(len(rows), 27)
        self.assertEqual(len({row[0] for row in rows}), 27)
        for file, guard in rows:
            with self.subTest(file=file):
                self.assertIn(file, manifest)
                expected = manifest[file]
                linux = 'error: line 3: ' + expected
                windows = 'error: line 3: ' + guard
                self.assertTrue(matches(file, expected, 1, 1, linux, windows))
                self.assertFalse(matches(file, expected, 1, 1, 'wrong diagnostic', windows))
                self.assertFalse(matches(file, expected, 1, 1, linux, ''))
                self.assertFalse(matches(file, expected, 1, 1, linux, linux))
                self.assertFalse(matches(file, expected, 1, 1, linux, windows + ' extra'))
                self.assertFalse(matches(file, expected, 0, 1, linux, windows))
                self.assertFalse(matches(file, expected, 1, 0, linux, windows))
                self.assertFalse(matches(file, expected, 2, 1, linux, windows))
                self.assertFalse(matches(file, expected, 1, 2, linux, windows))
                self.assertFalse(matches(file, expected, 1, 1, linux, windows + '\nextra'))

    def test_unregistered_rows_fail_closed(self):
        typed = 'error: line 3: typed error'
        platform = 'error: line 3: NewBuiltin requires ordinary Linux'
        file = 'tests/unregistered_negative.prg'
        self.assertTrue(matches(file, 'typed error', 1, 1, typed, typed))
        self.assertFalse(matches(file, 'typed error', 1, 1, typed, platform))
        self.assertFalse(matches(file, 'typed error', 0, 1, typed, typed))
        self.assertFalse(matches(file, 'typed error', 1, 0, typed, typed))


class WindowsOnlyExpectations(unittest.TestCase):
    def test_unregistered_and_extra(self):
        def check(file, text):
            return subprocess.run(['bash', '-c',
                'source tests/battery_neg_expectations.sh; battery_windows_neg_matches "$@"',
                'windows', file, 'typed diagnostic', '1', text], cwd=ROOT).returncode == 0
        self.assertTrue(check('unregistered', 'error: line 2: typed diagnostic'))
        self.assertFalse(check('unregistered', 'error: line 2: platform guard'))
        file, guard = (ROOT / 'tests/battery_neg_windows.tsv').read_text().splitlines()[0].split('\t')
        self.assertFalse(check(file, 'error: line 2: ' + guard + ' extra'))

    def test_source_and_crlf_table(self):
        helper = ROOT / 'tests/battery_neg_expectations.sh'
        with tempfile.TemporaryDirectory() as tmp:
            directory = pathlib.Path(tmp)
            (directory / helper.name).write_bytes(helper.read_bytes())
            table = ROOT / 'tests/battery_neg_windows.tsv'
            (directory / table.name).write_bytes(table.read_bytes().replace(b'\n', b'\r\n'))
            script = directory / helper.name
            loaded = subprocess.run(['bash', '-c', 'source "$1"', 'source', str(script)], capture_output=True)
            self.assertEqual((loaded.returncode, loaded.stdout, loaded.stderr), (0, b'', b''))
            for line in table.read_text().splitlines():
                file, guard = line.split('\t')
                result = subprocess.run(['bash', '-c',
                    'source "$1"; shift; battery_windows_neg_matches "$@"',
                    'crlf', str(script), file, 'typed', '1', 'error: line 2: ' + guard])
                self.assertEqual(result.returncode, 0, file)

    def test_windows_half(self):
        rows = [line.split('\t') for line in
                (ROOT / 'tests/battery_neg_windows.tsv').read_text().splitlines()]
        for file, guard in rows:
            for rc, text, good in [(1, 'error: line 2: ' + guard, True),
                                   (0, 'error: line 2: ' + guard, False),
                                   (2, 'error: line 2: ' + guard, False),
                                   (1, 'wrong', False), (1, '', False)]:
                result = subprocess.run(['bash', '-c',
                    'source tests/battery_neg_expectations.sh; battery_windows_neg_matches "$@"',
                    'windows', file, 'typed diagnostic', str(rc), text], cwd=ROOT)
                self.assertEqual(result.returncode == 0, good, file)


if __name__ == '__main__':
    unittest.main(verbosity=2)
