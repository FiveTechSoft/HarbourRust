#!/usr/bin/env python3
"""Compare native ELF, GNU as/ld and Harbour on a structural DBFCDX bag."""
import argparse
import hashlib
import shutil
import subprocess
import tempfile
from pathlib import Path


def check(compiler, hbmk2, directory):
    inputs = Path(__file__).resolve().parents[1] / 'dbf' / 'cdx-autoopen'
    shutil.copyfile(inputs / 'build_fixture.prg', directory / 'build_fixture.prg')
    shutil.copyfile(inputs / 'programs' / 'a02_ordlistadd_same_bag.prg', directory / 'probe.prg')
    (directory / 'oracle.prg').write_bytes((directory / 'probe.prg').read_bytes() + b'\nREQUEST DBFCDX\n')

    def run(label, *command, cwd=directory, must_succeed=True):
        result = subprocess.run(command, cwd=cwd, capture_output=True, timeout=60)
        (directory / f'{label}.stdout').write_bytes(result.stdout)
        (directory / f'{label}.stderr').write_bytes(result.stderr)
        (directory / f'{label}.rc').write_text(f'{result.returncode}\n')
        if must_succeed and result.returncode:
            raise RuntimeError((label, result.returncode, result.stderr))
        return result.returncode, result.stdout, result.stderr

    run('fixture-build', hbmk2, '-q0', '-gtstd', 'build_fixture.prg', '-obuild_fixture')
    run('fixture', './build_fixture')
    tracked = ('auto_s.dbf', 'auto_s.cdx', 'probe.prg')

    def manifest(cwd):
        return ''.join(f'{hashlib.sha256((cwd / name).read_bytes()).hexdigest()}  {name}\n'
                       for name in tracked)

    assert (directory / tracked[0]).read_bytes()[28] & 1, 'DBF must mark the structural bag'
    assert (directory / tracked[1]).stat().st_size, 'structural CDX must not be empty'
    before = manifest(directory)
    run('oracle-build', hbmk2, '-q0', '-gtstd', 'oracle.prg', '-ooracle')
    expected = run('oracle', './oracle')
    assert expected == (0, b'\n         2 C001\n         3 C002', b''), expected
    assert manifest(directory) == before, 'Harbour changed the read-only inputs'
    results = {}
    for mode, flags in [('native', []), ('external', ['--external-as'])]:
        case = directory / mode
        case.mkdir()
        for name in tracked:
            shutil.copyfile(directory / name, case / name)
        initial = manifest(case)
        (case / 'before.sha256').write_text(initial)
        assert initial == before, mode
        run(f'{mode}-build', compiler, 'probe.prg', 'run', '--target=linux', *flags, cwd=case)
        results[mode] = run(mode, './run', cwd=case, must_succeed=False)
        after = manifest(case)
        (case / 'after.sha256').write_text(after)
        assert after == before, mode
    assert all(result == expected for result in results.values()), (expected, results)
    print('PASS native ELF and as/ld match Harbour; DBF, CDX and probe unchanged')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--compiler', type=Path, required=True)
    parser.add_argument('--hbmk2', type=Path, required=True)
    parser.add_argument('--output', type=Path, help='new directory for build and run evidence')
    args = parser.parse_args()
    directory = args.output or Path(tempfile.mkdtemp(prefix='hbc-cdx-native-'))
    if args.output:
        directory.mkdir(parents=True, exist_ok=False)
    print(f'Evidence: {directory}', flush=True)
    check(args.compiler.resolve(), args.hbmk2.resolve(), directory)


if __name__ == '__main__':
    main()
