#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Pin only clock acquisition, then run the real Time, Date and Seconds."""
import argparse
import datetime as dt
import os
from pathlib import Path
import shutil
import subprocess
from zoneinfo import ZoneInfo

p = argparse.ArgumentParser(description=__doc__)
for option in ('compiler', 'baseline', 'hbmk2', 'output'):
    p.add_argument('--' + option, required=True, type=Path)
a = p.parse_args()
cc, base, hb, w = [getattr(a, name).resolve() for name in ('compiler', 'baseline', 'hbmk2', 'output')]
w.mkdir(parents=True)
src = Path(__file__).resolve().with_name('civil.prg')


def run(label, *command, **overrides):
    env = dict(os.environ, LC_ALL='C')
    for key in ('TZ', 'TZDIR'):
        env.pop(key, None)
    env.update(overrides)
    r = subprocess.run(list(map(str, command)), cwd=w, env=env, capture_output=True, timeout=20)
    for part, value in [('rc', str(r.returncode).encode()), ('stdout', r.stdout), ('stderr', r.stderr)]:
        (w / (label + '.' + part)).write_bytes(value)
    assert r.returncode == 0 and not r.stderr, (label, r)
    return r.stdout


hook = w / 'fixedclock.c'
hook.write_text(r'''
#include <stdlib.h>
#include <time.h>
#include <sys/time.h>
static time_t instant(void) { return strtoll(getenv("HBC_PROBE_EPOCH"), 0, 10); }
int gettimeofday(struct timeval *value, void *zone) {
    (void) zone;
    value->tv_sec = instant();
    value->tv_usec = 0;
    return 0;
}
time_t time(time_t *out) {
    time_t t = instant();
    if (out) *out = t;
    return t;
}
int clock_gettime(clockid_t id, struct timespec *value) {
    (void) id;
    value->tv_sec = instant();
    value->tv_nsec = 0;
    return 0;
}
''')
run('clock-hook-build', 'gcc', '-shared', '-fPIC', hook, '-o', 'fixedclock.so')
run('oracle-build', hb, '-q0', '-gtstd', src, '-ooracle')
for label, compiler in [('base', base), ('candidate', cc)]:
    run(label + '-assembly', compiler, src, label + '.s')


def pin_clock(s, epoch):
    for label, body in [('hbc_date_today', f'    movabs ${epoch}, %rax'),
                        ('hbc_time_str', f'    movabs ${epoch}, %rax\n    mov %rax, (%rsi)\n    movq $0, 8(%rsi)\n    xor %eax, %eax'),
                        ('hbc_seconds', f'    movabs ${epoch}, %rax\n    mov %rax, (%rsi)\n    movq $0, 8(%rsi)\n    xor %eax, %eax')]:
        start = s.index('\n' + label + ':\n')
        position = s.index('    syscall', start)
        assert position - start < 350, label
        s = s[:position] + body + s[position + len('    syscall'):]
    return s


def expected(epoch, tz):
    t = dt.datetime.fromtimestamp(epoch, tz)
    return (t.strftime('%Y%m%d/%H:%M:%S/') + str(3600*t.hour + 60*t.minute + t.second)).encode()


