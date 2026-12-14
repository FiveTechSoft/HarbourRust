// parse_units_dispatch, extracted from hbc.rs
// in round 266 (2026-12-12). Split of src/hbc.rs,
// same method as rounds 14-265: the code moved
// verbatim, modulo a uniform four-space dedent
// (the span was the whole body of parse_units,
// one level shallower here). One line is exempt
// from the dedent: a single blank line, kept
// byte-exact. No column-0 lines, no line ending
// with a backslash (so no backslash continuation
// can be touched), no odd-quote lines and no raw
// or multiline string literals; the multiline
// guards and closures are plain code lines whose
// relative indentation the uniform dedent
// preserves. The inverse check in move266.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 265: parse_units is
// 245 lines (body 243) with three call lines, all
// in hbc.rs itself (the #[cfg(test)] parse
// wrapper and the two real_main calls, single-
// and multi-unit), and no recursion inside the
// span: the thread-local reset block, line
// tokenization with the NOTE comment rule, the
// atsay/setcolor/class_var desugars, the ordered
// file-scope dispatch (file declarations,
// INIT/EXIT hooks, STATIC function / module
// STATIC, CREATE CLASS, METHOD, implicit main,
// function bodies), the EXTERNAL Chr, class-only
// and no-main synthetic-Main rules, the REQUEST
// allowlist, the module-static block-literal
// gate and binding, the closed scalar-accessor
// scan, the macro-text string rejection, and
// the bare-block / string-array local passes.
// Alternatives studied and left: layout_locals
// (240, twelve recursive calls inside the span
// plus one call line in cg_func_dispatch) is a
// whole-body candidate of the same kind but
// smaller; real_main (393) still needs a
// non-self-referential span (pos borrows args /
// default_output); check_stmts (935) still needs
// the enum-observe design for its post-match
// observe. parse_units goes now because its
// whole body is one self-contained unit-parse
// unit, like type_expr (round 261), apply_moves
// (round 262), cg_func (round 263),
// finalize_trace (round 264) and parse_stmts
// (round 265), and it is the largest of the
// clean whole-body candidates.
// DESIGN (whole body as one helper): the file-
// scope arm helpers were extracted in earlier
// rounds; what remains is the ordered dispatch
// itself, whose arm order is the disambiguation
// contract (file declarations before INIT/EXIT
// and STATIC stripping, class and method heads
// before implicit main and function bodies), so
// splitting it would scatter that ordering
// across files. The whole body is 243 lines and
// its inputs and output are already exactly the
// caller's: src and single_unit in,
// Result<Prog, String> out. The caller keeps
// the fn name and type all three call lines use
// and one line:
//   parse_units_dispatch::parse_units_dispatch(
//       src, single_unit)
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same reference and the Copy single_unit. The
// 13 returns and 8 continues in the span keep
// their targets (the helper's own return and
// its while/for loops, the same shapes as the
// original fn); there is no break. Side effects
// are the same thread-local writes and reads
// (AMP_MEMVARS, AMP_STRINGS, CASE_CHR_SITE,
// CURDIR_LINUX_NATIVE, DIRMAKE_USED,
// DYNPLUS_NODES, FD1_FLOATY, FD2_FLOAT_VARS,
// FD2_FOR_VARS, FILE_PATH_LINE, FILE_USED,
// FOR_INLINE_BLOCKS, INKEY_USED, LIT_ORIGIN,
// MACRO_CONTEXT, MAIN_ARGS_USED, MAIN_DELIVERS,
// MAIN_PCOUNT_ARGS, MODULE_SCALAR_GETTERS,
// QUIT_USED, SCOPES, SET_CONSOLE_LINE,
// STATIC_FN_IDX, STR_ORIGIN_USED, SYNTH_MAIN,
// VARIADIC_HEADERS), each exactly as before
// inside the helper. Closures in the span
// capture only locals of the span itself, as
// before.
// FREE NAMES: types ClassDecl, Expr, Func,
// MethodDef, Prog, Stmt, Tok, Ty; fns
// bare_block_locals, fd1_floaty,
// fd2_scan_float_assigns, str_array_locals,
// visit_stmts_ref; modules atsay, class_body,
// class_header, class_var, file_decls,
// function_body, implicit_main,
// lit_origin_names, method_body, method_header,
// module_static, setcolor, static_decl,
// static_eval, tokenizer; const RTL_HB_NAMES;
// the thread-locals listed above. All resolve
// via super::. NAME SHARING: module and fn
// share the name, so the caller qualifies to
// the module path (round-200 precedent).

