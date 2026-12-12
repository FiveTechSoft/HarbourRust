#!/usr/bin/env python3
"""Linux child PID and exact per-process display against pinned Harbour."""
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
ct = core / 'contrib/hbunix'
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


def live_pid(work, tag, binary, case):
    process = subprocess.Popen([binary], cwd=work, env=env, stdin=subprocess.DEVNULL,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        stdout, stderr = process.communicate(timeout=8)
    except subprocess.TimeoutExpired:
        process.kill()
        process.communicate()
        raise
    expect = ('\n' + str(process.pid).rjust(10) if case == 'getpid'
              else '\n' + str(2 * process.pid).rjust(10) + '          0 N').encode()
    (work / (tag + '.pid')).write_text(str(process.pid))
    (work / (tag + '.stdout')).write_bytes(stdout)
    (work / (tag + '.stderr')).write_bytes(stderr)
    (work / (tag + '.rc')).write_text(str(process.returncode))
    assert (process.returncode, stdout, stderr) == (0, expect, b''), (tag, process.pid, stdout, stderr)


originals = [(name, ct / 'tests' / (name + '.prg')) for name in ('getpid',)]
inv = json.loads((repo / 'corpus/harbour-694428e1-inventory.json').read_text())
for original in [originals[0][1]]:
    assert sha(original) == next(row['sha256'] for row in inv['files']
                                 if row['path'] == str(original.relative_to(core)))
assert sha(ct / 'posix.c') == 'cb277c48738c1bb8200e033a569f02fa46d55d5ef66e524c37c957554bfbd62b'
rows = []
for name, src in [*originals, *[(p.stem, p) for p in sorted(here.glob('*.prg')) if p.stem != 'extern']]:
    work = out / name
    work.mkdir()
    (work / 'input.sha256').write_text(sha(src) + '\n')
    if name.startswith('limit-'):
        check = run(work, 'candidate-boundary', cc, src, 'rejected')
        assert check[:2] == (1, b'') and not (work / 'rejected').exists(), (name, check)
        rows.append((name, 'outside-contract'))
        continue
    linked = [] if name == 'shadow' else [ct / 'posix.c']
    build = run(work, 'oracle-build', hbmk2, '-q0', '-gtstd', src, *linked, '-ooracle')
    assert build[0] == 0, (name, build)
    if name == 'shadow':
        want = run(work, 'oracle-run', './oracle')
        assert want[0] == 0 and not want[2], (name, want)
    else:
        live_pid(work, 'oracle-run', './oracle', name)
    for backend, flags in [('direct', []), ('gas', ['--external-as'])]:
        result = run(work, backend + '-build', cc, src, backend, '-I', core / 'include', '--target=linux', *flags)
        assert result[0] == 0, (name, result)
        if name == 'shadow':
            assert run(work, backend + '-run', './' + backend) == want, (name, backend)
            rows.append((name, backend, 'oracle-exact'))
        else:
            live_pid(work, backend + '-run', './' + backend, name)
            rows.append((name, backend, 'own-process-id-exact'))
        control = run(work, backend + '-base-build', baseline, src, 'base-' + backend, '-I', core / 'include', '--target=linux', *flags)
        if name == 'shadow':
            assert control[0] == 0
            assert run(work, backend + '-base-run', './base-' + backend) == want
        else:
            assert control[:2] == (1, b'') and b'unknown function `posix_getpid`' in control[2], (name, control)
            assert not (work / ('base-' + backend)).exists()
        rows.append((name, backend, 'baseline-control'))
    if name == 'status':
        for label, flag in [('windows', '--target=windows'), ('macho', '--target=macho'),
                            ('macho-arm64', '--target=macho-arm64'), ('llvm', '--experimental-llvm')]:
            rt = run(work, label + '-build', cc, src, label + '.s', flag)
            assert rt[:2] == (1, b'') and not (work / (label + '.s')).exists(), (label, rt)
            rows.append((name, label, 'profile-excluded'))
external = out / 'external-symbol'
external.mkdir()
source, unit = here / 'extern.prg', here / 'extension.c'
commands = (
    ('oracle-build', hbmk2, '-q0', '-gtstd', '-cflag=-DORACLE_WRAP', '-cflag=-include',
     '-cflag=hbapi.h', '-ldflag=-Wl,--wrap=HB_FUN_POSIX_GETPID', source, unit, '-ooracle'),
    ('extension', 'gcc', '-O2', '-I' + str(repo / 'extend'), '-c', unit, '-o', 'extension.o'),
    ('bridge', 'gcc', '-O2', '-ffreestanding', '-fno-stack-protector', '-I' + str(repo / 'extend'),
     '-c', repo / 'extend' / 'hbhbr.c', '-o', 'bridge.o'),
)
for label, *command in commands:
    result = run(external, label, *command)
    assert result[0] == 0, (label, result)
reference = run(external, 'oracle-run', './oracle')
assert reference == (0, b'\n       787', b'')
for label, compiler in [('baseline', baseline), ('candidate', cc)]:
    for suffix, argv in [('compile', [compiler, source, label + '.s', '--target=linux']),
                         ('assemble', ['as', '-o', label + '.o', label + '.s']),
                         ('link', ['ld', '-o', label, label + '.o', 'extension.o', 'bridge.o'])]:
        result = run(external, label + '-' + suffix, *argv)
        assert result[0] == 0, (label, suffix, result)
    assert run(external, label + '-run', './' + label) == reference
    rows.append(('external-symbol', label, 'oracle-exact'))

controls = out / 'extra-controls'
controls.mkdir()
source, unit = controls / 'driver.prg', controls / 'provider.prg'
source.write_text('procedure Driver()\n local n := posix_getpid()\n ? n\n return\n')
unit.write_text('function POSIX_GETPID()\n return "another source unit"\n')
result = run(controls, 'multi-oracle-build', hbmk2, '-q0', '-gtstd', source, unit, '-ooracle')
assert result[0] == 0, result
want = run(controls, 'multi-oracle-run', './oracle')
assert want == (0, b'\nanother source unit', b'')
for backend, flags in [('direct', []), ('gas', ['--external-as'])]:
    for label, compiler in [('baseline', baseline), ('candidate', cc)]:
        binary = label + '-' + backend
        result = run(controls, binary + '-build', compiler, source, binary,
                     '--target=linux', '--with=' + str(unit), *flags)
        assert result[0] == 0, (binary, result)
        assert run(controls, binary + '-run', './' + binary) == want
        rows.append(('multi-unit-shadow', binary, 'oracle-exact'))

for label, body, rejection in [
    ('thread', 'local th := hb_threadStart(@Worker())\n ? posix_getpid()\n return\n' +
     'function Worker()\n return 4\n', b'posix_getpid requires'),
    ('macro', 'private m := "4"\n ? &m, posix_getpid()\n return\n', b'posix_getpid requires'),
    ('thread-ref', 'local th := hb_threadStart(@posix_getpid())\n return\n', b'posix_getpid')]:
    source = controls / (label + '.prg')
    source.write_text('procedure MAIN ( )\n ' + body)
    result = run(controls, label + '-build', cc, source, label, '--target=linux')
    assert result[:2] == (1, b'') and rejection in result[2] and not (controls / label).exists(), (label, result)
    rows.append((label, 'direct', 'profile-excluded'))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(baseline), hbmk2=sha(hbmk2),
    harbour_dependency=sha(ct / 'posix.c'), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records')
