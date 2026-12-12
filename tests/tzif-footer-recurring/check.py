#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Pin only clock acquisition, then run the real Time, Date and Seconds."""
import argparse
import calendar
import datetime as dt
import json
import re
import struct
import os
from pathlib import Path
import subprocess
from zoneinfo import ZoneInfo

p = argparse.ArgumentParser(description=__doc__)
for option in ('compiler', 'baseline', 'hbmk2', 'output'):
    p.add_argument('--' + option, required=True, type=Path)
a = p.parse_args()
cc, base, hb, w = [getattr(a, name).resolve() for name in ('compiler', 'baseline', 'hbmk2', 'output')]
w.mkdir(parents=True)
src = Path(__file__).resolve().parents[1] / 'time-posix-fixed' / 'civil.prg'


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


# Independent model for the system-zone fixtures. Never replace an explicit
# transition. Check the same instants with the pinned Harbour executable.
name=rb'[A-Za-z]{3,}'
md=rb'M([2-9]|10|11)\.([1-5])\.([0-6])(?:/([0-9]|1[0-9]|2[0-3]))?'
profile=re.compile(name+rb'([+-]?)([0-9]|1[0-9]|2[0-3])(?::([0-5][0-9]))?'+name+rb','+md+rb','+md)

def tzif(z):
    b = (Path('/usr/share/zoneinfo')/z).read_bytes()
    def header(at, width):
        g,s,l,n,t,c=struct.unpack_from('>6I',b,at+20)
        start=at+44
        return n,l,start,start+n*(width+1)+t*6+c+l*(width+4)+s+g
    v2=header(0,4)[3]
    n,leaps,start,end=header(v2,8)
    times=list(struct.unpack_from(f'>{n}q',b,start))
    framing=b[end:]
    footer=framing[1:-1] if framing.startswith(b'\n') and framing.endswith(b'\n') and framing.count(b'\n')==2 else b''
    return times, leaps, footer

def transition(y,r,offset):
    m,w,d,h=r
    h=2 if h is None else h
    weekday, length=calendar.monthrange(y,m)
    day=1+(d-1-weekday)%7+7*(w-1)
    if day>length: day-=7
    wall=calendar.timegm((y,m,day,h,0,0))
    return wall-offset

def parse(rule):
    m=profile.fullmatch(rule)
    if not m: return None
    sign,h,minute,*parts=m.groups()
    std=(3600*int(h)+60*int(minute or b'0')) * (1 if sign==b'-' else -1)
    start=tuple(int(x) if x else None for x in parts[:4]); end=tuple(int(x) if x else None for x in parts[4:])
    return (std,start,end) if start[0]!=end[0] else None

def model(epoch,data):
    ts,leaps,footer=data
    r=parse(footer)
    if not ts or epoch<=ts[-1] or leaps or not r: return None
    std,start,end=r; dst=std+3600
    y=dt.datetime.fromtimestamp(epoch,dt.timezone.utc).year
    a,b=transition(y,start,std),transition(y,end,dst)
    return dst if (a<=epoch<b if a<b else epoch>=a or epoch<b) else std

def native_at(case, epoch, **env):
    results = {}
    for exe in ('base', 'candidate'):
        s = pin_clock((w / (exe + '.s')).read_text(), epoch)
        (w / 'pin.s').write_text(s)
        run(f'{case}-{exe}-as', 'as', '--64', 'pin.s', '-o', 'pin.o')
        run(f'{case}-{exe}-ld', 'ld', '-o', 'pin', 'pin.o')
        results[exe] = run(f'{case}-{exe}', './pin', **env).decode()
    return results


