"""B14D2A native Windows GUI gate. Never uses the user's DBFs."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile
from check_b14a_browse_grid import normalized

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
OPEN .T. .T.
BIND .T. .T. .T. .T.
CONNECT .T. A .T.
CLAIM .F. -1 -1
NEXT .T. 2 B TWO .F. .T.
PREV .T. 1 A .T.
DIRTY .F. .F. 1 AA .T.
SAVE 3 AA AA NEW .F. .T.
DISCARD .T. AA
INVALID -1 .F. NEW
RELOAD .T. .T. 2
EOF .T. .T. 0 .F. .T.
FIRST .T. 1 AA
REBIND .T. Y .T.
READONLY -1 .T.
BACK .T. AA
DETACH .T. .T. .T. .T.
DEAD .F. .T. .T. 2 .T.
"""

from check_b14d1_datasource_post import fixtures, verify

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    parser.add_argument("--mingw-bin", type=Path)
    parser.add_argument("--compile-only", action="store_true",
                        help="Generate and verify a Windows PE64 on another host, do not execute.")
    args = parser.parse_args()
    if os.name != "nt" and not args.compile_only:
        parser.error("native GUI execution requires Windows")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14d2a-sync-") as tmp:
        directory = Path(tmp)
        original = fixtures()
        for name, raw in original.items():
            (directory/name).write_bytes(raw)
        exe = directory/"sync.exe"
        cmd = [str(args.compiler.resolve()), str(HERE/"b14d2a_datasource_sync.prg"),
               str(exe), "--target=windows", "-DHR_DBF_ONLY",
               "-DHR_DBF_DATASOURCE_CONTROLS", "-DHR_DBF_DATASOURCE_EDIT",
               "-DHR_DBF_DATASOURCE_POST", "-DHR_DBF_DATASOURCE_SYNC", "-I"+str(ROOT/"gui")]
        for module in ("adoconnection", "dbftable", "datasource", "classes", "dbcontrols"):
            cmd.append("--with="+str(ROOT/"gui"/(module+".prg")))
        build = subprocess.run(cmd, cwd=directory, env=env, capture_output=True, text=True, timeout=180)
        assert build.returncode == 0 and exe.is_file(), (build.stdout, build.stderr)
        pe = exe.read_bytes()
        offset, = struct.unpack_from("<I", pe, 0x3c)
        assert pe[:2] == b"MZ" and pe[offset:offset+6] == b"PE\0\0\x64\x86"
        if args.compile_only:
            print("PASS B14D2A cross-compilation PE64 (execution pending)")
            return
        ran = subprocess.run([str(exe)], cwd=directory, env=env, capture_output=True, text=True, timeout=60)
        assert ran.returncode == 0 and not ran.stderr, (ran.returncode, ran.stdout, ran.stderr)
        assert normalized(ran.stdout) == normalized(EXPECTED), (ran.stdout, EXPECTED)
        verify(directory, original)
        print("PASS B14D2A native GUI (automatic sync, ownership, dirty guard, save, EOF, rebind, lifetime, persisted bytes)")

if __name__ == "__main__":
    main()
