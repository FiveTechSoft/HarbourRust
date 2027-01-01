"""B12C declarative DBF commands, native and three Harbour RDD modes."""
import argparse
import os
import pathlib
import subprocess
import tempfile

from check_b10 import table
from check_b12a import ROWS

P = pathlib.Path(__file__).resolve().parent

# One expected line per QOut in b12c_commands.prg. Strip Harbour's
# padding but preserve line order to identify discrepancies precisely.
EXPECTED = [
    "2", "SECOND", "MAIN", "MAIN 1", "B D 5", "3", "5",
    "B C 4", "U C 6", "B C 4", "B B 3", "B U 6",
    "SECOND U U 8", "MAIN B U 6", "U U 8", "0 1",
    "1", "2", "SECOND", "0",
]

INVALID = [
    'SET SCOPE TO "A",',
    'SET SCOPE TO ,',
    'SET SCOPE TO "A", "B", "C"',
    'SET SCOPETOP TO "A", "B"',
    'SET SCOPEBOTTOM TO "A", "B"',
    'SET SCOPETOP TO .T.',
    'SET SCOPE TO ("A", "B"',
    'SET ORDER TO TAG',
    'SET ORDER TO TAG MAIN IN main',
    'SET INDEX TO ADDITIVE',
    'SET INDEX TO , "main.ntx"',
    'SET INDEX TO "main.ntx",',
    'SET INDEX TO "main.ntx",, "other.ntx"',
]


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--compiler", required=True, type=pathlib.Path)
    p.add_argument("--hbmk2", type=pathlib.Path)
    p.add_argument("--harbour", type=pathlib.Path)
    p.add_argument("--mingw-bin", type=pathlib.Path)
    a = p.parse_args()
    env = os.environ.copy()
    if a.mingw_bin:
        env["PATH"] = str(a.mingw_bin.resolve()) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(a.mingw_bin.resolve() / "gcc.exe")
    target = "windows" if os.name == "nt" else "linux"
    engines = ["native"] + (["harbour"] if a.hbmk2 else []) + (["static", "dll"] if a.harbour else [])

    def compile_cmd(src, exe, engine):
        if engine == "harbour":
            return [str(a.hbmk2.resolve()), str(src), "-gtstd", "-o" + str(exe)]
        cmd = [str(a.compiler.resolve()), str(src), str(exe), "--target=" + target]
        if engine != "native":
            cmd += ["--harbour-rdd", "--harbour-dir=" + str(a.harbour.resolve())]
        if engine == "dll":
            cmd.append("--harbour-dll")
        return cmd

    with tempfile.TemporaryDirectory(prefix="hr-b12c-prg-") as tmp:
        for engine in engines:
            d = pathlib.Path(tmp) / engine
            d.mkdir()
            (d / "work.dbf").write_bytes(table(ROWS))
            exe = d / ("test.exe" if os.name == "nt" else "test")
            src = P / "b12c_commands.prg"
            subprocess.run(compile_cmd(src, exe, engine), cwd=d, env=env, check=True, timeout=180)
            r = subprocess.run([str(exe)], cwd=d, env=env, capture_output=True, text=True, timeout=30)
            assert r.returncode == 0 and not r.stderr, (engine, r.returncode, r.stdout, r.stderr)
            got = [" ".join(line.split()) for line in r.stdout.splitlines() if line.strip()]
            assert got == EXPECTED, (engine, got, EXPECTED)
            print("PASS B12C PRG", engine, flush=True)

        d = pathlib.Path(tmp) / "invalid"
        d.mkdir()
        for i, statement in enumerate(INVALID):
            bad = d / ("bad%d.prg" % i)
            bad.write_text("FUNCTION Main()\n   " + statement + "\nRETURN NIL\n")
            exe = d / ("bad%d.exe" % i)
            r = subprocess.run(compile_cmd(bad, exe, "native"), cwd=d, env=env,
                               capture_output=True, text=True, timeout=180)
            assert r.returncode != 0 and not exe.exists(), (statement, r.stdout, r.stderr)
        print("PASS B12C invalid command forms rejected", flush=True)


if __name__ == "__main__":
    main()
