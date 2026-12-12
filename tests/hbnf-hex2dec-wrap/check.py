#!/usr/bin/env python3
"""Compare the generated hbnf hex adapter with the pinned Harbour implementation."""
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


def run(work, task, *argv, overrides=None):
    cmd = [str(v) for v in argv]
    (work / (task + '.command.json')).write_text(json.dumps(dict(argv=cmd, env=overrides or {})) + '\n')
    result = subprocess.run(cmd, cwd=work, env={**env, **(overrides or {})}, capture_output=True,
                            timeout=30, stdin=subprocess.DEVNULL)
    record = (result.returncode, result.stdout, result.stderr)
    for field, value in zip(('rc', 'stdout', 'stderr'), (str(record[0]).encode(), *record[1:])):
        (work / (task + '.' + field)).write_bytes(value)
    return record


original = ct / 'tests/hex2dec.prg'
upstream = ct / 'hex2dec.prg'
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for source in (original, upstream):
    assert sha(source) == next(r['sha256'] for r in inv['files'] if r['path'] == str(source.relative_to(core)))
backends = [('direct', []), ('gas', ['--external-as'])]
rows = []
w = out / 'original'
w.mkdir()
entry = w / 'hex_driver.prg'
entry.write_bytes(original.read_bytes())
assert sha(entry) == sha(original)
assert run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', entry, upstream, '-ooracle')[0] == 0
for mode, flags in backends:
    assert run(w, mode + '-build', cc, original, mode, '--target=linux', *flags)[0] == 0
    assert run(w, mode + '-base-build', baseline, original, 'base-' + mode, '--target=linux', *flags)[0] == 0
    assert run(w, mode + '-linked-build', cc, original, 'linked-' + mode,
               '--with=' + str(upstream), '--target=linux', *flags)[0] == 0
cases = ['0', 'F', 'aB', '', '   ', '  d3', '0X14', 'F ', 'fffffffF', '123456789ABcdEF',
         '7FFFFFFFFFFFFFFF', '8000000000000000', 'FFFFFFFFFFFFFFFF', '10000000000000000',
         'F' * 100, 'f' * 1024 + 'z', '-1', '+1', 'A\t', '\nA', '0é']
for i, value in enumerate(cases):
    want = run(w, f'oracle-{i}', './oracle', value)
    assert want[0] == 0 and want[2] == b'', (value, want)
    for mode, _ in backends:
        result = run(w, f'{mode}-{i}', './' + mode, value)
        assert result == want, (mode, value, result, want)
        assert run(w, f'linked-{mode}-{i}', './linked-' + mode, value) == want
        rows.append(dict(case='original', argv=value, backend=mode, eq='oracle and intact linked dependency'))
for mode, _ in backends:
    wrong = run(w, 'base-' + mode + '-overflow', './base-' + mode, 'FFFFFFFFFFFFFFFF')
    assert wrong[0] == 1 and b'integer overflow' in wrong[1], wrong
    rows.append(dict(case='old overflow', backend=mode))

for name in ('effects', 'shadow'):
    w = out / name
    w.mkdir()
    source = here / (name + '.prg')
    assert run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', source,
               *([upstream] if name == 'effects' else []), '-ooracle')[0] == 0
    want = run(w, 'oracle', './oracle')
    assert want[0] == 0 and not want[2]
    if name == 'effects':
        assert want[1].count(b'computed once') == 1
    for mode, flags in backends:
        assert run(w, mode + '-build', cc, source, mode, '--target=linux', *flags)[0] == 0
        assert run(w, mode + '-run', './' + mode) == want
        rows.append(dict(case=name, backend=mode, eq='oracle'))

w = out / 'boundaries'
w.mkdir()
for name, definition, flags in [
    ('external-adapter', 'external ft_hex2dec', []),
    ('external-parser', 'external hb_hextonum', []),
    ('windows', '', ['--target=windows']),
    ('llvm', '', ['--experimental-llvm']),
    ('macho', '', ['--target=macho']),
]:
    source = w / (name + '.prg')
    source.write_text(definition + '\nprocedure Main()\n ? ft_hex2dec("17")\n return\n')
    target = flags if any(flag.startswith('--target=') for flag in flags) else ['--target=linux', *flags]
    before = run(w, name + '-base', baseline, source, 'base.s', *target)
    after = run(w, name + '-candidate', cc, source, 'candidate.s', *target)
    assert before[0] == after[0] and before[2] == after[2], (name, before, after)
    if after[0] == 0:
        assert (w / 'base.s').read_bytes() == (w / 'candidate.s').read_bytes(), name
    rows.append(dict(case=name, eq='baseline'))

for name, body, suffix in [
    ('literal-nil', ' ? ft_hex2dec(NIL)', ''),
    ('omitted', ' ? ft_hex2dec()', ''),
    ('mixed-typed-and-nil', ' ? ft_hex2dec("17")\n ? ft_hex2dec(NIL)', ''),
    ('extra-argument', ' ? ft_hex2dec("17", "18")', ''),
    ('integer', ' ? ft_hex2dec(17)', ''),
    ('by-reference', ' local s := "17"\n ? ft_hex2dec(@s), s', ''),
    ('thread', ' ? hb_threadSelf() == hb_threadSelf()\n ? ft_hex2dec("17")', ''),
    ('macro', ' ? &("2+3")\n ? ft_hex2dec("17")', ''),
    ('source-parser', ' ? ft_hex2dec("17")', 'function HB_HEXTONUM(v)\n return v\n'),
]:
    source = w / (name + '.prg')
    source.write_text('procedure Main()\n' + body + '\n return\n' + suffix)
    for mode, flags in backends:
        before = run(w, f'{name}-{mode}-base', baseline, source, 'probe', '--target=linux', *flags)
        old_binary = (w / 'probe').read_bytes() if before[0] == 0 else None
        old_run = run(w, f'{name}-{mode}-base-run', './probe') if old_binary else None
        after = run(w, f'{name}-{mode}-candidate', cc, source, 'probe', '--target=linux', *flags)
        assert before == after, (name, mode, before, after)
        if old_binary:
            now = run(w, f'{name}-{mode}-candidate-run', './probe')
            assert now == old_run, (name, mode, old_run, now)
            if name in {'literal-nil', 'omitted', 'mixed-typed-and-nil', 'thread', 'macro'}:
                assert (w / 'probe').read_bytes() == old_binary, (name, mode)
        rows.append(dict(case=name, backend=mode, eq='baseline'))
for mode, _ in backends:
    before = run(out / 'original', 'missing-base-' + mode, './base-' + mode)
    after = run(out / 'original', 'missing-' + mode, './' + mode)
    assert before == after and after[0] == 1, (mode, before, after)
    rows.append(dict(case='original missing argv', backend=mode, eq='baseline only'))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    upstream_dependency=sha(upstream), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