zones=['Europe/Madrid','America/New_York','Australia/Sydney','Europe/London','Australia/Adelaide','America/St_Johns','Australia/Lord_Howe','Asia/Jerusalem','Africa/Casablanca','Asia/Kolkata','right/Europe/Madrid']
rows=[]
for i,z in enumerate(zones):
    data=tzif(z); ts,leaps,footer=data
    r=parse(footer); last=ts[-1] if ts else None
    if r and not leaps:
        epochs=[last-1,last,last+1]
        for y in [2040,2100,2400]:
            std,start,end=r
            for instant in (transition(y,start,std),transition(y,end,std+3600)):
                epochs.extend([instant-1,instant,instant+1])
            epochs.extend([calendar.timegm((y,1,1,0,20,0)),calendar.timegm((y,7,1,23,20,0))])
    else: epochs=[calendar.timegm((2040,7,1,0,0,0))]
    for j,epoch in enumerate(epochs):
        native = native_at(f'zones-{i}-{j}', epoch, TZ=z)
        after = native['candidate']; native = native['base']
        oracle=run(f'oracle-{i}-{j}', './oracle', TZ=z, LD_PRELOAD=str(w/'fixedclock.so'),HBC_PROBE_EPOCH=str(epoch)).decode()
        off=model(epoch,data)
        want=expected(epoch,dt.timezone(dt.timedelta(seconds=off))).decode() if off is not None else None
        assert want is None or want==oracle, (z,epoch,off,want,oracle)
        if r and not leaps and epoch<=last: assert native==oracle,(z,epoch,last,native,oracle)
        assert after == (native if want is None else oracle), (z,epoch,native,oracle,after)
        rows.append(dict(zone=z,epoch=epoch,last=last,leaps=leaps,footer=footer.decode(),base=native,oracle=oracle,model=want,candidate=after))
(w/'observations.json').write_text(json.dumps(rows,indent=2)+'\n')
for z in zones:
    a=[r for r in rows if r['zone']==z]; b=[r for r in a if r['model'] is not None]; c=[r for r in b if r['base']!=r['oracle']]; print(z,len(a),'modeled',len(b),'fixable',len(c), 'examples', [(x['epoch'], x['base'],x['oracle']) for x in c[:1]])

# Rewrite only the 64-bit tail of a real file. Keep the transition table and
# type data, so the previous result and exact final transition are observable.
seed = Path('/usr/share/zoneinfo/Europe/Madrid').read_bytes()
def block_end(data, header, width):
    g,s,l,n,t,c = struct.unpack_from('>6I', data, header+20)
    return header+44+n*(width+1)+t*6+c+l*(width+4)+s+g

h = block_end(seed, 0, 4)
end = block_end(seed, h, 8)
gmt_count, std_count, leap_count = struct.unpack_from('>3I', seed, h+20)
assert leap_count == 0
chars_end = end-gmt_count-std_count
last = tzif('Europe/Madrid')[0][-1]
epoch = calendar.timegm((2040,7,1,0,0,0))
check_count = len(rows)

def compare(label, epoch, match_offset=None, want_distinct=False, **env):
    global check_count
    results = native_at(label, epoch, **env)
    if match_offset is None:
        assert results['candidate'] == results['base'], (label, epoch, results)
    else:
        want = expected(epoch, dt.timezone(dt.timedelta(seconds=match_offset))).decode()
        oracle = run(label+'-oracle', './oracle', **env, LD_PRELOAD=str(w / 'fixedclock.so'),
                     HBC_PROBE_EPOCH=str(epoch)).decode()
        assert oracle == want == results['candidate'], (label, epoch, oracle, want, results)
        if want_distinct:
            assert results['base'] != want, (label, results)
    check_count += 1

footer = seed[end:]
assert parse(footer[1:-1])
fixtures = w / 'fixtures'
fixtures.mkdir()
for i, suffix in enumerate([b'', b'\n\n', footer[:-1], footer[1:], footer+b'X', footer+b'\n',
                             b'\nCET-1CEST,M3.5.0,M10.5.0/3\0\n',
                             b'\nCET-1CEST,M3.5.0,M10.5.0/\n',
                             b'\nCET-1CEST,M3.5.0,M10.5.0/24\n',
                             b'\nCET-1CEST,M3.6.0,M10.5.0\n',
                             b'\nCET-1CEST,M3.5.7,M10.5.0\n',
                             b'\nCET-1CEST,M3.5.0,M3.2.0\n',
                             b'\nCET-1CEST,M1.5.0,M10.5.0\n',
                             b'\nCET-1CEST,M3.5.0,M12.5.0\n',
                             b'\nCET-1CEST-2,M3.5.0,M10.5.0\n',
                             b'\nCET-1CEST,J90,J300\n',
                             b'\nCET-1CEST,M3.5.0/-1,M10.5.0/3\n',
                             b'\nCET-1CEST,M3.5.0/2:30,M10.5.0/3\n',
                             b'\nCET-1CEST,M3.5.0/2u,M10.5.0/3\n',
                             b'\nCE-1CEST,M3.5.0,M10.5.0\n',
                             b'\nCET-1\xffEST,M3.5.0,M10.5.0\n',
                             b'\n'+b'A'*129+b'-1CEST,M3.5.0,M10.5.0\n']):
    file = fixtures / f'rejected-{i}'
    file.write_bytes(seed[:end] + suffix)
    compare(f'rejected-{i}', epoch, TZ=str(file))

