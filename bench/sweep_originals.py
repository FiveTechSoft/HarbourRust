#!/usr/bin/env python3
"""Process-level timing of the Harbour originals that compile, Harbour vs hbc.

For each original: build the same unchanged .prg with the pinned Harbour
(hbmk2 -gtstd) and with every candidate compiler, then run them alternately N
times with stdout to /dev/null and stdin closed, and take the median of each.

Several candidate compilers can be measured in ONE session with --candidate
LABEL=PATH (repeatable). That is how the longstr2 evolution table is produced:
the historical compilers are rebuilt from their commits and measured side by
side with the current one, so every row shares one Harbour baseline and one
machine state.

Order is alternated too, not just the pairing: on even passes Harbour runs
first, on odd passes the candidates run first. Pairing alone cancels monotone
drift but leaves a constant "the second run is faster" bias (CPU frequency,
fork/exec cache warmth), which is a large fraction of a 0.15 ms row.

Correctness is checked in the same run: stdout, stderr and the exit code must
match the Harbour capture byte for byte. A program that does not match is
reported as DIFF, is NOT timed (a program that prints something else is not a
data point), and makes the run exit non-zero.

This measures the WHOLE PROCESS, which is the right question for "does the
generated program start and finish faster" and the wrong one for "is the code
generated better": for small originals Harbour's VM startup (~0.95 ms) dominates
and the ratio mostly reports that. bench/ORIGINALS.md says which rows are
actually compute-bound.

Both binaries run in the original's own directory (they are built there), and
that directory is per original. None of the 21 originals creates files, so the
binaries never share a mutable artifact; a future original that writes one would
need its own directory per binary.

Usage:
  bench/sweep_originals.py --hbmk2 /path/core/bin/linux/gcc/hbmk2 \
      --core /path/harbour-core --output work/sweep --reps 21 --hbc ./hbc
  bench/sweep_originals.py --hbmk2 ... --core ... --output work/evolution \
      --only longstr2 --reps 21 \
      --candidate "b67ea550=/tmp/hbc-b67ea550" --candidate "954a443d=/tmp/hbc-954a443d" \
      --candidate "679adb81=/tmp/hbc-679adb81"
"""
import argparse
import datetime
import json
import pathlib
import shutil
import statistics
import subprocess
import sys
import time

SCHEMA = "bench/sweep-originals/1"

# The originals that compile today with the default backend. Keep this list in
# step with the census in docs/; the script fails loudly on a missing source
# instead of quietly measuring fewer programs.
ORIGINALS = ("arreval calling comments define docase exit fornext hello ifelse "
             "ifinline longstr2 mem nums procline procname recursiv returns "
             "statfun t1 while lnlenli2").split()


