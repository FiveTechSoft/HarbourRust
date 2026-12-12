// prescan_dyn_dispatch, extracted from
// hbc.rs in round 276 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-275: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of prescan_dyn, one level shallower here). No
// exempt lines: no blank lines, no column-0
// lines, no line ending with a backslash (so no
// backslash continuation can be touched), no
// odd-quote lines and no raw or multiline string
// literals. The inverse check in move276.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 275: prescan_dyn is
// 82 lines (body 80 under a one-line signature)
// with no call line in hbc.rs and one in
// real_main_pass1 (which imports it via super::);
// the wrapper keeps the name and type that call
// line uses. Two nested helper fns ride along
// (scan_darr, collect): they are local to the
// body, so moving the whole body keeps them
// local, recursion included. No self-recursion.
// The span is the dynamic-name pre-scan for one
// function: Dyn/DArr parameters seed the sets,
// scan_darr adds dynamic arrays declared in the
// body ({} or a nested literal, through
// If/While/For/ForEach/ForEachMulti/Switch),
// collect flattens Local/Static/Assign pairs
// through the same nesting, and a fixed-point
// loop (the one break, when the set stops
// growing) marks every name that may receive a
// Dyn value: NIL, decimal-profile float stores
// and var +/-/* float forms, an index into a
// dynamic array, a Dyn variable, a DBF field
// read or arithmetic over one, a call whose
// signature returns Dyn (Len/Eval/hb_memcheck
// exempt), plus the integer-origin float-call
// widening (Seconds/Val/F64-returning calls).
// Alternatives studied and left: borrow_stmts_ok
// (77) is smaller and is the next clean
// whole-body candidate; real_main (393) still
// needs a non-self-referential span (pos borrows
// args / default_output); check_stmts (935)
// still needs the enum-observe design for its
// post-match observe; emit_asm_inner (3,357) is
// the large remaining span and would need a
// separable contiguous sub-span study.
// DESIGN (whole body as one helper): the seed,
// scan, collect and fixed point share the two
// name sets and the pair list; splitting any
// stage out would thread those through a new
// signature for no gain. The whole body inputs
// are already exactly the caller's: f, sigs and
// ptys in, the Dyn name set out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. There is no return or
// continue in the span; the one break leaves
// the fixed-point loop inside the helper, as
// before. The only side effect is reading the
// DECIMAL_LOCAL_PROFILE thread-local, on the
// same static via super::, exactly as often and
// in the same short-circuit order as before.
// The may_be_dyn closure captures only sigs and
// locals of the span.
// Free names via super::: types Expr, Func, Sig,
// Stmt, Ty; fns has_dbf_read, is_builtin;
// thread-local DECIMAL_LOCAL_PROFILE.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{
    has_dbf_read, is_builtin, Expr, Func, Sig, Stmt, Ty,
    DECIMAL_LOCAL_PROFILE,
};

