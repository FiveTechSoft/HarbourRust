// real_main_prepare, extracted from hbc.rs in round
// 238 (2026-12-11). Split of src/hbc.rs, same method
// as rounds 14-237: the code moved verbatim, modulo a
// four-space dedent (the block sits one level
// shallower here). The span has 4 blank lines and no
// multiline-string continuation lines (0 odd-quote
// lines), so every line dedents cleanly; the inverse
// check in move238.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Third extraction from real_main (739 lines before
// this round, after rounds 236-237 moved the Pass-2
// tail and Pass 1; parse_stmts 2,494 and type_expr
// 3,302 are larger, check_stmts 935 stays blocked by
// its post-match observe). Re-measured structure:
// CLI ~120, preprocessing/parsing ~100, FIELD/extern/
// class preparation and AST lowering 348 (this span,
// L19113-L19460 incl. trailing blank), the @x byref
// prescan ~75, post-inference guards ~90, pass1/emit
// calls. This block is the next separable phase: its
// measured free locals are prog (mutated and partly
// consumed: prog.funcs/prog.methods move into funcs),
// macho/macho_arm64/llvm/target/hash_case_mode (all
// Copy); its products are funcs and externs, declared
// inside the span, plus the raw prog.externs emptiness
// the caller still reads for vas::classify, so all
// three are returned explicitly as a tuple.
// field_decls is declared and consumed entirely
// inside the span (DBF field rewrite at its end), so
// it does not cross the splice. prog is passed by
// value as mut prog because the span mutates it and
// moves fields out of it (let mut funcs = prog.funcs;
// for m in prog.methods), which a &mut splice could
// not do verbatim; the returned !prog.externs
// .is_empty() reads the one field not moved out.
// The moved span is the whole preparation/lowering:
// FIELD declaration stripping and validation, literal
// builtin-shadow resolution, Select/Alias/Used
// renaming, variadic headers, main nil locals,
// EXTERNAL dedup, root-param discovery, persistent/
// STATIC-loop validation, class table build with
// qualified parent-call rewriting and default-New
// synthesis, method Self insertion, decimal/thread
// profile flags, optional-block lowering, SToD
// normalisation, literal-Val index proofs, switch-
// local propagation, known-string copies, timestamp
// conversion, forward-block discard, main-return
// discard, Token/PCount guards, borrow retry, date
// narrowing, retyped-VAL/PCount/timestamp init, box
// validation, thread-block lifting and the DBF field
// rewrite.
// AUDIT: 0 return at real_main level (2 code return
// hits are inside the nested validate fn and a
// visit_stmts_mut closure, which move with the span;
// the rest are comments), 0 break, 11 continue, all
// inside loops contained in the span (FIELD strip,
// EXTERNAL dedup, literal-Val proof), so they keep
// their targets; braces 175/175, 20 process::exit
// calls and 41 thread-local .with accesses unchanged
// (thread-locals stay defined in hbc.rs, shared, not
// moved). Closures capture only parameters and
// locals of the span. The tuple return (funcs,
// externs, !prog.externs.is_empty()) after the span,
// the call-site destructuring and the one caller
// token prog.externs -> prog_has_externs in the
// vas::classify argument are the only added/changed
// code outside the span; no token of the span is
// rewritten.
// PARAMETERS (the span's free locals, measured):
// prog by value (mut), macho, macho_arm64, llvm,
// target and hash_case_mode by Copy. No other
// real_main local is referenced (args, pos,
// instrument, no_* flags, ext_dylib, harbour_dir
// have 0 hits in the span; args/pos hits are closure
// and pattern locals declared inside).
// FREE NAMES: types Expr, Func, Prog, Stmt, Target,
// Ty; fns borrow_readonly_args, build_class_table,
// class_find, class_is_a, collect_declared,
// compute_int_only, data_lookup,
// discard_main_return_values,
// discard_unobserved_forward_blocks,
// discover_root_params, expr_mentions,
// init_pcount_functions, init_retyped_val_functions,
// is_builtin, lift_thread_blocks, literal_val_index,
// main_params_as_nil_locals, method_lookup,
// narrow_bare_date_locals, prepare_variadic_headers,
// propagate_switch_local, rewrite_field_stmts,
// stmt_mentions, stmts_use_dbf, validate_persistent,
// visit_stmts_mut, visit_stmts_ref; sibling modules
// box_gtstd, module_static, optional_block,
// timestamp; thread-locals CLASSES,
// CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE,
// DIRMAKE_WIN, EXTERNS, FD1_FLOATY, FIELD_MAP,
// LLVM_DYNAMIC_STEP_PROFILE, MACRO_CONTEXT,
// MAIN_ARGS_USED, MAIN_DELIVERS, MAIN_PCOUNT_ARGS,
// METHOD_CLASS, PCOUNT_FUNCTIONS, PCOUNT_PROFILE,
// RETYPED_VAL_FUNCTIONS, SYNTH_NEW; std import
// process. All resolve via super::.
// NAME SHARING: module and fn share the name, so the
// call site qualifies to the module path
// (round-200 precedent).

