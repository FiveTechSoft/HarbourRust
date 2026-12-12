#!/usr/bin/env python3
"""Fixed, decisive workday cases rather than a corpus sweep."""
from hashlib import sha256
from pathlib import Path
from subprocess import DEVNULL, run
from tempfile import TemporaryDirectory
import re
import sys

hbc, base, core = [Path(x).resolve(strict=True) for x in sys.argv[1:]]
lib = core / 'contrib/hbnf'
original = lib / 'tests/workdays.prg'
hbmk = core / 'bin/linux/gcc/hbmk2'
here = Path(__file__).resolve().parent
assert sha256(original.read_bytes()).hexdigest() == 'cef7c214bd18fa0939c459c214c36b1c91b8ecfc216236dfb6da7f40266b3d16'


def proc(argv, cwd):
    r = run(argv, cwd=cwd, stdin=DEVNULL, capture_output=True, timeout=6)
    return r.returncode, r.stdout, r.stderr


def build(cmd, d):
    rc, out, err = proc(cmd, d)
    assert rc == 0, (cmd, rc, out, err)


cases = [('20261207', '20261211'), ('20261211', '20261207'), ('20261212', '20261213'),
         ('20261207', '20261207'), ('20261211', '20261213'), ('19000228', '19000301'),
         ('20000228', '20000301'), ('bad', '20261211'), ('20261207', 'bad'), ('bad', 'bad'),
         ('00000101', 'bad'), ('', '00010101'), ('', '99991231'), ('99991231', '99991231'),
         ('20261207',), ()]
with TemporaryDirectory(prefix='workdays-typed-') as path:
    d = Path(path)
    for src, name in [(original, 'original'), (here / 'typed.prg', 'typed')]:
        build([hbmk, '-q0', '-gtstd', src, lib / 'hbnf.hbc', f'-L{lib}', '-o' + name + '-oracle'], d)
    baseline = proc([base, original, 'base-original', f'-I{core / "include"}'], d)
    assert baseline[0] == 1 and b'unknown function `ft_workdays`' in baseline[2] and not (d / 'base-original').exists()
    for mode, flags in [('ELF internal', []), ('ELF GNU as/ld', ['--external-as'])]:
        for src, name in [(original, 'original'), (here / 'typed.prg', 'typed'), (here / 'ownership.prg', 'memory')]:
            build([hbc, src, name, '--instrument', f'-I{core / "include"}', *flags], d)
        for argv in cases:
            expected = proc([d / 'original-oracle', *argv], d)
            actual = proc([d / 'original', *argv], d)
            assert expected[0] == 0 and not expected[2] and actual == expected, (mode, argv, expected, actual)
        expected = proc([d / 'typed-oracle'], d)
        assert expected[0] == 0 and not expected[2] and expected == proc([d / 'typed'], d)
        assert expected[1].startswith(b'LR\n         1.00 N'), expected
        rc, out, err = proc([d / 'memory'], d)
        assert rc == 0 and not err and out.split() == [b'1000', b'0'], (rc, out, err)
        print(mode, len(cases), 'intact original argv vectors; separate typed fixture and 1,000 balanced iterations')
    (d / 'owner.prg').write_text('''PROCEDURE Main() // A forward user function still owns the source name.
   ? Ft_Workdays(hb_SToD("20261207"), hb_SToD("20261211"))
   ? DoW(hb_SToD("20261207"))
RETURN
FUNC Ft_Workdays(startDate, endDate)
   HB_SYMBOL_UNUSED(startDate)
   HB_SYMBOL_UNUSED(endDate)
RETURN 123
''')
    build([hbmk, '-q0', '-gtstd', 'owner.prg', '-oowner-oracle'], d)
    results = [proc([d / 'owner-oracle'], d)]
    for compiler in (base, hbc):
        build([compiler, 'owner.prg', 'owner'], d)
        results.append(proc([d / 'owner'], d))
    assert results[0] == results[1] == results[2], results
    (d / 'external.prg').write_text('''EXTERNAL Ft_Workdays
PROCEDURE Main() // The explicit bridge is not captured by the builtin.
   ? Ft_Workdays(17, 42)
RETURN
''')
    for compiler in (base, hbc):
        build([compiler, 'external.prg', 'external.s'], d)
        code = (d / 'external.s').read_text()
        assert 'call hbc_ft_workdays' not in code and re.search(r'call\s+\S*ft_workdays', code, re.I)
    for name, expr, flags, err_prefix in [
        ('arity', 'ft_Workdays(0d20261207)', [], b'exactly two typed Date'),
        ('type', 'ft_Workdays(0d20261207, 17)', [], b'exactly two typed Date'),
        ('windows', 'ft_Workdays(Date(), Date())', ['--target=windows'], b'requires ordinary Linux'),
        ('llvm', 'ft_Workdays(Date(), Date())', ['--experimental-llvm'], b'requires ordinary Linux'),
    ]:
        (d / 'bad.prg').write_text('PROCEDURE Main() // Retain the checked boundary.\n   ? ' + expr + '\nRETURN\n')
        rc, out, err = proc([hbc, 'bad.prg', 'no-binary', *flags], d)
        assert rc == 1 and not out and not (d / 'no-binary').exists() and err_prefix in err, (name, rc, out, err)
    print('forward user dispatch and explicit EXTERNAL preserved; four named out-of-scope rejections')
