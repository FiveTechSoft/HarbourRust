#!/usr/bin/env python3
"""Check the Linux hbnf login fallback against the unchanged upstream modules."""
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
cc, baseline, hbmk2, core, out = [getattr(args, k).resolve() for k in
                                ('compiler', 'baseline', 'hbmk2', 'core', 'output')]
here = Path(__file__).resolve().parent
repo = here.parents[1]

out.mkdir()
ct = core / 'contrib/hbnf'
env = dict(os.environ, LC_ALL='C')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(work, task, *argv):
    cmd = [str(v) for v in argv]
    (work / (task + '.command.json')).write_text(json.dumps(cmd) + '\n')
    result = subprocess.run(cmd, cwd=work, env=env, capture_output=True,
                            timeout=30, stdin=subprocess.DEVNULL)
    record = (result.returncode, result.stdout, result.stderr)
    for field, value in zip(('rc', 'stdout', 'stderr'), (str(record[0]).encode(), *record[1:])):
        (work / (task + '.' + field)).write_bytes(value)
    return record


upstream = [ct / name for name in ('nwuid.prg', 'cint86.c', 'nwlstat.prg', 'support.c')]
original = ct / 'tests/nwuid.prg'
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for source in [original, upstream[0], upstream[2]]:
    assert sha(source) == next(r['sha256'] for r in inv['files'] if r['path'] == str(source.relative_to(core)))
for name, fingerprint in {
    'cint86.c': '656cfc4c8e8bb3754c5c48ae406080d9db192186c4cdf3eebfc5b38e9194e24d',
    'support.c': '0e7c565200f0114f21522a7ca74d8d13b37d14485da8d9bca823cf342a69dc93',
    'ftint86.ch': 'e31aa5f1383451e039796cd2960071c2488ec296630680890b278d1731f1cb3a',
}.items():
    assert sha(ct / name) == fingerprint

rows = []
for name, source in [('original', original), ('typed', here / 'typed.prg'), ('shadow', here / 'shadow.prg')]:
    w = out / name
    w.mkdir()
    oracle_src = source
    if name == 'original':
        oracle_src = w / 'upstream_driver.prg'
        oracle_src.write_bytes(source.read_bytes())
        assert sha(oracle_src) == sha(source)
    build = run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', '-i' + str(ct), oracle_src,
                *(upstream if name != 'shadow' else []), '-ooracle')
    assert build[0] == 0, (name, build)
    want = run(w, 'oracle-run', './oracle')
    assert want[0] == 0 and not want[2], (name, want)
    if name == 'original':
        assert want[1] == b'\nI am: []\n' + b'-' * 21, want
    for backend, flags in [('direct', []), ('gas', ['--external-as'])]:
        result = run(w, backend + '-build', cc, source, backend, '--target=linux', *flags)
        assert result[0] == 0, (name, backend, result)
        assert run(w, backend + '-run', './' + backend) == want, (name, backend)
        rows.append((name, backend, 'oracle-exact'))
        base = run(w, backend + '-base', baseline, source, 'base-' + backend, '--target=linux', *flags)
        if name == 'shadow':
            assert base[0] == 0 and run(w, backend + '-base-run', './base-' + backend) == want
        else:
            assert base[:2] == (1, b'') and b'unknown function `ft_nwuid`' in base[2], (name, base)
            assert not (w / ('base-' + backend)).exists()
        rows.append((name, backend, 'base-control'))

w = out / 'external'
w.mkdir()
source, unit = here / 'extern.prg', here / 'extension.c'
commands = (
    ('oracle-build', hbmk2, '-q0', '-gtstd', '-cflag=-DORACLE_WRAP', '-cflag=-include', '-cflag=hbapi.h',
     '-ldflag=-Wl,--wrap=HB_FUN_FT_NWUID', source, unit, '-ooracle'),
    ('extension', 'gcc', '-O2', '-I' + str(repo / 'extend'), '-c', unit, '-o', 'extension.o'),
    ('bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', '-I' + str(repo / 'extend'),
     '-c', repo / 'extend' / 'hbhbr.c', '-o', 'bridge.o'),
)
for label, *argv in commands:
    result = run(w, label, *argv)
    assert result[0] == 0, (label, result)
want = run(w, 'oracle-run', './oracle')
assert want == (0, b'\n       242', b'')
for label, compiler in [('baseline', baseline), ('candidate', cc)]:
    for suffix, command in [('compile', [compiler, source, label + '.s', '--target=linux']),
                            ('assemble', ['as', '-o', label + '.o', label + '.s']),
                            ('link', ['ld', '-o', label, label + '.o', 'extension.o', 'bridge.o'])]:
        result = run(w, label + '-' + suffix, *command)
        assert result[0] == 0, (label, suffix, result)
    assert run(w, label + '-run', './' + label) == want
    rows.append(('external', label, 'oracle-exact'))

