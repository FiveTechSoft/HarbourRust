"""B15F repeatable platform gate. Separate native, mock and compile-only evidence."""
import argparse
import hashlib
import json
import os
import platform
from pathlib import Path
import subprocess
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    p.add_argument("--mingw-bin", type=Path)
    p.add_argument("--profile", required=True, choices=("linux", "windows", "pe", "portability"))
    p.add_argument("--report", required=True, type=Path, help="New directory: logs and matrix.json")
    a = p.parse_args()
    host = platform.system()
    if a.profile == "windows" and host != "Windows":
        p.error("Windows native profile requires Windows and an interactive desktop")
    if a.profile == "linux" and (host != "Linux" or platform.machine() != "x86_64"):
        p.error("Linux native DBF gate requires Linux x86_64")
    if a.profile == "windows" and not a.mingw_bin:
        p.error("Windows native profile requires --mingw-bin")
    compiler = a.compiler.resolve()
    if not compiler.is_file():
        p.error("compiler not found")
    report = a.report.resolve()
    report.mkdir(parents=True, exist_ok=False)
    env = os.environ.copy()
    mingw = []
    if a.mingw_bin:
        m = a.mingw_bin.resolve()
        mingw = ["--mingw-bin", str(m)]
        env["PATH"] = str(m) + os.pathsep + env.get("PATH", "")
        env["HR_MINGW_CC"] = str(m / "gcc.exe")
        env["HBC_GCC"] = str(m / "gcc.exe")
    meta = {"profile":a.profile, "host":host, "architecture":platform.machine(),
            "compiler_sha256":hashlib.sha256(compiler.read_bytes()).hexdigest(),
            "results":[], "complete":False,
            "limitations":["No real Mac/Android DBF or GUI certification.",
                           "Linux view tests use mock GUI; Win64 mock is not Windows.",
                           "PE compilation is not native execution."]}
    def checkpoint():
        dest=report/"matrix.json"
        temp=report/"matrix.json.tmp"
        temp.write_text(json.dumps(meta,indent=2)+"\n",encoding="utf-8")
        temp.replace(dest)
    checkpoint()
    def run(name, evidence, cmd, verify=None):
        row={"test":name,"evidence":evidence,"status":"RUNNING","command":[str(x) for x in cmd]}
        meta["results"].append(row);checkpoint()
        log=report/(name+".log")
        start=time.monotonic()
        with log.open("wb") as f:
            try:
                r=subprocess.run(cmd,cwd=ROOT,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=300)
                row["exit_code"]=r.returncode
                if r.returncode==0 and verify:
                    verify()
                row["status"]="PASS" if r.returncode==0 else "FAIL"
            except (subprocess.TimeoutExpired,OSError,AssertionError,ValueError) as ex:
                f.write(("\n"+repr(ex)+"\n").encode())
                row["status"]="FAIL"
        row["elapsed_seconds"]=round(time.monotonic()-start,3)
        row["log"]=log.name; checkpoint()
        print(f"{row['status']} {name} [{evidence}] ({row['elapsed_seconds']}s)",flush=True)
    def py(name, script, evidence, flags=(), needs_compiler=True, cc=False):
        cmd=[sys.executable,"-u",str(HERE/(script+".py"))]
        if needs_compiler: cmd+=["--compiler",str(compiler)]
        if cc: cmd+=mingw
        run(name,evidence,cmd+list(flags))
    if a.profile == "linux":
        run("v0027_baseline","Linux native ELF",["bash",str(HERE/"run_v0027_linux.sh"),str(compiler)])
        for name,script in (("b11b_locks","check_b11b"),("shared_locks","check_shared_lock"),
                            ("dbt_memo","check_b12b1"),("fpt_memo","check_b12b2")):
            py(name,script,"Linux independent native processes",needs_compiler=False)
        for name,script in (("b14d3_cells","check_b14d3_cell_linux"),("b14d7_cells","check_b14d7_extended_linux"),
                            ("b14d8_virtual","check_b14d8_virtual_linux"),("b15a_edit","check_b15a_virtual_linux"),
                            ("b15b_crud","check_b15b_virtual_crud_linux")):
            py(name,script,"Linux DBF native, GUI mock")
        py("b15c_query","check_b15c_virtual_query","Linux native console")
        py("b15d_owner","check_b15d_lock_ownership","Linux two native processes")
        run("win64_mock_suite","Win64 ABI execution with fake Win32 on Linux",["bash",str(ROOT/"tests/gui-native/run_mock.sh")])
    elif a.profile in ("windows","pe"):
        compile_only=a.profile=="pe"
        suffix=["--compile-only"] if compile_only else []
        evidence="PE64 compile only" if compile_only else "Windows native"
        tests=[
            ("b14d6_doubleclick","check_b14d6_datasource_dblclick",[]),
            ("b14d7_extended","check_b14d7_extended_cells",[]),
            ("b14d8_million","check_b14d8_virtual_views",["--all-features"]),
            ("b15a_edit","check_b15a_virtual_edit",["--all-features"]),
            ("b15b_crud","check_b15b_virtual_crud",["--all-features"]),
            ("b15c_gui","check_b15c_virtual_query",["--gui"]),
            ("b15abc_combined","check_b15abc_combined",[]),
            ("b15d_owner","check_b15d_lock_ownership",[]),
            ("b15e_resources","check_b15e_resources",[]),
        ]
        if not compile_only:
            py("b13_table","check_b13_table",evidence,cc=True)
            py("b15c_console","check_b15c_virtual_query",evidence,cc=True)
        for name,script,flags in tests:
            py(name,script,evidence,suffix+flags,cc=True)
    else:
        # Only compatibility smoke of existing unrelated targets; no claims
        # of DBF or native graphical support on those targets.
        with tempfile.TemporaryDirectory(prefix="hr-b15f-port-") as tmp:
            d=Path(tmp)
            for tag,cpu in (("macho",0x01000007),("macho-arm64",0x0100000c)):
                exe=d/tag
                def check(exe=exe,cpu=cpu):
                    import struct
                    data=exe.read_bytes()
                    assert len(data)>32 and struct.unpack_from("<II",data)==(0xfeedfacf,cpu)
                run(tag,"Mach-O hello compile/header only",
                    [str(compiler),str(ROOT/"tests/samples/hello.prg"),str(exe),"--target="+tag],check)
            dest=d/"login"
            def check_login():
                assert (dest/"LoginConfig.java").is_file()
            run("android_login","Android login configuration generator only",
                [sys.executable,str(ROOT/"tools/android-login.py"),str(ROOT/"tests/android-login/login.prg"),str(dest)],check_login)
    meta["complete"]=True
    meta["passed"]=sum(r["status"]=="PASS" for r in meta["results"])
    meta["failed"]=sum(r["status"]=="FAIL" for r in meta["results"])
    checkpoint()
    print(f"Matrix {a.profile}: {meta['passed']} passed, {meta['failed']} failed; {report}",flush=True)
    return int(meta["failed"]!=0)

if __name__ == "__main__":
    sys.exit(main())