pub(crate) fn prescan_dyn_dispatch(f: &Func, sigs: &[Sig], ptys: &[Ty]) -> std::collections::HashSet<String> {
use std::collections::HashSet;
let mut dyn_names: HashSet<String> = HashSet::new();
let mut darr_names: HashSet<String> = HashSet::new();
for (i, p) in f.params.iter().enumerate() {
    if ptys[i] == Ty::Dyn { dyn_names.insert(p.clone()); }
    if matches!(ptys[i], Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4) { darr_names.insert(p.clone()); }
}
// dynamic arrays declared in the body ({} or a nested literal)
fn scan_darr(stmts: &[Stmt], darr: &mut HashSet<String>) {
    for st in stmts {
        match st {
            Stmt::Local(_, id, Expr::DArrNew) | Stmt::Static(_, id, Expr::DArrNew) => { darr.insert(id.clone()); }
            Stmt::Local(_, id, Expr::ArrLit(es)) if es.iter().any(|e| matches!(e, Expr::ArrLit(_) | Expr::DArrNew)) => { darr.insert(id.clone()); }
            Stmt::If(_, _, t, e) => { scan_darr(t, darr); scan_darr(e, darr); }
            Stmt::While(_, _, b) => scan_darr(b, darr),
            Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => scan_darr(b, darr),
            Stmt::Switch(_, _, arms, otherwise) => { for (_, _, b) in arms { scan_darr(b, darr); } if let Some((_, ob)) = otherwise { scan_darr(ob, darr); } }
            _ => {}
        }
    }
}
scan_darr(&f.stmts, &mut darr_names);
// assignments/local inits as (name, expr) pairs, flattened
fn collect<'a>(stmts: &'a [Stmt], out: &mut Vec<(&'a String, &'a Expr)>) {
    for st in stmts {
        match st {
            Stmt::Local(_, id, e) | Stmt::Static(_, id, e) | Stmt::Assign(_, id, e) => out.push((id, e)),
            Stmt::If(_, _, t, e) => { collect(t, out); collect(e, out); }
            Stmt::While(_, _, b) => collect(b, out),
            Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => collect(b, out),
            Stmt::Switch(_, _, arms, otherwise) => { for (_, _, b) in arms { collect(b, out); } if let Some((_, ob)) = otherwise { collect(ob, out); } }
            _ => {}
        }
    }
}
let mut pairs: Vec<(&String, &Expr)> = Vec::new();
collect(&f.stmts, &mut pairs);
let int_origins: HashSet<String> = pairs.iter().filter_map(|(id,e)|
    if matches!(e,Expr::Int(_)) {Some((*id).clone())} else {None}).collect();
let may_be_dyn = |e: &Expr, dyn_names: &HashSet<String>, darr: &HashSet<String>| -> bool {
    match e {
        Expr::Nil => true,
        // A copied parameter can initialize as I64 before a later decimal
        // store. Preserve existing NumLocal precedence; otherwise let that
        // LOCAL use the already-owned Dyn slot/assignment/return contract.
        // Only literal stores and variable +/-/* literal-decimal forms
        // are evidenced here, never a speculative call/type_expr pass.
        Expr::Float(..) | Expr::FloatV(..) if DECIMAL_LOCAL_PROFILE.with(|v|v.get()) => true,
        Expr::Bin(op,a,b) if DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && matches!(op,'+'|'-'|'*') &&
            ((matches!(&**a,Expr::Var(_)) && matches!(&**b,Expr::Float(..)|Expr::FloatV(..))) ||
             (matches!(&**b,Expr::Var(_)) && matches!(&**a,Expr::Float(..)|Expr::FloatV(..)))) => true,
        Expr::Index(id, _) | Expr::Index2(id, _, _) => darr.contains(id),
        Expr::Var(v) => dyn_names.contains(v),
        // A DBF field read (FIELD->x / alias->x / FieldGet) yields a
        // Dyn value: the local receiving it must be Dyn-wide too.
        Expr::Call(id, _) if matches!(id.as_str(), "dbffieldref" | "fieldget") => true,
        // ...and so does arithmetic over one (T->NDEC * 2 widens to the
        // field's decimal value, not an I64).
        Expr::Bin(_, a, b) if [a, b].iter().any(|x| has_dbf_read(x)) => true,
        Expr::Call(id, _) if !is_builtin(id, "len") && !is_builtin(id, "eval") && !is_builtin(id, "hb_memcheck") => {
            sigs.iter().find(|s| s.name == *id).map(|s| s.ret == Some(Ty::Dyn)).unwrap_or(false)
        }
        _ => false,
    }
};
loop {
    let before = dyn_names.len();
    for (name, e) in &pairs {
        // A LOCAL with an integer literal store can also receive a
        // proven F64 call. Use existing Dyn ownership/storage, without
        // speculatively invoking type_expr or widening all F64 locals.
        let float_call = DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && int_origins.contains(*name) &&
            matches!(e,Expr::Call(id,_) if is_builtin(id,"seconds") || is_builtin(id,"val") || sigs.iter().any(|s|s.name==*id && s.ret==Some(Ty::F64)));
        if float_call || may_be_dyn(e, &dyn_names, &darr_names) {
            dyn_names.insert((*name).clone());
        }
    }
    if dyn_names.len() == before { break; }
}
dyn_names
}