use super::{
    atsay, bare_block_locals, class_body, class_header,
    class_var, fd1_floaty, fd2_scan_float_assigns,
    file_decls, function_body, implicit_main,
    lit_origin_names, method_body, method_header,
    module_static, setcolor, static_decl, static_eval,
    str_array_locals, tokenizer, visit_stmts_ref,
    ClassDecl, Expr, Func, MethodDef, Prog, Stmt, Tok,
    Ty, AMP_MEMVARS, AMP_STRINGS, CASE_CHR_SITE,
    CURDIR_LINUX_NATIVE, DIRMAKE_USED, DYNPLUS_NODES,
    FD1_FLOATY, FD2_FLOAT_VARS, FD2_FOR_VARS,
    FILE_PATH_LINE, FILE_USED, FOR_INLINE_BLOCKS,
    INKEY_USED, LIT_ORIGIN, MACRO_CONTEXT,
    MAIN_ARGS_USED, MAIN_DELIVERS, MAIN_PCOUNT_ARGS,
    MODULE_SCALAR_GETTERS, QUIT_USED, RTL_HB_NAMES,
    SCOPES, SET_CONSOLE_LINE, STATIC_FN_IDX,
    STR_ORIGIN_USED, SYNTH_MAIN, VARIADIC_HEADERS,
};

