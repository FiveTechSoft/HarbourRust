// --harbour-rdd link step (docs/HARBOUR-RDD-2026-11-16.md).
//
// The emitted assembly calls the DBF seam (hrdbf_app_*) and leaves through
// hr_hb_exitprocess; runtime/hrharbour_rdd.c (own MIT, embedded here)
// implements both over Harbour's VM + RDD. This step needs the tools a
// Harbour user already has: MinGW-w64 gcc (PATH, or HBC_GCC) and a Harbour
// mingw64 install (--harbour-dir=<dir> or HB_DIR). Default hbc builds
// never reach this file.
use std::env;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

const SHIM: &str = lf_str!("../runtime/hrharbour_rdd.c");
const HRVALUE_C: &str = lf_str!("../runtime/hrvalue.c");
const HRVALUE_H: &str = lf_str!("../runtime/hrvalue.h");
const HRDYN_H: &str = lf_str!("../runtime/hrdyn.h");
const HRMETAINFO_H: &str = lf_str!("../runtime/hrdbf_metainfo.h");
const HRORDMETA_H: &str = lf_str!("../runtime/hrdbf_ordmeta.h");
const HRDBF_H: &str = lf_str!("../runtime/hrdbf.h");

// Minimal static set, measured by removing each library in turn: the VM,
// RTL, RDD core, the three DBF drivers, HSX/SIX (needed by the drivers),
// the macro compiler (index keys) and GTCGI. winmm: timeGetTime.
const STATIC_LIBS: &[&str] = &["hbvm", "hbrtl", "hbrdd", "rddcdx", "rddntx", "rddfpt", "hbsix", "hbmacro", "hbcommon", "gtcgi"];
// Known 64-bit import library / DLL pairs, in the original preference order.
// The linker must use the archive for the DLL that is deployed with the exe.
const DLL_PAIRS: &[(&str, &str)] = &[
    ("libharbour-32-x64.a", "harbour-32-x64.dll"),
    ("libharbour-30-x64.a", "harbour-30-x64.dll"),
];

fn harbour_dll_pair(hb: &Path, lib: &Path) -> Result<(&'static str, &'static str), String> {
    let bin = hb.join("bin");
    for &(archive, dll) in DLL_PAIRS {
        if lib.join(archive).is_file() && bin.join(dll).is_file() {
            return Ok((archive, dll));
        }
    }
    Err(format!(
        "{} lacks a complete Harbour mingw64 DLL pair: expected lib/win/mingw64/libharbour-32-x64.a and bin/harbour-32-x64.dll, or libharbour-30-x64.a and bin/harbour-30-x64.dll",
        hb.display()
    ))
}

fn run(cmd: &mut Command, what: &str) -> Result<(), String> {
    let o = cmd.output().map_err(|e| format!("cannot run {}: {}", what, e))?;
    if o.status.success() { return Ok(()); }
    let mut msg = String::from_utf8_lossy(&o.stderr).trim().to_string();
    if msg.is_empty() { msg = String::from_utf8_lossy(&o.stdout).trim().to_string(); }
    Err(format!("{} failed:\n{}", what, msg))
}

