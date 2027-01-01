"""TDataSource B14C1: guarded DBF edits, cursor and file persistence."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile

from check_b08_b09_v0013 import fixture

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FIELDS = [('KEY', 'C', 2, 0), ('NUM', 'N', 5, 0),
          ('ACTIVE', 'L', 1, 0), ('DAY', 'D', 8, 0), ('FLOAT', 'F', 6, 2)]

EXPECTED = """
CLOSED .F. .F. .F. .F. .F.
CLOSED_ERROR Data source is inactive
UNBOUND .F. .F.
OTHER .T.
WORK .T.
BIND .T. .T. .T.
READONLY .F. .F. .F. .F. .F. .F.
READONLY_ERROR Writes require an owned writable table
SHARED .T.
SHARED_DENY .F. .F. .F. .F. .F. .F.
SHARED_ERROR Writes require an exclusive table
BORROW .T.
BORROW_DENY .F. .F. .F. .F. .F. .F.
BORROW_OWNER .T. .T.
INVALID_FIELD .F. Field number is out of range
INVALID_FIELD2 .F. Field number is out of range
INVALID_TYPE .F. Value type does not match DBF field
UNSUPPORTED_TYPE .F. Unsupported editable DBF field type
UNCHANGED A 10
EDIT .T. .T. .T. .T.
EDIT_VALUES AA 41 .F. 2.50 .T.
BOF .T. .F. .F. .F. No positioned record to edit
EOF .T. .F. .F. .F. No positioned record to edit
SAVE_EOF .T. 0
APPEND .T. 4 4
APPEND_VALUES .T. .T. .T. .T.
DELETE_TAIL .T. 4 .T.
RECALL_TAIL .T. .F.
DELETE_MIDDLE .T. 3
RECALL_MIDDLE .T. .T. .F.
DELETE_PERSIST .T. 4
SAVE .T. 0 .T.
OTHER_CURSOR 2 Y .T.
OWNER_CLOSED .F. .F.
REOPEN .T. .T. .F.
PERSIST_FIRST AA 41 .F. 2.50
PERSIST_DELETE .T.
PERSIST_LAST DD 77 .T. 8.75 .F. 4 .T.
OWNER_STAYS .T. .T.
"""


def normalize(text):
    return [" ".join(line.split()) for line in text.splitlines() if line.strip()]


def fields(rows):
    return fixture(FIELDS, [
        (key.encode().ljust(2), f"{num:5d}".encode(),
         b"T" if active else b"F", date.encode(), f"{amount:6.2f}".encode())
        for key, num, active, date, amount in rows
    ])


def fixtures():
    return {
        "work.dbf": fields([("A", 10, True, "20260101", 1.25),
                            ("B", 20, False, "20260202", 2.25),
                            ("C", 30, True, "20260303", 3.25)]),
        "other.dbf": fields([("X", 1, False, "20260404", 4.25),
                             ("Y", 2, True, "20260505", 5.25)]),
        "shared.dbf": fields([("P", 9, True, "20260606", 6.25)]),
    }


def verify_work(raw):
    count, head, width = struct.unpack_from("<IHH", raw, 4)
    assert (count, head, width) == (4, 193, 23), (count, head, width)
    rows = [raw[head + i * width:head + (i + 1) * width] for i in range(count)]
    assert rows == [
        b" AA   41F20260101  2.50",
        b" B    20F20260202  2.25",
        b"*C    30T20260303  3.25",
        b" DD   77T          8.75",
    ], rows


def run_case(a, mode, d, env):
    originals = fixtures()
    for name, raw in originals.items():
        (d / name).write_bytes(raw)
    target = "windows" if os.name == "nt" else "linux"
    exe = d / ("edit.exe" if target == "windows" else "edit")
    cmd = [str(a.compiler.resolve()), str(HERE / "b14c1_datasource_edit.prg"),
           str(exe), "--target=" + target, "-DHR_DBF_ONLY", "-DHR_DBF_DATASOURCE_EDIT", "-I" + str(ROOT / "gui")]
    for module in ("adoconnection", "dbftable", "datasource"):
        cmd.append("--with=" + str(ROOT / "gui" / (module + ".prg")))
    if mode != "native":
        cmd += ["--harbour-rdd", "--harbour-dir=" + str(a.harbour.resolve())]
    if mode == "dll":
        cmd.append("--harbour-dll")
    build = subprocess.run(cmd, cwd=d, env=env, capture_output=True, text=True, timeout=180)
    assert build.returncode == 0 and exe.is_file(), (mode, build.stdout, build.stderr)
    ran = subprocess.run([str(exe)], cwd=d, env=env, capture_output=True, text=True, timeout=60)
    assert ran.returncode == 0 and not ran.stderr, (mode, ran.returncode, ran.stdout, ran.stderr)
    assert normalize(ran.stdout) == normalize(EXPECTED), (mode, ran.stdout, EXPECTED)
    for name in ("other.dbf", "shared.dbf"):
        assert (d / name).read_bytes() == originals[name], (mode, name, "changed")
    verify_work((d / "work.dbf").read_bytes())
    print("PASS B14C1 TDataSource", mode, "(ownership, mode, edits, cursor, errors, bytes)")

    # Whole-program inference sees each of these programs independently.
    # A caller must not be forced to add dummy calls for other value types.
    for label, value in [("no-fieldput", None), ("character", '"X"'),
                         ("integer", "12"), ("decimal", "12.25"),
                         ("logical", ".T.")]:
        prg = d / (label + ".prg")
        asm = d / (label + ".s")
        call = "oSource:CheckWritable()" if value is None else f"oSource:FieldPut(1, {value})"
        prg.write_text("FUNCTION Main()\n"
                       "   LOCAL oTable := TDBFTable():New()\n"
                       "   LOCAL oSource := TDataSource():New(oTable)\n"
                       f"   ? {call}\n"
                       "RETURN NIL\n", encoding="ascii")
        built = subprocess.run([cmd[0], str(prg), str(asm)] + cmd[3:], cwd=d,
                               env=env, capture_output=True, text=True, timeout=180)
        assert built.returncode == 0 and asm.is_file(), (mode, label, built.stdout, built.stderr)
    print("PASS B14C1 TDataSource", mode, "(five independent compile-only inference probes)")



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
    with tempfile.TemporaryDirectory(prefix="hr-b14c1-edit-") as tmp:
        for mode in ["native"] + (["static", "dll"] if a.harbour else []):
            d = Path(tmp) / mode
            d.mkdir()
            run_case(a, mode, d, env)


if __name__ == "__main__":
    main()
