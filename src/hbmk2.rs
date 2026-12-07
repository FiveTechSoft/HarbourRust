// hbmk2-compatible front end (subset). Invoked as `hbmk2` (argv[0] stem) or
// `hbc --hbmk2 ...`. It only translates options, expands .hbp/.hbm files and
// runs the normal hbc compiler; every form it does not model is a named
// rejection (exit 6, like a failed Harbour compile).
use std::path::{Path, PathBuf};
use std::process::Command;

const GT_NOTE: &str = "hbmk2: Warning: no -gtstd: Harbour's default GT writes terminal escape sequences; hbc executables always write plain gtstd-style output.";

struct Plan {
    sources: Vec<PathBuf>,
    out: Option<PathBuf>,
    incs: Vec<String>,
    defs: Vec<String>,
    run: bool,
    gtstd: bool,
    es2: bool,
    warn_hi: bool,
    quiet: bool,
}

fn rej(msg: &str) -> i32 {
    eprintln!("hbmk2: Error: {} (not supported by hbc's hbmk2 mode)", msg);
    6
}

fn resolve(base: &Path, p: &str) -> PathBuf {
    let pb = PathBuf::from(p);
    if pb.is_absolute() { pb } else { base.join(pb) }
}

fn expand(args: &[String], base: &Path, depth: usize, plan: &mut Plan) -> Result<(), String> {
    if depth > 8 { return Err("project files nested too deep".to_string()); }
    for a in args {
        let a = a.as_str();
        if a.contains('"') || a.contains('\'') { return Err(format!("quoted token `{}` (quotes in command lines or project files are not modelled)", a)); }
        if !a.starts_with('-') && !a.starts_with('@') {
            let low = a.to_ascii_lowercase();
            if low.ends_with(".hbp") || low.ends_with(".hbm") {
                let path = resolve(base, a);
                let text = std::fs::read_to_string(&path).map_err(|_| format!("cannot open project file {}", a))?;
                let dir = path.parent().map(|p| p.to_path_buf()).unwrap_or_else(|| PathBuf::from("."));
                let mut toks: Vec<String> = Vec::new();
                for line in text.lines() {
                    let line = line.trim();
                    if line.is_empty() || line.starts_with('#') { continue; }
                    toks.extend(line.split_whitespace().map(|s| s.to_string()));
                }
                expand(&toks, &dir, depth + 1, plan)?;
            } else if low.ends_with(".prg") {
                plan.sources.push(resolve(base, a));
            } else {
                return Err(format!("source type of `{}` is not supported (only .prg, .hbp, .hbm)", a));
            }
            continue;
        }
        match a {
            // HBMK-1: options whose only effect in hbmk2 is on the C compile/link or a Windows resource;
            // the observable program is the same as without them (probed against the oracle).
            "-mt" | "-cpp" | "-gui" | "-debug" | "-ignore" => {}
            "-gtcgi" => plan.gtstd = true,
            _ if ["-warn=", "-cflag=", "-prgflag=", "-ldflag=", "-icon="].iter().any(|k| a.starts_with(k)) => {}
            _ if a.eq_ignore_ascii_case("-main=main") || a == "-plat=linux" || a == "-comp=gcc" => {}
            _ if a.starts_with('@') && a.len() > 1 => {
                let path = resolve(base, &a[1..]);
                let text = std::fs::read_to_string(&path).map_err(|_| format!("cannot open list file {}", a))?;
                let dir = path.parent().map(|p| p.to_path_buf()).unwrap_or_else(|| PathBuf::from("."));
                let mut toks: Vec<String> = Vec::new();
                for line in text.lines() {
                    let line = line.trim();
                    if line.is_empty() || line.starts_with('#') { continue; }
                    toks.extend(line.split_whitespace().map(|s| s.to_string()));
                }
                expand(&toks, &dir, depth + 1, plan)?;
            }
            "-n" | "-n1" | "-n2" | "-hbexe" | "-std" | "-st" | "-static" | "-fullstatic"
            | "-optim" | "-optim-" | "-strip" | "-strip-" | "-inc" | "-inc-" | "-trace" | "-trace-" | "-debug-" | "-w0" | "-w1" | "-w2" | "-w3"
            | "-es0" | "-es1" | "-beep-" | "-ignore-" | "-nulrdd-" | "-pic" | "-pic-" | "-map-" | "-cpp-" | "-clean-" | "-rebuild-" => {
                if a == "-w2" || a == "-w3" { plan.warn_hi = true; }
            }
            "-q" | "-q0" | "-quiet" => plan.quiet = true,
            "-es2" => plan.es2 = true,
            "-gtstd" => plan.gtstd = true,
            "-run" => plan.run = true,
            "-i-" | "-I-" => return Err(format!("`{}` (clear the include path) is not modelled", a)),
            _ if a.starts_with("-inc") && !a.starts_with("-incpath=") => return Err(format!("`{}` is an hbmk2 option that hbc does not model", a)),
            _ if ["-icon", "-implib", "-inst", "-info", "-ignore", "-instpath", "-instfile", "-install"].iter().any(|k| a.starts_with(k)) => return Err(format!("`{}` is an hbmk2 install/icon/library option that hbc does not model (Harbour accepts it; -instpath copies the executable)", a)),
            _ if a.starts_with("-o") && a.contains('=') => return Err(format!("`{}` is not a plain output name", a)),
            _ if a.starts_with("-o") && a.len() > 2 => plan.out = Some(resolve(base, &a[2..])),
            _ if a.starts_with("-incpath=") => plan.incs.push(resolve(base, &a[9..]).to_string_lossy().into_owned()),
            _ if (a.starts_with("-i") || a.starts_with("-I")) && a.len() > 2 => plan.incs.push(resolve(base, &a[2..]).to_string_lossy().into_owned()),
            _ if a.starts_with("-D") && a.len() > 2 => plan.defs.push(a[2..].to_string()),
            _ if a.starts_with("-gt") => return Err(format!("`{}`: only -gtstd output is modelled", a)),
            _ if a.starts_with("-l") || a.starts_with("-L") => return Err(format!("`{}`: libraries are not linked by hbc (no module linking)", a)),
            "-mt" | "-shared" | "-fullshared" | "-fixshared" | "-gui" | "-hblib" | "-hbdyn" | "-hbdynvm" => return Err(format!("`{}` is not supported", a)),
            _ if a.starts_with("-main=") || a.starts_with("-request=") => return Err(format!("`{}` is not supported", a)),
            _ => return Err(format!("unknown or unmodelled option `{}`", a)),
        }
    }
    Ok(())
}

