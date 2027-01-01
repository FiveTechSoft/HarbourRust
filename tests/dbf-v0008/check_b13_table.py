"""Class-level B13 regression, native and optional Harbour RDD adapters."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile

from check_b10 import table
from check_b12a import ROWS

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
CLOSED 0 0 .F. 0
CLOSED_META .T. 0
OTHER .T.
WORK .T.
STRUCT 3 KEY C 2 0
STRUCT2 NUM N 5 0
META DBFNTX WORK 3 .F. .F.
FILTER 0
AREA .T. 1 Z
READONLY .F. .F. .F. .F.
ORDER MAIN 1 1 MAIN .NTX KEY
ORDER_INFO KEY 8
KEYS 8 .T. 3 3
SCOPE B D 5
SCOPE_TOP 3 1 .T. 7 2
BAD_SCOPE Scope boundary must be 0 or 1
CLEAR_TOP B 7
CLEAR_BOTTOM D 8 .T.
SHARED .T.
NO_MAINT .F. .F. .F.
SHARED_ERROR Maintenance requires an exclusive table
LOCK .T. .T. .F.
LOCKS 2 5
BORROW .T. .F. .F.
BORROW_SAFE 2 .T.
UNLOCK 1 3 .T.
UNLOCK_ALL 0
PACK .T. 7
REINDEX .T. .T. 1
ZAP .T. 0 .T.
AFTER_ZAP 1 .T. 77
NO_ORDER 0 .T.
OWNED KEY 5 .F.
EMPTY_AGAIN 0 .T. 1 Z
"""


def normalize(value):
    return [" ".join(line.split()) for line in value.splitlines() if line.strip()]


def verify_work(data):
    count = int.from_bytes(data[4:8], "little")
    header, width = struct.unpack_from("<HH", data, 8)
    assert count == 1 and width == 9, (count, width)
    assert data[header:header + width] == b" X    77T", data[header:header + width]


def compile_run(a, mode, d, env):
    (d / "work.dbf").write_bytes(table(ROWS))
    other = table([("Z", 99, True)])
    shared = table(ROWS)
    (d / "other.dbf").write_bytes(other)
    (d / "shared.dbf").write_bytes(shared)
    target = "windows" if os.name == "nt" else "linux"
    exe = d / ("b13.exe" if target == "windows" else "b13")
    cmd = [str(a.compiler.resolve()), str(HERE / "b13_table.prg"), str(exe),
           "--target=" + target, "-DHR_DBF_ONLY", "-I" + str(ROOT / "gui"),
           "--with=" + str(ROOT / "gui/adoconnection.prg"),
           "--with=" + str(ROOT / "gui/dbftable.prg")]
    if mode != "native":
        cmd += ["--harbour-rdd", "--harbour-dir=" + str(a.harbour.resolve())]
    if mode == "dll":
        cmd += ["--harbour-dll"]
    build = subprocess.run(cmd, cwd=d, env=env, capture_output=True, text=True, timeout=180)
    assert build.returncode == 0, (mode, build.stdout, build.stderr)
    assert exe.is_file(), (mode, "compiler produced no output")
    run = subprocess.run([str(exe)], cwd=d, env=env, capture_output=True, text=True, timeout=60)
    assert run.returncode == 0 and not run.stderr, (mode, run.returncode, run.stdout, run.stderr)
    got, expected = normalize(run.stdout), normalize(EXPECTED)
    assert got == expected, (mode, "class output", got, expected)
    assert (d / "other.dbf").read_bytes() == other, "read-only control table changed"
    assert (d / "shared.dbf").read_bytes() == shared, "shared control table changed"
    verify_work((d / "work.dbf").read_bytes())
    assert (d / "main.ntx").is_file()
    print("PASS B13 TDBFTable", mode, "(metadata, arrays, orders, scopes, locks, ownership, maintenance, disk)")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    p.add_argument("--harbour", type=Path)
    p.add_argument("--mingw-bin", type=Path)
    a = p.parse_args()
    env = os.environ.copy()
    if a.mingw_bin:
        env["PATH"] = str(a.mingw_bin.resolve()) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(a.mingw_bin.resolve() / "gcc.exe")
    if a.harbour and os.name != "nt":
        p.error("external static/DLL RDD gates require Windows")
    modes = ["native"] + (["static", "dll"] if a.harbour else [])
    with tempfile.TemporaryDirectory(prefix="hr-b13-") as temp:
        for mode in modes:
            d = Path(temp) / mode
            d.mkdir()
            compile_run(a, mode, d, env)


if __name__ == "__main__":
    main()
