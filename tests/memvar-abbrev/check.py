#!/usr/bin/env python3
"""Pinned-oracle gate for contextual MEMVAR declaration abbreviations."""
import argparse
from hashlib import sha256
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
POSITIVE = ('accepted', 'contextual', 'separators', 'collision', 'bare-list')
LIMITS = {'too-short': (2, b'identifier-led line'), 'dynamic-dest': (3, b'identifier-led line'),
          'compound-init': (2, b'initializers require scalar literals'),
          'late-after-public': (3, b'MEMVAR declaration follows'),
          'late-after-private': (3, b'MEMVAR declaration follows')}
EQUALS = ('equals-publ', 'equals-publi', 'equals-priv', 'equals-priva', 'equals-privat', 'equals-mixed')
LIMITS.update({name: (2, b'requires := for an initializer') for name in EQUALS})
LIMITS['rhs-equality'] = (2, b'initializers require scalar literals')
ORIGINAL_SHA = '864f0ccc461c5452264345a3ce8b9aee434d1ec196cd4ded28b703e5f4eba846'


def run(path, *argv):
    p = subprocess.run(argv, cwd=path, stdin=subprocess.DEVNULL, capture_output=True, timeout=30)
    return p.returncode, p.stdout, p.stderr


def reject(result, artifact, line, diagnostic):
    assert result[:2] == (1, b'') and not artifact.exists(), result
    assert result[2].startswith(f'error: line {line}: '.encode()) and diagnostic in result[2], result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('harbour_root', 'compiler', 'baseline'):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    root = args.harbour_root.resolve()
    tools = root / 'bin/linux/gcc'
    compilers = args.compiler.resolve(), args.baseline.resolve()
    original = root / 'tests/memvar.prg'
    include = '-I' + str(root / 'include')
    assert sha256(original.read_bytes()).hexdigest() == ORIGINAL_SHA
    with TemporaryDirectory() as td:
        work = Path(td)
        expected = {}
        for name in POSITIVE:
            out = work / (name + '.oracle')
            built = run(work, tools / 'hbmk2', '-q0', '-gtstd', HERE / (name + '.prg'), '-o' + str(out))
            assert built[0] == 0, built
            expected[name] = run(work, out)
            assert expected[name][0] == 0 and not expected[name][2], expected[name]
        for name, hcode in (('too-short', b'E0030'), ('late-after-public', b'E0004'), ('late-after-private', b'E0004'),
                            ('dynamic-dest', None), ('compound-init', None), ('original', None),
                            ('rhs-equality', None), *((name, b'E0030') for name in EQUALS)):
            source = original if name == 'original' else HERE / (name + '.prg')
            out = work / (name + '.c')
            oracle = run(work, tools / 'harbour', source, '-q0', '-n', '-i' + str(root / 'include'), '-o' + str(out))
            assert (oracle[0] == 0 and out.is_file()) if hcode is None else (oracle[0] == 1 and hcode in oracle[2] and not out.exists()), oracle
        for backend, flags in (('direct', ()), ('as-ld', ('--external-as',))):
            for name in POSITIVE:
                source = HERE / (name + '.prg')
                for cc, tag in zip(compilers, ('candidate', 'base')):
                    out = work / f'{name}.{backend}.{tag}'
                    got = run(work, cc, source, out, '--instrument', *flags)
                    if tag == 'base' and name != 'contextual':
                        assert got[:2] == (1, b'') and b'identifier-led line' in got[2] and not out.exists(), got
                    else:
                        assert got[0] == 0, got
                        assert run(work, out) == expected[name], (backend, name, tag, expected[name])
                print(backend, name, 'exact', len(expected[name][1]), 'bytes')
            full_source = HERE / 'full-equals.prg'
            full_base = work / f'full-equals.{backend}.base'
            full_new = work / f'full-equals.{backend}.candidate'
            for cc, out in zip(compilers, (full_new, full_base)):
                got = run(work, cc, full_source, out, *flags)
                assert got[0] == 0, got
            assert run(work, full_new) == run(work, full_base) == (0, b'\n        25 .T.         45 .F.', b'')
            print(backend, 'full keywords retain =; RHS equality preserves baseline behavior')
            for name, (line, diag) in LIMITS.items():
                out = work / f'{name}.{backend}'
                reject(run(work, compilers[0], HERE / (name + '.prg'), out, *flags), out, line, diag)
                print(backend, name, 'rejected')
            out = work / f'memvar.{backend}'
            reject(run(work, compilers[1], original, out, include, *flags), out, 60, b'identifier-led line')
            reject(run(work, compilers[0], original, out, include, *flags), out, 199, b'identifier-led line')
            print(backend, 'intact memvar source still rejected at PARAMETERS (not executed)')
    assert sha256(original.read_bytes()).hexdigest() == ORIGINAL_SHA


if __name__ == '__main__':
    main()
