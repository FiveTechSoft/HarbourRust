// escape_analysis_dispatch, extracted from
// hbc.rs in round 273 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-272: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of escape_analysis, one level shallower here).
// No exempt lines: no blank lines, no column-0
// lines, no line ending with a backslash (so no
// backslash continuation can be touched), no
// odd-quote lines and no raw or multiline string
// literals. The inverse check in move273.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 272: escape_analysis
// is 85 lines (body 78 under a six-line
// signature) with one call line in hbc.rs and
// one in vas.rs, which reaches it through
// use super::*; the wrapper keeps the name and
// type both call lines use. No recursion: the
// body re-checks through check_stmts and walks
// through EscPass, neither of which calls back
// into escape_analysis.
// The span is the I1 escape pass entry point:
// it saves the per-function checker context
// (CUR_FN, CUR_PARAMS, RETAGGED_DATE,
// CUR_METHOD_CLASS, NUM_LOCALS,
// FOR_LOCAL_NAMES, STATIC_DYN, OBJ_NARROW),
// then per function sets the method class,
// builds the parameter environment from the
// converged signature (byref flags), re-checks
// against a cloned signature table, seeds the
// EscPass (params, scratch locals, outer-owned
// borrowed/aview/byref/root parameters, the
// always-ESC pre-marks, the conservative
// fallback when the re-check fails), walks the
// statements and collects the EscReport; the
// saved context is restored before returning.
// Alternatives studied and left: emit_strings
// and foreach_lv_readonly (83 each) are clean
// but smaller; real_main (393) still needs a
// non-self-referential span (pos borrows args /
// default_output); check_stmts (935) still
// needs the enum-observe design for its
// post-match observe; emit_asm_inner is the
// large remaining span and would need a
// separable contiguous sub-span study.
// escape_analysis goes now because it is the
// largest remaining clean whole-body candidate.
// DESIGN (whole body as one helper): splitting
// save/per-function/restore would scatter one
// context contract (the eight saved values and
// their restore) across two files; the whole
// body inputs and output are already exactly
// the caller's: funcs, sigs, byref_params,
// byref_locals in, Vec<EscReport> out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. There is no return, break or
// continue in the span; the final expression is
// the helper's return value, as before. Side
// effects (thread-local reads/writes CUR_FN,
// CUR_PARAMS, RETAGGED_DATE, CUR_METHOD_CLASS,
// METHOD_CLASS, NUM_LOCALS, FOR_LOCAL_NAMES,
// STATIC_DYN, OBJ_NARROW, plus whatever
// set_numeric, alias_clear, check_stmts and
// EscPass do) run exactly once, inside the
// helper, on the same statics via super::, as
// before. Closures capture only locals of the
// span.
// Free names via super::: fns alias_clear,
// catch_finally_return, check_stmts, root_param,
// set_numeric; types ChkCtx, EscPass, EscReport,
// Func, Local, Sig, Ty; thread-locals CUR_FN,
// CUR_METHOD_CLASS, CUR_PARAMS,
// FOR_LOCAL_NAMES, METHOD_CLASS, NUM_LOCALS,
// OBJ_NARROW, RETAGGED_DATE, STATIC_DYN.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{
    alias_clear, catch_finally_return,
    check_stmts, root_param, set_numeric, ChkCtx,
    EscPass, EscReport, Func, Local, Sig, Ty,
    CUR_FN, CUR_METHOD_CLASS, CUR_PARAMS,
    FOR_LOCAL_NAMES, METHOD_CLASS, NUM_LOCALS,
    OBJ_NARROW, RETAGGED_DATE, STATIC_DYN,
};