use super::{
    borrow_readonly_args, box_gtstd, build_class_table,
    class_find, class_is_a, collect_declared,
    compute_int_only, data_lookup,
    discard_main_return_values,
    discard_unobserved_forward_blocks,
    discover_root_params, expr_mentions,
    init_pcount_functions, init_retyped_val_functions,
    is_builtin, lift_thread_blocks, literal_val_index,
    main_params_as_nil_locals, method_lookup,
    module_static, narrow_bare_date_locals,
    optional_block, prepare_variadic_headers,
    process, propagate_switch_local,
    rewrite_field_stmts, stmt_mentions, stmts_use_dbf,
    timestamp, validate_persistent, visit_stmts_mut,
    visit_stmts_ref, Expr, Func, Prog, Stmt, Target,
    Ty, CLASSES, CURDIR_LINUX_NATIVE,
    DECIMAL_LOCAL_PROFILE, DIRMAKE_WIN, EXTERNS,
    FD1_FLOATY, FIELD_MAP, LLVM_DYNAMIC_STEP_PROFILE,
    MACRO_CONTEXT, MAIN_ARGS_USED, MAIN_DELIVERS,
    MAIN_PCOUNT_ARGS, METHOD_CLASS, PCOUNT_FUNCTIONS,
    PCOUNT_PROFILE, RETYPED_VAL_FUNCTIONS, SYNTH_NEW,
};

