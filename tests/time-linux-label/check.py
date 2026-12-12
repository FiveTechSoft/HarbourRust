#!/usr/bin/env python3
"""Test the restored Linux Time label against independently checked clock readings."""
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
for key in ('compiler', 'baseline', 'hbmk2', 'output'):
    cli.add_argument('--' + key, type=Path, required=True)
args = cli.parse_args()
cc, baseline, hbmk2, out = [getattr(args, k).resolve() for k in
                                ('compiler', 'baseline', 'hbmk2', 'output')]
here = Path(__file__).resolve().parent

out.mkdir()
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


rows = []
backends = [('direct', []), ('gas', ['--external-as'])]

for name in ('wall', 'owned', 'shadow'):
    w = out / name
    w.mkdir()
    source = here / (name + '.prg')
    if name == 'shadow':
        # Harbour reserves this name. Check existing HarbourRust behavior only.
        shadow = (0, b'\nuser implementation', b'')
    else:
        build = run(w, 'oracle-build', hbmk2, '-q0', '-gtstd', source, '-ooracle')
        assert build[0] == 0, (name, build)
        for tag, compiler, flags in [('before', baseline, []), ('unpruned', baseline, ['--no-prune']),
                                     ('after', cc, []), ('after-unpruned', cc, ['--no-prune'])]:
            result = run(w, tag + '-assembly', compiler, source, tag + '.s', '--target=linux', *flags)
            assert result[0] == 0, result
        read = lambda tag: (w / (tag + '.s')).read_bytes()
        assert b'call hbc_time_str' in read('before') and b'\nhbc_time_str:\n' not in read('before')
        assert b'\nhbc_tz_off:\n' in read('unpruned') and b'00:00:00.hbc_time_str:' in read('unpruned')
        assert read('after').count(b'\nhbc_time_str:\n') == read('after').count(b'\nhbc_tz_off:\n') == 1
        old_clock = b"# field and ':' separators. A failed clock read formats 00:00:00.hbc_time_str:\n"
        restored = b"# field and ':' separators.\nhbc_time_str:\n"
        assert read('unpruned').count(old_clock) == 1
        assert read('unpruned').replace(old_clock, restored) == read('after-unpruned')
        rows.append(dict(case=name, diagnostic='one valid label and retained TZ dependency'))
    for mode, flags in backends:
        old = run(w, mode + '-base', baseline, source, 'old-' + mode, '--target=linux', *flags)
        if name == 'shadow':
            assert old[0] == 0 and run(w, mode + '-base-run', './old-' + mode) == shadow, (mode, old)
        else:
            assert old[:2] == (1, b'') and b'hbc_time_str' in old[2] and not (w / ('old-' + mode)).exists(), old
            rows.append(dict(case=name, mode=mode, diagnostic='baseline undefined symbol'))
        build = run(w, mode + '-build', cc, source, mode, '--target=linux', *flags)
        assert build[0] == 0, (name, mode, build)
        if name == 'shadow':
            assert run(w, mode + '-run', './' + mode) == shadow
            rows.append(dict(case=name, mode=mode, eq='baseline'))
    if name == 'shadow':
        continue
    for zone in ('UTC', 'Europe/Madrid', 'Asia/Kolkata', 'Pacific/Kiritimati', 'America/New_York'):
        for binary in ('oracle', 'direct', 'gas'):
            tag = zone.replace('/', '-') + '-' + binary
            begin = time.time_ns()
            result = run(w, tag, './' + binary, overrides={'TZ': zone})
            end = time.time_ns()
            assert 0 <= end - begin < 15_000_000_000, (begin, end)
            allowed = {datetime.fromtimestamp(sec, ZoneInfo(zone)).strftime('%H:%M:%S')
                       for sec in range(begin // 10**9, (end // 10**9) + 1)}
            expected = {('\n' + reading if name == 'wall' else '\nC          8 [' + reading + ']').encode()
                        for reading in allowed}
            assert result[0] == 0 and result[2] == b'' and result[1] in expected, (tag, result, expected)
            rows.append(dict(case=name, mode=binary, zone=zone, begin_ns=begin, end_ns=end, bytes=result[1].decode()))

w = out / 'other-targets'
w.mkdir()
for target in ('windows', 'macho', 'macho-arm64'):
    source = here / 'wall.prg'
    first = run(w, target + '-base', baseline, source, target + '-base.s', '--target=' + target)
    second = run(w, target + '-candidate', cc, source, target + '-candidate.s', '--target=' + target)
    assert first[:1] == second[:1] and first[2] == second[2], (target, first, second)
    if first[0] == 0:
        assert (w / (target + '-base.s')).read_bytes() == (w / (target + '-candidate.s')).read_bytes()
    else:
        assert not (w / (target + '-candidate.s')).exists()
    rows.append(dict(case='unchanged-target', target=target, rc=first[0]))

w = out / 'balance'
w.mkdir()
for mode, flags in backends:
    build = run(w, mode + '-build', cc, here / 'balance.prg', mode, '--target=linux', '--instrument', *flags)
    assert build[0] == 0, build
    assert run(w, mode + '-run', './' + mode) == (0, b'\n         0', b'')
    rows.append(dict(case='balance', mode=mode, outstanding=0))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
