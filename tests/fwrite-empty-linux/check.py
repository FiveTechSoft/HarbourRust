#!/usr/bin/env python3
"""Differential for typed empty FWrite on scratch descriptors, Linux only."""
import argparse
import fcntl
import json
import os
from pathlib import Path
import subprocess

cli = argparse.ArgumentParser()
for key in ('compiler', 'baseline', 'hbmk2', 'output'):
    cli.add_argument('--' + key, type=Path, required=True)
a = cli.parse_args()
cc, baseline, oracle, out = (getattr(a, k).resolve() for k in ('compiler', 'baseline', 'hbmk2', 'output'))
src = Path(__file__).resolve().with_name('io.prg')
out.mkdir()

def run(argv, work, label, inherited=()):
    argv = list(map(str, argv))
    z = subprocess.run(argv, cwd=work, capture_output=True, pass_fds=inherited,
                       timeout=20, env=dict(os.environ, LC_ALL='C'))
    (work / (label + '.command.json')).write_text(json.dumps(argv) + '\n')
    for suffix, value in [('rc', str(z.returncode).encode()), ('stdout', z.stdout), ('stderr', z.stderr)]:
        (work / (label + '.' + suffix)).write_bytes(value)
    return z.returncode, z.stdout, z.stderr

assert run([oracle, '-q0', '-gtstd', src, '-ooracle'], out, 'oracle-build')[0] == 0
for label, compiler in [('candidate', cc), ('baseline', baseline)]:
    for mode, flags in [('elf', []), ('gas', ['--external-as'])]:
        name = label + '-' + mode
        assert run([compiler, src, name, *flags], out, name + '-build')[0] == 0


def one(case, offset, action, executable):
    work = out / (case + '-' + action + '-' + executable)
    work.mkdir()
    path = work / 'data'
    path.write_bytes(b'abcd')
    read_end = fd = None
    carrier = None
    try:
        if case == 'pipe':
            read_end, fd = os.pipe()
        elif case == 'directory':
            fd = os.open(work, os.O_RDONLY | os.O_DIRECTORY)
        elif case == 'sealed':
            fd = os.memfd_create('fwrite-scratch', os.MFD_ALLOW_SEALING)
            os.write(fd, b'abcd')
            fcntl.fcntl(fd, fcntl.F_ADD_SEALS, fcntl.F_SEAL_SHRINK)
        elif case != 'closed':
            fd = os.open(path, os.O_RDONLY if case == 'readonly' else os.O_RDWR)
        if fd is not None:
            if case not in ('pipe', 'directory'):
                os.lseek(fd, offset, os.SEEK_SET)
            if fd == 9:
                carrier = 9
                fd = None
            else:
                assert read_end != 9, 'fd 9 already occupied by the pipe reader'
                os.dup2(fd, 9)
                carrier = 9
        result = run([out / executable, action], work, 'run', (9,) if carrier is not None else ())
        final_offset = os.lseek(9, 0, os.SEEK_CUR) if carrier is not None and case != 'pipe' else None
        final_bytes = os.pread(9, 32, 0) if case == 'sealed' else path.read_bytes()
    finally:
        if carrier is not None:
            os.close(carrier)
        if fd is not None:
            os.close(fd)
        if read_end is not None:
            received = os.read(read_end, 32)
            os.close(read_end)
        else:
            received = b''
    assert sorted(p.name for p in work.iterdir() if not p.name.startswith('run.')) == ['data']
    (work / 'effects.json').write_text(json.dumps({'offset': final_offset, 'file': final_bytes.hex(),
                                                  'pipe': received.hex(), 'mode': path.stat().st_mode & 0o777}) + '\n')
    return result, final_offset, final_bytes, received

rows = []
for case, offset in [('middle', 2), ('past-end', 7), ('at-end', 4), ('start', 0),
                     ('readonly', 2), ('closed', 0), ('pipe', 0), ('directory', 0), ('sealed', 2)]:
    for action in ('empty', 'full'):
        expected = one(case, offset, action, 'oracle')
        (rc, stdout, stderr), after, data, received = expected
        assert rc == 0 and not stderr and stdout.split()[:2] == [b'-1', b'2'], expected
        if action == 'empty':
            failure = {'readonly': 13, 'closed': 13, 'pipe': 13, 'directory': 13, 'sealed': 5}
            expected_data = b'abcd' if case in failure else b'abcd'[:offset].ljust(offset, b'\0')
            expected_offset = None if case in ('closed', 'pipe') else offset
            assert stdout.split()[2:] == [b'0', str(failure.get(case, 0)).encode()]
            assert (after, data, received) == (expected_offset, expected_data, b'')
        for mode in ('elf', 'gas'):
            old = one(case, offset, action, 'baseline-' + mode)
            got = one(case, offset, action, 'candidate-' + mode)
            assert got == expected, (case, action, mode, got, expected)
            if action == 'full':
                assert old == expected, (case, mode, old, expected)
            elif case in ('middle', 'past-end', 'at-end', 'start', 'sealed'):
                assert old != expected and old[0][1].split()[2:] == [b'0', b'13'], old
            rows.append(f'{case}-{action}-{mode}')
for row in rows:
    print('PASS', row)
print(f'{len(rows)} / {len(rows)} fwrite-empty-linux')
