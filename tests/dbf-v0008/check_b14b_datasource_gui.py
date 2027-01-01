"""B14B Windows GUI integration: borrowed source, explicit refresh, no DBF writes."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile

from check_b14a_browse_grid import fixtures, normalized

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
OPEN .T. .T.
GUI .T. .T. .T.
BROWSE 3 3 C 2 .T.
GRID 3 3 10 2 .T.
UNBOUND -1 3 .T. .T.
REBOUND 2 2 X 2 .T.
CLOSED -1 3 .T.
"""


def run_native(args, d, env):
    original = fixtures()
    for name, data in original.items():
        (d / name).write_bytes(data)
    exe = d / "b14b_gui.exe"
    command = [
        str(args.compiler.resolve()), str(HERE / "b14b_datasource_gui.prg"),
        str(exe), "--target=windows", "-DHR_DBF_ONLY", "-DHR_DBF_BROWSE",
        "-DHR_DBF_DATASOURCE_GUI", "-I" + str(ROOT / "gui"),
    ]
    for module in ("adoconnection", "dbftable", "datasource", "classes", "dbbrowse"):
        command.append("--with=" + str(ROOT / "gui" / (module + ".prg")))
    built = subprocess.run(command, cwd=d, env=env, capture_output=True, text=True, timeout=180)
    assert built.returncode == 0 and exe.is_file(), (built.stdout, built.stderr)
    actual = subprocess.run([str(exe)], cwd=d, env=env, capture_output=True, text=True, timeout=60)
    assert actual.returncode == 0 and not actual.stderr, (actual.returncode, actual.stdout, actual.stderr)
    assert normalized(actual.stdout) == normalized(EXPECTED), (actual.stdout, EXPECTED)
    for name, data in original.items():
        assert (d / name).read_bytes() == data, (name, "read-only fixture changed")
    print("PASS B14B native GUI (source borrow, rebind, explicit reload, cursor, area, disk)")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    parser.add_argument("--mingw-bin", type=Path)
    args = parser.parse_args()
    if os.name != "nt":
        parser.error("B14B GUI integration requires a Windows desktop")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14b-gui-") as tmp:
        run_native(args, Path(tmp), env)


if __name__ == "__main__":
    main()
