"""Exercise the existing ABI targets of B12C, actual Linux ASM / Windows C."""
import argparse
import os
import pathlib
import subprocess
import tempfile

from check_b10 import table
from check_b12a import ROWS

P = pathlib.Path(__file__).resolve().parent
ROOT = P.parents[1]


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--mingw-bin", type=pathlib.Path)
    a = p.parse_args()
    with tempfile.TemporaryDirectory(prefix="hr-b12c-") as tmp:
        d = pathlib.Path(tmp)
        (d / "work.dbf").write_bytes(table(ROWS))
        exe = d / ("test.exe" if os.name == "nt" else "test")
        if os.name == "nt":
            cc = str(a.mingw_bin.resolve() / "gcc.exe") if a.mingw_bin else "gcc"
            cmd = [cc, "-O2", "-std=c99", "-fno-builtin", str(P / "b12c_commands.c"),
                   str(ROOT / "runtime/hrdbf_embedded_windows.c")]
        else:
            cmd = ["gcc", "-no-pie", str(P / "b12c_commands.c"), str(ROOT / "generated/hrdbf_linux.s")]
        subprocess.run(cmd + ["-o", str(exe)], check=True, timeout=90)
        subprocess.run([str(exe), "setup"], cwd=d, check=True, timeout=30)
        paths = [d / name for name in ("work.dbf", "main.ntx", "second.ntx")]
        before = [f.read_bytes() for f in paths]
        subprocess.run([str(exe), "exercise"], cwd=d, check=True, timeout=30)
        assert [f.read_bytes() for f in paths] == before, "readonly command targets changed disk contents"
        print("PASS B12C ABI targets: scopes, order focus, multiple/additive bags, cursor and readonly disk integrity")


if __name__ == "__main__":
    main()
