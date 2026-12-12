#!/usr/bin/env python3
"""Verify straight-line local Eval evidence against the pinned GTSTD oracle."""
import argparse
import pathlib
import subprocess
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument("candidate", type=pathlib.Path)
parser.add_argument("base", type=pathlib.Path)
parser.add_argument("hbmk2", type=pathlib.Path)
paths = parser.parse_args()
candidate, base, hbmk2 = (p.resolve() for p in (paths.candidate, paths.base, paths.hbmk2))
fixtures = pathlib.Path(__file__).resolve().parent


def invoke(args, folder):
    return subprocess.run(args, cwd=folder, stdin=subprocess.DEVNULL,
                          capture_output=True, timeout=20)


def state(result):
    return result.returncode, result.stdout, result.stderr


positive = ("same-local", "reassigned-no-eval", "scalar-same-local", "two-owners", "shared-source-line", "prefix-declarations")
negative = ("branch-join", "escape", "alias", "mixed-signatures")
with tempfile.TemporaryDirectory(prefix="eval-reaching-") as temp:
    work = pathlib.Path(temp)
    for name in (*positive, *negative):
        source = fixtures / f"{name}.prg"
        exe = work / "oracle"
        oracle_build = invoke([hbmk2, "-q0", "-gtstd", source, f"-o{exe}"], work)
        assert oracle_build.returncode == 0, oracle_build
        oracle = invoke([exe], work)
        assert oracle.returncode == 0 and not oracle.stderr and oracle.stdout, oracle
        for flags in ((), ("--external-as",)):
            tag = "as/ld" if flags else "direct"
            baseline_exe = work / "baseline"
            current_exe = work / "candidate"
            baseline = invoke([base, source, baseline_exe, "--target=linux", *flags], work)
            current = invoke([candidate, source, current_exe, "--target=linux", *flags], work)
            if name in negative:
                assert baseline.returncode == 1 and state(current) == state(baseline), (name, tag, baseline, current)
                assert not current.stdout and not current_exe.exists(), current
                print(f"{name} {tag}: exact baseline rejection")
            else:
                assert current.returncode == 0, current
                assert state(invoke([current_exe], work)) == state(oracle), (name, tag, oracle)
                if name == "scalar-same-local":
                    assert baseline.returncode == 0, baseline
                    assert state(invoke([baseline_exe], work)) == state(oracle), oracle
                    baseline_exe.unlink()
                else:
                    assert baseline.returncode == 1 and not baseline.stdout and not baseline_exe.exists(), baseline
                print(f"{name} {tag}: exact oracle bytes ({len(oracle.stdout)}), empty stderr, rc=0")
                current_exe.unlink()
    for name in ("late-first-local", "late-second-local", "late-existing-extension"):
        source = fixtures / f"{name}.prg"
        oracle_build = invoke([hbmk2, "-q0", "-gtstd", source, f"-o{work / 'late-oracle'}"], work)
        assert oracle_build.returncode != 0 and b"E0004" in oracle_build.stdout + oracle_build.stderr, oracle_build
        for flags in ((), ("--external-as",)):
            tag = "as/ld" if flags else "direct"
            base_exe, candidate_exe = work / "late-base", work / "late-candidate"
            old = invoke([base, source, base_exe, *flags], work)
            new = invoke([candidate, source, candidate_exe, *flags], work)
            if name == "late-existing-extension":
                assert old.returncode == new.returncode == 0, (old, new)
                before = state(invoke([base_exe], work))
                after = state(invoke([candidate_exe], work))
                assert before == after == (0, b"before:        42", b""), (before, after)
                base_exe.unlink()
                candidate_exe.unlink()
                print(f"{name} {tag}: existing scalar extension preserved despite oracle E0004")
            else:
                assert old.returncode == 1 and not old.stdout and state(old) == state(new), (old, new)
                assert not candidate_exe.exists(), new
                print(f"{name} {tag}: unchanged rejection; Harbour E0004")
    for flag in ("--target=windows", "--experimental-llvm"):
        exe = work / "other-target"
        args = [fixtures / "same-local.prg", exe, flag]
        baseline = invoke([base, *args], work)
        current = invoke([candidate, *args], work)
        assert baseline.returncode == 1 and state(current) == state(baseline), (flag, baseline, current)
        print(f"{flag}: exact baseline rejection")