pub(crate) fn escape_analysis_dispatch(
    funcs: &[Func],
    sigs: &[Sig],
    byref_params: &std::collections::HashMap<String, Vec<usize>>,
    byref_locals: &std::collections::HashMap<String, std::collections::HashSet<String>>,
) -> Vec<EscReport> {
// Rechecking must not leak per-function checker context to codegen.
let saved_fn = CUR_FN.with(|c| c.borrow().clone());
let saved_params = CUR_PARAMS.with(|c| std::mem::take(&mut *c.borrow_mut()));
let saved_retagged = RETAGGED_DATE.with(|c| std::mem::take(&mut *c.borrow_mut()));
let saved_method = CUR_METHOD_CLASS.with(|c| c.get());
let saved_num = NUM_LOCALS.with(|c| c.borrow().clone());
let saved_for_locals = FOR_LOCAL_NAMES.with(|c|c.borrow().clone());
let saved_static = STATIC_DYN.with(|c| c.borrow().clone());
let saved_narrow = OBJ_NARROW.with(|c| c.borrow().clone());
let mut out = Vec::new();
for f in funcs {
    CUR_METHOD_CLASS.with(|c| c.set(METHOD_CLASS.with(|m| m.borrow().get(&f.name).copied()).map(|ci| ci as i64).unwrap_or(-1)));
    let sg = sigs.iter().find(|s| s.name == f.name);
    let ptys: Vec<Ty> = sg.map(|s| s.params.clone()).unwrap_or_default();
    let brp: std::collections::HashSet<usize> = byref_params.get(&f.name).cloned().unwrap_or_default().into_iter().collect();
    let byref_names: std::collections::HashSet<String> = byref_locals.get(&f.name).cloned().unwrap_or_default();
    set_numeric(f);
    let mut env: Vec<Local> = Vec::new();
    for (i, p) in f.params.iter().enumerate() {
        env.push(Local { name: p.clone(), ty: ptys.get(i).copied().unwrap_or(Ty::Dyn), moved: false, ro: false, byref: brp.contains(&i), kd: false });
    }
    let mut sv: Vec<Sig> = sigs.to_vec();
    let mut ret = None;
    let mut ctxs: Vec<ChkCtx> = Vec::new();
    CUR_FN.with(|c| *c.borrow_mut() = f.name.clone());
    CUR_PARAMS.with(|c| *c.borrow_mut() = f.params.clone());
    alias_clear();
    let ok = check_stmts(&f.stmts, &mut env, &mut sv, &mut ret, &mut ctxs, &f.dyn_names, &byref_names, catch_finally_return(&f.stmts)).is_ok();
    if !ok { env.clear(); }
    let mut outer_owned: std::collections::HashSet<String> = std::collections::HashSet::new();
    if let Some(s) = sg {
        for (i, p) in f.params.iter().enumerate() {
            if s.borrowed.get(i).copied().unwrap_or(false) || s.aview.get(i).copied().unwrap_or(false) || brp.contains(&i) || root_param(&f.name, p) {
                outer_owned.insert(p.clone());
            }
        }
    }
    let mut pass = EscPass {
        sigs,
        scratch: env,
        outer_owned,
        parent: std::collections::HashMap::new(),
        marks: Vec::new(),
        crosses: std::collections::HashSet::new(),
        loop_decl: std::collections::HashSet::new(),
        decl: std::collections::HashMap::new(),
        order: Vec::new(),
        params: f.params.iter().cloned().collect(),
    };
    // Seed every known variable (params first), then the doc's always-ESC
    // pre-marks: `@`-received parameters, persistent root parameters, and
    // every local this function passes as `@x` anywhere (byref_locals).
    for p in &f.params { pass.note(p); pass.decl.insert(p.clone(), (0, false)); }
    for v in pass.scratch.clone().iter() { pass.note(&v.name); pass.decl.entry(v.name.clone()).or_insert((0, false)); }
    for (i, p) in f.params.iter().enumerate() {
        if brp.contains(&i) { pass.esc(p, "by-reference parameter (`@`-received)"); }
        if root_param(&f.name, p) { pass.esc(p, "persistent root parameter"); }
    }
    for v in &byref_names { pass.esc(v, "passed by reference (`@`)"); }
    if !ok {
        for n in pass.order.clone() { pass.esc(&n, "conservative fallback"); }
    }
    pass.walk(&f.stmts, 0, false);
    if !ok {
        // Include branch/body declarations discovered by the walk too.
        for n in pass.order.clone() { pass.esc(&n, "conservative fallback"); }
    }
    out.push(EscReport { fname: f.name.clone(), entries: pass.finish(), recheck_ok: ok });
}
CUR_FN.with(|c| *c.borrow_mut() = saved_fn);
CUR_PARAMS.with(|c| *c.borrow_mut() = saved_params);
RETAGGED_DATE.with(|c| *c.borrow_mut() = saved_retagged);
CUR_METHOD_CLASS.with(|c| c.set(saved_method));
NUM_LOCALS.with(|c| *c.borrow_mut() = saved_num);
FOR_LOCAL_NAMES.with(|c|*c.borrow_mut()=saved_for_locals);
STATIC_DYN.with(|c| *c.borrow_mut() = saved_static);
OBJ_NARROW.with(|c| *c.borrow_mut() = saved_narrow);
out
}
