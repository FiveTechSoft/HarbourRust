#!/usr/bin/env python3
"""Own MIT differential for per-unit module STATIC scope and NIL->string slot life.

Pins the unmodified upstream statics1.prg/statics2.prg pair against the pinned
Harbour inventory, runs the intact pair in both link orders and both Linux
backends byte-exact against fresh oracle captures, and covers the slot-life
contract (retype NIL->string->NIL->number->string, copy-on-read, return by
value, repeated store) plus the per-unit scope contract (STATIC via #include
and via #command expansion) and every named boundary (@ borrow, block
capture, array store, computed string, same-name cross-unit, STATIC after
code in its own unit, cross-unit reference, non-Linux target). The
exit-cleanup rows inject the test-only balance guard after the persistent
cleanup + string-cache flush anchor and require a zero allocation balance
with byte-exact output.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

cli = argparse.ArgumentParser()
for key in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    cli.add_argument('--' + key, type=Path, required=True)
args = cli.parse_args()
cc, baseline, hbmk2, core, out = [getattr(args, k).resolve() for k in ('compiler', 'baseline', 'hbmk2', 'core', 'output')]
here = Path(__file__).resolve().parent
repo = here.parents[1]
fixtures = here / 'fixtures'
profile = fixtures / 'profile'
out.mkdir()
env = dict(os.environ, LC_ALL='C')
rows = []


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(work, task, *argv, timeout=30):
    cmd = [str(v) for v in argv]
    (work / (task + '.command.json')).write_text(json.dumps(cmd) + '\n')
    result = subprocess.run(cmd, cwd=work, env=env, capture_output=True,
                            timeout=timeout, stdin=subprocess.DEVNULL)
    record = (result.returncode, result.stdout, result.stderr)
    for field, value in zip(('rc', 'stdout', 'stderr'), (str(record[0]).encode(), *record[1:])):
        (work / (task + '.' + field)).write_bytes(value)
    return record


def oracle_run(work, name, *sources, extra=()):
    built = run(work, 'oracle-build', hbmk2, '-q0', '-gtstd', *sources, '-o' + name, *extra)
    assert built[0] == 0 and built[2] == b'', (name, built)
    return run(work, 'oracle-run', work / name)


def candidate_run(work, name, main, withs, extra=()):
    order = [cc, main, name, *('--with=' + str(w) for w in withs), *extra]
    built = run(work, name + '-build', *order)
    assert built[0] == 0 and built[2] == b'', (name, built)
    return run(work, name + '-run', work / name)


# The intact originals are the pinned upstream bytes, never edited.
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for rel in ('tests/statics1.prg', 'tests/statics2.prg'):
    assert sha(core / rel) == next(row['sha256'] for row in inv['files'] if row['path'] == rel), rel
s1, s2 = core / 'tests/statics1.prg', core / 'tests/statics2.prg'

# The pair, both link orders, both Linux backends: byte-exact channels.
for tag, first, second in (('forward', s1, s2), ('reverse', s2, s1)):
    work = out / ('pair-' + tag)
    work.mkdir()
    expected = oracle_run(work, 'oracle', first, second)
    assert len(expected[1]) == 388 and expected[0] == 0 and expected[2] == b'', (tag, expected)
    for mode, extra in (('native', ()), ('gas', ('--external-as',))):
        old = run(work, 'baseline-' + mode, baseline, first, 'old-' + mode, '--with=' + str(second), *extra)
        assert old[:2] == (1, b'') and b'declarations must precede' in old[2], old
        got = candidate_run(work, 'candidate-' + mode, first, [second], extra=extra)
        assert got == expected, (tag, mode, got, expected)
        rows.append(('pair-%s-%s' % (tag, mode), 'exact'))

# Slot-life probes: fresh oracle capture, both backends byte-exact.
for name in ('life1', 'life5', 'life6', 'life4', 'life7'):
    work = out / name
    work.mkdir()
    expected = oracle_run(work, 'oracle', fixtures / (name + '.prg'))
    for mode, extra in (('native', ()), ('gas', ('--external-as',)),
                        ('instrument', ('--instrument',)),
                        ('instrument-gas', ('--instrument', '--external-as'))):
        got = candidate_run(work, 'candidate-' + mode, fixtures / (name + '.prg'), [], extra=extra)
        assert got == expected, (name, mode, got, expected)
    rows.append((name, 'exact-four-modes'))

# Scope probes: STATIC declared through an #include and through a #command
# expansion belongs to the including unit, byte-exact vs the oracle.
for tag, extra in (('include', ('-I' + str(fixtures / 'inc'),)), ('macro', ())):
    work = out / ('scope-' + tag)
    work.mkdir()
    a, b = fixtures / (tag[:3] + '-a.prg'), fixtures / (tag[:3] + '-b.prg')
    expected = oracle_run(work, 'oracle', a, b, extra=list(extra))
    for left, right, order in ((a, b, 'forward'), (b, a, 'reverse')):
        for mode, be in (('native', ()), ('gas', ('--external-as',))):
            for units in ([right], [profile / 'empty-unit.prg', right]):
                key = order + '-' + mode + '-' + str(len(units))
                argv = ['--with=' + str(unit) for unit in units]
                if order == 'forward':
                    old = run(work, 'baseline-' + key, baseline, left, 'old-' + key, *argv, *extra, *be)
                    assert old[:2] == (1, b'') and b'declarations must precede' in old[2], old
                got = candidate_run(work, 'candidate-' + key, left, units, extra=extra + be)
                assert got == expected, (tag, key, got, expected)
    rows.append(('scope-' + tag, 'exact, both orders with and without an empty unit'))

# A method alone is enough to hit the old global position check.
work = out / 'prior-method'
work.mkdir()
method, main = profile / 'method-first.prg', profile / 'method-main.prg'
empty = profile / 'empty-unit.prg'
include = '-I' + str(core / 'include')
expected = oracle_run(work, 'oracle', method, main)
assert expected == (0, b'\n        73         19', b''), expected
for mode, flags in (('native', ()), ('gas', ('--external-as',))):
    old = run(work, 'baseline-' + mode, baseline, method, 'old-' + mode,
              '--with=' + str(empty), '--with=' + str(main), include, *flags)
    assert old[:2] == (1, b'') and b'declarations must precede' in old[2], old
    for first, second, order in ((method, main, 'forward'), (main, method, 'reverse')):
        assert candidate_run(work, order + '-' + mode, first, [empty, second], (include, *flags)) == expected
rows.append(('prior-method', 'exact, old position rejection verified'))

for name in ('late-include', 'late-macro'):
    work = out / name
    work.mkdir()
    src = profile / (name + '.prg')
    for mode, flags in (('native', ()), ('gas', ('--external-as',))):
        for label, compiler in (('base', baseline), ('new', cc)):
            for order, first, second in (('primary', src, empty), ('companion', empty, src)):
                dest = label + '-' + mode + '-' + order
                got = run(work, dest, compiler, first, dest, '--with=' + str(second),
                          '-I' + str(fixtures / 'inc'), *flags)
                assert got[:2] == (1, b'') and b'declarations must precede' in got[2] and not (work / dest).exists(), got
    rows.append((name, 'same-unit late STATIC remains rejected'))

work = out / 'mixed-literal'
work.mkdir()
mixed = profile / 'mixed-literal.prg'
expected = oracle_run(work, 'oracle', mixed)
assert expected == (0, b'\nsaved          7         11', b''), expected
for mode, flags in (('native', ()), ('gas', ('--external-as',))):
    assert candidate_run(work, mode, mixed, [], flags) == expected
rows.append(('mixed-literal', 'scalar literal cell store remains exact'))

# No opt-in: retain both behavior and emitted assembly of the historical mode.
for case, names in (('legacy-cross-unit', ['old-scope-a', 'old-scope-b']),
                    ('local-shadow', ['shadow-a']), ('numeric-copy', ['number'])):
    work = out / case
    work.mkdir()
    main, *companions = (profile / (name + '.prg') for name in names)
    argv = ['--with=' + str(unit) for unit in companions]
    for mode, flags in (('native', ()), ('gas', ('--external-as',))):
        old = run(work, 'baseline-' + mode + '-build', baseline, main, 'old-' + mode, *argv, *flags)
        assert old[0] == 0 and not old[2], old
        expected = run(work, 'baseline-' + mode + '-run', work / ('old-' + mode))
        got = candidate_run(work, 'candidate-' + mode, main, companions, extra=flags)
        assert got == expected and got[0] == 0 and not got[2], (case, mode, got, expected)
    for key, compiler in (('before', baseline), ('after', cc)):
        assert run(work, 'asm-' + key, compiler, main, key + '.s', *argv)[0] == 0
    assert (work / 'before.s').read_bytes() == (work / 'after.s').read_bytes(), case
    rows.append((case, 'exact channels in both modes and unchanged assembly'))

# A source need not mention the string slot to reach a persistent sink.
for case, names, diag in [
    *((name, [name], b'requires a scalar literal') for name in
      ('direct', 'local', 'getter', 'local-via-copy', 'local-via-getter', 'persistent-array-via-getter')),
    ('mixed-cell', ['mixed-cell'], b'requires a scalar literal'),
    ('mixed-inline', ['mixed-inline'], b'excludes persistent aliases'),
    ('persistent-alias', ['closed-alias'], b'excludes persistent aliases'),
    ('cross-unit-sink', ['closed-sink', 'empty-unit', 'closed-owner'], b'requires a scalar literal'),
    ('cross-unit-sink-reverse', ['closed-owner', 'empty-unit', 'closed-sink'], b'requires a scalar literal'),
]:
    work = out / case
    work.mkdir()
    main, *companions = (profile / (name + '.prg') for name in names)
    argv = ['--with=' + str(unit) for unit in companions]
    for mode, flags in (('native', ()), ('gas', ('--external-as',))):
        got = run(work, 'candidate-' + mode, cc, main, 'rejected', *argv, *flags)
        assert got[:2] == (1, b'') and diag in got[2] and not (work / 'rejected').exists(), (case, got)
    rows.append((case, 'rejected before emission in both modes'))

# Named boundaries: every out-of-contract shape keeps its rejection.
NEGATIVES = {
    'neg-alias': b'outside this increment',
    'neg-capture': b'owned/container/inline-effect',
    'neg-array': b'module STATIC NIL scalar cannot store an array',
    'neg-computed': b'persistent tagged STATIC currently stores',
    'neg-borrowed': b'persistent tagged STATIC currently stores',
    'neg-local-persistent': b'persistent tagged STATIC currently stores',
    'neg-persistent-copy': b'closed module STATIC string profile',
    'neg-same-name': b'same-named cross-unit statics',
    'neg-late': b'module STATIC declarations must precede',
    'neg-cross-ref': b'undefined variable `uone`',
}
SOURCES = {
    'neg-alias': ('STATIC s\nPROCEDURE Main()\n   SetIt( @s )\n   ? s\n   RETURN\nPROCEDURE SetIt( r )\n   r := "zz"\n   RETURN\n', ()),
    'neg-capture': ('STATIC s\nPROCEDURE Main()\n   LOCAL b\n   s := "a"\n   b := {|| s }\n   ? Eval( b )\n   RETURN\n', ()),
    'neg-array': ('STATIC s\nPROCEDURE Main()\n   s := { 1, 2 }\n   ? s\n   RETURN\n', ()),
    'neg-computed': ('STATIC s\nPROCEDURE Main()\n   s := Upper( "abc" )\n   ? s\n   RETURN\n', ()),
    'neg-borrowed': ('STATIC s\nPROCEDURE Main()\n   s := ValType( 3 )\n   ? s\n   RETURN\n', ()),
    'neg-local-persistent': ('PROCEDURE Main()\n   STATIC slot\n   slot := "literal"\n   ? slot\n   RETURN\n', ()),
    'neg-persistent-copy': ('STATIC s\nPROCEDURE Main()\n   STATIC slot\n   s := "first"\n   slot := s\n   s := "other"\n   ? slot\n   RETURN\n', ()),
    'neg-same-name': ('STATIC x\nPROCEDURE Main()\n   x := 1\n   B_F()\n   RETURN\n', ('STATIC x\nPROCEDURE B_F()\n   x := "bee"\n   RETURN\n',)),
    'neg-late': ('PROCEDURE Main()\n   ? "m"\n   RETURN\nSTATIC late\n', ()),
    'neg-cross-ref': ('STATIC uOne\nPROCEDURE Main()\n   uOne := 7\n   B_G()\n   RETURN\n', ('STATIC unrelated := 2\nPROCEDURE B_G()\n   ? uOne\n   RETURN\n',)),
}
for name, (main_src, with_srcs) in SOURCES.items():
    work = out / name
    work.mkdir()
    main = work / 'main.prg'
    main.write_text(main_src)
    withs = []
    for i, wsrc in enumerate(with_srcs):
        w = work / ('with%d.prg' % i)
        w.write_text(wsrc)
        withs.append(w)
    got = run(work, 'candidate-build', cc, main, 'rejected',
              *('--with=' + str(w) for w in withs))
    assert got[0] == 1 and got[1] == b'' and got[2].startswith(b'error: ') and NEGATIVES[name] in got[2] \
        and not (work / 'rejected').exists(), (name, got)
    rows.append((name, NEGATIVES[name].decode()))

# Non-Linux targets keep the existing gate for NIL persistent slots.
work = out / 'neg-windows'
work.mkdir()
got = run(work, 'candidate-build', cc, fixtures / 'life1.prg', 'rejected', '--target=windows')
assert got[0] == 1 and b'require ordinary Linux' in got[2] and not (work / 'rejected').exists(), got
rows.append(('neg-windows', 'ordinary-Linux gate unchanged'))

# Exit cleanup: the test-only balance guard after the persistent cleanup +
# string-cache flush anchor must see a zero allocation balance, byte-exact
# output (same technique as tests/module-static-owned/check_memory.py).
for name in ('life1', 'life4', 'life5', 'life7'):
    work = out / ('mem-' + name)
    work.mkdir()
    emit = run(work, 'emit', cc, fixtures / (name + '.prg'), 'checked.s', '--instrument', '--no-prune')
    assert emit[0] == 0, (name, emit)
    text = (work / 'checked.s').read_text()
    anchor = '    call hbc_persistent_cleanup\n    call hbc_str_cache_flush\n'
    assert text.count(anchor) == 1, name
    tail = text[text.index(anchor):text.index(anchor) + 200]
    if '    call hbc_arena_flush\n' in tail:
        anchor += '    call hbc_arena_flush\n'
    guard = ('    mov hbc_mem_allocs(%rip), %rax\n    sub hbc_mem_frees(%rip), %rax\n'
             '    test %rax, %rax\n    je .Lprobe_zero\n'
             '    mov $60, %eax\n    mov $99, %edi\n    syscall\n.Lprobe_zero:\n')
    (work / 'checked.s').write_text(text.replace(anchor, anchor + guard))
    for i, cmd in enumerate((('as', '--64', '-o', 'checked.o', 'checked.s'),
                             ('ld', '-s', '-o', 'checked', 'checked.o'))):
        linked = run(work, 'link%d' % i, *cmd)
        assert linked[0] == 0, (name, linked)
    ran = run(work, 'run', work / 'checked')
    expected = oracle_run(work, 'oracle', fixtures / (name + '.prg'))
    assert ran == expected and ran[0] == 0, (name, ran, expected)
    rows.append(('mem-' + name, 'zero balance, exact output'))

(out / 'results.json').write_text(json.dumps(
    {'compiler_sha256': sha(cc), 'rows': [{'case': c, 'result': r} for c, r in rows]}, indent=2) + '\n')
for case, result in rows:
    print('PASS', case, '(' + result + ')', flush=True)
print(len(rows), '/', len(rows), 'statics-pair-linux')
