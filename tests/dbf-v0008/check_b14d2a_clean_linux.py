"""Exercise production clean/dirty logic with actual DBF and a synthetic GUI."""
import argparse
from pathlib import Path
import subprocess
import tempfile
from check_b14d1_stamp_linux import MOCK, fixtures, normalized, ROOT

MAIN = """
FUNCTION MockCheck(h)
RETURN h < 20
FUNCTION MockText(h)
   IF h >= 30
      RETURN ""
   ENDIF
   IF h >= 20
      RETURN "DIFF"
   ENDIF
   IF h == 12
      RETURN "A"
   ENDIF
RETURN "OLD"
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   dbGoTop()
   ? "CLEAN", HrDbControlsClean(1)
   ? "DIRTY", HrDbControlsClean(2)
   FieldPut(1," A")
   ? "LEADING", HrDbControlsClean(1)
   dbGoBottom()
   dbSkip()
   ? "EOF", HrDbControlsClean(3), HrDbControlsClean(1)
RETURN NIL
"""
def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    a = p.parse_args()
    source = (ROOT/"gui/dbcontrols.prg").read_text()
    start = source.index("FUNCTION HrDbCheckRefresh")
    stop = source.index("// The source selects", start)
    two = source.index("FUNCTION HrDbControlsClean")
    end = source.index("\n#endif", two)
    extracted = source[start:stop] + source[two:end]
    pairs = [("HrGuiDbNext(hForm, h)", "MockDbNext(Int(hForm), Int(h))"),
             ("HrGuiDbNext(hForm, 0)", "MockDbNext(Int(hForm), 0)"),
             ("HrGuiDbMode(h)", "MockDbMode(Int(h))"),
             ("HrGuiDbField(h)", "MockDbField(Int(h))"),
             ("HrGuiError()", "MockError()"),
             ('UI_GetProp(h, "lChecked")', 'MockCheck(Int(h))'),
             ('UI_GetProp(h, "cText")', 'MockText(Int(h))')]
    for old, new in pairs:
        extracted = extracted.replace(old, new)
    with tempfile.TemporaryDirectory(prefix="hr-b14d2a-clean-") as tmp:
        d = Path(tmp)
        for name, raw in fixtures().items():
            (d/name).write_bytes(raw)
        (d/"main.prg").write_text(MAIN+"\n"+extracted+"\n"+MOCK)
        cmd = [str(a.compiler.resolve()), str(d/"main.prg"), str(d/"test"),
               "--target=linux", "--external-as"]
        built = subprocess.run(cmd, cwd=d, capture_output=True, text=True, timeout=180)
        assert built.returncode == 0, (built.stdout, built.stderr)
        run = subprocess.run([str(d/"test")], cwd=d, capture_output=True, text=True, timeout=60)
        assert run.returncode == 0 and not run.stderr, (run.returncode, run.stdout, run.stderr)
        assert normalized(run.stdout) == normalized("CLEAN .T.\nDIRTY .F.\nLEADING .F.\nEOF .T. .F."), run.stdout
    print("PASS B14D2A Linux clean/dirty (real DBF, mock controls, padding, leading spaces, EOF)")
if __name__ == "__main__":
    main()