count = 0
for i, epoch in enumerate((0, 1704155410, 1704239110, 1774745999, 1774746000, 1792890000)):
    for exe in ('base', 'candidate'):
        s = (w / (exe + '.s')).read_text()
        (w / (exe + '-fixed.s')).write_text(pin_clock(s, epoch))
        run(f'{exe}-{i}-as', 'as', '--64', exe + '-fixed.s', '-o', exe + '.o')
        run(f'{exe}-{i}-ld', 'ld', '-o', exe + '-fixed', exe + '.o')
    for j, (zone, offset) in enumerate([('QXTEST-05:45', 20700), ('QXTEST+03:30', -12600),
                                        ('<+0545>-05:45:09', 20709), ('Europe/Madrid', None),
                                        ('America/New_York', None), ('UTC', None)]):
        oracle = run(f'oracle-{i}-{j}', './oracle', TZ=zone, LD_PRELOAD=str(w / 'fixedclock.so'), HBC_PROBE_EPOCH=str(epoch))
        tz = ZoneInfo(zone) if offset is None else dt.timezone(dt.timedelta(seconds=offset))
        assert oracle == expected(epoch,tz), (epoch, zone, oracle, expected(epoch,tz))
        current = run(f'new-{i}-{j}', './candidate-fixed', TZ=zone)
        previous = run(f'old-{i}-{j}', './base-fixed', TZ=zone)
        assert current == oracle, (epoch, zone, current, oracle)
        assert previous == (oracle if offset is None else expected(epoch,dt.timezone.utc)), (epoch, zone, previous)
        count += 1

# An injected open result affects only the zone file, not /proc/self/environ.
# These probes distinguish ENOENT from EACCES, ENOTDIR, ELOOP and EIO
# even when the spelling would otherwise activate the new parser.
s = pin_clock((w / 'candidate.s').read_text(), 1704155410)
start = s.index('\n.Ltz_slurp:\n')
open_at = s.index('    syscall', start)
s = s[:open_at] + '''    lea .Ltz_environ(%rip), %rcx
    cmp %rcx, %rdi
    je .Lprobe_actual_open
    mov $@ERRNO@, %rax
    jmp .Lprobe_after_open
.Lprobe_actual_open:
    syscall
.Lprobe_after_open:
''' + s[open_at + len('    syscall'):]
for err in (2,13,20,40,5):
    (w / 'injected.s').write_text(s.replace('@ERRNO@', str(-err)))
    run(f'errno-{err}-as','as','--64','injected.s','-o','injected.o')
    run(f'errno-{err}-ld','ld','-o','injected','injected.o')
    got = run(f'errno-{err}', './injected', TZ='QXTEST-05:45')
    assert got == expected(1704155410, dt.timezone(dt.timedelta(seconds=20700 if err == 2 else 0))), (err,got)
    count += 1
# A TZif name which is also a valid POSIX fixed offset: TZDIR set must
# preserve the baseline, not reinterpret the name as an offset. Verify that
# the private fixture is readable with an absolute name in every state.
fixture = w / 'private-zones' / 'QXTEST2'
fixture.parent.mkdir()
shutil.copyfile('/usr/share/zoneinfo/Asia/Kolkata', fixture)
epoch = 1792890000  # the final set of native binaries uses this instant
posix = expected(epoch, dt.timezone(dt.timedelta(hours=-2)))
kolkata = expected(epoch, ZoneInfo('Asia/Kolkata'))
utc = expected(epoch, dt.timezone.utc)
for name, directory in [('configured', str(fixture.parent)), ('empty', ''), ('absent', None)]:
    for label, zone in [('relative', fixture.name), ('absolute', str(fixture))]:
        # Append TZDIR after TZ in the actual environment scan order.
        env = {'TZ': zone}
        if directory is not None:
            env['TZDIR'] = directory
        oracle = run(f'tzdir-{name}-{label}-oracle', './oracle', **env,
                     LD_PRELOAD=str(w / 'fixedclock.so'), HBC_PROBE_EPOCH=str(epoch))
        before = run(f'tzdir-{name}-{label}-base', './base-fixed', **env)
        after = run(f'tzdir-{name}-{label}-candidate', './candidate-fixed', **env)
        assert oracle == (kolkata if label == 'absolute' or name == 'configured' else posix), (name, label, oracle)
        assert before == (kolkata if label == 'absolute' else utc), (name, label, before)
        assert after == (oracle if name == 'absent' else before), (name, label, after)
        count += 1

# Exact key matching, across an unrelated short entry and a near miss.
assert run('tzdir-prefix-control', './candidate-fixed', A='', TZDIR_EXTRA='', TZ=fixture.name) == posix
count += 1
print('PASS',count)
