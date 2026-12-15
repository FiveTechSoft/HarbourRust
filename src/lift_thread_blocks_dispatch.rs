// lift_thread_blocks_dispatch,
// extracted from hbc.rs in round
// 319 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-318: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// lift_thread_blocks, one level
// shallower here). The inverse
// check in move319.py re-indents
// and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree with
// rounds 317-318 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its
// column-0 close),
// lift_thread_blocks at 31
// lines is the largest
// remaining whole body, then
// fold_int and
// discard_unobserved_forward_blocks
// at 30.
// What it does: it rewrites
// hb_threadStart targets before
// checking. A name string that
// names a function of this
// program (case-insensitively)
// becomes a function reference
// to it. A codeblock literal
// that captures nothing but its
// own parameters, is non-empty,
// names only expressions the
// name collector understands,
// and has only calls before its
// last expression is lifted
// into a new function
// hbthreadblock__N whose body
// is those calls as statements
// plus a return of the last
// expression, and the start
// target becomes a reference to
// it. Anything else is left
// untouched for the checker to
// reject by name (captures,
// nested blocks, non-call
// prefixes, variables, unknown
// shapes). Lifted functions are
// appended after every existing
// function has been visited, in
// visit order, and their names
// count from the original
// function count plus the
// number already lifted.
// AUDIT: the five returns in
// the body all return from the
// inner visit closure, never
// from the function itself; no
// break or continue; the
// function returns unit, so the
// wrapper tail call is exact.
// The closure moves with the
// body and captures names by
// reference and lifted by
// mutable reference exactly as
// before. No nested fn items.
// No direct thread-local or
// static access: shared state
// is touched only inside the
// callees expr_names and
// visit_stmts_mut, called the
// same number of times in the
// same order, and their
// declarations stay where they
// were. Free names, all via
// super:: -- types Expr, Func
// and Stmt; fns expr_names and
// visit_stmts_mut. The single
// call site, in
// real_main_prepare via
// super::, keeps calling the
// hbc.rs wrapper with name and
// signature exact.
// DESIGN (whole body as one
// helper): the name arm, the
// block arm and the append are
// one rewrite pass over one
// function list; splitting an
// arm out would publish the
// lifted-name numbering for no
// gain. The whole-body input is
// already exactly the caller's:
// the function list in,
// rewritten in place.
// EQUIVALENCE: the same
// rewrites in the same order,
// the same lifted functions
// with the same names appended
// at the same point, and the
// same shared-state touches, as
// before.

use super::{expr_names, visit_stmts_mut, Expr, Func, Stmt};

pub(crate) fn lift_thread_blocks_dispatch(funcs: &mut Vec<Func>) {
let names: Vec<String> = funcs.iter().map(|f| f.name.clone()).collect();
let mut lifted: Vec<Func> = Vec::new();
for f in funcs.iter_mut() {
    let mut visit = |e: &mut Expr, ln: usize| {
        let Expr::Call(id, args) = e else { return };
        if !id.eq_ignore_ascii_case("hb_threadstart") || args.is_empty() { return; }
        match &args[0] {
            Expr::Str(n) => {
                let n = n.to_ascii_lowercase();
                if names.contains(&n) { args[0] = Expr::FuncRef(n); }
            }
            Expr::BlockLit(_, params, body) => {
                let line = &ln;
                let mut used = Vec::new();
                if body.is_empty() || !body.iter().all(|x| expr_names(x, &mut used)) { return; }
                if used.iter().any(|u| !params.iter().any(|p| p.eq_ignore_ascii_case(u))) { return; }
                if !body[..body.len() - 1].iter().all(|x| matches!(x, Expr::Call(..))) { return; }
                let name = format!("hbthreadblock__{}", names.len() + lifted.len());
                let mut stmts: Vec<Stmt> = body[..body.len() - 1].iter().map(|x| Stmt::CallStmt(*line, x.clone())).collect();
                stmts.push(Stmt::Ret(*line, Some(body[body.len() - 1].clone())));
                lifted.push(Func { init: false, name: name.clone(), params: params.clone(), ret: None, stmts, dyn_names: std::collections::HashSet::new() });
                args[0] = Expr::FuncRef(name);
            }
            _ => {}
        }
    };
    visit_stmts_mut(&mut f.stmts, &mut visit);
}
funcs.extend(lifted);
}
