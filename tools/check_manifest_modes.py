#!/usr/bin/env python3
"""Run the native manifest in BOTH compiler modes and enforce the declared result.

The manifest expectations were written against the instrumented backend, so the
instrumented run is required to be completely clean. The `--normal` (untraced
default backend) run is the second gate: it must fail on exactly the DECLARED
mode-only rows below and on nothing else.

A row in that set that starts passing is also a failure: it means the
declaration is stale and has to be updated (docs/MANIFEST-MODES-2026-12-30.md).

What is enforced, per mode:
  - the summary line exists and its arithmetic closes: passed + FAIL lines ==
    total. A lost FAIL line would otherwise let an incomplete summary through,
    because the runner prints its totals and its per-case lines separately;
  - the exit code matches the runner's contract: 0 when every case passed, 1
    when at least one failed, and anything else (2 is the runner's own error
    path) is a failure of the gate, not a result;
  - the FAIL set is exactly the declared set in --normal, and empty when
    instrumented;
  - both modes ran the same number of cases.

Usage:
  check_manifest_modes.py --compiler ./hbc --runner work/manifest-runner --output work/ci-manifest
  check_manifest_modes.py --self-test
"""
import argparse
import pathlib
import re
import shutil
import subprocess
import sys

# Rows whose expectation is written for the instrumented backend only.
# tests/t230_registry_guard.prg is a `posx` row that expects the traced
# out-of-memory guard: rc 1 plus "Out of memory" and its callstack. Without
# --instrument the same program exits 0 and prints 11 bytes, identically on
# the pre-change compiler (verified on b67ea550), so it is a mode limitation
# of the row, not a compiler defect. The row is NOT modified: it is declared.
DECLARED_NORMAL_FAILURES = {"tests/t230_registry_guard.prg"}

SUMMARY = re.compile(r"^(\d+) / (\d+) passed")

# tools/run_native_manifest.rs: Ok(true) -> 0, Ok(false) -> 1, Err -> 2.
RUNNER_RC_OK = 0
RUNNER_RC_CASES_FAILED = 1
RUNNER_RC_ERROR = 2


def parse_run(mode, stdout, rc, stderr=""):
    """Turn one runner run into the facts the gate reasons about."""
    fails = []
    passed = total = None
    for line in stdout.splitlines():
        if line.startswith("FAIL "):
            parts = line.split()
            if len(parts) > 1:
                fails.append(parts[1])
        match = SUMMARY.match(line)
        if match:
            passed, total = int(match.group(1)), int(match.group(2))
    return {"mode": mode, "fail_lines": fails, "fails": set(fails),
            "passed": passed, "total": total, "rc": rc, "stderr": stderr}


def problems_with(results, declared):
    """Every reason the two runs do not add up. Pure: takes the parsed facts."""
    problems = []
    for mode in ("instrumented", "normal"):
        run = results[mode]
        if run["passed"] is None or run["total"] is None:
            detail = run.get("stderr", "").strip().replace("\n", " ")
            problems.append("%s: no summary line (rc %d)%s"
                            % (mode, run["rc"], (": " + detail[:200]) if detail else ""))
            continue
        # The summary has to close. The runner prints the totals and the
        # per-case lines separately, so this is the check that a dropped or
        # duplicated FAIL line cannot slip past.
        if run["passed"] + len(run["fail_lines"]) != run["total"]:
            problems.append("%s: summary does not close: %d passed + %d FAIL lines != %d total"
                            % (mode, run["passed"], len(run["fail_lines"]), run["total"]))
        if len(run["fails"]) != len(run["fail_lines"]):
            problems.append("%s: %d FAIL lines name only %d distinct rows"
                            % (mode, len(run["fail_lines"]), len(run["fails"])))
        # Exit code contract.
        if run["rc"] not in (RUNNER_RC_OK, RUNNER_RC_CASES_FAILED):
            problems.append("%s: runner exited %d, outside the runner's contract "
                            "(0 all passed, 1 some case failed; %d is its error path)"
                            % (mode, run["rc"], RUNNER_RC_ERROR))
        else:
            expected_rc = RUNNER_RC_OK if run["total"] == run["passed"] else RUNNER_RC_CASES_FAILED
            if run["rc"] != expected_rc:
                problems.append("%s: runner exited %d but %d of %d cases passed"
                                % (mode, run["rc"], run["passed"], run["total"]))
    if "instrumented" in results and results["instrumented"]["fails"]:
        problems.append("instrumented failures: %s" % ", ".join(sorted(results["instrumented"]["fails"])))
    normal = results.get("normal")
    if normal is not None and normal["passed"] is not None:
        undeclared = normal["fails"] - declared
        stale = declared - normal["fails"]
        if undeclared:
            problems.append("undeclared --normal failures: %s" % ", ".join(sorted(undeclared)))
        if stale:
            problems.append("declared --normal rows now pass, update the declaration: %s"
                            % ", ".join(sorted(stale)))
    if (results.get("instrumented", {}).get("total") is not None
            and normal is not None and normal.get("total") is not None
            and results["instrumented"]["total"] != normal["total"]):
        problems.append("the two modes ran different row counts: %s vs %s"
                        % (results["instrumented"]["total"], normal["total"]))
    return problems


def launch(runner, compiler, manifest, target, extra):
    # The runner insists on creating the directory itself ("output must be new").
    target.parent.mkdir(parents=True, exist_ok=True)
    cmd = [str(runner), "--compiler", str(compiler), "--manifest", str(manifest), "--output", str(target)]
    return subprocess.Popen(cmd + extra, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)


