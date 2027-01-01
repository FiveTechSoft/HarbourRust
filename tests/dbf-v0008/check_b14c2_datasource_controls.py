"""B14C2: verify explicit native Windows form refresh from borrowed TDataSource."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile

from check_b14a_browse_grid import normalized
from check_b10 import table

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
OPEN .T. .T. .T.
BIND .T. .T. .T. .T. .T.
FIRST 4 A A A .F. 2 .T.
ISOLATE otro 2 0 .T.
NEXT 4 B .T. 3 .T.
BAD_TYPE -1 B .T.
BAD_FIELD -1 B .T.
EOF 4 0 0 0 .F. .T. .T.
BAD_EOF -1 .T.
REBIND 4 Y .T.
EMPTY 4 0 .T. .T.
CLOSED -1 Y
UNBOUND -1 Y
DESTROYED -1
"""


def run_native(args, directory, env):
    original = {
        "work.dbf": table([("C", 30, True), ("A", 10, False), ("B", 20, True)]),
        "other.dbf": table([("X", 1, True), ("Y", 2, False)]),
        "empty.dbf": table([]),
    }
    for name, data in original.items():
        (directory / name).write_bytes(data)
    exe = directory / "b14c2_controls.exe"
    command = [
        str(args.compiler.resolve()), str(HERE / "b14c2_datasource_controls.prg"),
        str(exe), "--target=windows", "-DHR_DBF_ONLY", "-DHR_DBF_DATASOURCE_CONTROLS",
        "-I" + str(ROOT / "gui"),
    ]
    for module in ("adoconnection", "dbftable", "datasource", "classes", "dbcontrols"):
        command.append("--with=" + str(ROOT / "gui" / (module + ".prg")))
    built = subprocess.run(command, cwd=directory, env=env, capture_output=True, text=True, timeout=180)
    assert built.returncode == 0 and exe.is_file(), (built.stdout, built.stderr)
    actual = subprocess.run([str(exe)], cwd=directory, env=env, capture_output=True, text=True, timeout=60)
    assert actual.returncode == 0 and not actual.stderr, (actual.returncode, actual.stdout, actual.stderr)
    assert normalized(actual.stdout) == normalized(EXPECTED), (actual.stdout, EXPECTED)
    for name, data in original.items():
        assert (directory / name).read_bytes() == data, (name, "read-only fixture changed")
    print("PASS B14C2 native GUI (forms, C/L controls, preflight, EOF, rebind, area, disk)")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    parser.add_argument("--mingw-bin", type=Path)
    args = parser.parse_args()
    if os.name != "nt":
        parser.error("B14C2 GUI integration requires a Windows desktop")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14c2-controls-") as tmp:
        run_native(args, Path(tmp), env)


if __name__ == "__main__":
    main()
