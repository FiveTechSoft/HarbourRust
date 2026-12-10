#!/usr/bin/env python3
"""First structural tag: native ELF, Harbour reopening, preservation and rollback."""
import argparse
import hashlib
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
TAG = '   INDEX ON NAME TAG BYNAME'
ROWS = b'\n         2 ANA\n         1 BEA\n         3 CAL'


def check(compiler, hbmk2, output, strace):
    def run(case, label, *argv):
        result = subprocess.run(argv, cwd=case, capture_output=True, timeout=45)
        (case / f'{label}.stdout').write_bytes(result.stdout)
        (case / f'{label}.stderr').write_bytes(result.stderr)
        (case / f'{label}.rc').write_text(f'{result.returncode}\n')
        return result.returncode, result.stdout, result.stderr

    def ok(case, label, *argv):
        result = run(case, label, *argv)
        assert not result[0], (case, label, result)
        return result

    def case_dir(name):
        case = output / name
        case.mkdir()
        if name != 'seed':
            (case / 'ledger.dbf').write_bytes(unmarked)
        return case

    def dbf(case):
        return (case / 'ledger.dbf').read_bytes()

    def require_new(case):
        image = dbf(case)
        assert image[28] == unmarked[28] | 1 and image[:28] == unmarked[:28]
        assert image[29:] == unmarked[29:], case
        bag = (case / 'ledger.cdx').read_bytes()
        assert len(bag) == 3072, case
        return bag

    seed = case_dir('seed')
    shutil.copyfile(HERE / 'fixture.prg', seed / 'fixture.prg')
    ok(seed, 'seed-compile', hbmk2, '-q0', '-gtstd', 'fixture.prg', '-oseed')
    ok(seed, 'seed-run', './seed')
    unmarked = dbf(seed)
    assert not unmarked[28] & 1 and not (seed / 'ledger.cdx').exists()
    source = (HERE / 'create.prg').read_text()
    oracle = case_dir('oracle')
    (oracle / 'create.prg').write_text(source + '\nREQUEST DBFCDX\n')
    ok(oracle, 'create-compile', hbmk2, '-q0', '-gtstd', 'create.prg', '-ocreate')
    assert ok(oracle, 'create-run', './create') == (0, ROWS, b'')
    oracle_bag = require_new(oracle)

    native = case_dir('native')
    (native / 'create.prg').write_text(source)
    ok(native, 'create-compile', compiler, 'create.prg', 'create', '--target=linux')
    assert ok(native, 'create-run', './create') == (0, ROWS, b'')
    candidate_bag = require_new(native)
    assert dbf(native) == dbf(oracle)
    assert candidate_bag != oracle_bag
    shutil.copyfile(HERE / 'reopen.prg', oracle / 'reopen.prg')
    ok(oracle, 'reopen-compile', hbmk2, '-q0', '-gtstd', 'reopen.prg', '-oreopen')
    shutil.copyfile(oracle / 'reopen', native / 'reopen').chmod(0o700)
    for case, bag in ((native, candidate_bag), (oracle, oracle_bag)):
        assert ok(case, 'reopen-run', './reopen') == (0, b'\n         1 BYNAME' + ROWS, b'')
        assert (case / 'ledger.cdx').read_bytes() == bag
        print(case.name, hashlib.sha256(dbf(case)).hexdigest(), hashlib.sha256(bag).hexdigest())

    def rejection(name, command, diagnostic, before=unmarked, existing=None):
        case = case_dir(name)
        index = case / 'ledger.cdx'
        (case / 'ledger.dbf').write_bytes(before)
        if existing is not None:
            index.write_bytes(existing)
        (case / 'case.prg').write_text(command)
        ok(case, 'compile', compiler, 'case.prg', 'run', '--target=linux')
        assert run(case, 'run', './run') == (1, b'', diagnostic), case
        assert dbf(case) == before, case
        assert index.read_bytes() == existing if existing is not None else not index.exists(), case
        print('PASS', name)

    existing_error = b'hbc: adding a tag to an existing CDX is outside this increment\n'
    other_tag = source.replace(TAG, '   INDEX ON CODE TAG BYCODE')
    rejection('existing-marked', other_tag, existing_error, dbf(oracle), oracle_bag)
    rejection('existing-unmarked', other_tag, existing_error, unmarked, oracle_bag)
    rejection('existing-opaque', source, existing_error, unmarked, b'pre-existing bytes')
    rejection('marked-without-bag', source, b'hbc: DBF already declares a structural index\n', dbf(oracle))
    rejection('ntx', source.replace('DBFCDX', 'DBFNTX'), b'hbc: INDEX ON TAG requires a DBFCDX workarea\n')
    readonly_error = b'hbc: INDEX ON TAG requires a writable exclusive DBFCDX workarea\n'
    rejection('readonly', source.replace('.F., .F.', '.F., .T.'), readonly_error)
    rejection('shared', source.replace('.F., .F.', '.T., .T.'), readonly_error)

    second = case_dir('second-command')
    (second / 'case.prg').write_text(source.replace(TAG, TAG + '\n   INDEX ON CODE TAG BYCODE'))
    ok(second, 'compile', compiler, 'case.prg', 'run', '--target=linux')
    assert run(second, 'run', './run') == (1, b'', existing_error)
    assert require_new(second) == candidate_bag
    print('PASS second-command; first tag retained')

    faults = [
        ('write', ['write:error=EIO:when=1'], b'hbc: CDX exclusive creation failed; existing files are not replaced\n', False, b'write('),
        ('flag', ['pwrite64:error=EIO:when=1'], b'hbc: CDX creation could not mark the DBF header\n', False, b'pwrite64('),
        ('cleanup', ['pwrite64:error=EIO:when=1', 'unlink:error=EIO:when=1'],
         b'hbc: DBF structural flag write failed and the new CDX could not be removed\n', True, b'unlink('),
    ]
    for name, errors, error, remains, call in faults:
        case = case_dir(name)
        trace = case / 'fault.trace'
        flags = [item for spec in errors for item in ('-e', 'inject=' + spec)]
        assert run(case, 'run', strace, '-qq', '-o', str(trace), '-e', 'trace=write,pwrite64,unlink',
                   *flags, native / 'create') == (1, b'', error), case
        assert any(call in line and b'(INJECTED)' in line for line in trace.read_bytes().splitlines()), case
        assert dbf(case) == unmarked, case
        index = case / 'ledger.cdx'
        assert index.read_bytes() == candidate_bag if remains else not index.exists(), case
        print('PASS', name)
    print('PASS native first TAG and Harbour read equivalence (CDX bytes differ)')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--compiler', type=Path, required=True)
    parser.add_argument('--hbmk2', type=Path, required=True)
    parser.add_argument('--strace', default='strace')
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    output = args.output.resolve() if args.output else Path(tempfile.mkdtemp(prefix='hbc-first-tag-'))
    if args.output:
        output.mkdir(parents=True, exist_ok=False)
    print('Evidence:', output, flush=True)
    check(args.compiler.resolve(), args.hbmk2.resolve(), output, args.strace)


if __name__ == '__main__':
    main()