w = out / 'boundaries'
w.mkdir()
for label, declaration, expr, flags, diagnostic in [
    ('extra', '', 'ft_nwuid(1, 2)', [], b'one I64 literal or variable'),
    ('string', '', 'ft_nwuid("invalid")', [], b'one I64 literal or variable'),
    ('float', '', 'ft_nwuid(0.5)', [], b'one I64 literal or variable'),
    ('float-var', 'local value := 0.5', 'ft_nwuid(value)', [], b'one I64 literal or variable'),
    ('dyn', 'local value', 'ft_nwuid(value)', [], b'one I64 literal or variable'),
    ('effect', 'local n := 1', 'ft_nwuid(++n)', [], b'one I64 literal or variable'),
    ('call', '', 'ft_nwuid(Len("abc"))', [], b'one I64 literal or variable'),
    ('byref', 'local n := 1', 'ft_nwuid(@n)', [], b'one I64 literal or variable'),
    ('windows', '', 'ft_nwuid(4)', ['--target=windows'], b'requires native Linux'),
    ('llvm', '', 'ft_nwuid(4)', ['--experimental-llvm'], b'requires native Linux'),
    ('macho', '', 'ft_nwuid(4)', ['--target=macho'], b'requires native Linux'),
    ('macro', 'private tag := "1"', '&tag, ft_nwuid(4)', [], b'requires native Linux'),
]:
    source = w / (label + '.prg')
    source.write_text('procedure Main()\n ' + declaration + '\n ? ' + expr + '\n return\n')
    result = run(w, label, cc, source, label, '--target=linux', *flags)
    assert result[:2] == (1, b'') and diagnostic in result[2] and not (w / label).exists(), (label, result)
    rows.append((label, 'direct', 'outside-contract'))

for dep in ('FT_INT86', 'FT_NWLSTAT', '_FT_NWKSTAT', 'HB_BCHAR', 'STRTRAN'):
    source = w / (dep + '.prg')
    source.write_text('procedure Driver()\n local n := 4\n ? ft_nwuid(n)\n return\n')
    for kind in ('source', 'external'):
        provider = w / (dep + '-' + kind + '.prg')
        provider.write_text('function ' + dep + '()\n return 19\n' if kind == 'source' else 'external ' + dep + '\n')
        result = run(w, dep + '-' + kind, cc, source, 'blocked', '--target=linux', '--with=' + str(provider))
        assert result[:2] == (1, b'') and not (w / 'blocked').exists(), (dep, kind, result)
        if b'is reserved by the code generator' in result[2]:
            base = run(w, dep + '-' + kind + '-base', baseline, source, 'blocked',
                       '--target=linux', '--with=' + str(provider))
            assert base == result, (dep, kind, result, base)
            rows.append((dep, kind, 'existing-reserved-name-rejection'))
        else:
            assert b'unknown function `ft_nwuid`' in result[2], (dep, kind, result)
            rows.append((dep, kind, 'fallback-not-selected'))

thread = w / 'thread.prg'
thread.write_text('procedure Main()\n local worker := hb_threadStart(@Run())\n ? ft_nwuid(3)\n return\n'
                  'function Run()\n return 4\n')
result = run(w, 'thread', cc, thread, 'blocked', '--target=linux')
assert result[:2] == (1, b'') and b'requires native Linux' in result[2] and not (w / 'blocked').exists(), result
rows.append(('thread', 'direct', 'outside-contract'))

balance = w / 'balanced.prg'
balance.write_text('procedure Main()\n local before := hb_memcheck()\n Cycle()\n'
                   ' ? hb_memcheck() - before\n return\nprocedure Cycle()\n local i, c\n'
                   ' for i := 1 to 1000\n  c := "label" + ft_nwuid(i)\n'
                   '  c := ft_nwuid(i)\n  if ! Empty(c)\n   ? "unexpected data"\n  endif\n'
                   ' next\n return\n')
for backend, flags in [('direct', []), ('gas', ['--external-as'])]:
    output = 'balance-' + backend
    result = run(w, output + '-build', cc, balance, output, '--target=linux', '--instrument', *flags)
    assert result[0] == 0, (backend, result)
    assert run(w, output + '-run', './' + output) == (0, b'\n         0', b'')
    rows.append(('balanced', backend, 'no-outstanding-allocations'))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    dependencies={p.name: sha(p) for p in upstream}, rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
