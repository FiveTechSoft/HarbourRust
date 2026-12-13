#!/usr/bin/env python3
"""Private F1 verification: prebuilt base and candidate hbc, LLVM23 and GNU binutils."""
import argparse
import hashlib
import itertools
import json
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
SCALAR = HERE.parent / 'llvm-scalar'
F1 = '--experimental-llvm-dyn-f1'
MODES = ('--experimental-llvm', '--experimental-llvm-no-trace')


def run(*cmd, expected=0):
    r = subprocess.run(cmd, capture_output=True, timeout=30)
    if expected is not None and r.returncode != expected:
        raise RuntimeError(f'{cmd}: exit {r.returncode}, stderr={r.stderr[:1000]!r}')
    return r


def run_aot(compiler, source, artifact, mode, use_f1=False):
    ir = artifact.with_suffix('.ll')
    asm = Path(str(ir) + '.runtime.s')
    obj = artifact.with_suffix('.o')
    runtime = artifact.with_suffix('.rt.o')
    r = run(compiler, source, ir, mode, *([F1] if use_f1 else []), expected=None)
    if r.returncode:
        return ('compile', r.returncode, r.stdout, r.stderr)
    assert r.stderr == b'', r.stderr
    content = [ir.read_bytes(), asm.read_bytes()]
    if use_f1:
        assert b'%f1_cell = type' in content[0]
        assert (b'store volatile ptr %f1_frame' in content[0]) == (mode == MODES[0])
    run('python3', SCALAR / 'llvm_aot.py', ir, obj)
    run('python3', SCALAR / 'link_runtime.py', asm)
    run('as', '-o', runtime, asm)
    run('ld', '-o', artifact, obj, runtime)
    assert run('nm', '-u', artifact).stdout == b''
    assert b'no dynamic section' in run('readelf', '-d', artifact).stdout.lower()
    exe = run(artifact, expected=None)
    return ('run', exe.returncode, exe.stdout, exe.stderr), content


def control(compiler, source, root, mode):
    if mode == 'native':
        # The native .s, raw bytes of the default executable, and runtime
        # streams have to be unchanged against the exact base revision.
        asm = root.with_suffix('.s')
        run(compiler, source, asm)
        run(compiler, source, root)
        r = run(root, expected=None)
        return r.returncode, r.stdout, r.stderr, asm.read_bytes(), root.read_bytes()
    return run_aot(compiler, source, root, mode)


def verified(path, size, sha):
    data = path.read_bytes()
    assert (len(data), hashlib.sha256(data).hexdigest()) == (size, sha), path
    return data


def oracle_capture(probe, directory):
    metadata = json.loads((directory / 'metadata.json').read_text())
    assert hashlib.sha256(probe.read_bytes()).hexdigest() == metadata['probe_sha256']
    def stream(n):
        m = metadata['streams'][n]
        return verified(directory / n, m['bytes'], m['sha256'])
    return metadata['exit_code'], stream('stdout.bin'), stream('stderr.bin')


def named_capture(directory, filename):
    metadata = json.loads((directory / 'metadata.json').read_text())
    def checked(name):
        item = metadata['files'][name]
        return verified(directory / name, item['bytes'], item['sha256'])
    checked(filename)
    stderr = checked('stderr.bin') if 'stderr.bin' in metadata['files'] else None
    return directory / filename, (metadata['exit_code'], checked('stdout.bin'), stderr)


