// real_main_emit, extracted from hbc.rs in round 236
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-235: the code moved verbatim, modulo a
// four-space dedent (the block sits one level
// shallower here) and the 10 multiline-string
// continuation lines (the two hbc_aclone_alloc stub
// literals and the hrm_fail format literal), which
// keep their exact bytes (their leading spaces are
// string content, i.e. emitted assembler). The span
// has 3 blank lines, kept as-is. The inverse check in
// move236.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// First extraction from real_main (1,420 lines
// before this round, the smallest of the remaining
// giants; parse_stmts and type_expr are larger, and
// check_stmts stays blocked by its post-match
// observe). The moved span is the whole Pass-2
// emission tail: the LLVM emit branch, the DATA INIT
// type checks, the late runtime guards, emit_asm
// plus the hbc_aclone_alloc stub, the EXIT-hook
// fatal-notice guard, prune/peephole/loopreg, and
// every output route (Harbour RDD link, explicit .s,
// Mach-O ARM64/Intel, Windows PE64 external/internal,
// Linux external as/ld, direct ELF).
// RETURN EQUIVALENCE: the span is the tail of
// real_main (nothing follows it but the closing
// brace), so each of its 10 code `return;` statements
// (LLVM Darwin sidecars, LLVM sidecar, RDD link,
// explicit .s, Mach-O ARM64, Mach-O Intel, Windows
// external, Windows internal, Linux external) returns
// from real_main exactly as return from this function
// returns to real_main's last statement. No token is
// rewritten. Audit: 0 break, 0 continue, braces
// 154/154, 31 process::exit calls unchanged, 16
// thread-local .with accesses unchanged (the
// thread-locals stay defined in hbc.rs, shared, not
// moved). Closures capture only parameters and
// locals of the span.
// PARAMETERS (the span's free locals, measured):
// pos/target/macho/macho_arm64/ext_dylib/instrument/
// llvm/no_arena/no_prune/no_peephole/no_loopreg/
// external_as/llvm_trace/harbour_dir/harbour_dll/
// explicit_output/funcs/externs are read only and
// passed by reference or Copy; sigs is mutated by
// the DATA INIT type_expr calls (which take
// &mut sigs verbatim) and, the span being the tail
// of real_main with no later use, is moved in by
// value as `mut sigs`; the caller's declaration
// drops its now-unused `mut` (the only token changed
// outside the span, keeping the 9-warning build).
// No other real_main local is referenced (args,
// incdirs, with_files, cli_defines, no_escape,
// no_vas, hash_case_mode, prog, field_decls,
// byref_* and has_main have 0 hits in the span; the
// two `src` hits are comments).
// FREE NAMES: types Func, Local, Sig, Target; fns
// check_data_value, emit_asm,
// gtstd_terminal_boundaries, hb_rdd, type_expr,
// uses_macro_runtime; sibling modules hasm, hbrdd,
// hmacho, llvm_darwin, llvm_scalar, loopreg, peep,
// prune, vas; thread-locals ARENA_ACTIVE, ARENA_MAP,
// CLASSES, DBF_USED, FILE_USED,
// LITERAL_CDPSELECT_USED, LITERAL_GT_USE,
// LLVM_CONSOLE_SIDECAR, RAW_TERMCP_USE,
// SET_CONSOLE_LINE, STR_PRELUDE, THREADS; std
// imports env, fs, process. All resolve via super::.
// NAME SHARING: module and fn share the name, so the
// call site qualifies to the module path
// (round-200 precedent).

use super::{
    check_data_value, emit_asm, env, fs,
    gtstd_terminal_boundaries, hasm, hb_rdd, hbrdd,
    hmacho, llvm_darwin, llvm_scalar, loopreg, peep,
    process, prune, type_expr, uses_macro_runtime,
    vas, Func, Local, Sig, Target, ARENA_ACTIVE,
    ARENA_MAP, CLASSES, DBF_USED, FILE_USED,
    LITERAL_CDPSELECT_USED, LITERAL_GT_USE,
    LLVM_CONSOLE_SIDECAR, RAW_TERMCP_USE,
    SET_CONSOLE_LINE, STR_PRELUDE, THREADS,
};

