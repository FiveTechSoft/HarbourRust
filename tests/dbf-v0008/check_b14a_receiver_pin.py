"""Compile/run the leaf-receiver regression independently of the GUI/DBF."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
EXPECTED = ["4", "1", "4 5", "9 9"]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    args = parser.parse_args()
    target = "windows" if os.name == "nt" else "linux"
    with tempfile.TemporaryDirectory(prefix="hr-b14a-receiver-") as tmp:
        exe = Path(tmp) / ("probe.exe" if os.name == "nt" else "probe")
        cmd = [str(args.compiler.resolve()), str(HERE / "b14a_receiver_pin.prg"), str(exe), "--target=" + target]
        built = subprocess.run(cmd, cwd=tmp, capture_output=True, text=True, timeout=180)
        assert built.returncode == 0 and exe.is_file(), (built.stdout, built.stderr)
        run = subprocess.run([str(exe)], cwd=tmp, capture_output=True, text=True, timeout=60)
        assert run.returncode == 0 and not run.stderr, (run.returncode, run.stdout, run.stderr)
        actual = [" ".join(line.split()) for line in run.stdout.splitlines() if line.strip()]
        assert actual == EXPECTED, (actual, EXPECTED)
    print("PASS B14A receiver pin (leaf methods/data, base, descendant override, sibling, ordering)")

if __name__ == "__main__":
    main()
