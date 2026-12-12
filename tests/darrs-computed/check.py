#!/usr/bin/env python3
"""Exact native string constructor probes against Harbour GTSTD."""
import argparse
import pathlib
import subprocess
import tempfile

parser = argparse.ArgumentParser()
for label in ("candidate", "base", "hbmk2"):
    parser.add_argument(label, type=pathlib.Path)
a = parser.parse_args()
new, base, hbmk2 = (p.resolve() for p in (a.candidate, a.base, a.hbmk2))
fixtures = pathlib.Path(__file__).resolve().parent


def run(args, folder):
    p = subprocess.run(args, cwd=folder, stdin=subprocess.DEVNULL,
                       capture_output=True, timeout=20)
    return p.returncode, p.stdout, p.stderr


balanced = ("success-balance",)
positives = ("computed-string-array", "closed-consumer", *balanced)
local_limits = ("mixed-computed", "source-replicate", "constructor-order", "constructor-rollback",
                "constructor-runtime-rollback", "constructor-borrows", "constructor-rollback-balance",
                "nested-unwind", "leak-substr", "leak-padr", "leak-left", "leak-strtran", "leak-replicate")
with tempfile.TemporaryDirectory(prefix="computed-string-cells-") as tmp:
    work = pathlib.Path(tmp)
    for case in positives:
        source = fixtures / f"{case}.prg"
        oracle = work / "hb"
        hb_build = run([hbmk2, "-q0", "-gtstd", source, f"-o{oracle}"], work)
        assert hb_build[0] == 0, (case, hb_build)
        expected = run([oracle], work)
        assert expected[0] == 0 and expected[1] and not expected[2], (case, expected)
        for mode in ((), ("--external-as",)):
            target = "as/ld" if mode else "direct"
            exe = work / "native"
            rejected = run([base, source, exe, *mode], work)
            assert rejected[0] == 1 and not rejected[1] and not exe.exists(), (case, rejected)
            done = run([new, source, exe, *mode], work)
            assert done[0] == 0, (case, done)
            got = run([exe], work)
            assert got == expected, (case, target, got, expected)
            print(f"{case} {target}: exact Harbour bytes ({len(got[1])}), empty stderr, rc=0")
            if case in balanced:
                built = run([new, source, exe, "-DNATIVE_BALANCE", *mode], work)
                assert built[0] == 0, (case, built)
                assert run([exe], work) == (0, expected[1] + b"\n         0", b""), case
                print(f"{case} {target}: allocation balance 0")
            exe.unlink()
    limits = [(case, flags) for case in local_limits for flags in ((), ("--external-as",))]
    limits += [("computed-string-array", flags) for flags in (("--target=windows",), ("--experimental-llvm",))]
    for source, flags in limits:
        argv = [fixtures / f"{source}.prg", work / "limit", *flags]
        rejected = run([base, *argv], work)
        assert rejected[0] == 1 and run([new, *argv], work) == rejected, (source, flags, rejected)
        print(f"{source} {flags}: identical prior rejection")
