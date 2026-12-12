#!/usr/bin/env python3
import argparse
import errno
import hashlib
import json
import os
import pty
import re
import select
import subprocess
import time
import tty
from pathlib import Path

p = argparse.ArgumentParser()
for field in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    p.add_argument('--' + field, type=Path, required=True)
a = p.parse_args()
cc, base, hb, core, out = (getattr(a, key).resolve() for key in ('compiler', 'baseline', 'hbmk2', 'core', 'output'))
out.mkdir()
env = dict(os.environ, LC_ALL='C', TZ='UTC', TERM='xterm')
root = Path(__file__).resolve().parents[2]
source = core / 'tests/gtstd.prg'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def record(tag, status, stdout, stderr):
    for kind, data in [('rc', str(status).encode()), ('stdout', stdout), ('stderr', stderr)]:
        (out / (tag + '.' + kind)).write_bytes(data)
    return status, stdout, stderr


def build(tag, *argv):
    args = [str(v) for v in argv]
    (out / (tag + '.command.json')).write_text(json.dumps(args) + '\n')
    result = subprocess.run(args, cwd=out, env=env, capture_output=True, timeout=30)
    return record(tag, result.returncode, result.stdout, result.stderr)


def play(tag, binary):
    master, slave = pty.openpty()
    tty.setraw(slave)
    child = None
    try:
        child = subprocess.Popen(['./' + binary], cwd=out, env=env, stdin=slave,
                                 stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    finally:
        os.close(slave)
        if child is None:
            os.close(master)
    stdout = bytearray()
    sent = 0
    begin = time.monotonic()
    try:
        while child.poll() is None and time.monotonic() - begin < 8:
            if select.select([child.stdout], [], [], 0.02)[0]:
                stdout += os.read(child.stdout.fileno(), 4096)
            try:
                os.write(master, b'Z')
                sent += 1
            except OSError as exc:
                if exc.errno != errno.EIO:
                    raise
                break
        if child.poll() is None:
            child.kill()
        rest, err = child.communicate(timeout=2)
    finally:
        if child.poll() is None:
            child.kill()
            child.communicate(timeout=2)
        os.close(master)
    stdout += rest
    (out / (tag + '.input.json')).write_text(json.dumps(dict(raw_pty=True, byte=90, sent=sent)) + '\n')
    return record(tag, child.returncode, bytes(stdout), err)


inventory = json.loads((root / 'corpus/harbour-694428e1-inventory.json').read_text())
assert sha(source) == next(r['sha256'] for r in inventory['files'] if r['path'] == 'tests/gtstd.prg')
assert build('oracle-build', hb, '-q0', '-gtstd', source, '-ooracle')[0] == 0
backends = [('direct', []), ('gas', ['--external-as'])]
for mode, flags in backends:
    result = build(mode + '-base', base, source, 'blocked', '--target=linux', *flags)
    assert result[:2] == (1, b'') and b'Tone requires two numeric literals' in result[2]
    assert not (out / 'blocked').exists()
    assert build(mode + '-build', cc, source, mode, '--target=linux', *flags)[0] == 0


def parts(recorded):
    rc, output, err = recorded
    assert rc == 0 and not err, recorded
    chunks = list(re.finditer(rb'\x07+', output))
    assert len(chunks) == 1 and 1 <= len(chunks[0][0]) <= 21, chunks
    mark = chunks[0]
    assert output[mark.end():].startswith(b'\nDone..')
    assert output.count(b'This line is on row ') == 25
    return output[:mark.start()], output[mark.end():], len(mark[0])


rows = []
for attempt in range(3):
    oracle = play(f'round-{attempt}-oracle', 'oracle')
    expected = parts(oracle)
    for mode, _ in backends:
        result = play(f'round-{attempt}-{mode}', mode)
        actual = parts(result)
        assert actual[:2] == expected[:2], (mode, attempt, actual, expected)
        rows.append(dict(case='original', mode=mode, round=attempt, exact=result == oracle,
                         oracle_bells=expected[2], actual_bells=actual[2], matched_nonbell_bytes=True))

for label, body, flags in [
    ('computed-frequency', 'local pitch := 44\n Tone(pitch + 1, 1)', []),
    ('float-frequency', 'local pitch := 44.0\n Tone(pitch, 1)', []),
    ('dyn-frequency', 'local pitch\n Tone(pitch, 1)', []),
    ('computed-duration', 'local span := 1\n Tone(400, span)', []),
    ('windows', 'local pitch := 44\n Tone(pitch, 1)', ['--target=windows']),
    ('llvm', 'local pitch := 44\n Tone(pitch, 1)', ['--experimental-llvm']),
]:
    fixture = out / (label + '.prg')
    fixture.write_text('procedure Main()\n ' + body + '\n return\n')
    result = build(label, cc, fixture, 'blocked', '--target=linux', *flags)
    assert result[:2] == (1, b'') and b'Tone requires' in result[2] and not (out / 'blocked').exists(), result
    rows.append(dict(case=label, closed=True))

(out / 'results.json').write_text(json.dumps(dict(compiler=sha(cc), baseline=sha(base), hbmk2=sha(hb),
    original=sha(source), rows=rows), indent=2) + '\n')
print('PASS', len(rows), 'records; exact full streams:', sum(r.get('exact', False) for r in rows), '/ 6')