def oracle_gate(args, work):
    metadata = json.loads((args.blackbox / 'metadata.json').read_text())
    assert metadata['harbourrust_verified_base'] == '8d9efdd9906491a28c5ca1c2fa568e3051c9997d'
    tests = {}
    for case in ('plus', 'minus', 'width', 'matrix'):
        row = metadata['cases'][case]
        source = args.blackbox / row['source']
        assert hashlib.sha256(source.read_bytes()).hexdigest() == row['source_sha256']
        assert row['stderr_bytes'] == 0
        tests[case] = source, (row['exit_status'], verified(args.blackbox / row['stdout'], row['stdout_bytes'], row['stdout_sha256']), b'')
    for case, loc in (('width-and-copy', args.copy_capture), ('extended', args.extended_capture), ('rounding-discriminate', args.rounding_capture), ('cancel-value-vs-format', args.value_capture)):
        source = HERE / f'{case}.prg'
        tests[case] = source, oracle_capture(source, loc)
    frontend = json.loads((args.frontend_capture / 'metadata.json').read_text())
    for case in ('const-overflow', 'min-literal'):
        source = HERE / f'{case}.prg'
        item = frontend['cases'][case]
        verified(source, item['probe_bytes'], item['probe_sha256'])
        def stream(name):
            stream_info = item['streams'][name]
            return verified(args.frontend_capture / stream_info['path'], stream_info['bytes'], stream_info['sha256'])
        tests[case] = source, (item['exit_code'], stream('stdout'), stream('stderr'))
    kind_source = HERE / 'literal-kind.prg'
    tests['literal-kind'] = kind_source, oracle_capture(kind_source, args.literal_kind_capture)
    tests['cancel-deep'] = named_capture(args.cancel_min_capture, 'cancel-deep.prg')
    tests['cancel-matrix'] = named_capture(args.cancel_matrix_capture, 'chains.prg')
    ok = True
    for case, (source, expected) in tests.items():
        for j, mode in enumerate(MODES):
            actual, _ = run_aot(args.candidate, source, work / f'{case}-{j}', mode, True)
            kind, exit_code, stdout, stderr = actual
            assert kind == 'run'
            fields = expected[1].split(b'\n')[1:]
            actual_fields = stdout.split(b'\n')[1:]
            diffs = [(i, a, b) for i, (a, b) in enumerate(itertools.zip_longest(actual_fields, fields), 1) if a != b]
            passed = ((exit_code, stdout) == expected[:2]
                      and (expected[2] is None or stderr == expected[2]))
            ok &= passed
            scope = ' (oracle stderr not captured)' if expected[2] is None else ''
            print(f'{case} {mode}: {"PASS" if passed else "FAIL"}; {len(diffs)}/{len(fields)} row differences; exit {exit_code}; stderr {len(stderr)} candidate bytes{scope}; stdout sha256 {hashlib.sha256(stdout).hexdigest()}')
            for line, actual, target in diffs:
                print(f'  {line}: got {actual!r}, expected {target!r}')
    return ok


def control_gate(args, work):
    scalar_cases = ('corpus', 'edge', 'arraywork', 'boolcalls', 'borrowedstrings', 'integeredges', 'error-bound')
    frontend_cases = ('const-overflow', 'min-literal')
    for case in (*scalar_cases, *frontend_cases):
        src = (HERE if case in frontend_cases else SCALAR) / f'{case}.prg'
        for idx, mode in enumerate(('native', *MODES)):
            # Reuse the same absolute output path, in case paths are embedded.
            dest = work / f'ctrl-{case}-{idx}'
            a = control(args.base, src, dest, mode)
            b = control(args.candidate, src, dest, mode)
            assert a == b, (case, mode)
            print(f'control {case} {mode}: unchanged')

    negative = {
        'loop': 'local x := 0\nwhile x < 1\nenddo',
        'call': 'local x := Int(1)',
        'byref': 'local x := 1\n? @x',
        'array': 'local x := {1}',
        'static': 'static x := 1',
        'float': 'local x := 1.5',
        'noinit': 'local x\n? x',
        'unknown': '? x',
        'missing-decl': 'x := 3',
        'two-items': '? 1, 2',
        'explicit-ret-value': 'return 3',
        'mul': '? 2 * 5',
        'oversized-positive': '? 9223372036854775808',
        'oversized-negative': '? -9223372036854775809',
        'oversized-binary-rhs': '? 0 - 9223372036854775808',
    }
    for case, snippet in negative.items():
        src = work / f'reject-{case}.prg'
        out = work / f'rejected-{case}.ll'
        src.write_text(f'procedure Main()\n{snippet}\nreturn\n')
        for mode in MODES:
            r = run(args.candidate, src, out, mode, F1, expected=1)
            assert b'LLVM Dyn F1:' in r.stderr and not out.exists(), (case, mode, r.stderr)
            assert not Path(str(out) + '.runtime.s').exists()
        print(f'reject {case}: both F1 modes')
    src = HERE / 'width-and-copy.prg'
    for opts in ((F1,), (F1, MODES[0], '--instrument'), (F1, MODES[0], '--target=windows'), (F1, MODES[0], '--target=macho-arm64')):
        out = work / 'bad-target.ll'
        assert run(args.candidate, src, out, *opts, expected=1).stderr and not out.exists()
    print('reject flag without opt-in LLVM, instrument, Windows and Mach-O ARM64')


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for part in ('base', 'candidate', 'blackbox', 'copy-capture', 'extended-capture', 'rounding-capture', 'value-capture',
                 'cancel-min-capture', 'cancel-matrix-capture', 'frontend-capture', 'literal-kind-capture'):
        p.add_argument(f'--{part}', required=True, type=lambda x: Path(x).resolve())
    a = p.parse_args()
    if 'HARBOUR_LLVM_LIB' not in os.environ:
        p.error('set HARBOUR_LLVM_LIB to the LLVM23 shared object')
    with tempfile.TemporaryDirectory(prefix='hbc-f1-') as td:
        work = Path(td)
        complete = oracle_gate(a, work)
        control_gate(a, work)
    return 0 if complete else 1


if __name__ == '__main__':
    raise SystemExit(main())
