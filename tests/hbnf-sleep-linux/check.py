#!/usr/bin/env python3
"""Compare the native single-duration sleep with the pinned Harbour implementation."""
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


original = ct / 'tests/sleep.prg'
upstream = ct / 'sleep.prg'
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
assert sha(original) == next(r['sha256'] for r in inv['files'] if r['path'] == str(original.relative_to(core)))
assert sha(upstream) == '5c92a543263de129b0dd309ac2683debf5d1c37bae47069b0b57fc041a2dd4da'
backends = [('direct', []), ('gas', ['--external-as'])]
rows = []
w = out / 'original'
w.mkdir()
entry = w / 'clock_driver.prg'
entry.write_bytes(original.read_bytes())
assert sha(entry) == sha(original)
r = run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', entry, upstream, '-ooracle')
assert r[0] == 0, r
for label, flags in backends:
    r = run(w, label + '-base', baseline, original, 'blocked', '--target=linux', *flags)
    assert r[:2] == (1, b'') and b'unknown function `ft_sleep`' in r[2] and not (w / 'blocked').exists(), r
    r = run(w, label + '-build', cc, original, label, '--target=linux', *flags)
    assert r[0] == 0, r

for zone in ('UTC', 'Asia/Kolkata', 'Pacific/Kiritimati'):
    for text, minimum, maximum in [('0', 0.0, 1.0), ('-0.125', 0.0, 1.0), ('invalid', 0.0, 1.0),
                                    ('0.12', 0.11, 1.1), ('0.25', 0.24, 1.3)]:
        for binary in ('oracle', 'direct', 'gas'):
            tag = zone.replace('/', '-') + '-' + text + '-' + binary
            start = time.time_ns()
            monotonic = time.monotonic_ns()
            r = run(w, tag, './' + binary, text, overrides={'TZ': zone})
            elapsed = (time.monotonic_ns() - monotonic) / 1e9
            stop = time.time_ns()
            assert minimum <= elapsed <= maximum and 0 <= stop - start < 3_000_000_000, (tag, elapsed)
            clock = [datetime.fromtimestamp(sec, ZoneInfo(zone)).strftime('%H:%M:%S')
                     for sec in range(start // 10**9, stop // 10**9 + 1)]
            want = {f'\nTime is now: {first}\nTime is now: {last}'.encode()
                    for i, first in enumerate(clock) for last in clock[i:]}
            assert r[0] == 0 and r[2] == b'' and r[1] in want, (tag, r, want)
            rows.append(dict(case='original', mode=binary, zone=zone, argv=text, begin_ns=start, end_ns=stop,
                             elapsed_seconds=elapsed, bytes=r[1].decode()))

for name in ('effects', 'shadow'):
    w = out / name
    w.mkdir()
    source = here / (name + '.prg')
    r = run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', source,
            *([] if name == 'shadow' else [upstream]), '-ooracle')
    assert r[0] == 0, (name, r)
    want = run(w, 'oracle-run', './oracle')
    assert want[0] == 0 and not want[2], (name, want)
    if name == 'effects':
        assert want[1].count(b'duration evaluated') == 1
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
     '-ldflag=-Wl,--wrap=HB_FUN_FT_SLEEP', source, unit, '-ooracle'),
    ('extension', 'gcc', '-O2', '-I' + str(repo / 'extend'), '-c', unit, '-o', 'extension.o'),
    ('bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', '-I' + str(repo / 'extend'),
     '-c', repo / 'extend' / 'hbhbr.c', '-o', 'bridge.o'),
)
for label, *argv in commands:
    result = run(w, label, *argv)
    assert result[0] == 0, (label, result)
want = run(w, 'oracle-run', './oracle')
assert want == (0, b'\n       303', b'')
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
    ('argument', '? ft_sleep("bad")', '', [], b'checked number'),
    ('extra', '? ft_sleep(0, 1)', '', [], b'no initial clock'),
    ('noarg', '? ft_sleep()', '', [], b'no initial clock'),
    ('dyn', 'local v\n ? ft_sleep(v)', '', [], b'checked number'),
    ('windows', '? ft_sleep(0)', '', ['--target=windows'], b'requires native Linux'),
    ('macho', '? ft_sleep(0)', '', ['--target=macho'], b'requires native Linux'),
    ('llvm', '? ft_sleep(0)', '', ['--experimental-llvm'], b'requires native Linux'),
    ('thread', 'local worker := hb_threadStart(@Run())\n ? ft_sleep(0)', 'function Run()\n return 1', [], b'requires native Linux'),
    ('macro', 'private expr := "4"\n ? &expr, ft_sleep(0)', '', [], b'requires native Linux'),
    ('shadow-helper', '? ft_sleep(0)', 'function hb_idleSleep(n)\n return 42', [], b'unknown function `ft_sleep`'),
    ('external-helper', '? ft_sleep(0)', 'external hb_idleSleep', [], b'unknown function `ft_sleep`'),
]:
    source = w / (tag + '.prg')
    source.write_text('procedure Main()\n ' + body + '\n return\n' + suffix + '\n')
    r = run(w, tag, cc, source, 'blocked', '--target=linux', *flags)
    assert r[:2] == (1, b'') and diagnostic in r[2] and not (w / 'blocked').exists(), (tag, r)
    rows.append(dict(case=tag, eq='named-rejection'))

control = w / 'idle-control.prg'
control.write_text('procedure Main()\n hb_idleSleep(0)\n ? 173\n return\n')
for backend, flags in backends:
    for label, compiler in [('before', baseline), ('after', cc)]:
        binary = label + '-' + backend
        result = run(w, binary + '-idle-build', compiler, control, binary, '--target=linux', *flags)
        assert result[0] == 0, result
        assert run(w, binary + '-idle-run', './' + binary) == (0, b'\n       173', b'')
    rows.append(dict(case='existing-idle', mode=backend, eq='baseline'))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    upstream_dependency=sha(upstream), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
