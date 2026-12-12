#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Measure the fixed POSIX TZ fallback without assuming a wall-clock value."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import time

p = argparse.ArgumentParser(description=__doc__)
for option in ('compiler', 'baseline', 'baseline-source', 'hbmk2', 'output'):
    p.add_argument('--' + option, required=True, type=Path)
a = p.parse_args()
cc, base, base_src, hb, out = (getattr(a, name).resolve() for name in ('compiler', 'baseline', 'baseline_source', 'hbmk2', 'output'))
out.mkdir(parents=True)
source = Path(__file__).resolve().with_name('probe.prg')
new_src = source.parents[2] / 'src' / 'asm_helpers.rs'
rows = []


def run(label, *cmd, tz=None):
    env = dict(os.environ, LC_ALL='C')
    env.pop('TZ', None)
    env.pop('TZDIR', None)
    if tz is not None:
        env['TZ'] = tz
    r = subprocess.run(list(map(str, cmd)), cwd=out, env=env, capture_output=True, timeout=12)
    for name, value in [('stdout', r.stdout), ('stderr', r.stderr), ('rc', str(r.returncode).encode())]:
        (out / (label + '.' + name)).write_bytes(value)
    assert r.returncode == 0 and not r.stderr, (label, tuple(cmd), r)
    return r.stdout


run('build-oracle', hb, '-q0', '-gtstd', source, '-ooracle')
for label, compiler, flags in [('base', base, []), ('elf', cc, []), ('as', cc, ['--external-as'])]:
    run('build-' + label, compiler, source, label, *flags)


def clock(label, exe, tz):
    first = int(time.time())
    out = run(label, './' + exe, tz=tz)
    last = int(time.time())
    assert 0 <= last - first <= 3 and re.fullmatch(rb'[0-9]{2}:[0-9]{2}:[0-9]{2}', out), (first, last, out)
    h, m, s = map(int, out.split(b':'))
    total = h * 3600 + m * 60 + s
    return {(total - sec) % 86400 for sec in range(first, last + 1)}


fixed = [('QXTEST-5:45', 20700), ('QXTEST+03:30', -12600), ('QXTEST1:02:03', -3723),
         ('<+0545>-05:45:09', 20709), (':QXTEST-0002', 7200), ('QXTEST+24:59:59', -89999),
         ('QXTEST+0', 0)]
for i, (zone, expected) in enumerate(fixed):
    for binary in ('oracle', 'elf', 'as'):
        assert expected % 86400 in clock(f'fixed-{i}-{binary}', binary, zone), (zone, binary)
        rows.append((zone, binary, 'fixed Time matches'))
    assert 0 in clock(f'fixed-{i}-base', 'base', zone)
for i, zone in enumerate((None, '', 'UTC', ':Europe/Madrid', 'America/New_York',
                          '/usr/share/zoneinfo/Asia/Kolkata', 'QXUNKNOWN/Zone', 'QXTEST5:',
                          'QXTEST5:99', 'QXTEST-25:15', 'QXTEST5QXDAY,M3.2.0/2,M11.1.0/2')):
    base_read = clock(f'old-{i}-base', 'base', zone)
    for binary in ('elf', 'as'):
        assert base_read & clock(f'old-{i}-{binary}', binary, zone), (zone, binary)
        rows.append((zone, binary, 'unchanged Time'))

# Execute the exact emitted zone routine against libc at fixed instants;
# this harness does not change the clock or the Harbour source tree.
c = out / 'driver.c'
c.write_text(r'''
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
long hbc_tz_off(long instant);
int main(int argc, char **argv) {
    for (int n = 1; n < argc; n++) {
        time_t t = strtoll(argv[n], NULL, 10);
        struct tm *local = localtime(&t);
        if (!local) return 3;
        printf("%ld %ld\n", hbc_tz_off(t), local->tm_gmtoff);
    }
    return 0;
}
''')
for mode, rust in [('offset-old', base_src), ('offset-new', new_src)]:
    routine = re.search(r'const TZ_LINUX: &str = r#"(.*?)"#;', rust.read_text(), re.S).group(1)
    s = out / (mode + '.s')
    s.write_text('.globl hbc_tz_off\n' + routine + '\n.section .note.GNU-stack,"",@progbits\n')
    run('build-' + mode, 'gcc', '-O2', '-no-pie', c, s, '-o', mode)
instants = (-2035321200, -1, 0, 1704155410, 1774745999, 1774746000, 1792890000, 2540509200)
for i, (zone, off) in enumerate(fixed):
    actual = run(f'offset-fixed-{i}', './offset-new', *instants, tz=zone).splitlines()
    assert len(actual) == len(instants) and all(tuple(map(int, line.split())) == (off, off) for line in actual), (zone, actual)
    rows.append((zone, 'exact offsets', len(actual)))
for i, zone in enumerate((None, 'Europe/Madrid', 'America/New_York', 'UTC',
                          '/dev/null', '/no/such/zone', 'QXTEST5:99', 'QXTEST5QXDAY,M3.2.0/2,M11.1.0/2')):
    # Recurring TZif after the explicit table is now tested separately
    # against Harbour by tzif-footer-recurring/check.py.
    controls = instants[:-1] if zone in ('Europe/Madrid', 'America/New_York') else instants
    before = run(f'offset-control-{i}-before', './offset-old', *controls, tz=zone)
    after = run(f'offset-control-{i}-after', './offset-new', *controls, tz=zone)
    assert before == after, zone
    rows.append((zone, 'existing offset behavior unchanged', len(controls)))
(out / 'results.json').write_text(json.dumps(rows, indent=2) + '\n')
print('PASS', len(rows))
