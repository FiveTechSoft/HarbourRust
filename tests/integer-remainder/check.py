#!/usr/bin/env python3
"""Differential checks for the native I64/I64 remainder value path."""
import argparse
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
EXACT = ('signs', 'evaluation', 'zero')
UNCHANGED = ('zero-recovered', 'minimum-minus-one', 'float-and-mod')


def run(path, *argv):
    proc = subprocess.run(argv, cwd=path, stdin=subprocess.DEVNULL, capture_output=True, timeout=25)
    return proc.returncode, proc.stdout, proc.stderr


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    for name in ('harbour_root', 'candidate', 'base'):
        ap.add_argument(name, type=Path)
    ns = ap.parse_args()
    hbmk2 = ns.harbour_root.resolve() / 'bin/linux/gcc/hbmk2'
    candidate, base = ns.candidate.resolve(), ns.base.resolve()
    with TemporaryDirectory() as tmp:
        work = Path(tmp)
        oracle = {}
        for name in (*EXACT, 'zero-recovered', 'float-and-mod'):
            src, hb = HERE / (name + '.prg'), work / (name + '.hb')
            built = run(work, hbmk2, '-q0', '-gtstd', src, '-o' + str(hb))
            assert built[0] == 0, (name, built)
            oracle[name] = run(work, hb)
            assert oracle[name][0] == 0 and not oracle[name][2], (name, oracle[name])
        grid = work / 'grid.prg'
        assert run(work, sys.executable, HERE / 'generate_matrix.py')[0] == 0
        pairs = [tuple(map(int, row.split())) for row in (work / 'pairs.tsv').read_text().splitlines()]
        grid_hb = work / 'grid.hb'
        assert run(work, hbmk2, '-q0', '-gtstd', grid, '-o' + str(grid_hb))[0] == 0
        hb_rows = run(work, grid_hb)
        assert hb_rows[0] == 0 and not hb_rows[2]
        for mode, flags in (('direct', ()), ('as-ld', ('--external-as',))):
            rows = []
            for cc, label in ((candidate, 'new'), (base, 'base')):
                exe = work / f'grid.{mode}.{label}'
                built = run(work, cc, grid, exe, *flags)
                assert built[0] == 0, built
                executed = run(work, exe)
                assert executed[0] == 0 and not executed[2], executed[:1]
                rows.append(executed[1].split(b'\n')[1:])
            hb_lines = hb_rows[1].split(b'\n')[1:]
            assert len(pairs) == len(hb_lines) == len(rows[0]) == len(rows[1])
            hits = fixes = kept = 0
            for (left, right, rem), oracle_line, new_line, old_line in zip(pairs, hb_lines, *rows):
                inside = abs(rem) <= 999_999_999 and right != -1
                assert new_line == (oracle_line if inside else old_line), (left, right, rem, oracle_line, new_line, old_line)
                hits += inside
                fixes += inside and old_line != oracle_line
                kept += not inside
            print(mode, 'matrix', len(pairs), 'exact in range:', hits, 'fixed:', fixes, 'prior preserved:', kept)
            for name in (*EXACT, *UNCHANGED):
                result = []
                for compiler, tag in ((candidate, 'candidate'), (base, 'base')):
                    src, exe = HERE / (name + '.prg'), work / f'{name}.{mode}.{tag}'
                    built = run(work, compiler, src, exe, '--instrument', *flags)
                    assert built[0] == 0, (mode, name, built)
                    result.append(run(work, exe))
                got, prior = result
                assert got[0] == 0 and not got[2], (mode, name, got)
                if name in EXACT:
                    assert got == oracle[name], (mode, name, got, oracle[name])
                    assert (prior == got) == (name == 'zero'), (mode, name, prior, got)
                else:
                    assert got == prior, (mode, name, got, prior)
                    if name == 'minimum-minus-one':
                        assert got[1] == b'\n         0.00', (mode, got)
                    else:
                        assert got != oracle[name], (mode, name, got, oracle[name])
                print(mode, name, 'exact oracle' if name in EXACT else 'baseline preserved')


if __name__ == '__main__':
    main()
