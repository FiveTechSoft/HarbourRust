#!/usr/bin/env python3
"""Compare the native date fallback with the pinned Harbour implementation."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import time
from datetime import datetime
from zoneinfo import ZoneInfo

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


original = ct / 'tests/setdate.prg'
upstream = ct / 'setdate.c'
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
assert sha(original) == next(r['sha256'] for r in inv['files'] if r['path'] == str(original.relative_to(core)))
assert sha(upstream) == '38fe214632f26e57df3e171dba4380aa9481df80cb214e0bbcac4e3b80928757'
backends = [('direct', []), ('gas', ['--external-as'])]
rows = []
w = out / 'original'
w.mkdir()
entry = w / 'date_driver.prg'
entry.write_bytes(original.read_bytes())
assert sha(entry) == sha(original)
r = run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', entry, upstream, '-ooracle')
assert r[0] == 0, r
for label, flags in backends:
    r = run(w, label + '-base', baseline, original, 'blocked', '--target=linux', *flags)
    assert r[:2] == (1, b'') and b'unknown function `ft_setdate`' in r[2] and not (w / 'blocked').exists(), r
    r = run(w, label + '-build', cc, original, label, '--target=linux', *flags)
    assert r[0] == 0, r

for zone in ('UTC', 'Europe/Madrid', 'Pacific/Kiritimati'):
    for argv in [[], ['20010203'], [''], ['invalid'], ['2000022901']]:
        for binary in ('oracle', 'direct', 'gas'):
            tag = zone.replace('/', '-') + '-' + (repr(argv).encode().hex()) + '-' + binary
            start = time.time_ns()
            r = run(w, tag, './' + binary, *argv, overrides={'TZ': zone})
            stop = time.time_ns()
            from_date, through_date = [datetime.fromtimestamp(ns / 1e9, ZoneInfo(zone)).date()
                                       for ns in (start, stop)]
            assert 0 <= stop - start < 30_000_000_000, (tag, start, stop)
            days = sorted({from_date, through_date})
            expected = set()
            for first in days:
                for last in days:
                    if last < first:
                        continue
                    chosen = first.strftime('%Y%m%d') if not argv else argv[0]
                    expected.add(f'\nSetting date to: {chosen}...\nToday is now: {last:%Y-%m-%d}'.encode())
            assert r[0] == 0 and r[2] == b'' and r[1] in expected, (tag, r, expected)
            rows.append(dict(case='original', mode=binary, zone=zone, argv=argv, begin_ns=start, end_ns=stop,
                             bytes=r[1].decode(), dates=[d.isoformat() for d in days]))

for name in ('effects', 'break', 'shadow'):
    w = out / name
    w.mkdir()
    source = here / (name + '.prg')
    r = run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', source,
            *([] if name == 'shadow' else [upstream]), '-ooracle')
    assert r[0] == 0, (name, r)
    want = run(w, 'oracle-run', './oracle')
    assert want[0] == 0 and not want[2], (name, want)
    if name == 'effects':
        assert want[1].count(b'argument once') == 1
    if name == 'break':
        assert want[1] == b'\ncaught'
    for mode, flags in backends:
        r = run(w, mode + '-build', cc, source, mode, '--target=linux', *flags)
        assert r[0] == 0 and run(w, mode + '-run', './' + mode) == want, (name, mode, r)
        rows.append(dict(case=name, mode=mode, eq='oracle'))
        if name == 'shadow':
            r = run(w, mode + '-base', baseline, source, 'base-' + mode, '--target=linux', *flags)
            assert r[0] == 0 and run(w, mode + '-base-run', './base-' + mode) == want

w = out / 'external'
w.mkdir()
source, unit = here / 'extend.prg', here / 'extension.c'
commands = (
    ('oracle-build', hbmk2, '-q0', '-gtstd', '-cflag=-DORACLE_WRAP', '-cflag=-include', '-cflag=hbapi.h',
     '-ldflag=-Wl,--wrap=HB_FUN_FT_SETDATE', source, unit, '-ooracle'),
    ('extension', 'gcc', '-O2', '-I' + str(repo / 'extend'), '-c', unit, '-o', 'extension.o'),
    ('bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', '-I' + str(repo / 'extend'),
     '-c', repo / 'extend' / 'hbhbr.c', '-o', 'bridge.o'),
)
for label, *argv in commands:
    result = run(w, label, *argv)
    assert result[0] == 0, (label, result)
want = run(w, 'oracle-run', './oracle')
assert want == (0, b'\n       282', b'')
for label, compiler in [('baseline', baseline), ('candidate', cc)]:
    for suffix, command in [('compile', [compiler, source, label + '.s', '--target=linux']),
                            ('assemble', ['as', '-o', label + '.o', label + '.s']),
                            ('link', ['ld', '-o', label, label + '.o', 'extension.o', 'bridge.o'])]:
        result = run(w, label + '-' + suffix, *command)
        assert result[0] == 0, (label, suffix, result)
    assert run(w, label + '-run', './' + label) == want
    rows.append(dict(case='external', mode=label, eq='oracle'))

w = out / 'boundaries'
w.mkdir()
for tag, body, suffix, flags, diagnostic in [
    ('argument', '? ft_setdate("bad")', '', [], b'one typed Date'),
    ('extra', '? ft_setdate(NIL, NIL)', '', [], b'one typed Date'),
    ('dyn', 'local v\n ? ft_setdate(v)', '', [], b'one typed Date'),
    ('windows', '? ft_setdate()', '', ['--target=windows'], b'requires native Linux'),
    ('macho', '? ft_setdate()', '', ['--target=macho'], b'requires native Linux'),
    ('llvm', '? ft_setdate()', '', ['--experimental-llvm'], b'requires native Linux'),
    ('thread', 'local worker := hb_threadStart(@Run())\n ? ft_setdate()', 'function Run()\n return 1', [], b'requires native Linux'),
    ('macro', 'private expr := "4"\n ? &expr, ft_setdate()', '', [], b'requires native Linux'),
]:
    source = w / (tag + '.prg')
    source.write_text('procedure Main()\n ' + body + '\n return\n' + suffix + '\n')
    r = run(w, tag, cc, source, 'blocked', '--target=linux', *flags)
    assert r[:2] == (1, b'') and diagnostic in r[2] and not (w / 'blocked').exists(), (tag, r)
    rows.append(dict(case=tag, eq='named-rejection'))

base_default = 'x := iif(x == NIL, DToS(Date()), x)'
for tag, before, after, suffix in [
    ('bad-mask-prefix', 'Set(5, 1920)', '', ''),
    ('call-prefix', 'n := 41', '', ''),
    ('other-write', '', 'x := 17', ''),
    ('borrow', '', 'hb_default(@x, "19040101")', ''),
    ('shadow-set', 'Set(4, "yyyy-mm-dd")', '', 'function Set(a,b)\n return 0'),
    ('shadow-iif', '', '', 'function Iif(a,b,c)\n return c'),
    ('shadow-dtos', '', '', 'function DToS(d)\n return "19040101"'),
    ('shadow-date', '', '', 'function Date()\n return hb_stod("19040101")'),
    ('capture', '', 'local b := {|| x}', ''),
    ('late-default', '? "before"', '', ''),
]:
    source = w / (tag + '.prg')
    source.write_text('procedure Main(x)\n ' + (('local n\n ' if tag == 'call-prefix' else '') + before)
                      + '\n ' + base_default + '\n ' + after + '\n ? hb_stod(x)\n return\n' + suffix + '\n')
    base = run(w, tag + '-base', baseline, source, 'blocked', '--target=linux')
    r = run(w, tag, cc, source, 'blocked', '--target=linux')
    assert r[:2] == (1, b'') and r == base and not (w / 'blocked').exists(), (tag, r, base)
    rows.append(dict(case=tag, eq='baseline-rejection'))

source = w / 'argv-control.prg'
source.write_text('procedure Main(a,b)\n ? DToS(hb_stod(a)), DToS(hb_stod(b))\n return\n')
for backend, flags in backends:
    for mode, compiler in [('base', baseline), ('candidate', cc)]:
        binary = mode + '-' + backend
        r = run(w, binary + '-argv-build', compiler, source, binary, '--target=linux', *flags)
        assert r[0] == 0, (binary, r)
    for idx, parameters in enumerate([(), ('19000101',), ('20000229', 'invalid')]):
        want = run(w, f'old-argv-{backend}-{idx}', './base-' + backend, *parameters)
        r = run(w, f'new-argv-{backend}-{idx}', './candidate-' + backend, *parameters)
        assert r == want and r[0] == 0 and not r[2], (backend, parameters, r, want)
        rows.append(dict(case='untouched-argv', mode=backend, argv=parameters, eq='baseline'))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    upstream_dependency=sha(upstream), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