pub(crate) fn real_main_prepare(mut prog: Prog, macho: bool, macho_arm64: bool, llvm: bool, target: Target, hash_case_mode: bool) -> (Vec<Func>, Vec<String>, bool, bool) {
// FIELD declarations (D2): strip the parser's marker statements into a per-function table.
let mut field_decls: std::collections::HashMap<String, Vec<(String, String)>> = std::collections::HashMap::new();
for f in &mut prog.funcs {
    let mut decls: Vec<(String, String)> = Vec::new();
    let mut seen_exec = false;
    let mut keep: Vec<Stmt> = Vec::new();
    for st in std::mem::take(&mut f.stmts) {
        if let Stmt::CallStmt(ln, Expr::Call(id, a)) = &st {
            if id == super::builtin_names::INTERNAL_FIELD_DECL {
                if seen_exec { eprintln!("error: line {}: FIELD declaration follows executable statement (Harbour E0004; oracle probes field_after_exec, field_nested)", ln); process::exit(1); }
                if let (Some(Expr::Str(nm)), Some(Expr::Str(al))) = (a.first(), a.get(1)) {
                    if decls.iter().any(|(d, _)| d.eq_ignore_ascii_case(nm)) {
                        eprintln!("error: line {}: duplicate FIELD declaration of `{}` (Harbour E0003)", ln, nm); process::exit(1);
                    }
                    decls.push((nm.clone(), al.clone()));
                }
                continue;
            }
        }
        if !matches!(st, Stmt::Local(..) | Stmt::Static(..) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..)) { seen_exec = true; }
        keep.push(st);
    }
    f.stmts = keep;
    // A marker left in a nested statement list (IF/FOR/WHILE/...) is a FIELD inside a block:
    // Harbour E0004 (oracle probe field_nested).
    let mut nested: Option<usize> = None;
    visit_stmts_ref(&f.stmts, &mut |st| { if let Stmt::CallStmt(ln, Expr::Call(id, _)) = st { if id == super::builtin_names::INTERNAL_FIELD_DECL && nested.is_none() { nested = Some(*ln); } } }, &mut |_| {});
    if let Some(ln) = nested { eprintln!("error: line {}: FIELD declaration follows executable statement (Harbour E0004; oracle probes field_after_exec, field_nested)", ln); process::exit(1); }
    if !decls.is_empty() {
        let mut declared: std::collections::HashSet<String> = f.params.iter().cloned().collect();
        collect_declared(&f.stmts, &mut declared);
        for (nm, _) in &decls {
            if declared.iter().any(|d| d.eq_ignore_ascii_case(nm)) {
                eprintln!("error: function `{}`: FIELD `{}` conflicts with a parameter, LOCAL/STATIC, MEMVAR or PRIVATE of the same name (Harbour E0003; oracle probes field_memvar, field_private)", f.name, nm); process::exit(1);
            }
        }
        field_decls.insert(f.name.clone(), decls);
    }
}
// Methods do not use the function FIELD-resolution table. Keep the marker
// out of the call checker and retain the rejection without displaying its ID.
for m in &prog.methods {
    let mut declaration = None;
    visit_stmts_ref(&m.f.stmts, &mut |st| {
        if let Stmt::CallStmt(line, Expr::Call(id, _)) = st {
            if id == super::builtin_names::INTERNAL_FIELD_DECL && declaration.is_none() {
                declaration = Some(*line);
            }
        }
    }, &mut |_| {});
    if let Some(line) = declaration {
        eprintln!("error: line {}: FIELD declarations in methods are outside this increment", line);
        process::exit(1);
    }
}
// Resolve once against the whole parsed program before class initializers
// are cloned or any expressions are typed.
prog.resolve_literal_builtin_shadowing();
// D6a: Select()/Alias()/Used() become internal DBF calls unless the program defines a function of that name.
{
    let user_names: std::collections::HashSet<String> = prog.funcs.iter().map(|f| f.name.to_ascii_lowercase()).chain(prog.externs.iter().map(|(_, nm)| nm.to_ascii_lowercase())).collect();
    for f in &mut prog.funcs {
        visit_stmts_mut(&mut f.stmts, &mut |e, _| {
            if let Expr::Call(id, _) = e {
                let l = id.to_ascii_lowercase();
                if l == "dbselectparen" { *id = if user_names.contains("select") { "select".to_string() } else { "dbselect".to_string() }; }
                if !user_names.contains(&l) {
                    match l.as_str() { "select" => *id = "dbselectfn".to_string(), "alias" => *id = "dbaliasfn".to_string(), "used" => *id = "dbusedfn".to_string(), _ => {} }
                }
            }
        });
    }
}
if let Err(msg)=prepare_variadic_headers(&mut prog, !macho && !macho_arm64 && !llvm && matches!(target,Target::Linux) && !MACRO_CONTEXT.with(|v|v.get())) {eprintln!("error: {}",msg);process::exit(1);}
if !macho && !macho_arm64 && !llvm && matches!(target, Target::Linux) { super::mark_stod_argv(&mut prog); super::mark_settime_argv(&mut prog); }
main_params_as_nil_locals(&mut prog.funcs, !macho && !macho_arm64 && !llvm);
// Extend-System bridge (docs/EXTEND-BRIDGE.md): deduped EXTERNAL
// symbols. A symbol also defined in this file is inert (like a
// REQUEST of a local symbol); the definition wins every call.
let mut externs: Vec<String> = Vec::new();
for (_, name) in &prog.externs {
    if prog.funcs.iter().any(|f| f.name == *name) { continue; }
    if !externs.contains(name) { externs.push(name.clone()); }
}
if !externs.is_empty() && llvm {
    eprintln!("error: EXTERNAL (C Extend bridge) is not available on the --experimental-llvm emit path (docs/EXTEND-BRIDGE.md)");
    process::exit(1);
}
EXTERNS.with(|c| { let mut names = c.borrow_mut(); *names = externs.iter().cloned().collect(); super::com_native::register_native_names(&mut names); super::gui_native::register_names(&mut names); });
discover_root_params(&prog.funcs);
for f in &prog.funcs {
    if let Err(msg)=validate_persistent(f) {eprintln!("error: {}",msg);process::exit(1);}
    let statics: std::collections::HashSet<&String> = f.stmts.iter().filter_map(|s| if let Stmt::Static(_,id,_) = s {Some(id)}else{None}).collect();
    fn validate(ss: &[Stmt], names: &std::collections::HashSet<&String>) -> Result<(), String> {
        for st in ss { match st {
            Stmt::For(n,id,_,_,_,_) | Stmt::ForEach(n,id,_,_, _) if names.contains(id) => return Err(format!("line {}: STATIC loop counters require persistent counter lowering and are not in this increment",n)),
            Stmt::ForEachMulti(n,vs,_,_, _) if vs.iter().any(|id| names.contains(id)) => return Err(format!("line {}: STATIC loop counters require persistent counter lowering and are not in this increment",n)),
            Stmt::If(_,_,a,b) => {validate(a,names)?;validate(b,names)?;},
            Stmt::While(_,_,b) | Stmt::For(_,_,_,_,_,b) | Stmt::ForEach(_,_,_,b, _) | Stmt::ForEachMulti(_,_,_,b, _) => validate(b,names)?,
            Stmt::Switch(_,_,arms,other) => {for (_,_,b) in arms {validate(b,names)?;} if let Some((_,b))=other {validate(b,names)?;}},
            _ => {}
        }} Ok(())
    }
    if let Err(msg)=validate(&f.stmts,&statics) {eprintln!("error: {}",msg);process::exit(1);}
}
let mut synth_new_funcs: Vec<Func> = Vec::new();
if !prog.classes.is_empty() || !prog.methods.is_empty() {
    // Classes (tag-13 objects, spike-validated flat model): build the
    // compile-time class table, then METHOD functions join `funcs`
    // below with an implicit leading `Self` parameter.
    compute_int_only(&prog.classes, &prog.funcs, &prog.methods);
    let table = match build_class_table(&prog.classes, &prog.methods) {
        Ok(t) => t,
        Err(m) => { eprintln!("error: {}", m); process::exit(1); }
    };
    CLASSES.with(|c| *c.borrow_mut() = table);
    let mut mmap: std::collections::HashMap<String, u32> = std::collections::HashMap::new();
    for m in prog.methods.iter_mut() {
        let ci = class_find(&m.class_name).unwrap_or(0);
        // `::Base:Method(...)` where Base is a strict ancestor of the
        // lexical class and not a DATA name: qualified parent call.
        visit_stmts_mut(&mut m.f.stmts, &mut |e, _| {
            if let Expr::Send(r, name, sargs) = e {
                if let Expr::SelfGet(b) = &**r {
                    let lb0 = b.to_lowercase();
                    let ln0 = name.to_lowercase();
                    // `::Base:data` read of an inherited DATA (no parens).
                    if sargs.is_empty() && !name.starts_with('@') && lb0 != "super" && data_lookup(ci, &lb0).is_none()
                        && class_find(&lb0).map_or(false, |bi| bi != ci && class_is_a(ci, bi))
                        && method_lookup(ci, &ln0).is_none() && data_lookup(ci, &ln0).is_some() {
                        let nm = name.clone();
                        *e = Expr::SelfGet(nm);
                        return;
                    }
                    let lb = b.to_lowercase();
                    if lb != "super" && !name.starts_with('@') && data_lookup(ci, &lb).is_none() {
                        if let Some(bi) = class_find(&lb) {
                            if bi != ci && class_is_a(ci, bi) {
                                let nn = format!("@cls/{}/{}", lb, name);
                                **r = Expr::SelfObj;
                                *name = nn;
                            }
                        }
                    }
                }
            }
        });
        mmap.insert(m.f.name.clone(), ci);
        // Validate lexical parent lookup before return-type inference can
        // mask a missing parent/member as a no-return function.
        let mut bad = None;
        visit_stmts_ref(&m.f.stmts, &mut |_| {}, &mut |e| {
            if let Expr::Send(_, name, _) = e {
                if let Some(member) = name.strip_prefix("@super/").or_else(|| name.strip_prefix("@cls/")) {
                    if method_lookup(ci, name).is_none() {
                        bad = Some(format!("method `{}`: parent has no member `{}` for super dispatch", m.f.name, member));
                    }
                }
            }
        });
        if let Some(message) = bad { eprintln!("error: {}", message); process::exit(1); }
    }
    // Materialize the default-New bodies build_class_table wired
    // into the slots: `return Self`, typed by the ordinary method
    // machinery through METHOD_CLASS (p16: INITs already ran lazily).
    CLASSES.with(|c| {
        for (ci, info) in c.borrow().iter().enumerate() {
            let fname = format!("{}__new", info.name);
            if info.slots.iter().any(|(x, f)| x == "new" && *f == fname)
                && !prog.methods.iter().any(|m| m.f.name.eq_ignore_ascii_case(&fname))
            {
                mmap.insert(fname.clone(), ci as u32);
                let mut params = vec!["Self".to_string()];
                let mut stmts = Vec::new();
                if let Some((_, init_fn)) = info.slots.iter().find(|(x, _)| x == "init") {
                    if let Some(im) = prog.methods.iter().find(|m| m.f.name.eq_ignore_ascii_case(init_fn)) {
                        let args: Vec<Expr> = im.f.params.iter().map(|p| Expr::Var(p.clone())).collect();
                        params.extend(im.f.params.iter().cloned());
                        stmts.push(Stmt::SendStmt(0, Expr::Send(Box::new(Expr::SelfObj), "init".to_string(), args)));
                    }
                }
                stmts.push(Stmt::Ret(0, Some(Expr::SelfObj)));
                SYNTH_NEW.with(|m| { m.borrow_mut().insert(fname.clone()); });
                synth_new_funcs.push(Func {
                    init: false,
                    name: fname,
                    params,
                    ret: None,
                    stmts,
                    dyn_names: std::collections::HashSet::new(),
                });
            }
        }
    });
    METHOD_CLASS.with(|c| *c.borrow_mut() = mmap);
}
if llvm && prog.funcs.iter().any(|f| f.init || f.name.ends_with("$exit")) {
    eprintln!("error: LLVM scalar: INIT startup procedures are not in this increment");
    process::exit(1);
}
let mut funcs = prog.funcs;
for m in prog.methods {
    let mut f = m.f;
    f.params.insert(0, "Self".to_string());
    funcs.push(f);
}
funcs.extend(synth_new_funcs);
let mut decimal_thread_profile=false;
for f in &funcs {
    visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {
        if let Expr::Call(id,_) = e {
            // Conservative family exclusion includes calls nested in
            // blocks, methods and functions appearing after the copy.
            if id.starts_with("hb_thread") || id.starts_with("hb_mutex") { decimal_thread_profile=true; }
        }
    });
}
LLVM_DYNAMIC_STEP_PROFILE.with(|v|v.set(llvm && !macho && matches!(target,Target::Linux) && !decimal_thread_profile));
DECIMAL_LOCAL_PROFILE.with(|v|v.set(CURDIR_LINUX_NATIVE.with(|v|v.get()) && !decimal_thread_profile));
PCOUNT_PROFILE.with(|v|v.set((CURDIR_LINUX_NATIVE.with(|v|v.get()) || DIRMAKE_WIN.with(|v|v.get())) && !decimal_thread_profile));
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get()) {
    for f in &mut funcs { super::foreach_local_epochs::lower(f); }
}
if (!DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get())) && funcs.iter().any(|f|f.stmts.iter().any(|s|matches!(s,Stmt::Static(_,id,_)if module_static::kind(&f.name,id)==Some(Ty::RefDyn)))){eprintln!("error: module STATIC NIL scalars require ordinary Linux without threads/macros");process::exit(1);}
// --hash-logical-case is obsolete: the logical contract is the default now.
if hash_case_mode { eprintln!("warning: --hash-logical-case is obsolete and has no effect: the logical hb_HCaseMatch contract is the default (HCASE1)"); }
if optional_block::lower(&mut funcs) && (!DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get())) {eprintln!("error: static optional-block wrappers require ordinary Linux without threads or macros");process::exit(1);}
// Only the generated CT prelude participates. A source function has an
// original line; the appended prelude has none. Keep this ahead of
// parameter discovery so the query does not pin the setter's signature.
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get()) {
    let last_source_line = super::TRACE_ORIGINS.with(|m| m.borrow().len());
    let is_ct_prelude = funcs.iter().any(|f| f.name == "setatlike"
        && f.stmts.first().is_some_and(|s| super::stmt_line(s) > last_source_line));
    let byte_override = funcs.iter().any(|f| f.name == "hb_bchar") || EXTERNS.with(|s| s.borrow().contains("hb_bchar"));
    let literal_locals = |f: &Func| -> std::collections::HashSet<String> {
        f.stmts.iter().filter_map(|s| match s {
            Stmt::Local(_, name, Expr::Str(_)) => Some(name.clone()),
            _ => None,
        }).collect()
    };
    let mut unsupported = false;
    if is_ct_prelude && !byte_override {
        for f in &funcs {
            let locals = literal_locals(f);
            visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
                if let Expr::Call(id, args) = e {
                    if id == "setatlike" && args.iter().any(|a| matches!(a, Expr::ByRef(_)))
                        && !matches!(args.as_slice(), [Expr::Nil, Expr::ByRef(name)] if locals.contains(name)) {
                        unsupported = true;
                    }
                }
            });
        }
    }
    if is_ct_prelude && !byte_override && !unsupported {
        // '$' is not part of a source identifier. The helper uses the
        // existing string-reference ABI, separately from the value setter.
        let helper = "setatlike$query";
        let mut used = false;
        for f in &mut funcs {
            let locals = literal_locals(f);
            visit_stmts_mut(&mut f.stmts, &mut |e, _| {
                if let Expr::Call(id, args) = e {
                    if id == "setatlike" && matches!(args.as_slice(), [Expr::Nil, Expr::ByRef(name)] if locals.contains(name)) {
                        *id = helper.into();
                        args.remove(0);
                        used = true;
                    }
                }
            });
        }
        if used {
            let current_byte = Expr::Call("setatlike".into(), vec![Expr::Int("-7777".into())]);
            funcs.push(Func {
                init: false, name: helper.into(), params: vec!["output".into()], ret: None,
                stmts: vec![
                    Stmt::Assign(0, "output".into(), Expr::Call("hb_bchar".into(), vec![current_byte])),
                    Stmt::Ret(0, Some(Expr::Call("setatlike".into(), vec![]))),
                ],
                dyn_names: std::collections::HashSet::new(),
            });
        }
    }
}
// The native Linux compatibility result of ft_IsShare() is numeric 0.
// Leave arguments (including their effects), indirect targets and custom
// implementations outside this zero-argument lowering.
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get())
    && !funcs.iter().any(|f| f.name == "ft_isshare")
    && !EXTERNS.with(|names| names.borrow().contains("ft_isshare")) {
    for f in &mut funcs {
        visit_stmts_mut(&mut f.stmts, &mut |e, _| {
            if matches!(e, Expr::Call(name, args) if name == "ft_isshare" && args.is_empty()) {
                *e = Expr::Int("0".into());
            }
        });
    }
}
// A native Linux ft_DosVer() has no DOS version string to report.
// Keep this direct call separate from external and indirect lookups.
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get())
    && !funcs.iter().any(|f| f.name == "ft_dosver")
    && !EXTERNS.with(|names| names.borrow().contains("ft_dosver")) {
    for f in &mut funcs {
        visit_stmts_mut(&mut f.stmts, &mut |e, _| {
            if matches!(e, Expr::Call(name, args) if name == "ft_dosver" && args.is_empty()) {
                *e = Expr::Str(String::new());
            }
        });
    }
}
// The pinned Linux Memory fixed-heap query reports the legacy sentinel,
// not the amount of RAM on the machine. Admit only the direct hbnf call.
if DECIMAL_LOCAL_PROFILE.with(|p| p.get()) && !MACRO_CONTEXT.with(|p| p.get())
    && !funcs.iter().any(|f| f.name == "ft_sysmem")
    && !EXTERNS.with(|names| names.borrow().contains("ft_sysmem") || names.borrow().contains("memory"))
    && !funcs.iter().any(|f| f.name == "memory" && f.stmts.first().is_none_or(|st| {
        super::stmt_line(st) <= super::TRACE_ORIGINS.with(|origins| origins.borrow().len())
    })) {
    for func in &mut funcs {
        visit_stmts_mut(&mut func.stmts, &mut |expr, _| {
            if let Expr::Call(name, args) = expr {
                if name == "ft_sysmem" && args.is_empty() {
                    *expr = Expr::Int(9999.to_string());
                }
            }
        });
    }
}
// On native Linux the hbnf station helper returns numeric zero. A
// source or EXTERNAL implementation still resolves like any other call.
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get())
    && !funcs.iter().any(|f| f.name == "_ft_nwkstat")
    && !EXTERNS.with(|names| names.borrow().contains("_ft_nwkstat")) {
    for f in &mut funcs {
        visit_stmts_mut(&mut f.stmts, &mut |e, _| {
            if matches!(e, Expr::Call(id, args) if id == "_ft_nwkstat" && args.is_empty()) {
                *e = Expr::Int("0".into());
            }
        });
    }
}
// Normalize the measured no-argument empty-date constructor before
// all existing SToD checker/lowering paths index its sole argument.
let source_names:std::collections::HashSet<_>=funcs.iter().map(|f|f.name.clone()).collect();
for f in &mut funcs {visit_stmts_mut(&mut f.stmts,&mut |e,_|{if let Expr::Call(id,args)=e{if ["stod","hb_stod"].contains(&id.as_str())&&!source_names.contains(id)&&args.is_empty(){args.push(Expr::Str(String::new()));}}});}
// Prove the first subscript of a two-level read from an immediately
// preceding, fresh local integer array. Do this only when the other
// subscript is already covered by the literal Val fold below. FD2c and
// its conservative float-source flag still apply to every unproved read.
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get())
    && !source_names.contains("val") && FD1_FLOATY.with(|v| v.get()) {
    for f in &mut funcs {
        for i in 1..f.stmts.len() {
            let (before, after) = f.stmts.split_at_mut(i);
            let Some(Stmt::Assign(_, local, Expr::ArrLit(cells))) = before.last() else { continue };
            if !cells.iter().all(|e| matches!(e, Expr::Int(v) if v.parse::<i32>().is_ok())) { continue; }
            let mut bare_local = false;
            let mut prior_use = false;
            for st in &before[..i-1] {
                if matches!(st, Stmt::Local(_, name, Expr::Nil) if name == local) && !bare_local {
                    bare_local = true;
                } else if stmt_mentions(st, local) {
                    prior_use = true;
                }
            }
            if !bare_local || prior_use || f.params.contains(local) { continue; }
            let Stmt::Assign(_, dst, Expr::Index2(root, first, second)) = &mut after[0] else { continue };
            if dst == local || root == local { continue; }
            let Expr::Index(base, pos) = first.as_ref() else { continue };
            let Expr::Int(pos) = pos.as_ref() else { continue };
            if base != local { continue; }
            let Some(value) = pos.parse::<usize>().ok().and_then(|n| n.checked_sub(1)).and_then(|n| cells.get(n)) else { continue };
            if let Some(index) = literal_val_index(second, &source_names) {
                **first = value.clone();
                **second = index;
            }
        }
    }
}
// Pure decimal literal Val indexes have an exact integer spelling.
// Keep computed/decimal Val and source-owned Val calls on old paths.
if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get()) {for f in &mut funcs {visit_stmts_mut(&mut f.stmts,&mut |e,_|{
    fn index(e: &mut Expr, source_names: &std::collections::HashSet<String>) {
        if let Some(value) = literal_val_index(e, source_names) { *e = value; }
    }
    match e {Expr::Index(_,a)=>index(a,&source_names),Expr::Index2(_,a,b)=>{index(a,&source_names);index(b,&source_names);},Expr::Index3(_,a,b,c)=>{index(a,&source_names);index(b,&source_names);index(c,&source_names);},Expr::Index4(_,a,b,c,d)=>{index(a,&source_names);index(b,&source_names);index(c,&source_names);index(d,&source_names);},_=>{}}
});}}
// A top-level replacement of an unborrowed integer local by a plain
// string literal can be propagated through an output/SWITCH-only suffix.
// No slot changes type: the prefix keeps its integer local; the suffix
// has only by-value reads, with no calls, writes or alternate entries.
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) {
    for f in &mut funcs {
        propagate_switch_local(&mut f.stmts);
    }
}
// Dominated bare-local string copies reuse the existing owned SubStr
// path. Only direct literal/known-string flow is proved here.
if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&!source_names.contains("substr") {
    for f in &mut funcs {
        let mut known=std::collections::HashSet::new();
        let mut bare=std::collections::HashSet::new();
        let mut refs=std::collections::HashSet::new();
        visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{if let Expr::ByRef(n)=e{refs.insert(n.clone());}});
        for st in &mut f.stmts {
            match st {
                Stmt::Local(_,n,Expr::Str(_)) if !refs.contains(n)=>{known.insert(n.clone());},
                Stmt::Local(_,n,Expr::Nil) if !refs.contains(n)=>{bare.insert(n.clone());},
                Stmt::Assign(_,n,e) if bare.contains(n)&&matches!(&*e,Expr::Var(v)if known.contains(v))=>{
                    *e=Expr::Call("substr".to_string(),vec![e.clone(),Expr::Int("1".to_string())]);known.insert(n.clone());
                },
                Stmt::For(_,v,start,end,step,body) if !known.contains(v)&&!known.iter().any(|n|expr_mentions(start,n)||expr_mentions(end,n)||expr_mentions(step,n))&&body.iter().all(|st|matches!(st,Stmt::Assign(_,n,Expr::Bin('+',a,b)) if known.contains(n)&&matches!(a.as_ref(),Expr::Var(v)if v==n)&&matches!(b.as_ref(),Expr::Var(v)if v==n)))=>{},
                st=>{let mut touched=Vec::new();for n in &known {if stmt_mentions(st,n){touched.push(n.clone());}}for n in touched {known.remove(&n);}}
            }
        }
    }
}
// Direct timestamp producers can feed the existing date consumers
// through the measured timestamp-to-date conversion. Generic Dyn
// consumers and variables retain their existing admission boundary.
if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&!source_names.contains("hb_ttod") {
    for f in &mut funcs {visit_stmts_mut(&mut f.stmts,&mut |e,_|{
        if let Expr::Call(id,args)=e {if ["year","month","day","dow","cdow","cmonth","dtoc"].iter().any(|b|is_builtin(id,b))&&args.len()==1 {
            if matches!(&args[0],Expr::Call(id,_)if ["hb_datetime","hb_stot","hb_dtot"].contains(&id.as_str())&&!source_names.contains(id)) {
                args[0]=Expr::Call("hb_ttod".to_string(),vec![args[0].clone()]);
            }
        }}
    });}
}
if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get()) {
    for f in &mut funcs {
        discard_unobserved_forward_blocks(&mut f.stmts);
    }
}
discard_main_return_values(&mut funcs);
{
    // Keep reference calls away from the mixed by-value signature of
    // the generated casing routines. The wrapper copies the input before
    // writing through the existing exclusive string reference.
    if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get()) {
        let last = super::TRACE_ORIGINS.with(|m| m.borrow().len());
        let generated = |name: &str| funcs.iter().any(|f| f.name == name
            && f.stmts.first().is_some_and(|st| super::stmt_line(st) > last));
        let has_copy = !funcs.iter().any(|f| f.name == "substr")
            && !EXTERNS.with(|names| names.borrow().contains("substr"));
        let names: Vec<_> = ["tokenlower", "tokenupper"].into_iter()
            .filter(|name| has_copy && generated(name) && generated("csetref")).collect();
        let string_locals = |f: &Func| -> std::collections::HashSet<String> {
            f.stmts.iter().filter_map(|st| match st {
                Stmt::Local(_, v, Expr::Str(_)) => Some(v.clone()),
                _ => None,
            }).collect()
        };
        for name in names {
            let mut supported = true;
            for f in &funcs {
                let locals = string_locals(f);
                visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
                    if let Expr::Call(id, args) = e {
                        if id == name && args.iter().any(|a| matches!(a, Expr::ByRef(_)))
                            && !matches!(args.as_slice(), [Expr::ByRef(v)] if locals.contains(v)) {
                            supported = false;
                        }
                    }
                });
            }
            if !supported { continue; }
            let wrapper = format!("{}$cellcase", name);
            let mut used = false;
            for f in &mut funcs {
                let locals = string_locals(f);
                visit_stmts_mut(&mut f.stmts, &mut |e, _| {
                    if let Expr::Call(id, args) = e {
                        if id == name && matches!(args.as_slice(), [Expr::ByRef(v)] if locals.contains(v)) {
                            *id = wrapper.clone();
                            used = true;
                        }
                    }
                });
            }
            if used {
                let copy = || Expr::Call("substr".into(), vec![Expr::Var("slot".into()), Expr::Int("1".into())]);
                funcs.push(Func {
                    init: false, name: wrapper, params: vec!["slot".into()], ret: None,
                    stmts: vec![
                        Stmt::Local(0, "result".into(), Expr::Nil),
                        Stmt::Assign(0, "slot".into(), Expr::Call(name.into(), vec![copy()])),
                        Stmt::If(0, Expr::Call("csetref".into(), vec![]),
                            vec![Stmt::Assign(0, "result".into(), Expr::Log(false))],
                            vec![Stmt::Assign(0, "result".into(), copy())]),
                        Stmt::Ret(0, Some(Expr::Var("result".into()))),
                    ],
                    dyn_names: std::collections::HashSet::new(),
                });
            }
        }
    }
    // Copy literal-initialized local strings before the generated
    // AddAscii consumes a by-value argument. References stay unchanged.
    if DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get()) {
        let last = super::TRACE_ORIGINS.with(|m| m.borrow().len());
        let generated = funcs.iter().any(|f| f.name == "addascii"
            && f.stmts.first().is_some_and(|st| super::stmt_line(st) > last));
        let local_copy = funcs.iter().any(|f| f.name == "substr")
            || EXTERNS.with(|ext| ext.borrow().contains("substr"));
        let mut reference_call = false;
        if generated && !local_copy {
            for f in &funcs {
                visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| match e {
                    Expr::Call(id, args) if id == "addascii" && args.iter().any(|a| matches!(a, Expr::ByRef(_))) => reference_call = true,
                    Expr::FuncRef(id) if id == "addascii" => reference_call = true,
                    _ => {},
                });
            }
        }
        if generated && !local_copy && !reference_call {
            let exact_integer = |e: &Expr| matches!(e, Expr::Int(n) if n.parse::<i32>().is_ok());
            for f in &mut funcs {
                let local_strings: std::collections::HashSet<_> = f.stmts.iter().filter_map(|st| match st {
                    Stmt::Local(_, id, Expr::Str(_)) => Some(id.clone()),
                    _ => None,
                }).collect();
                visit_stmts_mut(&mut f.stmts, &mut |e, _| {
                    if let Expr::Call(id, args) = e {
                        if id == "addascii" && matches!(args.as_slice(), [Expr::Var(v), delta, place]
                            if local_strings.contains(v) && exact_integer(delta) && exact_integer(place)) {
                            args[0] = Expr::Call("substr".into(), vec![args[0].clone(), Expr::Int("1".into())]);
                        }
                    }
                });
            }
        }
    }
    let pre: std::collections::HashSet<String> = funcs.iter().filter(|f| ["token","attoken","tokenlower","tokenupper"].contains(&f.name.to_ascii_lowercase().as_str()) && f.params.first().map_or(false, |p| p.eq_ignore_ascii_case("cString"))).map(|f| f.name.to_ascii_lowercase()).collect();
    let mut tk_ref = false;
    let mut tk_arity = false;
    for f in &funcs { visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| { if let Expr::Call(id, args) = e {
        let l = id.to_ascii_lowercase();
        if pre.contains(&l) && (l == "tokenlower" || l == "tokenupper") && args.iter().any(|a| matches!(a, Expr::ByRef(_))) { tk_ref = true; }
        if pre.contains(&l) && l == "token" && args.len() > 4 { tk_arity = true; }
    } }); }
    if tk_ref { eprintln!("error: TokenLower/TokenUpper with a by-reference string (CSetRef mode, TokenLower(@cStr)) is not supported in this increment"); process::exit(1); }
    if tk_arity { eprintln!("error: Token with the 5th and 6th by-reference arguments (separator output) is not supported in this increment"); process::exit(1); }
}
if std::env::var("HBC_BORROW_RETRY").map_or(false, |v| v == "*") { borrow_readonly_args(&mut funcs); }
narrow_bare_date_locals(&mut funcs);
init_retyped_val_functions(&funcs);
init_pcount_functions(&funcs);
timestamp::init(&funcs);
let mut bad_pcount_arity=false;
for f in &funcs {visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{if matches!(e,Expr::Call(id,args) if is_builtin(id,"pcount") && !args.is_empty()){bad_pcount_arity=true;}});}
if bad_pcount_arity {eprintln!("error: PCount takes no arguments in this increment");process::exit(1);}

