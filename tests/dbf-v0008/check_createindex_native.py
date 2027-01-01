"""Linux x86-64 native DBF runtime test (no Harbour or Rust needed)."""
import hashlib
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def main():
    with tempfile.TemporaryDirectory(prefix="hrdbf-createindex-") as tmp:
        out = Path(tmp)
        source = (ROOT / "tests/gui-native/products_v3.dbf").read_bytes()
        table = out / "products.dbf"
        table.write_bytes(source)
        exe = out / "check"
        subprocess.run(["gcc", "-no-pie", str(HERE / "createindex_native.c"),
                        str(ROOT / "generated/hrdbf_linux.s"), "-o", str(exe)], check=True)
        subprocess.run([str(exe)], cwd=out, check=True)
        index = out / "created.ntx"
        before = index.read_bytes()
        assert len(before) == 2048 and before[22:28] == b"PRECIO"
        print("PASS native NTX create, seek, close/reopen")
        subprocess.run([str(exe), "5"], cwd=out, check=True)
        cdx = out / "created.cdx"
        cdx_before = cdx.read_bytes()
        oracle = (HERE / "fixtures/cdx-hb30/ixw_tag.cdx").read_bytes()
        assert len(cdx_before) == 3072
        assert cdx_before[14:24] == oracle[14:24]
        assert cdx_before[1536+14:1536+24] == oracle[1536+14:1536+24]
        assert cdx_before[2048:2055] == b"PRECIO\0"
        assert table.read_bytes() == source
        print("PASS native independent CDX create, seek, close/reopen and legacy profile")
        for mode, expected in (
            ("1", b"writable exclusive"), ("2", b"requires a CDX filename"),
            ("3", b"requires an NTX filename"), ("4", b"single field name"),
            ("6", b"existing files are not replaced"), ("7", b"different stem"),
            ("8", b"requires a character field"),
        ):
            run = subprocess.run([str(exe), mode], cwd=out, capture_output=True)
            assert run.returncode == 1 and expected in run.stderr, (mode, run)
            assert table.read_bytes() == source and index.read_bytes() == before
            assert cdx.read_bytes() == cdx_before
            assert not any((out / n).exists() for n in ("bad.ntx", "products.cdx", "another.cdx"))
            print("PASS reject " + expected.decode())
        print("DBF unchanged:", hashlib.sha256(source).hexdigest())
        tagged = out / "tagged.dbf"
        tagged.write_bytes(source)
        for mode, dbf, bag in (("9", table, out / "products.cdx"), ("a", tagged, out / "tagged.cdx")):
            subprocess.run([str(exe), mode], cwd=out, check=True)
            data = dbf.read_bytes()
            assert data[28] == (source[28] | 1)
            assert int.from_bytes(data[4:8], "little") == 4
            header = int.from_bytes(data[8:10], "little")
            width = int.from_bytes(data[10:12], "little")
            assert data[header:header+3*width] == source[header:header+3*width]
            assert data[header+3*width:header+4*width] == b" " + b" "*26 + b"05.00".ljust(10)
            assert bag.stat().st_size >= 3072
            print("PASS structural CDX creation, append, flag and autoopen:", bag.name)
        dbf_before = table.read_bytes()
        prod = out / "products.cdx"
        prod_before = prod.read_bytes()
        run = subprocess.run([str(exe), "b"], cwd=out, capture_output=True)
        assert run.returncode == 1 and b"no existing open order" in run.stderr
        assert table.read_bytes() == dbf_before and prod.read_bytes() == prod_before
        print("PASS reject replacement of production CDX")


if __name__ == "__main__":
    main()
