"""GUI B14A regression: compile and run Windows classes, read-only synthetic DBFs."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile
from check_b10 import table
from check_b08_b09_v0013 import fixture

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
OPEN .T. .T.
GUI .T. .T. .T. .T.
BROWSE 3 3 3 C 10 Si 2 .T. 2
GRID 3 3 3 C 10 Si 2 .T. 2
BOF 3 1 .T. .F. .T.
EOF 3 4 .F. .T. .T.
CLOSED -1 3 .T.
NO_COLS -1 4 .F. .T. .T.
EMPTY_OPEN .T.
EMPTY 0 0 1 .T. .T. .T.
BAD_OPEN .T.
PARTIAL -1 0 1 .F. .F. .T.
DIRECT 3 2 3
OTHER 2 .T.
NO_AREA -1 3
"""

def normalized(s):
    return [" ".join(line.split()) for line in s.splitlines() if line.strip()]

def fixtures():
    return {
        "work.dbf": table([("C", 30, True), ("A", 10, False), ("B", 20, True)]),
        "other.dbf": table([("X", 1, True), ("Y", 2, False)]),
        "empty.dbf": table([]),
        "bad.dbf": fixture([("KEY", "C", 2, 0), ("DOUBLE", "B", 8, 2), ("ACTIVE", "L", 1, 0)],
                           [(b"X ", struct.pack("<d", 1.5), b"T")]),
    }

def run_native(args, d, env):
    original = fixtures()
    for name, data in original.items():
        (d / name).write_bytes(data)
    exe = d / "b14a.exe"
    command = [
        str(args.compiler.resolve()), str(HERE / "b14a_browse_grid.prg"),
        str(exe), "--target=windows", "-DHR_DBF_ONLY", "-DHR_DBF_BROWSE",
        "-I" + str(ROOT / "gui"),
    ]
    for module in ("adoconnection", "dbftable", "classes", "dbbrowse"):
        command.append("--with=" + str(ROOT / "gui" / (module + ".prg")))
    built = subprocess.run(command, cwd=d, env=env, capture_output=True, text=True, timeout=180)
    assert built.returncode == 0 and exe.is_file(), (built.stdout, built.stderr)
    actual = subprocess.run([str(exe)], cwd=d, env=env, capture_output=True, text=True, timeout=60)
    assert actual.returncode == 0 and not actual.stderr, (actual.returncode, actual.stdout, actual.stderr)
    assert normalized(actual.stdout) == normalized(EXPECTED), (actual.stdout, EXPECTED)
    for name, data in original.items():
        assert (d / name).read_bytes() == data, (name, "read-only fixture changed")
    print("PASS B14A Browse/DBGrid native", "(classes, declarative syntax, contents, cursor, area, errors, disk)")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    parser.add_argument("--mingw-bin", type=Path)
    args = parser.parse_args()
    if os.name != "nt":
        parser.error("B14A GUI integration requires a Windows desktop; use GUI mock on Linux")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14a-") as tmp:
        run_native(args, Path(tmp), env)

if __name__ == "__main__":
    main()
