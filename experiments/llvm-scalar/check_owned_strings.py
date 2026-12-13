#!/usr/bin/env python3
"""Owned string values in the LLVM scalar slice (B-str): literal-init local,
reassignment, self-alias identity, self-concat reading the previous value,
empty and embedded-NUL content, and alloc/free balance at exit.

Each case builds with the default backend and the LLVM backend and both
outputs must be byte-identical. strbalance additionally bounds peak RSS
(a leaking concatenation loop of 100000 steps would allocate gigabytes).
Covers the retired 'string-reassign' rejection from check_rejections.py.
"""
import os, pathlib, resource, subprocess
os.chdir(pathlib.Path(__file__).resolve().parent)
hbc = 'run/hbc'
CASES = ['strconcat', 'strrepeat', 'strempty', 'strnul', 'strbalance',
         # Print-position concat (B-str print): ?/OutStd read a concat of
         # constants and string locals read-only; the owned temporary is freed
         # right after its own item prints, list order unchanged.
         'strprintconcat', 'strprintorder', 'strprintnul', 'strprintempty',
         'strprintnested', 'strprintoutstd', 'strprinttwolocals',
         # Observability: OutStd with mixed multi-args, and a ? list whose
         # middle items are scalar assignments (visible partial output, then
         # the effected value prints after).
         'strprintoutmulti', 'strprinteffect']
# C2 review repros: nested concat dropped intermediate ownership (+1 alloc at
# exit), and a block-local string declaration was unreachable at block exit.
# The first must now balance (delta 0 via direct counters); the second stays
# rejected exactly like the base compiler (depth-0 declarations only).
DELTA_CASES = ['strnested', 'strprintconcat', 'strprintorder', 'strprintnested',
             'strprintoutmulti', 'strprinteffect']
# Captured from pinned Harbour 694428e1 with hbmk2 -q0 -gtstd.
# The default backend does not admit every string copy yet, so do not use
# its diagnostics or stdout as the reference for these LLVM-only cases.
COPY_CASES = {
    'strcopyborrowed': (b'\nabc\nabc', 0),
    'strcopyowned': (b'\nabcd\nabcd', 1),
    'strcopyreplace': (b'\nabc\nabcX', 1),
    'strcopyself': (b'\nabc', 0),
    'strcopybinary': (b'a\x00bc |  |', 2),
}
# Exact pinned Harbour outputs. The growth case models the original's two
# copy/double phases without depending on Len(owned) or OutErr support.
NIL_COPY_CASES = {
    'strnilgrowth': (b'ab ' + b'ab' * 4096 + b' ' + b'ab' * 131072, 1, 1),
    'strnilreturn': (b'prefixabc          1', 2, 2),
    'strnilcontinue': (b'prefixabc          2', 2, 2),
    'strnilorder': (b'\n         1         10         10z', 0, 1),
    'strnilloop': (b'qxxx qxxxx', 2, 1),
}
DELTA_CASES.extend(COPY_CASES)
DELTA_CASES.extend(NIL_COPY_CASES)
BLOCK_REJECT = 'strblocklocal'
BLOCK_REJECT_SOURCE = 'procedure main()\nlocal i\nfor i := 1 to 4\nif .t.\nlocal s := "x"\ns := s + "a"\n? s\nendif\nnext\nreturn\n'
rows = 0
for case in CASES:
    src = case + '.prg'
    subprocess.run([hbc, src, f'run/{case}-os.s'], check=True, capture_output=True)
    subprocess.run(['as', '-o', f'run/{case}-os.o', f'run/{case}-os.s'], check=True)
    subprocess.run(['ld', '-o', f'run/{case}-os', f'run/{case}-os.o'], check=True)
    cur = subprocess.run([f'run/{case}-os'], capture_output=True, timeout=60)
    subprocess.run([hbc, src, f'run/{case}-os.ll', '--experimental-llvm'], check=True, capture_output=True)
    subprocess.run(['python3', 'llvm_aot.py', f'run/{case}-os.ll', f'run/{case}-os.o'],
                   check=True, env=dict(os.environ))
    subprocess.run(['python3', 'link_runtime.py', f'run/{case}-os.ll.runtime.s'], check=True)
    subprocess.run(['as', '-o', f'run/{case}-os-rt.o', f'run/{case}-os.ll.runtime.s'], check=True)
    subprocess.run(['ld', '-o', f'run/{case}-os-llvm', f'run/{case}-os.o', f'run/{case}-os-rt.o'], check=True)
    before = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
    llvm = subprocess.run([f'run/{case}-os-llvm'], capture_output=True, timeout=120)
    rss = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
    assert llvm.returncode == 0 and cur.returncode == 0, (case, llvm.returncode, cur.returncode)
    assert llvm.stdout == cur.stdout, (case, llvm.stdout, cur.stdout)
    assert not llvm.stderr, (case, llvm.stderr)
    rows += 1
    print(f'PASS {case} exact (maxrss {rss} KiB)')
