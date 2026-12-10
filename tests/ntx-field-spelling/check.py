#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import argparse
import shutil
import subprocess
from pathlib import Path


def check(compiler, baseline, hbmk2, out):
    here = Path(__file__).resolve().parent
    out.mkdir(parents=True)

    def run(where, label, *args):
        result = subprocess.run(args, cwd=where, stdin=subprocess.DEVNULL, capture_output=True, timeout=20)
        for suffix, blob in [('stdout', result.stdout), ('stderr', result.stderr), ('rc', f'{result.returncode}\n'.encode())]:
            (where / (label + '.' + suffix)).write_bytes(blob)
        assert result.returncode == 0, (label, result.returncode, result.stderr)
        return result.stdout, result.stderr

    for folder in ('oracle', 'candidate', 'baseline'):
        work = out / folder
        work.mkdir()
        for source in here.glob('*.prg'):
            shutil.copyfile(source, work / source.name)
    oracle, native, old = [out / name for name in ('oracle', 'candidate', 'baseline')]
    run(oracle, 'seed-build', hbmk2, '-q0', '-gtstd', 'seed.prg', '-oseed')
    run(oracle, 'seed', './seed')
    for dest in (native, old):
        shutil.copyfile(oracle / 'names.dbf', dest / 'names.dbf')
    for path, tool in ((oracle, hbmk2), (native, compiler), (old, baseline)):
        for fixture in ('create', 'read'):
            args = ['-q0', '-gtstd', fixture + '.prg', '-o' + fixture] if path == oracle else [fixture + '.prg', fixture, '--target=linux']
            run(path, fixture + '-build', tool, *args)
        run(path, 'create', './create')
    for name, spelling in [('mixedcase', b'lAsT'), ('lowercase', b'last'), ('uppercase', b'LAST')]:
        filename = name + '.ntx'
        prod, ref, prev = [(folder / filename).read_bytes() for folder in (native, oracle, old)]
        assert prod == ref, name
        assert prod[22:27] == spelling + b'\0' and prev[22:27] == b'LAST\0'
        assert prod[:22] == prev[:22] and prod[26:] == prev[26:], name
    (oracle / 'mixedcase.ntx').replace(oracle / 'harbour-mixedcase.ntx')
    (native / 'mixedcase.ntx').replace(native / 'native-mixedcase.ntx')
    shutil.copyfile(native / 'native-mixedcase.ntx', oracle / 'mixedcase.ntx')
    shutil.copyfile(oracle / 'harbour-mixedcase.ntx', native / 'mixedcase.ntx')
    assert run(oracle, 'read-native-order', './read') == run(native, 'read-harbour-order', './read') == (b'6,5,4,8,3,2,1,7,\n', b'')
    print('PASS source spelling matches Harbour bytes; only expression case changed against base')
    print('PASS Harbour and native reopen each other\'s order with the same traversal')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    for option in ('compiler', 'baseline', 'hbmk2', 'output'):
        parser.add_argument('--' + option, type=Path, required=True)
    args = parser.parse_args()
    check(args.compiler.resolve(), args.baseline.resolve(), args.hbmk2.resolve(), args.output.resolve())