def run_once(binary, work, expected_rc):
    """One timed run; the exit code must match the comparison run's code."""
    start = time.perf_counter()
    proc = subprocess.run(["./" + binary], cwd=str(work), stdin=subprocess.DEVNULL,
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    elapsed = (time.perf_counter() - start) * 1000.0
    if proc.returncode != expected_rc:
        raise SystemExit("%s changed exit code mid-measurement (%d, expected %d) in %s"
                         % (binary, proc.returncode, expected_rc, work))
    return elapsed


def parse_candidates(args):
    candidates = []
    for spec in args.candidate:
        label, _, path = spec.partition("=")
        if not label or not path:
            raise SystemExit("--candidate needs LABEL=PATH, got %r" % spec)
        candidates.append((label, path))
    if args.hbc:
        candidates.append(("hbc", args.hbc))
    if not candidates:
        raise SystemExit("give --hbc PATH or at least one --candidate LABEL=PATH")
    for label, path in candidates:
        if not pathlib.Path(path).resolve().is_file():
            raise SystemExit("candidate %s: no such compiler: %s" % (label, path))
    return candidates


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--hbc", default="", help="single candidate compiler (label 'hbc')")
    p.add_argument("--candidate", action="append", default=[], metavar="LABEL=PATH",
                   help="extra candidate compiler with a label; repeatable")
    p.add_argument("--hbmk2", required=True)
    p.add_argument("--core", required=True, help="Harbour source tree (contains tests/<name>.prg)")
    p.add_argument("--output", required=True)
    p.add_argument("--reps", type=int, default=21)
    p.add_argument("--only", default="", help="comma separated subset of names")
    a = p.parse_args()

    core = pathlib.Path(a.core).resolve()
    out = pathlib.Path(a.output).resolve()
    out.mkdir(parents=True, exist_ok=True)
    names = a.only.split(",") if a.only else ORIGINALS
    candidates = [(label, str(pathlib.Path(path).resolve())) for label, path in parse_candidates(a)]

    programs = []
    for name in names:
        source = core / "tests" / (name + ".prg")
        if not source.is_file():
            raise SystemExit("missing original: %s" % source)
        work = out / name
        if work.exists():
            shutil.rmtree(work)
        work.mkdir(parents=True)
        (work / (name + ".prg")).write_bytes(source.read_bytes())

        built = subprocess.run([a.hbmk2, "-q0", "-gtstd", name + ".prg", "-ooracle"],
                               cwd=str(work), stdin=subprocess.DEVNULL, capture_output=True)
        if built.returncode != 0:
            raise SystemExit("oracle build failed for %s: %s"
                             % (name, built.stderr.decode(errors="replace")[:200]))

        binaries = []
        for index, (label, path) in enumerate(candidates):
            target = "cand%d" % index
            built = subprocess.run([path, name + ".prg", target], cwd=str(work),
                                   stdin=subprocess.DEVNULL, capture_output=True)
            if built.returncode != 0:
                raise SystemExit("candidate %s build failed for %s: %s"
                                 % (label, name, built.stderr.decode(errors="replace")[:200]))
            binaries.append((label, path, target))

        oracle_run = subprocess.run(["./oracle"], cwd=str(work), stdin=subprocess.DEVNULL,
                                    capture_output=True)
        entry = {"name": name, "bytes": source.stat().st_size,
                 "harbour": {"median_ms": None, "min_ms": None},
                 "candidates": []}
        candidate_runs = {}
        for label, path, target in binaries:
            run = subprocess.run(["./" + target], cwd=str(work), stdin=subprocess.DEVNULL,
                                 capture_output=True)
            exact = (oracle_run.stdout == run.stdout and oracle_run.stderr == run.stderr
                     and oracle_run.returncode == run.returncode)
            candidate_runs[label] = (path, target, run, exact)
        entry["output"] = "exact" if all(c[3] for c in candidate_runs.values()) else "DIFF"

        if entry["output"] == "exact":
            # Alternate the order as well as the pairing: even passes Harbour
            # first, odd passes the candidates first.
            harbour_times = []
            cand_times = {label: [] for label, _, _ in binaries}
            targets = [(label, target) for label, _, target in binaries]
            for rep in range(a.reps):
                # Both biases have to go: Harbour alternates between first and
                # last, AND the candidates rotate among themselves, so no
                # candidate is systematically earlier or later than another
                # (the evolution table compares candidates against each other,
                # not only against Harbour).
                rotated = targets[rep % len(targets):] + targets[:rep % len(targets)]
                order = [("harbour", "oracle")] + rotated if rep % 2 == 0 \
                    else rotated + [("harbour", "oracle")]
                for label, binary in order:
                    elapsed = run_once(binary, work, oracle_run.returncode)
                    (harbour_times if label == "harbour" else cand_times[label]).append(elapsed)
            harbour = statistics.median(harbour_times)
            entry["harbour"] = {"median_ms": round(harbour, 3),
                                "min_ms": round(min(harbour_times), 3)}
            for label, path, target in binaries:
                median = statistics.median(cand_times[label])
                entry["candidates"].append({"label": label, "path": path, "output": "exact",
                                            "median_ms": round(median, 3),
                                            "min_ms": round(min(cand_times[label]), 3),
                                            "speed": round(harbour / median, 3)})
            for row in entry["candidates"]:
                print("%-10s %-26s %7.3f ms  %7.3f ms  %5.2fx  exact"
                      % (name, row["label"], harbour, row["median_ms"], row["speed"]), flush=True)
        else:
            for label, (path, target, run, exact) in candidate_runs.items():
                entry["candidates"].append({"label": label, "path": path,
                                            "output": "exact" if exact else "DIFF",
                                            "median_ms": None, "min_ms": None, "speed": None})
                print("%-10s %-26s DIFF, not timed (stdout %d/%d B, stderr %d/%d B, rc %d/%d)"
                      % (name, label, len(oracle_run.stdout), len(run.stdout),
                         len(oracle_run.stderr), len(run.stderr),
                         oracle_run.returncode, run.returncode), flush=True)
        programs.append(entry)

    timed = [row for program in programs for row in program["candidates"]
             if row["speed"] is not None]
    timed.sort(key=lambda row: row["speed"])
    if len(candidates) == 1:
        print("\n| original | bytes | Harbour (ms) | hbc (ms) | hbc faster | output |")
        print("|---|---|---|---|---|---|")
        for program in sorted([p for p in programs if p["candidates"][0]["speed"] is not None],
                              key=lambda p: p["candidates"][0]["speed"]):
            row = program["candidates"][0]
            print("| %s | %d | %.2f | %.2f | %.2fx | %s |"
                  % (program["name"], program["bytes"], program["harbour"]["median_ms"],
                     row["median_ms"], row["speed"], program["output"]))
    else:
        print("\n| program | bytes | candidate | Harbour (ms) | candidate (ms) | faster | output |")
        print("|---|---|---|---|---|---|---|")
        for program in programs:
            for row in program["candidates"]:
                if row["speed"] is None:
                    continue
                print("| %s | %d | %s | %.2f | %.2f | %.2fx | %s |"
                      % (program["name"], program["bytes"], row["label"],
                         program["harbour"]["median_ms"], row["median_ms"], row["speed"],
                         row["output"]))

    record = {"schema": SCHEMA,
              "session_utc": datetime.datetime.now(datetime.timezone.utc)
                             .isoformat(timespec="seconds").replace("+00:00", "Z"),
              "reps": a.reps,
              "order": "harbour alternates first/last per pass; candidates rotate per pass",
              "hbmk2": str(pathlib.Path(a.hbmk2).resolve()), "core": str(core),
              "programs": programs}
    (out / "sweep.json").write_text(json.dumps(record, indent=1) + "\n")
    print("\nreps=%d, median per binary, order alternated per pass, stdout to /dev/null;"
          " records: %s" % (a.reps, out / "sweep.json"))
    return 0 if all(program["output"] == "exact" for program in programs) else 1


if __name__ == "__main__":
    sys.exit(main())
