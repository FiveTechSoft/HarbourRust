#!/usr/bin/env python3
"""Fresh differential for the Linux hbnf system-memory fallback with pinned unmodified Harbour dependency."""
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


original = ct / 'tests/sysmem.prg'
unit = ct / 'sysmem.prg'
inventory = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for src in (original, unit):
    item = next((r for r in inventory['files'] if r['path'] == str(src.relative_to(core))), None)
    if item is not None:
        assert sha(src) == item['sha256']
assert sha(unit) == '5e24fd37a9c1cac62d56aaa4219ec5286644594081f09c3f28497662b11d2383'
assert sha(original) == '406f4f6e6ccb7df3032b0388b5ef960a5b899dc6c4c6c812dbd3c1cbf38978e2'
backends = [('direct', []), ('gas', ['--external-as'])]
rows = []
for name, src in [('original', original), ('shape', here / 'shape.prg'), ('shadow', here / 'shadow.prg')]:
    w = out / name
    w.mkdir()
    oracle_src = src
    if name == 'original':
        oracle_src = w / 'legacy_driver.prg'
        oracle_src.write_bytes(src.read_bytes())
        assert sha(oracle_src) == sha(original)
    assert run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', oracle_src,
               *([unit] if name != 'shadow' else []), '-ooracle')[0] == 0
    want = run(w, 'oracle-run', './oracle')
    assert want[0] == 0 and want[2] == b''
    if name == 'original':
        assert want[1] == b'\nConventional memory:       9999K installed'
    for label, flags in backends:
        assert run(w, label + '-compile', cc, src, label, *flags, '--target=linux')[0] == 0
        assert run(w, label + '-execute', './' + label) == want
        rows.append((name, label, 'oracle-exact'))
        control = run(w, label + '-old-compile', baseline, src, 'old-' + label, '--target=linux', *flags)
        if name == 'shadow':
            assert control[0] == 0 and run(w, label + '-old-execute', './old-' + label) == want
        else:
            assert control[:2] == (1, b'') and b'unknown function `ft_sysmem`' in control[2]
        rows.append((name, label, 'baseline-control'))
        if name == 'original':
            for prefix, compiler in [('old', baseline), ('new', cc)]:
                exe = prefix + '-linked-' + label
                assert run(w, exe + '-compile', compiler, src, exe, '--target=linux', *flags,
                           '--with=' + str(unit), '-I', core / 'include')[0] == 0
                assert run(w, exe + '-execute', './' + exe) == want
                rows.append((name, exe, 'explicit-link-oracle-exact'))

w = out / 'external'
w.mkdir()
inc = '-I' + str(repo / 'extend')
assert run(w, 'build-function', 'gcc', '-O2', inc, '-c', here / 'extension.c', '-o', 'function.o')[0] == 0
assert run(w, 'build-bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', inc,
           '-c', repo / 'extend/hbhbr.c', '-o', 'bridge.o')[0] == 0
for label, compiler in [('old', baseline), ('new', cc)]:
    asm = label + '.s'
    obj = label + '.o'
    assert run(w, label + '-emit', compiler, here / 'extern.prg', asm, '--target=linux')[0] == 0
    assert run(w, label + '-assemble', 'as', '-o', obj, asm)[0] == 0
    assert run(w, label + '-link', 'ld', '-o', label, obj, 'function.o', 'bridge.o')[0] == 0
    assert run(w, label + '-execute', './' + label) == (0, b'\n      4321', b'')
    rows.append(('external', label, 'actual existing bridge'))
assert (w / 'old.s').read_bytes() == (w / 'new.s').read_bytes()

w = out / 'limits'
w.mkdir()
for name, decl, code, appendix, flags in [
    ('extra', '', ' ? ft_sysmem(123)', '', []),
    ('byref', ' local n := 1', ' ? ft_sysmem(@n)', '', []),
    ('macro', ' private name := "FT_SYSMEM()"', ' ? &name\n ? ft_sysmem()', '', []),
    ('thread', '', ' ? hb_threadSelf() == hb_threadSelf()\n ? ft_sysmem()', '', []),
    ('dynamic', ' local name := "ft_sysmem"', ' ? hb_ExecFromArray(name, {})', '', []),
    ('hbmem-external', 'external memory', ' ? ft_sysmem()', '', []),
    ('hbmem-local', '', ' ? ft_sysmem()', 'function Memory(v)\n return 17 + v\n', []),
    ('windows', '', ' ? ft_sysmem()', '', ['--target=windows']),
    ('macho', '', ' ? ft_sysmem()', '', ['--target=macho']),
    ('llvm', '', ' ? ft_sysmem()', '', ['--experimental-llvm']),
]:
    src = w / (name + '.prg')
    pre = decl if decl.startswith('external') else ''
    start = decl if not pre else ''
    src.write_text(pre + '\nprocedure Main()\n' + start + '\n' + code + '\n return\n' + appendix)
    result = run(w, name + '-base', baseline, src, name + '.s', *flags)
    assert result[:2] == (1, b''), (name, result)
    assert run(w, name + '-candidate', cc, src, name + '.s', *flags) == result
    assert not (w / (name + '.s')).exists()
    rows.append((name, 'outside fallback', 'baseline-exact rejection'))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline),
    hbmk2=sha(hbmk2), unit=sha(unit), original=sha(original), rows=rows), indent=2) + '\n')
print(f'PASS {len(rows)} records')
