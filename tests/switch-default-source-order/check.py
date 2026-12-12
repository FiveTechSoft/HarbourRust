#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import argparse
from pathlib import Path
import subprocess

p = argparse.ArgumentParser()
for name in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    p.add_argument('--' + name, type=Path, required=True)
a = p.parse_args()
cc, base, hb, core, w = (getattr(a, key).resolve() for key in ('compiler', 'baseline', 'hbmk2', 'core', 'output'))
w.mkdir()
template = Path(__file__).with_name('base.prg').read_text()
limit = b'`case` after `otherwise`'
checked = 0


def run(name, *args):
    q = subprocess.run(args, cwd=w, capture_output=True, timeout=8)
    for suffix, b in [('out', q.stdout), ('err', q.stderr), ('rc', str(q.returncode).encode())]:
        (w / (name + '.' + suffix)).write_bytes(b)
    return q.returncode, q.stdout, q.stderr


def write(name, text):
    path = w / (name + '.prg')
    path.write_text(text)
    return path


def harbour(name, src):
    build = run(name + '-oracle-build', hb, '-q0', '-gtstd', src, '-o' + name + '-oracle')
    return run(name + '-oracle', './' + name + '-oracle') if build[0] == 0 else build


def compile(name, compiler, src, *flags):
    return run(name + '-build', compiler, src, name, '-I', core / 'include', *flags)


one = '  CASE 1\n    ? "one"\n'
other = '  OTHERWISE\n    ? "default"\n'
two = '  CASE 2\n    ? "two"\n'
positives = {
    'middle': (template, [b'1\none\ndefault\ntwo\ndone', b'2\ntwo\ndone', b'0\ndefault\ntwo\ndone']),
    'first-exit': (template.replace(one + other, other + '    EXIT\n' + one), [b'1\none\ntwo\ndone', b'2\ntwo\ndone', b'0\ndefault\ndone']),
    'middle-exit': (template.replace(other, other + '    EXIT\n'), [b'1\none\ndefault\ndone', b'2\ntwo\ndone', b'0\ndefault\ndone']),
    'case-exit': (template.replace(one, one + '    EXIT\n'), [b'1\none\ndone', b'2\ntwo\ndone', b'0\ndefault\ntwo\ndone']),
    'empty-default': (template.replace(other, '  OTHERWISE\n'), [b'1\none\ntwo\ndone', b'0\ntwo\ndone']),
    'literal-qout': (template.replace('? \"default\"', 'QOut( \"default\" )'), [b'1\none\ndefault\ntwo\ndone', b'2\ntwo\ndone', b'0\ndefault\ntwo\ndone']),
    'same-line': (template.replace(one + other + two, '  CASE 1; ? "one"; OTHERWISE; ? "default"; CASE 2; ? "two"\n'), [b'1\none\ndefault\ntwo\ndone', b'2\ntwo\ndone', b'0\ndefault\ntwo\ndone']),
    'min-label': (template.replace('n := 1', 'n := -2147483648').replace('CASE 1', 'CASE -2147483648'),
                  [b'-2147483648\none\ndefault\ntwo\ndone']),
    'max-folded-label': (template.replace('n := 1', 'n := 2147483647').replace('CASE 1', 'CASE 2147483646 + 1'),
                         [b'2147483647\none\ndefault\ntwo\ndone']),
    'large-selector': (template.replace('n := 1', 'n := 4294967297'), [b'4294967297\ndefault\ntwo\ndone']),
    'literal-selector': (template.replace('SWITCH n', 'SWITCH 2'), [b'1\ntwo\ndone', b'2\ntwo\ndone', b'0\ntwo\ndone']),
}
controls = {
    'last': write('last', template.replace(one + other + two, one + two + other)),
    'empty': write('empty', template.replace(one + other + two, '')),
    'stock': core / 'tests' / 'switch.prg',
}
for name, (text, tags) in positives.items():
    src = write(name, text)
    want = harbour(name, src)
    assert want[0] == 0 and not want[2] and all(tag in want[1] for tag in tags), (name, want)
    for mode, flags in [('direct', ()), ('gas', ('--external-as',))]:
        old = compile(name + '-' + mode + '-old', base, src, *flags)
        assert old[:2] == (1, b'') and limit in old[2], (name, old)
        new = name + '-' + mode + '-new'
        assert compile(new, cc, src, *flags)[0] == 0, new
        assert run(new, './' + new) == want, new
        checked += 1
