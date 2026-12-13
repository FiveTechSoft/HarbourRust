#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import hashlib
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'llvm-dyn-f1'))
from check import MODES, SCALAR, run

F6 = '--experimental-llvm-dyn-f6'


def main():
    cc, captures = (Path(v).resolve() for v in sys.argv[1:])
    with tempfile.TemporaryDirectory(prefix='hbc-f6-') as td:
        w = Path(td)
        for name, source, digest in [
            ('wrapper', 'f6-fib-for-own.prg', '3c00ff4385ef6b820d660eeca46a975a8e608fc16bb996a660baf2f1c1b43f32'),
            ('boundary', 'f6-for-width-boundary.prg', '0c548f34aa53a77b703fe8c7faefd595a8e014080189ced90e89ca3b3c5910c4'),
        ]:
            src = HERE / source
            assert hashlib.sha256(src.read_bytes()).hexdigest() == digest
            stdout = (captures / f'{name}.stdout').read_bytes()
            expected = {'wrapper': 'e94158f6a6ef25633c28623b5d9abacddaa6c215e9ce3ced2c4c00b3b090392d',
                        'boundary': 'd8cde41384c2708e91f40c1026458acfbcfdb99beef12d13709860d3ed84e92a'}
            assert hashlib.sha256(stdout).hexdigest() == expected[name]
            assert (captures / f'{name}.stderr').read_bytes() == b''
            for index, mode in enumerate(MODES):
                ir, obj, exe, rt = (w / f'{name}-{index}.{ext}' for ext in ('ll', 'o', 'exe', 'rt.o'))
                sidecar = Path(str(ir) + '.runtime.s')
                run(cc, src, ir, mode, F6)
                text = ir.read_bytes()
                assert b'label %f6_test' in text and b'icmp sle i64' in text
                assert (b'store volatile ptr %f1_frame' in text) == (index == 0)
                print(name, mode, 'IR emitted')
                run('python3', SCALAR / 'llvm_aot.py', ir, obj)
                print(name, mode, 'LLVM verified, object emitted')
                run('python3', SCALAR / 'link_runtime.py', sidecar)
                run('as', '-o', rt, sidecar)
                run('ld', '-o', exe, obj, rt)
                assert run('nm', '-u', exe).stdout == b''
                print(name, mode, 'ELF linked')
                r = run(exe)
                assert (r.stdout, r.stderr) == (stdout, b''), (name, mode, r.stdout, stdout)
                print(name, mode, 'exact execution, rc 0, empty stderr,', len(stdout), 'stdout bytes')
                if name == 'wrapper':
                    for n in range(1, 6):
                        run(cc, src, w / 'rejected.ll', mode, f'--experimental-llvm-dyn-f{n}', expected=1)
                        assert not (w / 'rejected.ll').exists()
        for label, snippet in {
            'explicit-step': 'for i := 1 to 2 step 1\nnext',
            'variable-bound': 'for i := 1 to i\nnext',
            'overflow-end': 'for i := 9223372036854775807 to 9223372036854775807\nnext',
            'min-lower': 'for i := -9223372036854775808 to -9223372036854775807\nnext',
            'counter-assignment': 'for i := 1 to 2\ni := 1\nnext',
            'counter-increment': 'for i := 1 to 2\n++i\nnext',
            'nesting': 'for i := 1 to 2\nfor i := 1 to 2\nnext\nnext',
            'undeclared-counter': 'for j := 1 to 2\nnext',
            'array': 'for i := 1 to 2\n? {1}\nnext',
            'byref': 'for i := 1 to 2\n? @i\nnext',
            'self-call': 'for i := 1 to 2\na := Main(i)\nnext',
        }.items():
            src = w / f'{label}.prg'
            src.write_text('procedure Main()\nlocal i := 0, a := 0\n' + snippet + '\nreturn\n')
            for mode in MODES:
                out = w / 'rejected.ll'
                r = run(cc, src, out, mode, F6, expected=1)
                if label == 'min-lower':
                    assert b'F6 excludes i64::MIN as the lower FOR bound' in r.stderr
                if label == 'overflow-end':
                    assert b'F6 excludes i64::MAX as the upper FOR bound' in r.stderr
                assert not out.exists() and not Path(str(out) + '.runtime.s').exists()
            print('rejected in both modes:', label)

        empty = HERE / 'f6-signed-min-own.prg'
        assert hashlib.sha256(empty.read_bytes()).hexdigest() == 'c50adaa287295d77ce5a7139a6665419dc92bd7177196bdd21e856d034cd3de4'
        for mode in MODES:
            out = w / 'min-upper.ll'
            r = run(cc, empty, out, mode, F6, expected=1)
            assert b'F6 excludes i64::MIN as the upper FOR bound' in r.stderr
            assert not out.exists() and not Path(str(out) + '.runtime.s').exists()
        print('rejected in both modes: min-upper (empty oracle range)')


if __name__ == '__main__':
    main()
