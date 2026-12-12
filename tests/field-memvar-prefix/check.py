#!/usr/bin/env python3
"""Pinned Harbour differential for declarations that share the routine prefix."""
import argparse
from hashlib import sha256
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
POSITIVES = ('field-first', 'bare-field-first', 'named-call-control')
NEGATIVES = {
    'real-statement': ('E0004', b'MEMVAR declaration follows'),
    'nested': ('E0004', b'MEMVAR declaration follows'),
    'same-name': ('E0003', b'FIELD `testvalue` conflicts'),
    'named-call': ('E0004', b'MEMVAR declaration follows'),
    'field-late': ('E0004', b'FIELD declaration follows'),
    'nested-field': ('E0004', b'FIELD declaration follows'),
    'public-before': ('E0004', b'MEMVAR declaration follows'),
}
ALIAS_SHA = "b3db629b5ba8276fb32281c24e4b6fbff9fbb3c6a73a149392266c06c794796c"


def run(*argv, cwd):
    p = subprocess.run(argv, cwd=cwd, capture_output=True, timeout=20)
    return p.returncode, p.stdout, p.stderr


def require(ok, *detail):
    if not ok:
        raise SystemExit(repr(detail))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('harbour_root', type=Path)
    ap.add_argument('hbc', type=Path)
    ap.add_argument('--baseline', type=Path)
    ns = ap.parse_args()
    root, hbc = ns.harbour_root.resolve(), ns.hbc.resolve()
    hb, hbmk = (root / 'bin/linux/gcc' / name for name in ('harbour', 'hbmk2'))
    inc = root / 'include'
    original = root / 'tests/alias.prg'
    require(sha256(original.read_bytes()).hexdigest() == ALIAS_SHA, 'alias source does not match the pin')
    with TemporaryDirectory() as td:
        work = Path(td)
        oracle = {}
        for name in POSITIVES:
            out = work / (name + '.hb')
            build = run(hbmk, '-q0', '-gtstd', str(HERE / (name + '.prg')), '-o' + str(out), cwd=work)
            require(build[0] == 0, name, build)
            oracle[name] = run(out, cwd=work)
            require(oracle[name][0] == 0 and not oracle[name][2], name, oracle[name])
        for name, (code, _) in NEGATIVES.items():
            got = run(hb, str(HERE / (name + '.prg')), '-q0', '-n', '-i' + str(inc), '-o' + name + '.c', cwd=work)
            require(got[0] == 1 and ('Error ' + code).encode() in got[2] and not (work / (name + '.c')).exists(), name, got)
        for src in (original, HERE / 'method-field.prg'):
            out = work / (src.stem + '.c')
            got = run(hb, str(src), '-q0', '-n', '-i' + str(inc), '-o' + str(out), cwd=work)
            require(got[0] == 0 and out.is_file(), src, got)
        for backend, flags in (('direct', ()), ('as-ld', ('--external-as',))):
            for name in POSITIVES:
                out = work / (name + '.' + backend)
                src = str(HERE / (name + '.prg'))
                built = run(hbc, src, out, *flags, cwd=work)
                require(built[0] == 0, name, backend, built)
                result = run(out, cwd=work)
                require(result == oracle[name], name, backend, result, oracle[name])
                print(backend, name, 'exact', len(result[1]), 'bytes')
                if ns.baseline:
                    prior = run(ns.baseline.resolve(), src, out.with_suffix('.base'), *flags, cwd=work)
                    if name == 'named-call-control':
                        require(prior[0] == 0 and run(out.with_suffix('.base'), cwd=work)[1] == b'', name, prior)
                    else:
                        require(prior[:2] == (1, b'') and b'MEMVAR declaration follows' in prior[2], name, prior)
            for name, (_, diag) in NEGATIVES.items():
                out = work / name
                src = str(HERE / (name + '.prg'))
                got = run(hbc, src, out, *flags, cwd=work)
                require(got[:2] == (1, b'') and diag in got[2] and not out.exists(), name, backend, got)
                if ns.baseline and name != 'same-name':
                    prior = run(ns.baseline.resolve(), src, out, *flags, cwd=work)
                    require(prior == got, name, backend, got, prior)
                print(backend, name, 'rejected')
            out = work / 'method-field'
            got = run(hbc, HERE / 'method-field.prg', out, '-I' + str(inc), *flags, cwd=work)
            require(got[:2] == (1, b'') and b'FIELD declarations in methods are outside' in got[2] and not out.exists(), backend, got)
            out = work / 'alias'
            got = run(hbc, original, out, '-I' + str(inc), *flags, cwd=work)
            require(got[:2] == (1, b'') and re.search(rb'^error: line 26: unexpected token Gt in expression', got[2]) and not out.exists(), backend, got)
            if ns.baseline:
                prior = run(ns.baseline.resolve(), original, out, '-I' + str(inc), *flags, cwd=work)
                require(prior[:2] == (1, b'') and b'line 15: MEMVAR declaration follows' in prior[2], backend, prior)
            print(backend, 'alias original still rejected, now at numeric workarea syntax')
    require(sha256(original.read_bytes()).hexdigest() == ALIAS_SHA, 'alias source changed')


if __name__ == '__main__':
    main()