for name, src in controls.items():
    want = harbour(name, src)
    for mode, flags in [('direct', ()), ('gas', ('--external-as',))]:
        for which, compiler in [('old', base), ('new', cc)]:
            tag = name + '-' + mode + '-' + which
            assert compile(tag, compiler, src, *flags)[0] == 0, tag
            assert run(tag, './' + tag) == want, tag
        checked += 1
    for which, compiler in [('old', base), ('new', cc)]:
        assert compile(name + '-' + which + '.s', compiler, src)[0] == 0
    assert (w / (name + '-old.s')).read_bytes() == (w / (name + '-new.s')).read_bytes(), name
    checked += 1

nonmembers = {
    'string': template.replace('SWITCH n', 'SWITCH "a"'),
    'dyn': template.replace('LOCAL n := 0', 'LOCAL n\n  n := 0'),
    'other-label': template.replace('CASE 1', 'CASE "one"'),
    'call': template.replace('SWITCH n', 'SWITCH GetN()') + '\nFUNCTION GetN()\nRETURN 1\n',
    'store': template.replace(other, other + '    n := 7\n'),
    'body-call': template.replace(other, other + '    Touch()\n') + '\nPROCEDURE Touch()\n? \"called\"\nRETURN\n',
    'body-decl': template.replace(other, other + '    LOCAL extra := 7\n'),
    'return': template.replace(other, '  OTHERWISE\n    RETURN\n'),
    'lc': template.replace('? "default"', '?? "default"'),
}
for name, text in nonmembers.items():
    src = write('neg-' + name, text)
    for mode, flags in [('direct', ()), ('gas', ('--external-as',))]:
        old = compile(name + '-' + mode + '-old', base, src, *flags)
        new = compile(name + '-' + mode + '-new', cc, src, *flags)
        assert old[:2] == new[:2] == (1, b'') and old[2] == new[2] and limit in old[2], (name, old, new)
        checked += 1

# The pinned oracle misdispatches some labels outside I32 from variable
# selectors. Newly admitting those programs would expose a preexisting gap.
wide = {
    'c2-large': '2147483648',
    'below-min': '-2147483649',
    'folded-large': '2147483647 + 1',
    'folded-small': '-2147483648 - 1',
}
for name, label in wide.items():
    text = template.replace('CASE 1', 'CASE ' + label)
    src = write(name, text)
    ref = harbour(name, src)
    assert ref[0] == 0 and not ref[2], (name, ref)
    if name == 'c2-large':
        assert b'0\none\ndefault\ntwo\ndone' in ref[1], ref
    for mode, flags in [('direct', ()), ('gas', ('--external-as',))]:
        old = compile(name + '-' + mode + '-old', base, src, *flags)
        new = compile(name + '-' + mode + '-new', cc, src, *flags)
        assert old == new and old[:2] == (1, b'') and limit in old[2], (name, old, new)
        checked += 1
    final_src = write(name + '-final', text.replace(other + two, two + other))
    for mode, flags in [('direct', ()), ('gas', ('--external-as',))]:
        versions = []
        for which, compiler in [('base', base), ('review', cc)]:
            tag = name + '-final-' + mode + '-' + which
            assert compile(tag, compiler, final_src, *flags)[0] == 0, tag
            versions.append(run(tag, './' + tag))
        assert versions[0] == versions[1] and versions[0][0] == 0 and not versions[0][2], (name, versions)
        checked += 1
    for which, compiler in [('base', base), ('review', cc)]:
        assert compile(name + '-final-' + which + '.s', compiler, final_src)[0] == 0
    assert (w / (name + '-final-base.s')).read_bytes() == (w / (name + '-final-review.s')).read_bytes(), name
    checked += 1

for name, text, code in [('duplicate-default', template.replace(other, other + other), b'E0037'),
                         ('duplicate-case', template.replace('CASE 2', 'CASE 1'), b'E0070')]:
    src = write(name, text)
    stock = harbour(name, src)
    assert stock[0] != 0 and code in stock[2], stock
    for mode, flags in [('direct', ()), ('gas', ('--external-as',))]:
        found = compile(name + '-' + mode, cc, src, *flags)
        assert found[:2] == (1, b'') and code in found[2], found
        checked += 1

for name, flags in [('win', ('--target=windows',)), ('mac-intel', ('--target=macho',)),
                    ('mac-arm', ('--target=macho-arm64',)), ('llvm', ('--experimental-llvm',))]:
    old = compile(name + '-old', base, w / 'middle.prg', *flags)
    new = compile(name + '-new', cc, w / 'middle.prg', *flags)
    assert old == new and old[:2] == (1, b'') and limit in old[2], (name, old, new)
    checked += 1
print('PASS', checked)