for i, length in enumerate((65535,65536,65537)):
    file = fixtures / f'length-{length}'
    expanded = bytearray(seed[:end])
    count_at = h+40
    chars = struct.unpack_from('>I', expanded, count_at)[0]
    extra = length-len(expanded)-len(footer)
    struct.pack_into('>I', expanded, count_at, chars+extra)
    file.write_bytes(expanded[:chars_end]+b'\0'*extra+expanded[chars_end:]+footer)
    assert file.stat().st_size == length
    compare(f'length-{length}', epoch, 7200 if length<=65536 else None, length<=65536, TZ=str(file))
    if length == 65537:
        assert run('over-limit-remains-utc', './pin', TZ=str(file)) == expected(epoch,dt.timezone.utc)

# The synthetic rule for the last Tuesday of February is Feb 29 in 2400,
# Feb 23 in 2100. Keep the original winter offset at the last explicit time.
file = fixtures / 'february'
file.write_bytes(seed[:end]+b'\nCET-1CEST,M2.5.2/0,M10.5.0/3\n')
for year, day in [(2100,23), (2400,29)]:
    onset = calendar.timegm((year,2,day,0,0,0))-3600
    for delta, off in [(-1,3600),(0,7200),(1,7200)]:
        compare(f'february-{year}-{delta}',onset+delta,off,delta>=0,TZ=str(file))

# A contradictory footer must keep the last explicit type. A consistent
# synthetic transition one second before an onset checks that the explicit
# table still owns the last instant and the footer owns the next second.
file = fixtures / 'contradictory'
file.write_bytes(seed[:end]+b'\nWET0WEST,M3.5.0,M10.5.0/2\n')
for delta in (-1,0,1):
    compare(f'contradictory-{delta}',last+delta,TZ=str(file))
file = fixtures / 'strict-last'
onset = transition(2040, parse(footer[1:-1])[1], 3600)
patched = bytearray(seed[:end])
num = struct.unpack_from('>I', seed, h+32)[0]
struct.pack_into('>q', patched, h+44+8*(num-1), onset-1)
file.write_bytes(patched+footer)
for delta, off in (-2,7200),(-1,3600),(0,7200),(1,7200):
    if delta<0:
        compare(f'last-explicit-{delta}',onset+delta,TZ=str(file))
    else:
        compare(f'last-explicit-{delta}',onset+delta,off,True,TZ=str(file))
for state in ('',str(fixtures)):
    compare('tzdir-present-'+('set' if state else 'empty'),epoch,TZ='Europe/Madrid',TZDIR=state)
compare('raw-posix-dst-unchanged',epoch,TZ='CET-1CEST,M3.5.0,M10.5.0/3')

# Adjacent calendar months can have rules one wall hour apart. The implicit
# one-hour daylight offset makes the UTC endpoints equal in some years.
# Exercise both month orders and a variant with a nonempty one-hour interval.
for label, spec in [
    ('tie', b'CET-1CEST,M3.5.0/23,M4.1.1/0'),
    ('short', b'CET-1CEST,M3.5.0/22,M4.1.1/0'),
    ('reverse', b'CET-1CEST,M4.1.1/0,M3.5.0/23'),
]:
    file = fixtures / label
    fixture = bytearray(seed[:end])
    if label == 'reverse':
        # The footer calls for daylight at the seed's final October
        # transition. Make that explicit type consistent with the footer.
        types_at = h+44+8*num
        fixture[types_at+num-1] = fixture[types_at+num-2]
    file.write_bytes(fixture+b'\n'+spec+b'\n')
    std, start, stop = parse(spec)
    for year, week in [(2040, True), (2041, False), (2046, True), (2047, False), (2052, False)]:
        t0 = transition(year, start, std)
        t1 = transition(year, stop, std+3600)
        week_seconds = 7*86400 if week else 0
        assert t1-t0 == {'tie':week_seconds, 'short':week_seconds+3600,
                         'reverse':-week_seconds-7200}[label]
        instants = {t+d for t in (t0,t1) for d in (-1,0,1)}
        instants.update(calendar.timegm((year,m,1,12,0,0)) for m in (1,7))
        for j,t in enumerate(sorted(instants)):
            if label == 'reverse':
                daylight = not t1<=t<t0
            else:
                daylight = t0<=t<t1
            compare(f'adjacent-{label}-{year}-{j}', t, 7200 if daylight else 3600, TZ=str(file))
print('PASS',check_count)