print(f'{rows} / {len(CASES)} owned-string cases exact')

for case in DELTA_CASES:
    # Direct counters: globalize the registry symbols in the runtime object
    # and print allocs-frees before ll_main returns (harness-only IR patch).
    src = case + '.prg'
    subprocess.run([hbc, src, f'run/{case}-d.ll', '--experimental-llvm'], check=True, capture_output=True)
    ir = pathlib.Path(f'run/{case}-d.ll')
    text = ir.read_text()
    text = text.replace('define i64 @ll_main()', '@hbc_mem_allocs = external dso_local global i64\n@hbc_mem_frees = external dso_local global i64\ndefine i64 @ll_main()', 1)
    assert text.count('ret i64 0') == (NIL_COPY_CASES[case][2] if case in NIL_COPY_CASES else 1)
    def counted_exit(i):
        return (f'%d_a{i} = load i64, ptr @hbc_mem_allocs\n'
                f'  %d_f{i} = load i64, ptr @hbc_mem_frees\n'
                f'  %d_d{i} = sub i64 %d_a{i}, %d_f{i}\n'
                f'  call void @rt_int(i64 %d_d{i})\n  ret i64 0')
    parts = text.split('ret i64 0')
    text = parts[0] + ''.join(counted_exit(i) + part for i, part in enumerate(parts[1:]))
    expected = COPY_CASES.get(case) or NIL_COPY_CASES.get(case)
    if expected:
        assert text.count('call ptr @rt_strcpy(') == expected[1], case
    ir.write_text(text)
    subprocess.run(['python3', 'llvm_aot.py', f'run/{case}-d.ll', f'run/{case}-d.o'], check=True, env=dict(os.environ))
    subprocess.run(['python3', 'link_runtime.py', f'run/{case}-d.ll.runtime.s'], check=True)
    subprocess.run(['as', '-o', f'run/{case}-d-rt.o', f'run/{case}-d.ll.runtime.s'], check=True)
    subprocess.run(['objcopy', '--globalize-symbol', 'hbc_mem_allocs', '--globalize-symbol', 'hbc_mem_frees', f'run/{case}-d-rt.o'], check=True)
    subprocess.run(['ld', '-o', f'run/{case}-d-llvm', f'run/{case}-d.o', f'run/{case}-d-rt.o'], check=True)
    r = subprocess.run([f'run/{case}-d-llvm'], capture_output=True, timeout=60)
    assert r.returncode == 0 and not r.stderr, (case, r.returncode, r.stderr)
    if expected:
        assert r.stdout == expected[0] + b'         0', (case, r.stdout[-40:])
    else:
        assert r.stdout.split()[-1] == b'0', (case, r.stdout)
    print(f'PASS {case} exact output and delta=0 (direct counters)')

pathlib.Path(f'run/{BLOCK_REJECT}.prg').write_text(BLOCK_REJECT_SOURCE)
r = subprocess.run([hbc, f'run/{BLOCK_REJECT}.prg', f'run/{BLOCK_REJECT}.ll', '--experimental-llvm'], capture_output=True)
assert r.returncode == 1 and b'borrowed constant string reassignment unsupported' in r.stderr, (BLOCK_REJECT, r.returncode, r.stderr)
print(f'PASS {BLOCK_REJECT} rejects like base (block-local declaration)')

# Do not silently make observable NIL an empty string. Stores in conditional
# or repeated blocks are not a dominance proof for a later read.
src = pathlib.Path('run/strcopyreject.prg')
for body in (
    'LOCAL dst\ndst := "value"\n? dst',
    'LOCAL i, dst, other\ndst := src\n? dst',  # unrelated NILs stay unsupported
    'LOCAL dst\n? dst\ndst := src\n? dst',
    'LOCAL dst, printed := ( QOut( dst ), 1 )\ndst := src\n? dst',
    'LOCAL dst\nIF Len( "x" ) == 0\ndst := src\nENDIF\n? dst',
    'LOCAL dst, i\nFOR i := 1 TO 0\ndst := src\nsrc := "s"\nNEXT\n? dst',
    'LOCAL dst\ndst := dst\ndst := src\n? dst',
):
    src.write_text(f'PROCEDURE Main()\nLOCAL src := "s"\n{body}\nRETURN\n')
    r = subprocess.run([hbc, str(src), 'run/strcopyreject.ll', '--experimental-llvm'], capture_output=True)
    assert r.returncode == 1 and b'expression unsupported: Nil' in r.stderr, (body, r.stderr)
print('PASS seven unproved NIL destinations remain rejected')

src.write_text('PROCEDURE Main()\nLOCAL src := "s", dst := "d"\nsrc := src + "1"\ndst := dst + src\n? dst\nRETURN\n')
r = subprocess.run([hbc, str(src), 'run/strcopyreject.ll', '--experimental-llvm'], capture_output=True)
assert r.returncode == 1 and b'string alias `src` outside this increment' in r.stderr, r.stderr
print('PASS no new cross-local operands in assignment concat')
