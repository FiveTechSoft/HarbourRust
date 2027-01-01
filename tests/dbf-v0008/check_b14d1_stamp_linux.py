"""Execute the production stamp/schema functions on Linux with synthetic GUI registry.
Only the Win32 registry calls are substituted, with explicit integer arguments
for this compiler's Linux mock-function ABI. No GUI or post-write loop is emulated.
"""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile
from check_b14d1_datasource_post import fixtures
from check_b14a_browse_grid import normalized

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
MOCK = """
FUNCTION MockDbNext(hForm, h)
   IF h == 0
      RETURN hForm*10+1
   ENDIF
   IF h < hForm*10+4
      RETURN h+1
   ENDIF
RETURN 0
FUNCTION MockDbMode(h)
RETURN Int(h-Int(h/10)*10)
FUNCTION MockDbField(h)
   LOCAL n := Int(h-Int(h/10)*10)
   IF n < 3
      RETURN 1
   ENDIF
   IF n == 3
      RETURN 2
   ENDIF
RETURN 3
FUNCTION MockError()
RETURN 0
"""
MAIN = """
FUNCTION Main()
   LOCAL nArea, nOther, cStamp := HB_CStr("")
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   dbGoTop()
   nArea := Select()
   cStamp := HrDbEditStamp(1)
   ? "STAMP", Len(cStamp)>0
   dbUseArea(.T., "DBFNTX", "other.dbf", "OTHER", .F., .T.)
   nOther := Select()
   dbSelectArea(Int(nArea))
   ? "EQUAL", HrDbStampMatches(1, Int(nOther), cStamp), Select()==nOther
   dbSelectArea(Int(nArea))
   dbGoTo(2)
   ? "STALE", HrDbStampMatches(1, Int(nOther), cStamp), Select()==nOther
   dbSelectArea(Int(nArea))
   dbGoTop()
   FieldPut(2,"DIFF")
   ? "VALUE", HrDbStampMatches(1, Int(nOther), cStamp), Select()==nOther
   dbSelectArea(Int(nArea))
   FieldPut(2,"OLD")
   ? "REGISTRY", HrDbStampMatches(2, Int(nOther), cStamp), Select()==nOther
   dbSelectArea(Int(nArea))
   dbGoTop()
   dbSkip(-1)
   ? "BOF", Len(HrDbEditStamp(1))
   dbGoBottom()
   dbSkip()
   ? "EOF", Len(HrDbEditStamp(1))
RETURN NIL
"""
EXPECTED = """STAMP .T.
EQUAL .T. .T.
STALE .F. .T.
VALUE .F. .T.
REGISTRY .F. .T.
BOF 0
EOF 0"""

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    a = p.parse_args()
    if os.name == "nt":
        p.error("this is the Linux GNU-as gate")
    source = (ROOT/"gui/dbcontrols.prg").read_text()
    start = source.index("FUNCTION HrDbCheckRefresh")
    stop = source.index("// The source selects", start)
    two = source.index("FUNCTION HrDbEditStamp")
    end = source.index("\n#endif", two)
    extracted = source[start:stop] + source[two:end]
    for old, new in [("HrGuiDbNext(hForm, h)", "MockDbNext(Int(hForm), Int(h))"),
                     ("HrGuiDbNext(hForm, 0)", "MockDbNext(Int(hForm), 0)"),
                     ("HrGuiDbMode(h)", "MockDbMode(Int(h))"),
                     ("HrGuiDbField(h)", "MockDbField(Int(h))"),
                     ("HrGuiError()", "MockError()")]:
        extracted = extracted.replace(old, new)
    with tempfile.TemporaryDirectory(prefix="hr-b14d1-stamp-") as tmp:
        d = Path(tmp)
        for name, raw in fixtures().items():
            (d/name).write_bytes(raw)
        (d/"stamp.prg").write_text(extracted+"\n"+MOCK)
        (d/"main.prg").write_text(MAIN)
        cmd = [str(a.compiler.resolve()), str(d/"main.prg"), str(d/"test"),
               "--target=linux", "--external-as", "--with="+str(d/"stamp.prg")]
        built = subprocess.run(cmd, cwd=d, capture_output=True, text=True, timeout=180)
        assert built.returncode == 0 and (d/"test").is_file(), (built.stdout, built.stderr)
        run = subprocess.run([str(d/"test")], cwd=d, capture_output=True, text=True, timeout=60)
        assert run.returncode == 0 and not run.stderr, (run.returncode, run.stdout, run.stderr)
        assert normalized(run.stdout) == normalized(EXPECTED), (run.stdout, EXPECTED)
    print("PASS B14D1 Linux stamp/schema (real DBF, synthetic form registry, record/value/registry/BOF/EOF/area)")
if __name__ == "__main__":
    main()
