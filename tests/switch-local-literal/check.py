#!/usr/bin/env python3
"""Own MIT: dominated, nonescaping literal replacement for SWITCH."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

candidate, baseline, oracle = [Path(s).resolve(strict=True) for s in sys.argv[1:]]
with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)

    def run(*argv):
        r = subprocess.run(argv, cwd=work, env=dict(os.environ, LC_ALL='C'),
                           capture_output=True, stdin=subprocess.DEVNULL, timeout=8)
        return r.returncode, r.stdout, r.stderr

    prefix = 'PROCEDURE Main()\n   LOCAL v := 8\n'
    switch = '''   SWITCH v
   CASE "copper"
      SWITCH v + v
      CASE "coppercopper"
         ? "hit"
         EXIT
      ENDSWITCH
      ? v
      EXIT
   ENDSWITCH
'''
    positive = prefix + '   ? v\n   v := "copper"\n' + switch + '   v := "jade"\n   ? v\nRETURN\n'
    path = work / 'probe.prg'
    path.write_text(positive)
    assert run(baseline, path, 'baseline', '--target=linux')[0] == 1
    assert run(candidate, path, 'candidate', '--target=linux')[0] == 0
    assert run(oracle, '-q0', '-gtstd', '-ooracle', path)[0] == 0
    assert run(work / 'candidate') == run(work / 'oracle') == (0, b'\n         8\nhit\ncopper\njade', b'')
    print('literal replacement, nested selector and second store PASS')
    for label, text in {
        'prefix-byref': positive.replace('   ? v', '   Touch(@v)', 1) + '\nPROCEDURE Touch(x)\n   x := 2\nRETURN\n',
        'prefix-mutates': positive.replace('   ? v', '   v := 9', 1),
        'macro-literal': positive.replace('"copper"', '"&copper"', 1),
        'conditional-write': positive.replace('      ? v', '      v := "tin"\n      ? v', 1),
        'escape-after': positive.replace('   ? v\nRETURN', '   Touch(v)\nRETURN') + '\nPROCEDURE Touch(x)\n   ? x\nRETURN\n',
        'branch-store': positive.replace('   v := "copper"', '   IF .T.\n      v := "copper"\n   ENDIF', 1),
    }.items():
        path.write_text(text)
        b = run(baseline, path, 'baseline', '--target=linux')
        n = run(candidate, path, 'candidate', '--target=linux')
        assert b == n and b[0] == 1, (label, b, n)
        print(label, 'unchanged rejection PASS')
