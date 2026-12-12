#!/usr/bin/env python3
"""Compare the local Eval string profile with independently built Harbour."""
import argparse
import pathlib
import subprocess
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument("hbc", type=pathlib.Path)
parser.add_argument("hbmk2", type=pathlib.Path)
args = parser.parse_args()
hbc, hbmk2 = args.hbc.resolve(), args.hbmk2.resolve()
root = pathlib.Path(__file__).resolve().parent


def run(argv, cwd):
    return subprocess.run(argv, cwd=cwd, stdin=subprocess.DEVNULL,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=25)


def success(result):
    assert result.returncode == 0, (result.args, result.stdout, result.stderr)


with tempfile.TemporaryDirectory(prefix="eval-string-") as tmp:
    temp = pathlib.Path(tmp)
    for case in ("effect", "lifetime", "owned-control", "scalar-controls"):
        fixture = root / f"{case}.prg"
        oracle_exe = temp / f"{case}.oracle"
        success(run([hbmk2, "-q0", "-gtstd", fixture, f"-o{oracle_exe}"], temp))
        oracle = run([oracle_exe], temp)
        success(oracle)
        assert oracle.stdout and not oracle.stderr, case
        for mode in ((), ("--external-as",)):
            tag = "as" if mode else "direct"
            exe = temp / f"{case}.{tag}"
            success(run([hbc, fixture, exe, "--target=linux", *mode], temp))
            native = run([exe], temp)
            assert (native.returncode, native.stdout, native.stderr) == (0, oracle.stdout, b""), (case, tag, native)
            print(f"{case} {tag}: exact stdout ({len(native.stdout)} bytes), empty stderr, rc=0")
            if case in ("lifetime", "owned-control"):
                success(run([hbc, fixture, exe, "--target=linux", "-DNATIVE_BALANCE", *mode], temp))
                native = run([exe], temp)
                assert (native.returncode, native.stdout, native.stderr) == (0, oracle.stdout + b"\n         0", b""), (case, tag, native)
                print(f"{case} {tag}: final allocation balance 0")
    for case in ("alias", "capture", "escape", "extra-args", "reassigned", "arg-variable", "callback"):
        fixture = root / f"{case}.prg"
        for mode in ((), ("--external-as",)):
            exe = temp / "reject"
            rejected = run([hbc, fixture, exe, "--target=linux", *mode], temp)
            assert rejected.returncode == 1 and not rejected.stdout and not exe.exists(), (case, mode, rejected)
            assert b"codeblock" in rejected.stderr, (case, mode, rejected)
        print(f"{case}: remains rejected in both ELF paths")
    for mode in ((), ("--external-as",)):
        rejected = run([hbc, root / "shadow-negative.prg", temp / "shadow", *mode], temp)
        assert rejected.returncode == 1 and not rejected.stdout and b"reserved by the code generator" in rejected.stderr, rejected
    print("user-defined Eval: existing reserved-name rejection unchanged in both ELF paths")
    for mode in (("--target=windows",), ("--experimental-llvm",)):
        rejected = run([hbc, root / "effect.prg", temp / "wrong-target", *mode], temp)
        assert rejected.returncode == 1 and not rejected.stdout and b"codeblock" in rejected.stderr, (mode, rejected)
        print(f"{mode[0]}: remains rejected")
