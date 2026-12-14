#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Private parity gate for the Linux scalar procedure stack."""
import argparse
import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
PROBES = HERE / 'proc-stack'
MODES = ('--experimental-llvm', '--experimental-llvm-no-trace')


def run(*cmd, rc=0, timeout=30):
    r = subprocess.run(cmd, capture_output=True, timeout=timeout)
    assert r.returncode == rc, (cmd, r.returncode, r.stderr)
    return r.stdout, r.stderr


def sidecar(ir):
    return Path(str(ir) + '.runtime.s')


def elf(ir):
    obj, runtime, exe = (ir.with_suffix(s) for s in ('.o', '.rt.o', '.exe'))
    run(sys.executable, HERE / 'llvm_aot.py', ir, obj)
    run(sys.executable, HERE / 'link_runtime.py', sidecar(ir))
    run('as', '-o', runtime, sidecar(ir))
    run('ld', '-o', exe, obj, runtime)
    assert run('nm', '-u', exe) == (b'', b'')
    return exe


def compile_ir(cc, src, ir, mode):
    assert run(cc, src, ir, mode) == (b'', b'')
    return ir.read_bytes(), sidecar(ir).read_bytes()


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('base', type=Path)
    p.add_argument('candidate', type=Path)
    p.add_argument('captures', type=Path)
    p.add_argument('--v1', type=Path, help='optional first private cut, for the consumer rejection check')
    a = p.parse_args()
    baseline, cc = a.base.resolve(), a.candidate.resolve()
    with tempfile.TemporaryDirectory(prefix='scalar-proc-') as td:
        w = Path(td)
        for mode in MODES:
            for name, src_hash, stdout_hash in [
                ('variable', '6bbbe8a621ee03833199c6d3a9a6864a084d604fdffc014e05da28b61cffc1f7',
                 '3e24404587ce21bc1e7e9a2d6d5f126633570b12112587ae45bdea09fc5489ab'),
                ('numeric', '5e377b61b2d262a2544e874c0b3210528488954df0564785009a1ebaf3e36445',
                 '3e24404587ce21bc1e7e9a2d6d5f126633570b12112587ae45bdea09fc5489ab'),
                ('range', 'c7a99cc8c1cc7beab24ebf89efe4090f746b048a1b0e80457e800b8fd31cffc9',
                 'c0515ea5b3ef4c5107e2a5f19cc926bce9f37617d3a17a39f5550d3cf2250697'),
                ('consumers', 'dfc4c1952bd0bb2f0f7556f9b365be38fccd582d098f650b113bca7679a40bc8',
                 '44920aa707d745a11496fc3354ef8ff2b5055fcc2fe2cec5a545a053df5aadfc'),
            ]:
                src = PROBES / (f'scalar-proc-stack-{name}-own.prg' if name != 'consumers' else 'scalar-proc-consumers-own.prg')
                stdout, stderr = ((a.captures / f'{name}.{s}').read_bytes()
                                  for s in ('stdout', 'stderr'))
                assert hashlib.sha256(src.read_bytes()).hexdigest() == src_hash
                assert hashlib.sha256(stdout).hexdigest() == stdout_hash and not stderr
                ir = w / 'same.ll'
                baseline_err = run(baseline, src, ir, mode, rc=1)[1]
                assert b'ancestor or dynamic level is not supported' in baseline_err
                if name == 'consumers' and a.v1:
                    assert b'expression unsupported' in run(a.v1.resolve(), src, ir, mode, rc=1)[1]
                assert not ir.exists() and not sidecar(ir).exists()
                text, _ = compile_ir(cc, src, ir, mode)
                assert b'@ll_proc_top = internal global' in text
                assert (b'store volatile ptr %v' in text) == (mode == MODES[0])
                assert run(elf(ir), timeout=5) == (stdout, stderr)
                ir.unlink()
                sidecar(ir).unlink()
                print(mode, name, len(stdout), 'exact stdout bytes, empty stderr, status 0')

            # Same path, separate compilers, byte-for-byte IR, sidecar and execution.
            controls = ('corpus', 'voideffects', 'procline', 'trace-entry/recursive',
                        'error-recursive', 'error-include')
            for name in controls:
                src = HERE / f'{name}.prg'
                ir = w / 'control.ll'
                before = compile_ir(baseline, src, ir, mode)
                expect_rc = 1 if name.startswith('error-') else 0
                expected = run(elf(ir), rc=expect_rc, timeout=5)
                assert compile_ir(cc, src, ir, mode) == before, (mode, name)
                assert b'@ll_proc_top' not in before[0]
                assert run(elf(ir), rc=expect_rc, timeout=5) == expected
                asm = w / 'native.s'
                run(baseline, src, asm)
                orig = asm.read_bytes()
                run(cc, src, asm)
                assert asm.read_bytes() == orig
                print(mode, name, 'unchanged IR, sidecar, execution and native assembly')

            for name, body, diag in [
                ('string-value', 'local name := ProcName()\n? name', b'ProcName'),
                ('concat-local', 'local label := ProcName(0) + "!"\n? label', b'ProcName'),
                ('concat-unproved-leaf', 'local suffix := "!"\n? ProcName(0) + suffix', b'ProcName'),
                ('concat-raw', 'OutStd(ProcName(0) + "!")', b'ProcName'),
                ('block-frame', '? ProcName()\nEval({|| 1})', b'stack queries require closed'),
                ('nonscalar-level', '? ProcLine("x")', b'level must be I64'),
                ('for-calls', 'local i := 0\n? ProcName()\nfor i := 1 to ProcLine()\nexit\nnext', b'calls in FOR TO/STEP'),
                ('argument-count', '? ProcName(0, 1)', b'supports only no argument'),
            ]:
                src, ir = w / 'negative.prg', w / 'negative.ll'
                src.write_text(f'procedure Main()\n{body}\nreturn\n')
                err = run(cc, src, ir, mode, rc=1)[1]
                assert diag.lower() in err.lower(), (name, err)
                assert not ir.exists() and not sidecar(ir).exists()
                print(mode, name, 'rejected before IR/sidecar')


if __name__ == '__main__':
    main()