if PCOUNT_FUNCTIONS.with(|v|!v.borrow().is_empty()) && (!PCOUNT_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get())) {eprintln!("error: PCount requires ordinary Linux or Windows without threads or macros in this increment");process::exit(1);}
for f in &funcs {if PCOUNT_FUNCTIONS.with(|v|v.borrow().contains(&f.name)) && METHOD_CLASS.with(|v|v.borrow().contains_key(&f.name)) {eprintln!("error: PCount in a method is not in this increment");process::exit(1);}}
// PCount() in main counts the command-line arguments, uncapped by the
// declared parameters (measured against Harbour 3.2, tests/main-args).
if MAIN_DELIVERS.with(|v|v.get()) && PCOUNT_FUNCTIONS.with(|v|v.borrow().contains("main")) {
    MAIN_PCOUNT_ARGS.with(|v|v.set(true));
    MAIN_ARGS_USED.with(|v|v.set(true));
}

if RETYPED_VAL_FUNCTIONS.with(|v|!v.borrow().is_empty()) && (!DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get())) {
    eprintln!("error: retyped VAL parameters require ordinary Linux without threads or macros in this increment");process::exit(1);
}
if let Err(e)=box_gtstd::validate(&funcs){eprintln!("error: {}",e);process::exit(1);}
lift_thread_blocks(&mut funcs);

