"""Native Windows/Linux A1 compiler gate, separate from the A0 ASM harness."""
import argparse
import os
from pathlib import Path
import platform
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
CASES = {
    "a1_locals.prg": "0\n9\n7\n19\n11\n11\n19",
    "a1_repeat.prg": "2001000",
    "a1_scalar_regression.prg": "2 7 13\n2 first second",
}
CLASS_DECLS = """#include "hbclass.ch"
CLASS TA1Reject
   DATA nValue INIT 7
ENDCLASS
CLASS TA1Other
   DATA nValue INIT 9
ENDCLASS
"""
NEGATIVE_BODIES = {
    "alias": """FUNCTION Main()
   LOCAL a := {}
   LOCAL b
   AAdd(a, TA1Reject():New())
   b := a
   ? Len(b)
RETURN NIL
""",
    "alias_before_append": """FUNCTION Main()
   LOCAL a := {}
   LOCAL b
   b := a
   AAdd(a, TA1Reject():New())
   ? Len(b), Len(a)
RETURN NIL
""",
    "mixed_classes": """FUNCTION Main()
   LOCAL a := {}
   AAdd(a, TA1Reject():New())
   AAdd(a, TA1Other():New())
   ? Len(a)
RETURN NIL
""",
    "mixed_scalar": """FUNCTION Main()
   LOCAL a := {}
   AAdd(a, TA1Reject():New())
   AAdd(a, 5)
   ? Len(a)
RETURN NIL
""",
    "reassignment": """FUNCTION Main()
   LOCAL a := {}
   AAdd(a, TA1Reject():New())
   a := {}
   ? Len(a)
RETURN NIL
""",
    "return_escape": """FUNCTION Escape()
   LOCAL a := {}
   AAdd(a, TA1Reject():New())
RETURN a
FUNCTION Main()
   ? Len(Escape())
RETURN NIL
""",
    "argument_escape": """FUNCTION Consume(a)
RETURN Len(a)
FUNCTION Main()
   LOCAL a := {}
   AAdd(a, TA1Reject():New())
   ? Consume(a)
RETURN NIL
""",
}


def normalized(s):
    return [" ".join(line.split()) for line in s.splitlines() if line.strip()]


def details(result):
    return f"exit={result.returncode}\nstdout:\n{result.stdout}\nstderr:\n{result.stderr}"


def is_bound_error(result):
    """Accept the native diagnostic, with or without its callstack."""
    if result.returncode != 1 or result.stderr:
        return False
    lines = normalized(result.stdout)
    if not lines or lines[0] != "Bound error: array access":
        return False
    tail = lines[1:]
    return not tail or (
        tail[0] == "Callstack:" and len(tail) > 1
        and all(line.startswith("at ") for line in tail[1:])
    )


def compile_prg(compiler, src, exe, target, env, cwd):
    return subprocess.run(
        [str(compiler), str(src), str(exe), "--target=" + target],
        cwd=cwd, env=env, capture_output=True, text=True,
        errors="replace", timeout=180,
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path,
                        help="Path to freshly built hbc executable")
    parser.add_argument("--mingw-bin", type=Path,
                        help="MinGW directory (Windows if needed)")
    parser.add_argument("--direct-members", action="store_true",
                        help="Also require direct a[i]:DATA and a[i]:METHOD()")
    args = parser.parse_args()
    compiler = args.compiler.resolve()
    if not compiler.is_file():
        parser.error(f"compiler not found: {compiler}")
    if platform.machine().lower() not in ("amd64", "x86_64") or (
        os.name != "nt" and platform.system() != "Linux"
    ):
        parser.error("A1 gate targets native x86-64 Windows/Linux")
    target = "windows" if os.name == "nt" else "linux"
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HR_MINGW_CC"] = str(mingw / "gcc.exe")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    cases = dict(CASES)
    if args.direct_members:
        cases["a1_direct_members.prg"] = "42\n42"
    with tempfile.TemporaryDirectory(prefix="hr-oarr-a1-") as tmp:
        cwd = Path(tmp)
        suffix = ".exe" if target == "windows" else ""
        for name, expected in cases.items():
            exe = cwd / (Path(name).stem + suffix)
            built = compile_prg(compiler, HERE / name, exe, target, env, cwd)
            if built.returncode != 0 or not exe.is_file():
                raise RuntimeError(f"{name}: compile failed\n{details(built)}")
            run = subprocess.run(
                [str(exe)], cwd=cwd, env=env, capture_output=True,
                text=True, errors="replace", timeout=60,
            )
            if run.returncode != 0 or run.stderr or normalized(run.stdout) != normalized(expected):
                raise RuntimeError(f"{name}: expected {expected!r}\n{details(run)}")
            print(f"PASS {name}")
        for index in (0, 2):
            name = f"bounds_{index}"
            src = cwd / (name + ".prg")
            exe = cwd / (name + suffix)
            src.write_text(CLASS_DECLS + f"""FUNCTION Main()
   LOCAL a := {{}}
   LOCAL picked
   LOCAL i := {index}
   AAdd(a, TA1Reject():New())
   picked := a[i]
   ? Int(picked:nValue)
RETURN NIL
""", encoding="utf-8")
            built = compile_prg(compiler, src, exe, target, env, cwd)
            if built.returncode != 0 or not exe.is_file():
                raise RuntimeError(f"{name}: compile failed\n{details(built)}")
            run = subprocess.run(
                [str(exe)], cwd=cwd, env=env, capture_output=True,
                text=True, errors="replace", timeout=60,
            )
            if not is_bound_error(run):
                raise RuntimeError(f"{name}: expected defined array error, not a crash\n{details(run)}")
            print(f"PASS {name}")
        for name, body in NEGATIVE_BODIES.items():
            src = cwd / ("reject_" + name + ".prg")
            exe = cwd / ("reject_" + name + suffix)
            src.write_text(CLASS_DECLS + body, encoding="utf-8")
            built = compile_prg(compiler, src, exe, target, env, cwd)
            diagnostic = (built.stdout + "\n" + built.stderr).lower()
            if (built.returncode == 0 or exe.exists()
                    or "error:" not in diagnostic or "panicked at" in diagnostic
                    or "internal compiler error" in diagnostic):
                raise RuntimeError(f"{src.name}: expected explicit rejection\n{details(built)}")
            print(f"PASS reject_{name}")
    print(f"PASS A1 {target} ({len(cases)} native positives, 2 runtime bound errors, {len(NEGATIVE_BODIES)} compile rejections)")
    if not args.direct_members:
        print("Direct indexed member access not included; run --direct-members when supported.")


if __name__ == "__main__":
    main()
