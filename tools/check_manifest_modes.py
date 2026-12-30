#!/usr/bin/env python3
"""Run the native manifest in BOTH compiler modes and enforce the declared result.

The manifest expectations were written against the instrumented backend, so the
instrumented run is required to be completely clean. The `--normal` (untraced
default backend) run is the second gate: it must fail on exactly the DECLARED
mode-only rows below and on nothing else.

A row in that set that starts passing is also a failure: it means the
declaration is stale and has to be updated (docs/MANIFEST-MODES-2026-12-30.md).

Usage:
  check_manifest_modes.py --compiler ./hbc --runner work/manifest-runner --output work/ci-manifest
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


def launch(runner, compiler, manifest, target, extra):
    # The runner insists on creating the directory itself ("output must be new").
    target.parent.mkdir(parents=True, exist_ok=True)
    cmd = [str(runner), "--compiler", str(compiler), "--manifest", str(manifest), "--output", str(target)]
    return subprocess.Popen(cmd + extra, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)


def collect(mode, proc):
    out, err = proc.communicate()
    fails = set()
    passed = total = None
    for line in out.splitlines():
        if line.startswith("FAIL "):
            parts = line.split()
            if len(parts) > 1:
                fails.add(parts[1])
        m = SUMMARY.match(line)
        if m:
            passed, total = int(m.group(1)), int(m.group(2))
    return {"mode": mode, "fails": fails, "passed": passed, "total": total,
            "rc": proc.returncode, "stderr": err.strip()}


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--compiler", required=True)
    p.add_argument("--runner", required=True)
    p.add_argument("--manifest", default="tests/manifest.txt")
    p.add_argument("--output", required=True)
    a = p.parse_args()

    out = pathlib.Path(a.output).resolve()
    out.mkdir(parents=True, exist_ok=True)
    dirs = {"instrumented": out / "instrumented", "normal": out / "normal"}
    for d in dirs.values():
        if d.exists():
            shutil.rmtree(d)

    # Both modes run side by side: the whole gate stays around one manifest run.
    procs = {"instrumented": launch(a.runner, a.compiler, a.manifest, dirs["instrumented"], []),
             "normal": launch(a.runner, a.compiler, a.manifest, dirs["normal"], ["--normal"])}
    results = {mode: collect(mode, procs[mode]) for mode in ("instrumented", "normal")}

    problems = []
    for mode in ("instrumented", "normal"):
        r = results[mode]
        if r["passed"] is None or r["total"] is None:
            problems.append("%s run produced no summary (rc %s): %s" % (mode, r["rc"], r["stderr"][:200]))
    if results["instrumented"]["fails"]:
        problems.append("instrumented failures: %s" % ", ".join(sorted(results["instrumented"]["fails"])))
    normal = results["normal"]
    if normal["passed"] is not None:
        undeclared = normal["fails"] - DECLARED_NORMAL_FAILURES
        stale = DECLARED_NORMAL_FAILURES - normal["fails"]
        if undeclared:
            problems.append("undeclared --normal failures: %s" % ", ".join(sorted(undeclared)))
        if stale:
            problems.append("declared --normal rows now pass, update the declaration: %s" % ", ".join(sorted(stale)))
    if results["instrumented"]["total"] != normal["total"]:
        problems.append("the two modes ran different row counts: %s vs %s"
                        % (results["instrumented"]["total"], normal["total"]))

    for mode in ("instrumented", "normal"):
        r = results[mode]
        print("%-13s %s / %s passed, %d failing" % (mode, r["passed"], r["total"], len(r["fails"])))
    if problems:
        for problem in problems:
            print("FAIL %s" % problem)
        return 1
    print("OK both modes: instrumented clean, --normal clean apart from %d declared row(s)"
          % len(DECLARED_NORMAL_FAILURES))
    return 0


if __name__ == "__main__":
    sys.exit(main())
