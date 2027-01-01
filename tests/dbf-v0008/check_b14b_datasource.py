"""B14B console gate: native DBF source, optional Windows Harbour RDD."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile
from check_b10 import table

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
CLOSED .F. 0 0 .T. .T. 0 .F.
CLOSED_FIELD .T. 0
OPEN .T. .T.
ACTIVE .T. WORK 3 3 NUM .T.
FIRST .T. 1 C
BOF .T. 1 .T. .F.
NEXT .T. 2 10
LAST .T. 3 20
EOF .T. 4 .F. .T. .T.
GOTO .T. 2 2 .T.
INVALID .F. 2 Record number must be positive .T. .T.
ENTER .T. WORK 2
OTHER 2 .T.
REBIND .T. OTHER 2 .T.
UNBOUND .F. 0 0 .T. .T.
RELINK .T. .T.
OWNER_CLOSE .F. 0 .F.
REOPEN .T. .T. WORK2 1
OWNER_STAYS .T. .T.
"""

def normalized(text):
    return [" ".join(line.split()) for line in text.splitlines() if line.strip()]

def fixtures():
    return {
        "work.dbf": table([("C", 30, True), ("A", 10, False), ("B", 20, True)]),
        "other.dbf": table([("X", 1, True), ("Y", 2, False)]),
    }

def run_case(args, d, mode, env):
    original = fixtures()
    for name, raw in original.items():
        (d / name).write_bytes(raw)
    target = "windows" if os.name == "nt" else "linux"
    exe = d / ("source.exe" if os.name == "nt" else "source")
    command = [str(args.compiler.resolve()), str(HERE / "b14b_datasource.prg"), str(exe),
               "--target=" + target, "-DHR_DBF_ONLY", "-I" + str(ROOT / "gui")]
    for module in ("adoconnection", "dbftable", "datasource"):
        command.append("--with=" + str(ROOT / "gui" / (module + ".prg")))
    if mode != "native":
        command += ["--harbour-rdd", "--harbour-dir=" + str(args.harbour.resolve())]
    if mode == "dll":
        command.append("--harbour-dll")
    built = subprocess.run(command, cwd=d, env=env, capture_output=True, text=True, timeout=180)
    assert built.returncode == 0 and exe.is_file(), (mode, built.stdout, built.stderr)
    ran = subprocess.run([str(exe)], cwd=d, env=env, capture_output=True, text=True, timeout=60)
    assert ran.returncode == 0 and not ran.stderr, (mode, ran.returncode, ran.stdout, ran.stderr)
    assert normalized(ran.stdout) == normalized(EXPECTED), (mode, ran.stdout, EXPECTED)
    for name, raw in original.items():
        assert (d / name).read_bytes() == raw, (mode, name, "read-only DBF changed")
    print("PASS B14B TDataSource", mode, "(lifecycle, alias, cursor, field, area, ownership, disk)")

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    p.add_argument("--harbour", type=Path)
    p.add_argument("--mingw-bin", type=Path)
    a = p.parse_args()
    if a.harbour and os.name != "nt":
        p.error("external RDD modes require Windows")
    env = os.environ.copy()
    if a.mingw_bin:
        mingw = a.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14b-console-") as tmp:
        for mode in ["native"] + (["static", "dll"] if a.harbour else []):
            d = Path(tmp) / mode
            d.mkdir()
            run_case(a, d, mode, env)

if __name__ == "__main__":
    main()