pub fn run(args: &[String]) -> i32 {
    let base = PathBuf::from(".");
    let mut plan = Plan { sources: Vec::new(), out: None, incs: Vec::new(), defs: Vec::new(), run: false, gtstd: false, es2: false, warn_hi: false, quiet: false };
    if let Err(e) = expand(args, &base, 0, &mut plan) { return rej(&e); }
    if plan.sources.is_empty() { return rej("no source file"); }
    if plan.es2 && plan.warn_hi { return rej("-w2/-w3 with -es2 turns Harbour warnings into errors that hbc does not report"); }
    if !plan.gtstd { eprintln!("{}", GT_NOTE); }
    // Several .prg: the module that defines Main is the entry (as with the oracle), the others are extra units.
    let mut extra: Vec<PathBuf> = Vec::new();
    if plan.sources.len() > 1 {
        let has_main = |p: &PathBuf| std::fs::read_to_string(p).map(|t| t.lines().any(|l| { let w: Vec<String> = l.split_whitespace().map(|x| x.to_ascii_lowercase()).collect(); w.len() >= 2 && (w[0] == "procedure" || w[0] == "function") && (w[1] == "main" || w[1].starts_with("main(")) })).unwrap_or(false);
        let k = plan.sources.iter().position(|p| has_main(p)).unwrap_or(0);
        let first = plan.sources.remove(k);
        extra = std::mem::take(&mut plan.sources);
        plan.sources = vec![first];
    }
    let src = plan.sources[0].clone();
    if !src.exists() { eprintln!("Cannot open {}, assumed external", src.display()); return 6; }
    let out = plan.out.clone().unwrap_or_else(|| PathBuf::from(src.file_stem().unwrap_or_default()));
    if let (Ok(a), Ok(b)) = (std::fs::canonicalize(&src), std::fs::canonicalize(&out)) { if a == b { return rej("the output file is the source file (Harbour overwrites the source with the executable)"); } }
    if out.with_extension("") == src.with_extension("") && out.extension().map_or(false, |e| e.eq_ignore_ascii_case("prg")) { return rej("the output name ends in .prg like a source file"); }
    if let Some(dir) = out.parent() { if !dir.as_os_str().is_empty() { let _ = std::fs::create_dir_all(dir); } }
    let exe = match std::env::current_exe() { Ok(e) => e, Err(_) => return rej("cannot locate the compiler") };
    let mut c = Command::new(exe);
    c.arg("--hbc-compile");
    c.arg(&src).arg(&out);
    for e in &extra { if !e.exists() { eprintln!("Cannot open {}, assumed external", e.display()); return 6; } c.arg(format!("--with={}", e.display())); }
    if let Some(d) = src.parent() { if !d.as_os_str().is_empty() { c.arg("-I").arg(d); } }
    for i in &plan.incs { c.arg("-I").arg(i); }
    for d in &plan.defs { c.arg(format!("-D{}", d)); }
    match c.output() {
        Ok(o) if o.status.success() => { if !plan.quiet { print!("{}", String::from_utf8_lossy(&o.stdout)); } }
        Ok(o) => { print!("{}", String::from_utf8_lossy(&o.stdout)); eprint!("{}", String::from_utf8_lossy(&o.stderr)); return 6; }
        Err(_) => return 6,
    }
    if plan.run {
        let mut p = out.clone();
        if p.is_relative() { p = Path::new(".").join(p); }
        let _ = Command::new(p).status();
    }
    0
}
