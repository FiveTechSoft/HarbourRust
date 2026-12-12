#!/usr/bin/env python3
"""Differential tests for splitting an unobservable local across two widths."""
import argparse
import pathlib
import subprocess
import tempfile

parser = argparse.ArgumentParser()
for key in ("candidate", "base", "hbmk2"):
    parser.add_argument(key, type=pathlib.Path)
args = parser.parse_args()
new, base, harbour = (value.resolve() for value in (args.candidate, args.base, args.hbmk2))
fixtures = pathlib.Path(__file__).resolve().parent


def run(args, work):
    result = subprocess.run(args, cwd=work, stdin=subprocess.DEVNULL,
                            capture_output=True, timeout=15)
    return result.returncode, result.stdout, result.stderr


positive = ("changed-width", "integer-changed-width", "different-slots", "reverse-widths")
limits = ("absent-versus-empty", "join-widths", "escape-widths", "identity-widths", "mixed-widths", "late-widths", "omitted-after-split")
with tempfile.TemporaryDirectory(prefix="width-split-") as directory:
    work = pathlib.Path(directory)
    for name in (*positive, *limits):
        source = fixtures / f"{name}.prg"
        oracle = work / f"{name}.hb"
        build = run([harbour, "-q0", "-gtstd", source, f"-o{oracle}"], work)
        if name == "late-widths":
            assert build[0] != 0 and b"E0004" in build[1] + build[2], build
        else:
            assert build[0] == 0, (name, build)
            expected = run([oracle], work)
            assert expected[0] == 0 and expected[1] and not expected[2], expected
        for mode in ((), ("--external-as",)):
            label = "as/ld" if mode else "direct"
            before_exe, after_exe = work / "old", work / "new"
            before = run([base, source, before_exe, "--target=linux", *mode], work)
            after = run([new, source, after_exe, "--target=linux", *mode], work)
            if name in limits:
                assert before[0] == 1 and before[1] == b"" and before == after, (name, before, after)
                assert not after_exe.exists(), name
                print(f"{name} {label}: existing rejection, exact stdout/stderr and status")
            else:
                assert after[0] == 0 and run([after_exe], work) == expected, (name, after, expected)
                if name == "different-slots":
                    assert before[0] == 0 and run([before_exe], work) == expected, before
                    before_exe.unlink()
                else:
                    assert before[0] == 1 and not before[1] and not before_exe.exists(), before
                after_exe.unlink()
                print(f"{name} {label}: exact Harbour stdout ({len(expected[1])} bytes), stderr and rc")
    for target in ("--target=windows", "--experimental-llvm"):
        cli = [fixtures / "changed-width.prg", work / "disallowed", target]
        prior, next_result = run([base, *cli], work), run([new, *cli], work)
        assert prior[0] == 1 and next_result == prior, (target, prior, next_result)
        print(f"{target}: existing rejection preserved")
