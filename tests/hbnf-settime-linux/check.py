#!/usr/bin/env python3
"""Compare the native time fallback with the pinned Harbour implementation."""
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


original = ct / 'tests/settime.prg'
upstream = ct / 'settime.c'
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
assert sha(original) == next(r['sha256'] for r in inv['files'] if r['path'] == str(original.relative_to(core)))
assert sha(upstream) == '81ce5cf85681344d9b2de4e4aa7ba07dc58216768ed0a27251cb8fc94d9a97f5'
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
    assert r[:2] == (1, b'') and b'unknown function `ft_settime`' in r[2] and not (w / 'blocked').exists(), r
    r = run(w, label + '-build', cc, original, label, '--target=linux', *flags)
    assert r[0] == 0, r

for zone in ('UTC', 'Europe/Madrid', 'Pacific/Kiritimati'):
    for argv in [[], ['07:08:09'], [''], ['invalid'], ['23:59:59']]:
        for binary in ('oracle', 'direct', 'gas'):
            tag = zone.replace('/', '-') + '-' + (repr(argv).encode().hex()) + '-' + binary
            start = time.time_ns()
            r = run(w, tag, './' + binary, *argv, overrides={'TZ': zone})
            stop = time.time_ns()
            assert 0 <= stop - start < 15_000_000_000, (tag, start, stop)
            seconds = range(start // 10**9, stop // 10**9 + 1)
            clock = [datetime.fromtimestamp(sec, ZoneInfo(zone)).strftime('%H:%M:%S') for sec in seconds]
            want = set()
            for i, first in enumerate(clock):
                for last in clock[i:]:
                    chosen = argv[0] if argv else first
                    want.add(f'\nSetting time to: {chosen}...\nTime is now: {last}'.encode())
            assert r[0] == 0 and r[2] == b'' and r[1] in want, (tag, r, want)
            rows.append(dict(case='original', mode=binary, zone=zone, argv=argv, begin_ns=start, end_ns=stop,
                             bytes=r[1].decode()))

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
        assert want[1] == b'\nclock argument interrupted'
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
     '-ldflag=-Wl,--wrap=HB_FUN_FT_SETTIME', source, unit, '-ooracle'),
    ('extension', 'gcc', '-O2', '-I' + str(repo / 'extend'), '-c', unit, '-o', 'extension.o'),
    ('bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', '-I' + str(repo / 'extend'),
     '-c', repo / 'extend' / 'hbhbr.c', '-o', 'bridge.o'),
)
for label, *argv in commands:
    result = run(w, label, *argv)
    assert result[0] == 0, (label, result)
want = run(w, 'oracle-run', './oracle')
assert want == (0, b'\n       413', b'')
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
    ('argument', '? ft_settime(17)', '', [], b'one string'),
    ('extra', '? ft_settime(NIL, NIL)', '', [], b'one string'),
    ('dyn', 'local v\n ? ft_settime(v)', '', [], b'one string'),
    ('windows', '? ft_settime()', '', ['--target=windows'], b'requires native Linux'),
    ('macho', '? ft_settime()', '', ['--target=macho'], b'requires native Linux'),
    ('llvm', '? ft_settime()', '', ['--experimental-llvm'], b'requires native Linux'),
    ('thread', 'local worker := hb_threadStart(@Run())\n ? ft_settime()', 'function Run()\n return 1', [], b'requires native Linux'),
    ('macro', 'private expr := "4"\n ? &expr, ft_settime()', '', [], b'requires native Linux'),
]:
    source = w / (tag + '.prg')
    source.write_text('procedure Main()\n ' + body + '\n return\n' + suffix + '\n')
    r = run(w, tag, cc, source, 'blocked', '--target=linux', *flags)
    assert r[:2] == (1, b'') and diagnostic in r[2] and not (w / 'blocked').exists(), (tag, r)
    rows.append(dict(case=tag, eq='named-rejection'))

default = 'x := iif(x == NIL, Time(), x)'
for tag, prefix, body, suffix in [
    ('late-default', '? "first"', default, ''),
    ('second-write', '', default + '\n x := 17', ''),
    ('borrow', '', default + '\n hb_default(@x, "19040101")', ''),
    ('capture', '', default + '\n local b := {|| x}', ''),
    ('shadow-clock', '', default, 'function Time()\n return "fake clock"'),
    ('shadow-iif', '', default, 'function Iif(a,b,c)\n return c'),
    ('raw-argv', '', '', ''),
]:
    source = w / (tag + '.prg')
    source.write_text('procedure Main(x)\n ' + prefix + '\n ' + body
                      + '\n ? ft_settime(x)\n return\n' + suffix + '\n')
    r = run(w, tag, cc, source, 'blocked', '--target=linux')
    assert r[:2] == (1, b'') and (b'one string' in r[2] or (tag == 'capture' and b'codeblock captures' in r[2])) and not (w / 'blocked').exists(), (tag, r)
    rows.append(dict(case=tag, eq='argv-exception-not-selected'))

balance = w / 'balanced.prg'
balance.write_text('procedure Main()\n local before := hb_memcheck()\n RepeatClock()\n'
                   ' ? hb_memcheck() - before\n return\nprocedure RepeatClock()\n local k\n'
                   ' for k := 1 to 300\n  if ft_settime(Upper("owned temporary"))\n'
                   '   ? "incorrect true"\n  endif\n next\n return\n')
for backend, flags in backends:
    binary = 'balance-' + backend
    r = run(w, binary + '-build', cc, balance, binary, '--target=linux', '--instrument', *flags)
    assert r[0] == 0, (binary, r)
    assert run(w, binary + '-run', './' + binary) == (0, b'\n         0', b'')
    rows.append(dict(case='allocation balance', mode=backend, outstanding=0))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    upstream_dependency=sha(upstream), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
