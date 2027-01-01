"""Build and execute the A0 assembly harness on Windows with MinGW x86-64."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mingw-bin", type=Path, help="Directory containing gcc.exe")
    args = parser.parse_args()
    if os.name != "nt":
        parser.error("Windows native gate; use run_mock.sh on Linux")
    env = os.environ.copy()
    if args.mingw_bin:
        env["PATH"] = str(args.mingw_bin.resolve()) + os.pathsep + env.get("PATH", "")
    compiler = shutil.which("gcc.exe", path=env.get("PATH"))
    if not compiler:
        parser.error("gcc.exe not found; supply --mingw-bin")
    triple = subprocess.check_output([compiler, "-dumpmachine"], env=env, text=True).strip()
    if not triple.startswith("x86_64-") or "mingw" not in triple:
        parser.error("this assembly requires the x86-64 MinGW GCC target")
    src = (ROOT / "src" / "asm_helpers.rs").read_text()
    start = src.index("\nhbc_aadd:\n") + 1
    end = src.index("\n# hbc_asize:", start)
    helper = ".text\n.globl hbc_aadd\n" + src[start:end] + "\n"
    with tempfile.TemporaryDirectory(prefix="hr-oarr-a0-") as tmp:
        path = Path(tmp)
        extracted = path / "aadd.s"
        extracted.write_text(helper)
        exe = path / "a0.exe"
        subprocess.run(
            [compiler, "-Wall", "-Wextra", "-Werror", "-O0", "-g",
             str(HERE / "mock_runtime.c"), str(HERE / "win_abi_bridge.s"),
             str(ROOT / "src" / "object_array.s"),
             str(extracted), str(ROOT / "src" / "hrobj_blob_win.s"), "-o", str(exe)],
            env=env, check=True, timeout=120
        )
        subprocess.run([str(exe)], env=env, check=True, timeout=30)
    print("PASS A0 native Windows harness (not Harbour syntax or compiler integration)")


if __name__ == "__main__":
    main()
