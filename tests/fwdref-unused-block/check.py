#!/usr/bin/env python3
"""Own MIT: differential for a nonescaping, unused forward-reference block."""
import hashlib
import os
from pathlib import Path
import subprocess
import sys
import tempfile

compiler, baseline, hbmk, core = [Path(arg).resolve(strict=True) for arg in sys.argv[1:]]
original = core / 'tests/fwdref.prg'
assert hashlib.sha256(original.read_bytes()).hexdigest() == '4b863a32824e9754b1e6fe86180dc1d351ee7a62132e5973e360423e0955301f'
start = 'PROCEDURE Main()\n   LOCAL delayed := {| item | item * offset + 6 }\n   LOCAL offset := 9\n'
with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    def run(*argv):
        r = subprocess.run(argv, cwd=work, env=dict(os.environ, LC_ALL='C'), stdin=subprocess.DEVNULL,
                           capture_output=True, timeout=8)
        return r.returncode, r.stdout, r.stderr

    probe = work / 'probe.prg'
    probe.write_text(start + '   ? offset\nRETURN\n')
    for src, expected in ((original, b''), (probe, b'\n         9')):
        old = run(baseline, src, 'baseline', '--target=linux')
        assert old[0] == 1 and b'codeblock captures' in old[2], old
        assert run(hbmk, '-q0', '-gtstd', '-ooracle', src)[0] == 0
        for flags in ([], ['--instrument'], ['--external-as']):
            built = run(compiler, src, 'native', '--target=linux', *flags)
            assert built[0] == 0, built
            assert run(work / 'native') == run(work / 'oracle') == (0, expected, b'')
        print(src.name, 'three paired modes PASS')

    observed = start + '''   BEGIN SEQUENCE WITH {| err | Break(err) }
      ? Eval(delayed, 2)
   RECOVER
      ? "unbound"
   END SEQUENCE
RETURN
'''
    probe.write_text(observed)
    assert run(hbmk, '-q0', '-gtstd', '-ooracle', probe)[0] == 0
    assert run(work / 'oracle') == (0, b'\nunbound', b'')
    for label, source in {
        'evaluated': observed,
        'printed': start + '   ? delayed\nRETURN\n',
        'aliased': start + '   LOCAL copy := delayed\nRETURN\n',
        'returned': start + 'RETURN delayed\n',
        'effectful-body': start.replace('item * offset + 6', 'Effect() + offset') + 'RETURN\nFUNCTION Effect()\nRETURN 1\n',
        'not-forward': start.replace('   LOCAL offset := 9\n', '').replace('   LOCAL delayed', '   LOCAL offset := 9\n   LOCAL delayed') + 'RETURN\n',
        'no-declaration': start.replace('   LOCAL offset := 9\n', '') + 'RETURN\n',
    }.items():
        probe.write_text(source)
        old = run(baseline, probe, 'baseline', '--target=linux')
        new = run(compiler, probe, 'native', '--target=linux')
        assert old == new, (label, old, new)
        if old[0] == 0:
            assert run(work / 'baseline') == run(work / 'native'), label
        print(label, 'unchanged PASS')