// DBF field-name access (D1b): bare undeclared identifiers in a
// DBF-using program lower to dbffieldref calls before analysis.
if !field_decls.is_empty() || funcs.iter().any(|f| stmts_use_dbf(&f.stmts)) {
    for f in &mut funcs {
        let mut declared: std::collections::HashSet<String> = f.params.iter().cloned().collect();
        collect_declared(&f.stmts, &mut declared);
        FIELD_MAP.with(|m| *m.borrow_mut() = field_decls.get(&f.name).map(|v| v.iter().map(|(n, a)| (n.to_ascii_lowercase(), a.clone())).collect()).unwrap_or_default());
        rewrite_field_stmts(&mut f.stmts, &declared, &mut Vec::new());
    }
}
// Raw declarations matter: an EXTERNAL covered by a generated name can
// have been filtered out of the bridge list, but must keep its old path.
let generated_hex_allowed = DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get())
    && !prog.externs.iter().any(|(_, name)| hex_adapter_dependency(name) || name == "ft_hex2dec")
    && !funcs.iter().any(|f| hex_adapter_dependency(&f.name));
(funcs, externs, !prog.externs.is_empty(), generated_hex_allowed)
}

fn hex_adapter_dependency(name: &str) -> bool {
    matches!(name, "hb_hextonum" | "len" | "asc" | "substr")
}

pub(crate) fn lower_typed_hex_adapter(funcs: &mut [Func], sigs: &[super::Sig]) {
    // Do not change the inferred signature or prior error paths. Calls
    // with an omitted or NIL argument can select a tagged parameter ABI.
    if !sigs.iter().any(|s| s.name == "ft_hex2dec" && matches!(s.params.as_slice(), [Ty::StrOwn])
        && s.ret == Some(Ty::I64) && !s.nil_ret_only) {
        return;
    }
    let last_source_line = super::TRACE_ORIGINS.with(|m| m.borrow().len());
    for f in funcs.iter_mut().filter(|f| f.name == "ft_hex2dec") {
        let (Some(first), [arg]) = (f.stmts.first(), f.params.as_slice()) else { continue; };
        let line = super::stmt_line(first);
        if line <= last_source_line { continue; }
        f.stmts = vec![Stmt::Ret(line, Some(Expr::Call("hb_hextonum".into(), vec![Expr::Var(arg.clone())])))];
    }
}
