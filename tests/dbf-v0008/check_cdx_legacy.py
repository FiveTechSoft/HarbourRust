"""Build and test the shared CDX codec against the Harbour 3.0 evidence."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile

here = Path(__file__).resolve().parent
root = here.parents[1]
runtime = root / "runtime"
fixture = here / "fixtures" / "cdx-hb30"

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cc", default=os.environ.get("CC", "gcc"))
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="hrcdx-legacy-") as directory:
        exe = Path(directory) / ("check.exe" if os.name == "nt" else "check")
        subprocess.run([args.cc, "-std=c99", "-O2", "-I", str(runtime),
                        str(here / "cdx_legacy_codec.c"),
                        *(str(runtime / src) for src in ("hrdbf.c", "hrntx.c", "hrcdx.c")),
                        "-o", str(exe)], check=True)
        subprocess.run([str(exe), str(fixture / "ixw_cdx.dbf"),
                        str(fixture / "ixw_tag.cdx")], check=True)

if __name__ == "__main__":
    main()
