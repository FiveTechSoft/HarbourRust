#!/usr/bin/env python3
"""Focused argv conversion and existing admission boundaries."""
from pathlib import Path
from subprocess import DEVNULL, run
from tempfile import TemporaryDirectory
import sys

oracle, base, candidate = [Path(p).resolve(strict=True) for p in sys.argv[1:]]


def call(cmd, cwd):
    p = run(cmd, cwd=cwd, stdin=DEVNULL, capture_output=True, timeout=5)
    return p.returncode, p.stdout, p.stderr


with TemporaryDirectory(prefix='hb-stod-argv-') as pending:
    d = Path(pending)
    (d / 'convert.prg').write_text('''PROCEDURE Main(firstArg, secondArg) // Borrow both entry slots twice.
   LOCAL parsed := hb_SToD(firstArg)
   ? DToS(parsed), DToS(hb_SToD(secondArg))
   ? DToS(hb_SToD(firstArg)), firstArg, secondArg
RETURN
''')
    prior = call([base, 'convert.prg', 'prior'], d)
    assert prior[0] == 1 and not (d / 'prior').exists() and b'SToD` expects a string' in prior[2], prior
    assert call([oracle, '-q0', '-gtstd', 'convert.prg', '-ooracle'], d)[0] == 0
    cases = [('20261207', '20000229'), ('19000229', 'bad'), ('20000229suffix', '00000229'),
             ('20261207',), (), ('', ''), ('20261301', '2026010')]
    for mode, flags in [('ELF internal', []), ('ELF GNU as/ld', ['--external-as'])]:
        rc, _, err = call([candidate, 'convert.prg', 'candidate', '--target=linux', '--instrument', *flags], d)
        assert rc == 0, err
        for argv in cases:
            a = call([d / 'oracle', *argv], d)
            b = call([d / 'candidate', *argv], d)
            assert a[0] == 0 and not a[2] and a == b, (mode, argv, a, b)
        print(mode, len(cases), 'byte-exact argv cases, including repeated reads before slot cleanup')
    paired = {
        'static-user': '''PROCEDURE Main(raw) // Dispatch to the user's declaration.
   ? hb_SToD(raw)
RETURN
STATIC FUNC hb_SToD(input)
   HB_SYMBOL_UNUSED(input)
RETURN 73
''',
        'unrelated-call': '''PROCEDURE Main() // Preserve a normal forward call and the ordinary date path.
   ? OwnerRule(), DToS(hb_SToD("20000229"))
RETURN
FUNC OwnerRule()
RETURN 73
''',
        'external-dispatch': '''EXTERNAL hb_SToD
PROCEDURE Main(raw) // Keep explicit C-extension dispatch.
   ? hb_SToD(raw)
RETURN
''',
        'reassigned': '''PROCEDURE Main(raw) // Reassigned parameters are not proven argv strings.
   raw := 10
   ? hb_SToD(raw)
RETURN
''',
        'no-call-argument': "PROCEDURE Main() // Preserve the existing zero-argument form.\n   ? DToS(hb_SToD())\nRETURN\n",
        'passed-byref': "PROCEDURE Main(raw) // Do not widen a possibly reassigned argument.\n   Rewrite(@raw)\n   ? hb_SToD(raw)\nRETURN\nFUNCTION Rewrite(value)\n   value := 5\nRETURN NIL\n",
        'copied-alias': "PROCEDURE Main(raw) // A local copy is not an argv binding.\n   LOCAL aliasValue\n   aliasValue := raw\n   ? hb_SToD(aliasValue)\nRETURN\n",
        'byref-alias': "PROCEDURE Main(raw) // A helper can rewrite the slot through an alias.\n   Forward(@raw)\n   ? hb_SToD(raw)\nRETURN\nFUNCTION Forward(aliasValue)\n   Rewrite(@aliasValue)\nRETURN NIL\nFUNCTION Rewrite(value)\n   value := 5\nRETURN NIL\n",
        'generic-dyn': '''PROCEDURE Main() // Generic Dyn is outside the argv increment.
   LOCAL textValue
   textValue := "20000229"
   ? hb_SToD(textValue)
RETURN
''',
        'ctod': '''PROCEDURE Main(raw) // Do not widen the CToD family.
   ? CToD(raw)
RETURN
''',
        'date': '''PROCEDURE Main(raw) // Do not add a Date argument contract.
   ? Date(raw)
RETURN
''',
    }
    for name, text in paired.items():
        (d / 'probe.prg').write_text(text)
        results = []
        for hbc in (base, candidate):
            out = d / 'probe'
            if out.exists():
                out.unlink()
            b = call([hbc, 'probe.prg', 'probe'], d)
            results.append((b[0], b[2], call([out, '20000229'], d) if b[0] == 0 and name != 'external-dispatch' else None))
        assert results[0] == results[1], (name, results)
        print(name, 'baseline dispatch or rejection retained')
