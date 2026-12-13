#!/usr/bin/env python3
"""Linux LLVM AOT OutErr: exact independent streams and balanced temporaries."""
import os
from pathlib import Path
import subprocess as sp

os.chdir(Path(__file__).resolve().parent)
# Captured with pinned Harbour 694428e1, hbmk2 -q0 -gtstd.
CASES = {
    'errmix': (b'startinsideend          1',
               b'inneropen ab  once marked  12345678901 .T. NIL close'),
    'errbinary': (b'held  end', b' a\x00bc \x00  a\x00bc\x00z'),
    'errseps': (b'stdout', b' 12345678901          3 '),
    'errempty': (b'beforeafter', b''),
}

def call(*args):
    return sp.run(args, check=True, capture_output=True, timeout=20)

# Link each family on its own, not only when the mixed case already pulls
# in the shared writer. Captures are also from the pinned Harbour build.
SINGLE = {
    'int-only': ('42', b'        42'),
    'len-only': ('Len( "abc" )', b'         3'),
    'logical-only': ('.F.', b'.F.'),
    'nil-only': ('NIL', b'NIL'),
    'string-only': ('"text  "', b'text  '),
    'empty-string-only': ('""', b''),
    'noargs-only': ('', b''),
}
for case, (arg, expected) in SINGLE.items():
    Path(f'run/{case}.prg').write_text(f'PROCEDURE Main()\nOutErr( {arg} )\nRETURN\n')
    CASES[case] = (b'', expected)

for case, expected in CASES.items():
    source = f'run/{case}.prg' if case in SINGLE else case + '.prg'
    for mode in ('native', 'llvm', 'balance'):
        p = f'run/{case}-{mode}'
        if mode == 'native':
            call('run/hbc', source, p + '.s')
            call('as', '-o', p + '.o', p + '.s')
            call('ld', '-o', p, p + '.o')
        else:
            call('run/hbc', source, p + '.ll', '--experimental-llvm')
            ir = Path(p + '.ll')
            if case in ('errempty', 'noargs-only'):
                assert 'declare void @rt_e' not in ir.read_text()
                assert 'hbc_eprint_' not in Path(p + '.ll.runtime.s').read_text()
            if mode == 'balance':
                text = ir.read_text().replace('define i64 @ll_main()',
                    '@hbc_mem_allocs = external dso_local global i64\n'
                    '@hbc_mem_frees = external dso_local global i64\ndefine i64 @ll_main()', 1)
                assert 'ret i64 0' in text
                text = text.replace('ret i64 0',
                    '%da = load i64, ptr @hbc_mem_allocs\n'
                    '  %df = load i64, ptr @hbc_mem_frees\n'
                    '  %delta = sub i64 %da, %df\n'
                    '  call void @rt_int(i64 %delta)\n  ret i64 0', 1)
                ir.write_text(text)
            call('python3', 'llvm_aot.py', p + '.ll', p + '.o')
            call('python3', 'link_runtime.py', p + '.ll.runtime.s')
            call('as', '-o', p + '-rt.o', p + '.ll.runtime.s')
            if mode == 'balance':
                call('objcopy', '--globalize-symbol', 'hbc_mem_allocs',
                     '--globalize-symbol', 'hbc_mem_frees', p + '-rt.o')
            call('ld', '-o', p, p + '.o', p + '-rt.o')
        r = call(p)
        assert r.stdout == expected[0] + (b'         0' if mode == 'balance' else b''), (p, r.stdout)
        assert r.stderr == expected[1], (p, r.stderr)
    print(f'PASS {case}: streams exact, direct balance zero')

# Same open file description: errors during argument evaluation precede the
# outer rendering and stay ordered relative to raw stdout.
for mode in ('native', 'llvm'):
    r = sp.run([f'run/errmix-{mode}'], stdout=sp.PIPE, stderr=sp.STDOUT,
               check=True, timeout=20)
    assert r.stdout == (b'startinnerinsideopen ab  once marked  12345678901 .T. NIL close'
                        b'end          1'), r.stdout
print('PASS merged stream ordering')

p = Path('run/outerr-value.prg')
p.write_text('PROCEDURE Main()\n? OutErr( "not a scalar" )\nRETURN\n')
r = sp.run(['run/hbc', str(p), str(p.with_suffix('.ll')), '--experimental-llvm'], capture_output=True)
assert r.returncode == 1 and b'Call("outerr"' in r.stderr, r.stderr
print('PASS OutErr remains unavailable as a value')

p.write_text('PROCEDURE Main()\nLOCAL n := 12345678901\nOutErr( n )\nRETURN\n')
r = sp.run(['run/hbc', str(p), str(p.with_suffix('.ll')), '--experimental-llvm'], capture_output=True)
assert r.returncode == 1 and b'OutErr integer items require a literal or supported Len()' in r.stderr, r.stderr
print('PASS OutErr rejects integers with untracked display-width provenance')

r = sp.run(['run/hbc', 'errbinary.prg', str(p.with_suffix('.ll')), '--experimental-llvm',
            '--target=windows'], capture_output=True)
assert r.returncode == 1, r.stderr
print('PASS no Windows LLVM OutErr admission')