def run_gate(args):
    out = pathlib.Path(args.output).resolve()
    out.mkdir(parents=True, exist_ok=True)
    dirs = {"instrumented": out / "instrumented", "normal": out / "normal"}
    for d in dirs.values():
        if d.exists():
            shutil.rmtree(d)

    # Both modes run side by side: the whole gate stays around one manifest run.
    procs = {"instrumented": launch(args.runner, args.compiler, args.manifest, dirs["instrumented"], []),
             "normal": launch(args.runner, args.compiler, args.manifest, dirs["normal"], ["--normal"])}
    results = {}
    for mode, proc in procs.items():
        stdout, stderr = proc.communicate()
        run = parse_run(mode, stdout, proc.returncode)
        run["stderr"] = stderr.strip()
        results[mode] = run

    problems = problems_with(results, DECLARED_NORMAL_FAILURES)
    for mode in ("instrumented", "normal"):
        run = results[mode]
        print("%-13s %s / %s passed, %d failing, rc %d"
              % (mode, run["passed"], run["total"], len(run["fail_lines"]), run["rc"]))
    if problems:
        for problem in problems:
            print("FAIL %s" % problem)
        return 1
    print("OK both modes: instrumented clean, --normal clean apart from %d declared row(s)"
          % len(DECLARED_NORMAL_FAILURES))
    return 0


def self_test():
    """The gate's own rules, on synthetic runner output.

    A summary that does not close, a lost FAIL line, a duplicate FAIL line, a
    runner error exit code and a stale declaration all have to fail the gate;
    the real shape of a clean run has to pass it.
    """
    def run(mode, body, rc):
        return parse_run(mode, body, rc)

    clean_inst = "PASS a\nPASS b\n5 / 5 passed; records: x\n"
    clean_norm = "PASS a\nFAIL tests/t230_registry_guard.prg (legacy pos trims final LF only)\nPASS b\n4 / 5 passed; records: x\n"
    cases = [
        ("clean run passes",
         {"instrumented": run("instrumented", clean_inst, 0),
          "normal": run("normal", clean_norm, 1)}, []),
        ("summary does not close",
         {"instrumented": run("instrumented", "PASS a\n4 / 5 passed; records: x\n", 0),
          "normal": run("normal", clean_norm, 1)}, ["does not close"]),
        # The exit code still says "some case failed", so the arithmetic is the
        # only thing that can catch a FAIL line the parser never saw.
        ("lost FAIL line",
         {"instrumented": run("instrumented", "PASS a\nPASS b\n5 / 5 passed; records: x\n", 0),
          "normal": run("normal", "PASS a\nPASS b\n4 / 5 passed; records: x\n", 1)},
         ["does not close"]),
        ("duplicate FAIL line",
         {"instrumented": run("instrumented", clean_inst, 0),
          "normal": run("normal", "FAIL tests/t230_registry_guard.prg x\nFAIL tests/t230_registry_guard.prg x\n4 / 5 passed; records: x\n", 1)},
         ["does not close", "distinct rows"]),
        ("runner error exit code",
         {"instrumented": run("instrumented", clean_inst, 2),
          "normal": run("normal", clean_norm, 1)}, ["error path"]),
        ("all passed but rc says failed",
         {"instrumented": run("instrumented", clean_inst, 1),
          "normal": run("normal", clean_norm, 1)}, ["exited 1 but 5 of 5"]),
        ("no summary at all",
         {"instrumented": run("instrumented", "PASS a\n", 0),
          "normal": run("normal", clean_norm, 1)}, ["no summary"]),
        ("undeclared failure in normal",
         {"instrumented": run("instrumented", clean_inst, 0),
          "normal": run("normal", "FAIL tests/other.prg x\n4 / 5 passed; records: x\n", 1)},
         ["undeclared"]),
        ("declared row now passes",
         {"instrumented": run("instrumented", clean_inst, 0),
          "normal": run("normal", "PASS a\n5 / 5 passed; records: x\n", 0)}, ["update the declaration"]),
        # The instrumented run is the one mode that must be COMPLETELY clean.
        # Without this case that rule could break silently: the arithmetic
        # closes and rc 1 is coherent with "one case failed".
        ("instrumented failure",
         {"instrumented": run("instrumented", "FAIL tests/other.prg x\n4 / 5 passed; records: x\n", 1),
          "normal": run("normal", clean_norm, 1)}, ["instrumented failures"]),
        ("different row counts",
         {"instrumented": run("instrumented", clean_inst, 0),
          "normal": run("normal", "FAIL tests/t230_registry_guard.prg x\n3 / 4 passed; records: x\n", 1)},
         ["different row counts"]),
    ]
    failures = 0
    for name, results, expected in cases:
        problems = problems_with(results, DECLARED_NORMAL_FAILURES)
        if expected:
            hit = all(any(fragment in problem for problem in problems) for fragment in expected)
            ok = bool(problems) and hit
        else:
            ok = not problems
        if not ok:
            failures += 1
            print("FAIL self-test %s: expected %r, got %r" % (name, expected, problems))
        else:
            print("ok   self-test %s" % name)
    print("%d self-test case(s) failed" % failures if failures else "OK self-test: all %d cases" % len(cases))
    return 1 if failures else 0


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--compiler")
    p.add_argument("--runner")
    p.add_argument("--manifest", default="tests/manifest.txt")
    p.add_argument("--output")
    p.add_argument("--self-test", action="store_true",
                   help="check the gate's own rules on synthetic runner output")
    a = p.parse_args()
    if a.self_test:
        return self_test()
    if not (a.compiler and a.runner and a.output):
        p.error("--compiler, --runner and --output are required unless --self-test")
    return run_gate(a)


if __name__ == "__main__":
    sys.exit(main())
