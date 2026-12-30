#!/usr/bin/env python3
"""Process-level timing of the Harbour originals that compile, hbc vs Harbour.

For each original: build the same unchanged .prg with the pinned Harbour
(hbmk2 -gtstd) and with hbc, then run both alternately N times with stdout to
/dev/null and stdin closed, and take the median of each.

Order is alternated too, not just the pairing: on even passes Harbour runs
first and hbc second, on odd passes the other way round. Pairing alone cancels
monotone drift but leaves a constant "the second run is faster" bias (CPU
frequency, fork/exec cache warmth), which is a large fraction of a 0.15 ms row.

Correctness is checked in the same run: stdout, stderr and the exit code must
match the Harbour capture byte for byte. A row that does not match is reported
as DIFF, is NOT timed (a program that prints something else is not a data
point), and makes the run exit non-zero.

This measures the WHOLE PROCESS, which is the right question for "does the
generated program start and finish faster" and the wrong one for "is the code
generated better": for small originals Harbour's VM startup (~0.95 ms) dominates
and the ratio mostly reports that. bench/ORIGINALS.md says which rows are
actually compute-bound.

Both binaries run in the original's own directory (they are built there), and
that directory is per original. None of the 21 originals creates files, so the
two binaries never share a mutable artifact; a future original that writes one
would need its own directory per binary.

Usage:
  bench/sweep_originals.py --hbc ./hbc --hbmk2 /path/core/bin/linux/gcc/hbmk2 \
      --core /path/harbour-core --output work/sweep --reps 21
"""
import argparse
import json
import os
import pathlib
import shutil
import statistics
import subprocess
import sys
import time

# The originals that compile today with the default backend. Keep this list in
# step with the census in docs/; the script fails loudly on a missing source
# instead of quietly measuring fewer programs.
ORIGINALS = ("arreval calling comments define docase exit fornext hello ifelse "
             "ifinline longstr2 mem nums procline procname recursiv returns "
             "statfun t1 while lnlenli2").split()


def run_once(binary, work, reps_rc):
    """One timed run; the exit code must match the comparison run's code."""
    start = time.perf_counter()
    proc = subprocess.run(["./" + binary], cwd=str(work), stdin=subprocess.DEVNULL,
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    elapsed = (time.perf_counter() - start) * 1000.0
    if proc.returncode != reps_rc:
        raise SystemExit("%s changed exit code mid-measurement (%d, expected %d) in %s"
                         % (binary, proc.returncode, reps_rc, work))
    return elapsed


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--hbc", required=True)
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
    hbc = str(pathlib.Path(a.hbc).resolve())

    rows = []
    for name in names:
        source = core / "tests" / (name + ".prg")
        if not source.is_file():
            raise SystemExit("missing original: %s" % source)
        work = out / name
        if work.exists():
            shutil.rmtree(work)
        work.mkdir(parents=True)
        (work / (name + ".prg")).write_bytes(source.read_bytes())

        for cmd in ([a.hbmk2, "-q0", "-gtstd", name + ".prg", "-ooracle"],
                    [hbc, name + ".prg", "candidate"]):
            built = subprocess.run([str(c) for c in cmd], cwd=str(work),
                                   stdin=subprocess.DEVNULL, capture_output=True)
            if built.returncode != 0:
                raise SystemExit("%s build failed: %s"
                                 % (cmd[0], built.stderr.decode(errors="replace")[:200]))

        oracle_run = subprocess.run(["./oracle"], cwd=str(work), stdin=subprocess.DEVNULL,
                                    capture_output=True)
        cand_run = subprocess.run(["./candidate"], cwd=str(work), stdin=subprocess.DEVNULL,
                                  capture_output=True)
        exact = (oracle_run.stdout == cand_run.stdout
                 and oracle_run.stderr == cand_run.stderr
                 and oracle_run.returncode == cand_run.returncode)

        row = {"name": name, "bytes": source.stat().st_size,
               "output": "exact" if exact else "DIFF"}
        if exact:
            # Alternate the order as well as the pairing: even passes Harbour
            # first, odd passes hbc first.
            harbour_times, hbc_times = [], []
            for rep in range(a.reps):
                order = ("oracle", "candidate") if rep % 2 == 0 else ("candidate", "oracle")
                for binary in order:
                    elapsed = run_once(binary, work, oracle_run.returncode)
                    (harbour_times if binary == "oracle" else hbc_times).append(elapsed)
            harbour = statistics.median(harbour_times)
            candidate = statistics.median(hbc_times)
            row.update({"harbour_ms": round(harbour, 3), "hbc_ms": round(candidate, 3),
                        "speed": round(harbour / candidate, 3),
                        "harbour_min_ms": round(min(harbour_times), 3),
                        "hbc_min_ms": round(min(hbc_times), 3)})
            print("%-10s %7.3f ms  %7.3f ms  %5.2fx  exact"
                  % (name, harbour, candidate, harbour / candidate), flush=True)
        else:
            row.update({"harbour_ms": None, "hbc_ms": None, "speed": None,
                        "harbour_min_ms": None, "hbc_min_ms": None,
                        "detail": "stdout/stderr/exit differ from the Harbour capture; not timed"})
            print("%-10s DIFF, not timed (stdout %d/%d B, stderr %d/%d B, rc %d/%d)"
                  % (name, len(oracle_run.stdout), len(cand_run.stdout),
                     len(oracle_run.stderr), len(cand_run.stderr),
                     oracle_run.returncode, cand_run.returncode), flush=True)
        rows.append(row)

    timed = sorted([r for r in rows if r["speed"] is not None], key=lambda r: r["speed"])
    print("\n| original | bytes | Harbour (ms) | hbc (ms) | hbc faster | output |")
    print("|---|---|---|---|---|---|")
    for r in timed:
        print("| %s | %d | %.2f | %.2f | %.2fx | %s |"
              % (r["name"], r["bytes"], r["harbour_ms"], r["hbc_ms"], r["speed"], r["output"]))
    record = {"reps": a.reps, "order": "alternated per pass (even: harbour first)",
              "rows": rows}
    (out / "sweep.json").write_text(json.dumps(record, indent=1) + "\n")
    print("\nreps=%d, median per binary, order alternated per pass, stdout to /dev/null; records: %s"
          % (a.reps, out / "sweep.json"))
    return 0 if all(r["output"] == "exact" for r in rows) else 1


if __name__ == "__main__":
    sys.exit(main())
