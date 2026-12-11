#!/usr/bin/env python3
"""Own MIT, live differential for nonmatching typed SWITCH labels."""
from pathlib import Path
import os
import subprocess as sp
import sys
import tempfile

native, baseline, oracle = (Path(p).resolve(strict=True) for p in sys.argv[1:])

with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)

    def run(*cmd):
        r = sp.run(cmd, cwd=work, stdin=sp.DEVNULL, capture_output=True,
                   timeout=8, env=dict(os.environ, LC_ALL='C'))
        return r.returncode, r.stdout, r.stderr

    for selector, matching, other in [('7', '7', '"7"'), ('"7"', '"7"', '7'), ('"" + "7"', '"7"', '7')]:
        for mode in ('skip', 'fallthrough', 'default'):
            arms = {
                'skip': [(other, 'wrong', True), (matching, 'hit', True)],
                'fallthrough': [(matching, 'hit', False), (other, 'fell', True)],
                'default': [(other, 'wrong', True)],
            }[mode]
            body = ''.join(f'   CASE {lit}\n      ? "{text}"\n' + ('      EXIT\n' if stop else '')
                           for lit, text, stop in arms)
            (work / 'probe.prg').write_text(f'''PROCEDURE Main()
   SWITCH ReadValue()
{body}   OTHERWISE
      ? "fallback"
   ENDSWITCH
RETURN

FUNCTION ReadValue()
   ? "selector"
RETURN {selector}
''')
            b = run(baseline, 'probe.prg', 'base-bin', '--target=linux')
            assert b[0] == 1 and b'literal family does not match' in b[2], b
            for exe, args in [(native, ['probe.prg', 'native-bin', '--target=linux']),
                              (oracle, ['-q0', '-gtstd', '-ooracle-bin', 'probe.prg'])]:
                built = run(exe, *args)
                assert built[0] == 0, built
            expected = {'skip': b'hit', 'fallthrough': b'hit\nfell', 'default': b'fallback'}[mode]
            assert run(work / 'native-bin') == run(work / 'oracle-bin') == (0, b'\nselector\n' + expected, b'')
            print(selector, mode, 'PASS')
    for selector in ('.T.', '7.5', '{1}'):
        (work / 'probe.prg').write_text(f'PROCEDURE Main()\n   SWITCH {selector}\n   CASE 7\n      ? "hit"\n   ENDSWITCH\nRETURN\n')
        b = run(baseline, 'probe.prg', 'base-bin', '--target=linux')
        n = run(native, 'probe.prg', 'native-bin', '--target=linux')
        assert n == b and n[0] == 1 and b'selector must be' in n[2], (n, b)
        print(selector, 'unchanged rejection PASS')
