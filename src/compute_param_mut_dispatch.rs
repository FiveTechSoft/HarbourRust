// compute_param_mut_dispatch,
// extracted from hbc.rs in round 292
// (2026-12-13). Split of src/hbc.rs, same
// method as rounds 14-291: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// compute_param_mut, one level shallower
// here). No exempt lines: no blank lines,
// no column-0 lines, no line ending with
// a backslash (so no backslash
// continuation can be touched), no
// odd-quote lines and no raw or multiline
// string literals. The inverse check in
// move292.py re-indents and compares 0
// lines different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (197e71f, rounds 278-291 already in
// remote as 4fd2940): compute_param_mut
// is 48 lines (one-line signature,
// 46-line body, closing brace);
// date_static_cond is 46; real_main 407,
// check_stmts 970 and emit_asm_inner
// 3,379 remain pending (all three grew
// with the upstream increment that
// landed between the round-291 note and
// this round). Took compute_param_mut
// whole-body, the round-291 candidate.
// One production call site, in
// emit_asm_inner, which keeps calling
// the hbc.rs wrapper with name and
// signature exact, so the caller is
// unchanged. No unit test calls it
// directly, and the body does not
// recurse.
// The span is the fixed-point analysis
// behind the fixed-size-array boundary
// rejection: for every (function,
// parameter) pair it decides whether
// the callee may change that parameter's
// elements -- element stores and
// in-place array statements, aliasing
// into a LOCAL/STATIC/assignment, an
// index-compound or inline set of the
// parameter, a method send carrying it,
// a mutating builtin (ASort, AFill,
// AIns, ADel, ASize, AAdd, AEval,
// ACopy), hb_threadStart/Eval carrying
// it, capture by a codeblock literal,
// or passing it on to a parameter that
// is itself modified (the fixed point
// over the call graph). The resulting
// set is published into PARAM_MUT,
// which param_mutated reads at the
// call boundary in cg_generic_call.
// DESIGN (whole body as one helper):
// the fixed-point loop, the statement
// and expression visitors and the
// publication into PARAM_MUT are one
// analysis sharing the growing set;
// splitting them would publish that
// set mid-iteration for no gain. The
// whole-body input is already exactly
// the caller's: the function list in,
// the PARAM_MUT set out.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same argument.
// There is no return; the one break
// leaves the fixed-point loop when a
// pass adds nothing, and the two
// continues skip an already-known pair
// and a non-parameter argument -- all
// three move with the whole body and
// keep their targets. The is_p closure
// captures the parameter name, and the
// two visitor closures capture hit,
// is_p, the parameter name, the user
// set, the growing set and the builtin
// table, exactly as before; all move
// together.
// Thread-local audit: PARAM_MUT is
// written here, once, at the end; its
// declaration stays in hbc.rs because
// param_mutated reads it there, so the
// users do not all move together
// (lessons 30/285/287/289/290/291). It
// is reached via super:: in the same
// order and the same number of times
// as before. No other thread-local or
// static is touched.
// Free names via super::: types Expr,
// Func and Stmt, fns expr_names and
// visit_stmts_ref, and thread-local
// PARAM_MUT.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{expr_names, visit_stmts_ref, Expr, Func, Stmt, PARAM_MUT};

pub(crate) fn compute_param_mut_dispatch(funcs: &[Func]) {
let mut set: std::collections::HashSet<(String, usize)> = std::collections::HashSet::new();
let user: std::collections::HashSet<String> = funcs.iter().map(|f| f.name.clone()).collect();
const MUT_BUILTINS: [&str; 8] = ["asort", "afill", "ains", "adel", "asize", "aadd", "aeval", "acopy"];
loop {
    let before = set.len();
    for f in funcs {
        for (i, p) in f.params.iter().enumerate() {
            if set.contains(&(f.name.clone(), i)) { continue; }
            let hit = std::cell::Cell::new(false);
            let is_p = |e: &Expr| matches!(e, Expr::Var(v) | Expr::ByRef(v) if v.eq_ignore_ascii_case(p));
            visit_stmts_ref(&f.stmts, &mut |st: &Stmt| {
                let name = match st {
                    Stmt::ArrSet(_, n, ..) | Stmt::ArrSet2(_, n, ..) | Stmt::ArrSet3(_, n, ..) | Stmt::ArrSet4(_, n, ..)
                    | Stmt::AIns(_, n, _) | Stmt::ADel(_, n, _) | Stmt::AFill(_, n, ..) | Stmt::AAdd(_, n, _) | Stmt::ASize(_, n, _)
                    | Stmt::AAddSub(_, n, ..) | Stmt::ASizeSub(_, n, ..) | Stmt::AAddSub2(_, n, ..) | Stmt::ASizeSub2(_, n, ..)
                    | Stmt::AAddSub3(_, n, ..) | Stmt::ASizeSub3(_, n, ..) => Some(n),
                    Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) if is_p(e) => { hit.set(true); None }
                    _ => None,
                };
                if name.map(|n| n.eq_ignore_ascii_case(p)).unwrap_or(false) { hit.set(true); }
            }, &mut |e: &Expr| match e {
                Expr::IdxCompound(n, ..) if n.eq_ignore_ascii_case(p) => hit.set(true),
                Expr::Set(_, v) if is_p(v) => hit.set(true),
                Expr::Send(_, _, args) if args.iter().any(|a| is_p(a)) => hit.set(true),
                Expr::Call(id, args) => {
                    for (j, a) in args.iter().enumerate() {
                        if !is_p(a) { continue; }
                        let lid = id.to_ascii_lowercase();
                        if MUT_BUILTINS.contains(&lid.as_str()) { hit.set(true); }
                        if user.contains(&lid) && set.contains(&(lid.clone(), j)) { hit.set(true); }
                        if lid == "hb_threadstart" || lid == "eval" { hit.set(true); }
                    }
                }
                Expr::BlockLit(_, _, body) => {
                    let mut names = Vec::new();
                    for x in body { expr_names(x, &mut names); }
                    if names.iter().any(|n| n.eq_ignore_ascii_case(p)) { hit.set(true); }
                }
                _ => {}
            });
            if hit.get() { set.insert((f.name.clone(), i)); }
        }
    }
    if set.len() == before { break; }
}
PARAM_MUT.with(|m| *m.borrow_mut() = set);
}