pub(crate) fn parse_units_dispatch(src: &str, single_unit: bool) -> Result<Prog, String> {
STATIC_FN_IDX.with(|v| v.borrow_mut().clear());
FD1_FLOATY.with(|v| v.set(fd1_floaty(src)));
FD2_FLOAT_VARS.with(|f| { let mut f = f.borrow_mut(); f.clear(); let mut acc = String::new(); for ln in src.lines() { let t = ln.to_lowercase(); let tt = t.trim_end(); if let Some(h) = tt.strip_suffix(';') { acc.push_str(h); acc.push(' '); continue; } acc.push_str(&t); fd2_scan_float_assigns(&acc, &mut f); acc.clear(); } if !acc.is_empty() { fd2_scan_float_assigns(&acc, &mut f); } });
FD2_FOR_VARS.with(|f| { let mut f = f.borrow_mut(); f.clear(); for ln in src.lines() { let t = ln.trim_start().to_lowercase(); if let Some(r) = t.strip_prefix("for ") { let id: String = r.trim_start().chars().take_while(|c| c.is_ascii_alphanumeric() || *c == '_').collect(); if !id.is_empty() && id != "each" { f.insert(id); } } } });
AMP_STRINGS.with(|v| v.borrow_mut().clear());
CASE_CHR_SITE.with(|v| v.set(None));
super::CASE_ASC_SITE.with(|v| v.set(None));
AMP_MEMVARS.with(|v| v.borrow_mut().clear());
VARIADIC_HEADERS.with(|v|v.borrow_mut().clear());
module_static::reset();
super::reset_func_units();
SCOPES.with(|m| m.borrow_mut().clear());
FOR_INLINE_BLOCKS.with(|v|v.borrow_mut().clear());
MODULE_SCALAR_GETTERS.with(|v|v.borrow_mut().clear());
MACRO_CONTEXT.with(|c|c.set(false));
DIRMAKE_USED.with(|v|v.set(false));
INKEY_USED.with(|v|v.set(false));
QUIT_USED.with(|v|v.set(false));
STR_ORIGIN_USED.with(|v|v.set(false));
LIT_ORIGIN.with(|v| *v.borrow_mut() = lit_origin_names::lit_origin_names(src));
MAIN_ARGS_USED.with(|v|v.set(false));
MAIN_DELIVERS.with(|v|v.set(false));
MAIN_PCOUNT_ARGS.with(|v|v.set(false));
DYNPLUS_NODES.with(|v|v.borrow_mut().clear());
FILE_USED.with(|v|v.set(false));
FILE_PATH_LINE.with(|v|v.set(None));
SET_CONSOLE_LINE.with(|v|v.set(None));
let mut lines: Vec<(usize, Vec<Tok>)> = Vec::new();
for (idx, raw) in src.lines().enumerate() {
    let n = idx + 1;
    let toks = tokenizer::tokenize(raw, n)?;
    // NOTE starts an old-style comment to end of line (oracle hk249),
    // at file scope or inside a body; a `note` variable being
    // assigned stays a statement.
    if matches!(toks.first(), Some(Tok::Ident(id)) if id.eq_ignore_ascii_case("note"))
        && !matches!(toks.get(1), Some(Tok::Assign) | Some(Tok::Eq)) {
        continue;
    }
    if !toks.is_empty() { lines.push((n, toks)); }
}

let has_macro = lines.iter().any(|(_, ts)| ts.contains(&Tok::Macro));
let mut file_memvars = Vec::new();
let mut complex_file_memvar = false;
// (line, name, initializer, unit): the unit scopes the slot (Harbour
// compiles every --with file as its own module, oracle probe scope1).
let mut module_slots: Vec<(usize, String, Expr, usize)> = Vec::new();
let mut funcs: Vec<Func> = Vec::new();
let lines = atsay::desugar(lines)?;
let lines = setcolor::desugar(lines)?;
let lines = class_var::desugar(lines)?;
let mut classes: Vec<ClassDecl> = Vec::new();
let mut methods: Vec<MethodDef> = Vec::new();
let mut requests: Vec<(usize, String)> = Vec::new();
let mut externs: Vec<(usize, String)> = Vec::new();
let mut explicit_public_main = false;
// Per-unit E0004 (oracle probe s3: "STATIC declaration follows
// executable statement" is a per-FILE rule in Harbour): a unit owns code
// once a function, method or implicit Main is parsed from its lines.
let mut unit_static_mode = false;
let mut units_with_code: std::collections::HashSet<usize> = std::collections::HashSet::new();
let mut i = 0usize;
while i < lines.len() {
    let (n, toks) = &lines[i];
    let n = *n;
    // File-scope declaration lines, measured on the pinned Harbour:
    // MEMVAR (hk247b) only relaxes Harbour's compile-time memvar name
    // resolution - memvars are not in this subset, the declaration
    // alone has no runtime effect, so it is accepted and ignored.
    // REQUEST (hk250a) is a link-time module request with no meaning
    // for this compiler. Parameterless NIL-returning INIT hooks have
    // a single-module startup route below. EXIT teardown remains rejected;
    // module STATIC uses the restricted constant-i64 route below.
    if file_decls::parse_file_decl(toks, n, &mut requests, &mut externs)? {
        if matches!(&toks[0], Tok::Ident(id) if id == "memvar") {
            match toks.as_slice() {
                [_, Tok::Ident(name)] => file_memvars.push(name.clone()),
                _ => complex_file_memvar = true,
            }
        }
        i += 1;
        continue;
    }
    let exit_hook=toks[0] == Tok::KwExit && toks.get(1) == Some(&Tok::KwFunction);
    let init = toks[0] == Tok::KwInit && toks.get(1) == Some(&Tok::KwFunction);
    let mut init_header = if init || exit_hook { toks[1..].to_vec() } else { toks.to_vec() };
    // The original initproc.prg calls its hook Init, a contextual name.
    if init && init_header.get(1) == Some(&Tok::KwInit) {
        init_header[1] = Tok::Ident("init".to_string());
    }
    if exit_hook && init_header.get(1)==Some(&Tok::KwExit) {init_header[1]=Tok::Ident("exit".to_string());}
    static_decl::strip_thread_static_prefix(toks, &mut init_header, n);
    let toks: &[Tok] = &init_header;
    // STATIC FUNCTION/PROCEDURE is plain visibility: a single-module
    // compiler has one visibility domain (oracle hk249). Module
    // STATIC variables use the restricted constant route below.
    let toks: &[Tok] = if matches!(&toks[0], Tok::Ident(id) if id.eq_ignore_ascii_case("static")) {
        if toks.len() >= 2 && toks[1] == Tok::KwFunction {
            STATIC_FN_IDX.with(|v| v.borrow_mut().push(funcs.len()));
            &toks[1..]
        } else {
            // Only a historical position rejection can enable scoped binding.
            // If the owning unit is unknown, keep that rejection as well.
            let prior_code = !funcs.is_empty() || !methods.is_empty();
            let before = module_slots.len();
            static_decl::parse_module_static(toks, n, prior_code, &units_with_code, &mut module_slots)?;
            unit_static_mode |= prior_code && module_slots.len() > before;
            i += 1;
            continue;
        }
    } else {
        &toks[..]
    };
    // CREATE CLASS Name [INHERIT Base] ... ENDCLASS
    if toks[0] == Tok::KwCreate || toks[0] == Tok::KwClass {
        let (cname, parent) = class_header::parse_class_header(toks, n)?;
        if classes.iter().any(|c| c.name == cname) {
            return Err(format!("line {}: duplicate class `{}`", n, cname));
        }
        i += 1;
        let decl = ClassDecl { name: cname, parent, datas: Vec::new(), methods: Vec::new(), virtuals: Vec::new(), inline_methods: Vec::new() };
        let methods_before = methods.len();
        let decl = class_body::parse_class_body(&lines, &mut i, decl, &classes, &mut methods)?;
        // Inline methods of the class belong to the class's own unit.
        if methods.len() != methods_before {
            let u = super::unit_of_line(n).unwrap_or(usize::MAX);
            units_with_code.insert(u);
            for m in &methods[methods_before..] { super::note_func_unit(&m.f.name, u); }
        }
        classes.push(decl);
        continue;
    }
    // METHOD Name(params) CLASS CName ... return ...
    if toks[0] == Tok::KwMethod {
        let (mname, params, cname) = method_header::parse_method_header(toks, n)?;
        if !classes.iter().any(|c| c.name == cname) {
            return Err(format!("line {}: method `{}` defined for unknown class `{}`", n, mname, cname));
        }
        i += 1;
        method_body::parse_method_body(&lines, &mut i, &mname, params, cname, &mut methods)?;
        let u = super::unit_of_line(n).unwrap_or(usize::MAX);
        units_with_code.insert(u);
        if let Some(m) = methods.last() { super::note_func_unit(&m.f.name, u); }
        continue;
    }
    if toks[0] != Tok::KwFunction {
        let funcs_before = funcs.len();
        implicit_main::parse_implicit_main(&lines, &mut i, n, &mut funcs, &classes, &methods)?;
        if funcs.len() != funcs_before {
            let u = super::unit_of_line(n).unwrap_or(usize::MAX);
            units_with_code.insert(u);
            for f in &funcs[funcs_before..] { super::note_func_unit(&f.name, u); }
        }
        continue;
    }
    let function_index = funcs.len();
    function_body::parse_function_body(&lines, &mut i, toks, n, init, exit_hook, &mut funcs)?;
    let fn_unit = super::unit_of_line(n).unwrap_or(usize::MAX);
    units_with_code.insert(fn_unit);
    super::note_func_unit(&funcs[function_index].name, fn_unit);
    // Both implicit entry routes also create a Func named main.
    // Only the explicit function branch can prove the source declaration.
    if funcs[function_index].name == "main" && !STATIC_FN_IDX.with(|v| v.borrow().contains(&function_index)) {
        explicit_public_main = true;
    }
}
// A source function CHR is reserved; EXTERNAL can bind that name
// later through the Extend bridge, so do not accept its folded call.
if let Some(n) = CASE_CHR_SITE.with(|site| site.get()) {
    if externs.iter().any(|(_, name)| name.eq_ignore_ascii_case("chr")) {
        return Err(format!("line {}: `case` cannot fold an EXTERNAL declaration of Chr", n));
    }
}
if let Some(n) = super::CASE_ASC_SITE.with(|site| site.get()) {
    if externs.iter().any(|(_, name)| name.eq_ignore_ascii_case("asc")) {
        return Err(format!("line {}: `case` cannot fold an EXTERNAL declaration of Asc", n));
    }
}
if funcs.is_empty() && (!classes.is_empty() || !methods.is_empty()) {
    // Class-only unit: the oracle compiles and runs it with rc 0 and no output
    // (oracle n_class). An empty synthetic Main stands in for the missing entry.
    funcs.push(Func { init: false, name: "main".to_string(), params: Vec::new(), ret: None, stmts: vec![Stmt::Ret(1, None)], dyn_names: std::collections::HashSet::new() });
}
if funcs.is_empty() {
    return Err("no functions found".to_string());
}
// No Main: Harbour starts the FIRST function/procedure (INIT and EXIT
// procedures are skipped; Main wins wherever it is defined). Oracle
// probes nomain1: a STATIC first function or an INIT-only unit raises
// runtime error 9012 at startup, which is not measured here.
if !funcs.iter().any(|f| f.name.eq_ignore_ascii_case("main")) {
    let first = funcs.iter().position(|f| !f.init && !f.name.ends_with("$exit"));
    match first {
        Some(ix) if !STATIC_FN_IDX.with(|v| v.borrow().contains(&ix)) => {
            // A synthetic Main would show up in the call stack the program
            // can read (ProcName/ProcLine/ProcFile of depth >= 1): reject.
            let mut stack_reader = false;
            for f in funcs.iter() {
                visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
                    if let Expr::Call(id, _) = e {
                        if ["procname", "procline", "procfile"].iter().any(|k| id.eq_ignore_ascii_case(k)) { stack_reader = true; }
                    }
                });
            }
            // A macro can build the name at run time: same rejection.
            if MACRO_CONTEXT.with(|c| c.get()) { stack_reader = true; }
            if stack_reader {
                return Err("no main function: the entry function would run under a synthetic Main, and this program reads the call stack (ProcName/ProcLine/ProcFile, or uses a macro that could build such a call), which would differ (oracle nomain1 p11)".to_string());
            }
            let nm = funcs[ix].name.clone();
            // An entry named like a runtime hb_ function can clash with it at
            // link time (oracle p13: duplicate symbol; a corpus unit with such
            // an entry gets 9012 from the oracle). RTL_HB_NAMES lists the names
            // the oracle's default libraries define; the test is conservative
            // (some listed names still link), and names outside the list pass.
            if RTL_HB_NAMES.binary_search(&nm.to_ascii_lowercase().as_str()).is_ok() {
                return Err("no main function: the first function has the name of a runtime hb_ function and may collide with it at link time (Harbour raises 9012 or fails to link; not measured in this increment)".to_string());
            }
            SYNTH_MAIN.with(|c| c.set(true));
            funcs.push(Func { init: false, name: "main".to_string(), params: Vec::new(), ret: None, stmts: vec![Stmt::CallStmt(1, Expr::Call(nm, vec![]))], dyn_names: std::collections::HashSet::new() });
        }
        Some(_) => return Err("no main function: the first function is STATIC: Harbour raises runtime error 9012 at startup (not measured in this increment)".to_string()),
        None => return Err("no main function: no startable function: Harbour raises runtime error 9012 at startup (not measured in this increment)".to_string()),
    }
}
// REQUEST is otherwise inert only for a local function. DBFCDX is
// the one explicit incorporated-driver declaration: own read-only
// helpers are selected by dbUseArea, never external module linkage.
// Other module/init requests remain named rejections.
for (ln, sym) in &requests {
    // D3 allowlist, measured on the oracle (no observable effect, links fine): the RDD
    // names (our DBF adapter is incorporated; dbUseArea's literal-driver rule still decides
    // what runs) and the always-present standard GT. Codepage, language, other GT and PP
    // modules stay named rejections.
    let inert = ["dbf", "dbfntx", "dbfcdx", "dbffpt", "hb_gt_std", "hb_gt_std_default"];
    if !inert.iter().any(|w| sym.eq_ignore_ascii_case(w)) && !funcs.iter().any(|f| f.name.eq_ignore_ascii_case(sym)) {
        return Err(format!("line {}: REQUEST `{}` cannot be honored: the subset has no module linking; only functions defined in this file may be requested", ln, sym));
    }
}
if let Some(line) = module_slots.iter().find_map(|(line, _, v, _)| matches!(v, Expr::BlockLit(..)).then_some(*line)) {
    let llvm_static_eval = super::LLVM_CLOSED_STATIC_EVAL.with(|v| v.get());
    let allowed_unit = single_unit && explicit_public_main && !has_macro && !complex_file_memvar
        && (CURDIR_LINUX_NATIVE.with(|v| v.get()) || llvm_static_eval) && classes.is_empty() && methods.is_empty()
        && requests.is_empty() && externs.is_empty();
    if !allowed_unit || !static_eval::lower(&mut funcs, &mut module_slots, &file_memvars, llvm_static_eval) {
        return Err(static_eval::diagnostic(line));
    }
    if llvm_static_eval { super::LLVM_CLOSED_STATIC_EVAL_USED.with(|v| v.set(true)); }
}
if unit_static_mode && super::func_unit_ambiguous() && !module_slots.is_empty() {
    // Two units define the same function or method name and a module
    // STATIC exists: the name->unit table cannot place every slot.
    return Err("module STATIC scoping with the same function or method name in more than one unit is not in this increment".to_string());
}
module_static::discover_objects(&funcs,&methods,&classes,&module_slots,unit_static_mode)?;
for f in &mut funcs { module_static::bind(f, &module_slots, unit_static_mode)?; }
for m in &mut methods { module_static::bind(&mut m.f, &module_slots, unit_static_mode)?; }
module_static::check_closed_string_profile(&funcs, &methods)?;
// Closed scalar-accessor shape: one module NIL scalar return, optional
// literal-only output, and the synthetic STATIC binding. No owned Dyn.
for f in &funcs {
    if !f.params.is_empty(){continue;}
    let mut returns=0;
    let safe=f.stmts.iter().all(|st|match st {
        Stmt::Static(_,id,Expr::Nil)=>module_static::kind(&f.name,id)==Some(Ty::RefDyn),
        Stmt::Print(_,es,_)=>es.iter().all(|e|matches!(e,Expr::Int(_)|Expr::Str(_)|Expr::Log(_))),
        Stmt::Ret(_,Some(Expr::Var(v)))=>{returns+=1;module_static::kind(&f.name,v)==Some(Ty::RefDyn)&&!module_static::string_slot(&f.name,v)},
        _=>false,
    });
    if safe&&returns==1{MODULE_SCALAR_GETTERS.with(|v|v.borrow_mut().insert(f.name.clone()));}
}
{
    let mut bound: std::collections::HashSet<String> = AMP_MEMVARS.with(|v| v.borrow().clone());
    for f in funcs.iter().chain(methods.iter().map(|m| &m.f)) {
        for p in f.params.iter() { bound.insert(p.to_ascii_uppercase()); }
        visit_stmts_ref(&f.stmts, &mut |st| match st {
            Stmt::Local(_, id, _) | Stmt::Static(_, id, _) | Stmt::MemvarDecl(_, _, id) | Stmt::MemvarSet(_, _, id, _) | Stmt::MemvarUse(_, id) => { bound.insert(id.to_ascii_uppercase()); }
            Stmt::For(_, id, ..) | Stmt::ForEach(_, id, ..) => { bound.insert(id.to_ascii_uppercase()); }
            _ => {}
        }, &mut |_| {});
    }
    if let Some((name, line)) = AMP_STRINGS.with(|v| v.borrow().iter().find(|(nm, _)| bound.contains(nm)).cloned()) {
        return Err(format!("line {}: string literal with macro text `&{}`: the program also binds a variable of that name, and Harbour substitutes a PRIVATE/PUBLIC string variable at run time (a declared LOCAL is E0042); not in this increment", line, name.to_ascii_lowercase()));
    }
}
let mut funcs = funcs;
bare_block_locals(&mut funcs);
str_array_locals(&mut funcs);
Ok(Prog { funcs, classes, methods, externs })
}