pub fn link(asm: &str, out: &str, dir: Option<&str>, dll: bool) -> Result<(), String> {
    let hb = match dir.map(str::to_string).or_else(|| env::var("HB_DIR").ok().filter(|v| !v.is_empty())) {
        Some(d) => PathBuf::from(d),
        None => return Err("no Harbour install given: pass --harbour-dir=<dir> or set HB_DIR (the directory holding include/ and lib/win/mingw64/)".into()),
    };
    let inc = hb.join("include");
    let lib = hb.join("lib").join("win").join("mingw64");
    if !inc.join("hbapi.h").is_file() { return Err(format!("{} is not a Harbour install (missing include/hbapi.h)", hb.display())); }
    let dll_pair = if dll {
        Some(harbour_dll_pair(&hb, &lib)?)
    } else {
        if !lib.join("libhbvm.a").is_file() {
            return Err(format!("{} lacks lib/win/mingw64/libhbvm.a (Harbour mingw64 build expected)", hb.display()));
        }
        None
    };
    let gcc = env::var("HBC_GCC").ok().filter(|v| !v.is_empty()).unwrap_or_else(|| "gcc".to_string());
    match Command::new(&gcc).arg("--version").output() {
        Ok(o) if o.status.success() => {}
        _ => return Err(format!("MinGW-w64 gcc not found ({}): put its bin directory on PATH or set HBC_GCC", gcc)),
    }

    let tmp = env::temp_dir().join(format!("hbc-rdd-{}", std::process::id()));
    fs::create_dir_all(&tmp).map_err(|e| format!("cannot create {}: {}", tmp.display(), e))?;
    let res = (|| {
        for (n, t) in [("hrharbour_rdd.c", SHIM), ("hrvalue.c", HRVALUE_C), ("hrvalue.h", HRVALUE_H), ("hrdyn.h", HRDYN_H), ("hrdbf.h", HRDBF_H), ("hrdbf_ordmeta.h", HRORDMETA_H), ("hrdbf_metainfo.h", HRMETAINFO_H), ("prog.s", asm)] {
            fs::write(tmp.join(n), t).map_err(|e| format!("cannot write {}: {}", tmp.join(n).display(), e))?;
        }
        let mut c = Command::new(&gcc);
        c.args(["-c", "-O2"]).arg(format!("-I{}", inc.display())).arg(format!("-I{}", tmp.display()));
        if dll { c.arg("-DHR_HB_DLL"); }
        c.arg(tmp.join("hrharbour_rdd.c")).arg("-o").arg(tmp.join("shim.o"));
        run(&mut c, "gcc (Harbour RDD shim)")?;
        run(Command::new(&gcc).arg("-c").arg(tmp.join("prog.s")).arg("-o").arg(tmp.join("prog.o")), "gcc (assembling hbc output)")?;
        let mut l = Command::new(&gcc);
        l.args(["-s", "-mconsole"]).arg("-o").arg(out).arg(tmp.join("prog.o")).arg(tmp.join("shim.o")).arg(format!("-L{}", lib.display()));
        if let Some((archive, _)) = dll_pair {
            l.arg(lib.join(archive));
        } else {
            l.arg("-Wl,--gc-sections").arg("-Wl,--start-group");
            for x in STATIC_LIBS { l.arg(format!("-l{}", x)); }
            l.args(["-lkernel32", "-lwinmm", "-Wl,--end-group"]);
        }
        run(&mut l, "gcc (link with Harbour)")?;
        if let Some((_, dll_name)) = dll_pair {
            // The exe loads the DLL from its own directory first.
            let dst = Path::new(out).parent().filter(|p| !p.as_os_str().is_empty()).unwrap_or(Path::new(".")).join(dll_name);
            if !dst.exists() {
                fs::copy(hb.join("bin").join(dll_name), &dst).map_err(|e| format!("cannot copy {} next to the executable: {}", dll_name, e))?;
            }
        }
        Ok(())
    })();
    let _ = fs::remove_dir_all(&tmp);
    res
}

#[cfg(test)]
mod harbour_dll_tests {
    use super::*;

    #[test]
    fn harbour_dll_pairs() {
        // Only file names are being tested here; integration uses real libraries.
        let unique = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).unwrap().as_nanos();
        let hb = env::temp_dir().join(format!("hbc-harbour-dll-{}-{}", std::process::id(), unique));
        struct Cleanup(PathBuf);
        impl Drop for Cleanup {
            fn drop(&mut self) { let _ = fs::remove_dir_all(&self.0); }
        }
        let _cleanup = Cleanup(hb.clone());
        let lib = hb.join("lib").join("win").join("mingw64");
        let bin = hb.join("bin");
        fs::create_dir_all(&lib).unwrap();
        fs::create_dir_all(&bin).unwrap();

        assert!(harbour_dll_pair(&hb, &lib).is_err());
        fs::write(lib.join("libharbour-30-x64.a"), b"").unwrap();
        fs::write(bin.join("harbour-30.dll"), b"").unwrap(); // 32-bit DLL is not a match
        assert!(harbour_dll_pair(&hb, &lib).is_err());
        fs::write(bin.join("harbour-32-x64.dll"), b"").unwrap(); // wrong version
        assert!(harbour_dll_pair(&hb, &lib).is_err());
        fs::write(bin.join("harbour-30-x64.dll"), b"").unwrap();
        assert_eq!(harbour_dll_pair(&hb, &lib).unwrap(), ("libharbour-30-x64.a", "harbour-30-x64.dll"));
        fs::write(lib.join("libharbour-32-x64.a"), b"").unwrap();
        assert_eq!(harbour_dll_pair(&hb, &lib).unwrap(), ("libharbour-32-x64.a", "harbour-32-x64.dll"));
        fs::remove_file(bin.join("harbour-32-x64.dll")).unwrap();
        assert_eq!(harbour_dll_pair(&hb, &lib).unwrap(), ("libharbour-30-x64.a", "harbour-30-x64.dll"));
        fs::remove_file(bin.join("harbour-30-x64.dll")).unwrap();
        assert!(harbour_dll_pair(&hb, &lib).is_err());
    }
}