pub(crate) fn llvm_runtime(target: Target) -> String {
    // Sidecar-only console profile. Do not enable native frontend
    // admissions or change the Windows/Darwin experimental routes.
    LLVM_CONSOLE_SIDECAR.with(|v|v.set(target==Target::Linux && !THREADS.with(|t|t.get())));
    let mut rt = emit_asm(&[], &[], &[], target, false);
    LLVM_CONSOLE_SIDECAR.with(|v|v.set(false));
    if target==Target::Linux && !THREADS.with(|t|t.get()) {
        rt.push_str("\n.text\n.globl rt_console_begin\nrt_console_begin:\n    movq $1, hbc_console_mode(%rip)\n    ret\n.globl rt_console_end\nrt_console_end:\n    sub $8, %rsp\n    call hbc_gtstd_finish\n    add $8, %rsp\n    movq $0, hbc_console_mode(%rip)\n    ret\n");
    }
    rt = rt.replace("call hbc_fn_main", "call ll_main");
    rt
}

#[allow(clippy::too_many_arguments)]
pub(crate) fn real_main_emit(pos: &Vec<&String>, target: Target, macho: bool, macho_arm64: bool, ext_dylib: &Option<String>, instrument: bool, llvm: bool, no_arena: bool, no_prune: bool, no_peephole: bool, no_loopreg: bool, external_as: bool, llvm_trace: bool, harbour_dir: &Option<String>, harbour_dll: bool, explicit_output: bool, funcs: &Vec<Func>, mut sigs: Vec<Sig>, externs: &Vec<String>) {
// Pass 2: generate x86-64 assembly from the validated AST only.
if llvm {
    if FILE_USED.with(|v|v.get()) {eprintln!("error: FILE/SET DEFAULT/PATH are not implemented by the experimental LLVM backend");process::exit(1);}
    match llvm_scalar::emit(&funcs, &sigs, target, llvm_trace) {
        Ok(ir) => { fs::write(pos[1], &ir).unwrap();
            // The unchanged feasibility workflow builds this compiler on Darwin
            // ARM64, while keeping --target=linux for the portable LLVM AST.
            // Choose only the sidecar ABI by host; native emitters are untouched.
            if target == Target::Linux && cfg!(all(target_os="macos",target_arch="aarch64")) {
                fs::write(format!("{}.runtime.s",pos[1]), llvm_darwin::arm64()).unwrap();
                return;
            }
            if target == Target::Linux && cfg!(all(target_os="macos",target_arch="x86_64")) {
                fs::write(format!("{}.runtime.s",pos[1]), llvm_darwin::intel()).unwrap();
                return;
            }
            let mut rt = llvm_runtime(target);
            if ir.contains("declare {ptr, i64} @hbc_curdir_linux()") {
                rt.push_str("\n.globl hbc_curdir_linux\n");
                rt.push_str(super::CURDIR_LINUX_HELPER);
            }
            if ir.contains("declare {ptr, i64} @hbc_os_uname_linux()") {
                rt.push_str("\n.globl hbc_os_uname_linux\n");
                rt.push_str(super::OS_UNAME_LINUX_HELPER);
            }
            // Linux x86-64 hbc_strcpy already takes ptr/len in rdi/rsi and
            // returns the independent allocation in rax.
            // SysV passes the double in xmm0 and the independent display
            // metadata in rdi, exactly the existing sidecar convention.
            if ir.contains("declare void @rt_print_decimal(") {
                rt.push_str("\n.text\n.globl rt_print_decimal\nrt_print_decimal:\n    jmp hbc_print_f64\n");
            }
            if ir.contains("declare ptr @rt_strcpy(") {
                rt.push_str("\n.text\n.globl rt_strcpy\nrt_strcpy:\n    jmp hbc_strcpy\n");
            }
            // Attach only the stderr renderers this module calls. Their
            // legacy register convention needs a small SysV adapter.
            let adapters=[("estr","str","    mov %rdi, %rax\n    mov %rsi, %rdx\n"),
                ("eint","i64","    mov %rdi, %rax\n"),
                ("ecomputed","i64c","    mov %rdi, %rax\n")];
            let mut numeric_helpers=Vec::new();
            let mut needs_stderr=false;
            for (name,helper,setup) in adapters {
                if ir.contains(&format!("declare void @rt_{}(",name)) {
                    needs_stderr=true;
                    if helper!="str" {numeric_helpers.push(helper);}
                    rt.push_str(&format!("\n.text\n.globl rt_{name}\nrt_{name}:\n{setup}    jmp hbc_eprint_{helper}\n"));
                }
            }
            if ir.contains("declare void @rt_esep(") {
                rt.push_str("\n.text\n.globl rt_esep\nrt_esep:\n    lea .Lpad20(%rip), %rax\n    mov $1, %edx\n    jmp hbc_eprint_str\n");
                needs_stderr=true;
            }
            if needs_stderr {
                // Every stderr renderer uses the raw writer, including
                // integer renderers when no string or separator is emitted.
                let mut helpers=vec!["str"];
                helpers.extend(numeric_helpers);
                let original=rt.clone();
                super::finalize_trace_dispatch::append_stderr_helpers(&mut rt,&original,target,&helpers);
            }
            rt.push_str("\n.globl hbc_trace_top\n");
            // Same hbc_aclone_alloc stub the main path appends (VAS never
            // active on the LLVM path): the unpruned sidecar references it
            // from hbc_aclone_i/hbc_aclone_s and would not link otherwise.
            rt.push_str("\n.text\nhbc_aclone_alloc:\n    jmp hbc_alloc\n");
            fs::write(format!("{}.runtime.s",pos[1]), rt).unwrap();
            return;
        },
        Err(e) => {eprintln!("error: {}",e);process::exit(1);}
    }
}
// DATA INIT expressions get their type check here (the class table
// carried them as syntax; scalar/Dyn-representable only).
CLASSES.with(|c| {
    for ci in c.borrow().iter() {
        for (_, e) in &ci.inits {
            let mut ienv: Vec<Local> = Vec::new();
            match type_expr(e, &mut ienv, &mut sigs, 0) {
                Ok(t) => {
                    if let Err(m) = check_data_value(0, "INIT", t) {
                        eprintln!("error: class `{}`: {}", ci.name, m);
                        process::exit(1);
                    }
                }
                Err(m) => { eprintln!("error: class `{}`: {}", ci.name, m); process::exit(1); }
            }
        }
    }
});
if DBF_USED.with(|v|v.get()) {
    if let Some(n)=SET_CONSOLE_LINE.with(|v|v.get()) {
        eprintln!("error: line {}: SET TALK/ECHO with DBF operations is not in this increment (TALK feedback is not implemented)",n);
        process::exit(1);
    }
}
// DATA INIT type checks above can still request MEMVAR support. Reject
// only after those checks and before emitting any native output.
let uses_macro = uses_macro_runtime();
let single_thread_atsay = STR_PRELUDE.with(|v| v.get()) && !THREADS.with(|v| v.get());
let raw_termcp = RAW_TERMCP_USE.with(|state| state.get());
// Lift only the hb_gtInfo restriction. With either other intrinsic,
// keep the former first-use diagnostic even if hb_gtInfo came first.
if uses_macro || (single_thread_atsay && (LITERAL_CDPSELECT_USED.with(|v| v.get()) || raw_termcp.is_some())) {
    if let Some((line, requirement)) = LITERAL_GT_USE.with(|state| state.get()) {
        eprintln!("error: line {}: {}; the program uses the macro or MEMVAR runtime", line, requirement);
        process::exit(1);
    }
}
// The byte-stream runtime is closed: neither a macro/VM nor a linked
// extension can supply an alternate codepage or terminal driver.
if let Some(line) = raw_termcp {
    if uses_macro || single_thread_atsay || !externs.is_empty() || hb_rdd() {
        eprintln!("error: line {}: hb_setTermCP requires native Linux raw output with fixed EN; the program uses the macro or MEMVAR runtime or an external runtime", line);
        process::exit(1);
    }
}
let arena_active = !macho && !no_arena && !THREADS.with(|c| c.get()) && ARENA_MAP.with(|m| m.borrow().values().any(|a| a.any()));
ARENA_ACTIVE.with(|a| a.set(arena_active));
let mut out = vas::finish(emit_asm(&funcs, &sigs, &externs, target, instrument), target, instrument);
out.push_str(if vas::active() {
    "
    .text
hbc_aclone_alloc:
    jmp hbc_valloc
"
} else {
    "
    .text
hbc_aclone_alloc:
    jmp hbc_alloc
"
});
// This runs after every runtime producer (trace, macro, Str(Dyn), DBF,
// VAS), before pruning. Do not move it into the earlier emitter pass.
if target==Target::Linux && !macho && !THREADS.with(|v|v.get()) {
    out=gtstd_terminal_boundaries(out);
}
// Normal-return EXIT is not exceptional unwind. Make any explicit
// failing Linux termination visible, including late runtime producers.
// The guard preserves every register and does not run user callbacks.
if funcs.iter().any(|f|f.name.ends_with("$exit")) {
    let mut checked=String::new();
    for line in out.lines() {
        if line.trim()=="syscall" {checked.push_str("    lea -128(%rsp), %rsp\n    call hbc_exit_fatal_notice\n    lea 128(%rsp), %rsp\n");}
        checked.push_str(line);checked.push('\n');
    }
    let msg=b"EXIT hooks skipped: fatal runtime termination (normal-return-only)\n";
    checked.push_str("\n.data\n.align 8\nhbc_exit_hooks_completed: .quad 0\n.text\nhbc_exit_fatal_notice:\n    .byte 156 # pushfq\n    cmp $60, %eax\n    jne .Lexitnotice_done\n    test %edi, %edi\n    jz .Lexitnotice_done\n    cmpq $0, hbc_exit_hooks_completed(%rip)\n    jne .Lexitnotice_done\n    push %rax\n    push %rdi\n    push %rsi\n    push %rdx\n    push %rcx\n    push %r11\n    mov $1, %eax\n    mov $2, %edi\n    lea .Lexitnotice_msg(%rip), %rsi\n");
    checked.push_str(&format!("    mov ${}, %edx\n    syscall\n",msg.len()));
    checked.push_str("    pop %r11\n    pop %rcx\n    pop %rdx\n    pop %rsi\n    pop %rdi\n    pop %rax\n.Lexitnotice_done:\n    .byte 157 # popfq\n    ret\n.section .rodata\n.Lexitnotice_msg:\n    .byte ");
    checked.push_str(&msg.iter().map(|b|b.to_string()).collect::<Vec<_>>().join(","));checked.push_str("\n.text\n");out=checked;
}
if super::com_native::active(externs) {
    if THREADS.with(|c| c.get()) || uses_macro {
        eprintln!("error: native COM requires the single-threaded non-macro runtime"); process::exit(1);
    }
    out.push_str(super::com_native::runtime());
}
if super::gui_native::active() {
    if THREADS.with(|c| c.get()) || uses_macro {
        eprintln!("error: native GUI requires the single-threaded non-macro runtime"); process::exit(1);
    }
    out.push_str(super::gui_native::runtime());
}
// Drop runtime helpers the program never reaches (src/prune.rs).
let out = if no_prune { out } else { prune::prune(&out) };
// Local rewrites of the stack-machine output (src/peep.rs).
let out = if no_peephole { out } else { peep::peephole(&out) };
let out = if no_loopreg { out } else { loopreg::loopreg(&out) };
// runtime/hrharbour_rdd.c (a separate object) reports Harbour errors
// through hrm_fail: keep the symbol exported after pruning.
let out = if hb_rdd() { format!("{}
    .globl hrm_fail
", out) } else { out };
let (out, dyld) = if macho && !macho_arm64 {
    let (o, d) = hmacho::darwin_dyld_asm(&out, THREADS.with(|v| v.get()), !externs.is_empty()).unwrap_or_else(|e| {eprintln!("error: {}",e);process::exit(1);});
    (o, Some(d))
} else { (out, None) };

if hb_rdd() && THREADS.with(|c| c.get()) { eprintln!("error: --harbour-rdd links Harbour's single-thread VM; threads are not supported with it"); process::exit(1); }
if hb_rdd() && !(explicit_output && pos[1].ends_with(".s")) {
    hbrdd::link(&out, pos[1], harbour_dir.as_deref(), harbour_dll).unwrap_or_else(|e| { eprintln!("error: --harbour-rdd: {}", e); process::exit(1); });
    println!("{} -> {} ({} functions, Harbour RDD {})", pos[0], pos[1], funcs.len(), if harbour_dll {"DLL"} else {"static"});
    return;
}
if explicit_output && pos[1].ends_with(".s") {
    fs::write(pos[1], out)
        .unwrap_or_else(|e| { eprintln!("cannot write {}: {}", pos[1], e); process::exit(2); });
    println!("{} -> {} ({} functions)", pos[0], pos[1], funcs.len());
    return;
}

if macho_arm64 {
    // The DBF runtime blob is Linux-only (raw syscalls, rep stos): same named rejection as Mach-O Intel instead of an untranslated-instruction error.
    if out.contains("hrdbf_app_") { eprintln!("error: Mach-O ARM64: DBF programs are not supported on this target (the DBF runtime is Linux-only)"); process::exit(1); }
    let ext = if externs.is_empty() { None } else { Some(ext_dylib.clone().unwrap_or_else(|| "@executable_path/libhbext.dylib".to_string())) };
    let bytes = hasm::arm64::assemble_macho_arm64_ext(&out, ext.as_deref()).unwrap_or_else(|e| {eprintln!("error: Mach-O ARM64: {}",e);process::exit(1);});
    fs::write(pos[1],bytes).unwrap_or_else(|e| {eprintln!("cannot write {}: {}",pos[1],e);process::exit(2);});
    #[cfg(unix)] {use std::os::unix::fs::PermissionsExt; let _=fs::set_permissions(pos[1],fs::Permissions::from_mode(0o755));}
    println!("{} -> {} ({} functions, native Mach-O ARM64)",pos[0],pos[1],funcs.len());
    return;
}
if macho {
    let ext = if externs.is_empty() { None } else { Some(ext_dylib.clone().unwrap_or_else(|| "@executable_path/libhbext.dylib".to_string())) };
    let plan = dyld.as_ref().unwrap();
    // D8: the direct ELF assembler now encodes the DBF runtime blob, but that blob is Linux-only (raw syscalls); never emit it as Mach-O.
    if out.contains("hrdbf_app_") { eprintln!("error: Mach-O Intel: DBF programs are not supported on this target (the DBF runtime is Linux-only)"); process::exit(1); }
    let bytes = hasm::assemble(&out).and_then(|elf| hmacho::from_elf_dyld(&elf, plan, ext.as_deref())).unwrap_or_else(|e| {eprintln!("error: Mach-O Intel: {}",e);process::exit(1);});
    fs::write(pos[1],bytes).unwrap_or_else(|e| {eprintln!("cannot write {}: {}",pos[1],e);process::exit(2);});
    #[cfg(unix)] {use std::os::unix::fs::PermissionsExt; let _=fs::set_permissions(pos[1],fs::Permissions::from_mode(0o755));}
    println!("{} -> {} ({} functions, Mach-O Intel)",pos[0],pos[1],funcs.len());
    return;
}

// hbc AUTÃƒâ€œNOMO: la salida no termina en .s -> ejecutable directo,
// sin invocar as/ld (Fase 1: Linux x86-64 ELF; Fase 2: Windows PE64).
// --external-as conserva la vÃƒÂ­a externa como fallback en ambos targets.
if matches!(target, Target::Windows) {
    if external_as {
        // La lÃƒÂ­nea exacta de tests/run_battery.sh (toolchain mingw-w64
        // en PATH); --target=windows con .s no pasa por aquÃƒÂ­.
        let dir = env::temp_dir();
        let stem = format!("hbc-{}-extwin", process::id());
        let s_path = dir.join(format!("{}.s", stem));
        let o_path = dir.join(format!("{}.o", stem));
        fs::write(&s_path, &out).unwrap_or_else(|e| { eprintln!("cannot write {:?}: {}", s_path, e); process::exit(2); });
        let st = process::Command::new("x86_64-w64-mingw32-as").arg("-o").arg(&o_path).arg(&s_path).status()
            .unwrap_or_else(|e| { eprintln!("error: cannot run x86_64-w64-mingw32-as: {} (mingw-w64 no esta en PATH; quita --external-as para el escritor interno)", e); process::exit(2); });
        if !st.success() { eprintln!("error: x86_64-w64-mingw32-as failed on generated assembly"); process::exit(1); }
        let mut cmd = process::Command::new("x86_64-w64-mingw32-ld");
        cmd.arg(&o_path).arg("-o").arg(pos[1]).arg("-e").arg("_start")
            .arg("--subsystem").arg("console");
        if let Ok(mlib) = env::var("HBC_MINGW_LIB") { cmd.arg(format!("-L{}", mlib)); }
        let st = cmd.arg("-lkernel32").status()
            .unwrap_or_else(|e| { eprintln!("error: cannot run x86_64-w64-mingw32-ld: {} (mingw-w64 no esta en PATH; quita --external-as para el escritor interno)", e); process::exit(2); });
        if !st.success() { eprintln!("error: x86_64-w64-mingw32-ld failed"); process::exit(1); }
        let _ = fs::remove_file(&s_path); let _ = fs::remove_file(&o_path);
        println!("{} -> {} ({} functions, external mingw as/ld)", pos[0], pos[1], funcs.len());
        return;
    }
    match hasm::assemble_pe(&out) {
        Ok(bytes) => {
            fs::write(pos[1], bytes)
                .unwrap_or_else(|e| { eprintln!("cannot write {}: {}", pos[1], e); process::exit(2); });
            #[cfg(unix)]
            {
                use std::os::unix::fs::PermissionsExt;
                let _ = fs::set_permissions(pos[1], fs::Permissions::from_mode(0o755));
            }
            println!("{} -> {} ({} functions, PE64)", pos[0], pos[1], funcs.len());
        }
        Err(e) => { eprintln!("error: hasm(PE64): {}", e); process::exit(1); }
    }
    return;
}
if external_as {
    let dir = env::temp_dir();
    let stem = format!("hbc-{}-{}", process::id(), "ext");
    let s_path = dir.join(format!("{}.s", stem));
    let o_path = dir.join(format!("{}.o", stem));
    fs::write(&s_path, &out).unwrap_or_else(|e| { eprintln!("cannot write {:?}: {}", s_path, e); process::exit(2); });
    let st = process::Command::new("as").arg("--64").arg("-o").arg(&o_path).arg(&s_path).status()
        .unwrap_or_else(|e| { eprintln!("cannot run as: {}", e); process::exit(2); });
    if !st.success() { eprintln!("error: as failed on generated assembly"); process::exit(1); }
    let st = process::Command::new("ld").arg("-s").arg("-o").arg(pos[1]).arg(&o_path).status()
        .unwrap_or_else(|e| { eprintln!("cannot run ld: {}", e); process::exit(2); });
    if !st.success() { eprintln!("error: ld failed"); process::exit(1); }
    let _ = fs::remove_file(&s_path); let _ = fs::remove_file(&o_path);
    println!("{} -> {} ({} functions, external as/ld)", pos[0], pos[1], funcs.len());
    return;
}
match hasm::assemble(&out) {
    Ok(bytes) => {
        fs::write(pos[1], bytes)
            .unwrap_or_else(|e| { eprintln!("cannot write {}: {}", pos[1], e); process::exit(2); });
        #[cfg(unix)] {
            use std::os::unix::fs::PermissionsExt;
            let _ = fs::set_permissions(pos[1], fs::Permissions::from_mode(0o755));
        }
        println!("{} -> {} ({} functions, ELF directo)", pos[0], pos[1], funcs.len());
    }
    Err(e) => { eprintln!("error: ensamblador interno: {}", e); process::exit(1); }
}
}
