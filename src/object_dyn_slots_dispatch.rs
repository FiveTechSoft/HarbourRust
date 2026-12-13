// object_dyn_slots_dispatch, extracted from
// hbc.rs in round 284 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-283: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of object_dyn_slots, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can
// be touched), no odd-quote lines and no raw
// or multiline string literals. The inverse
// check in move284.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Re-measured after round 283:
// object_dyn_slots is 57 lines (a one-line
// signature, a 55-line body and the closing
// brace) with two production call sites -- the
// OBJ_DYN_SLOTS publish in hbc.rs itself and
// method_results::init via super::* -- plus
// five calls from the object_dyn_slots_tests
// unit tests in hbc.rs; the wrapper keeps the
// name and signature exact, so every caller,
// the tests included, is unchanged and no test
// moves. Three nested helper fns ride along
// (fresh_obj_class, block and walk): they are
// local to the body, so moving the whole body
// keeps them local; walk/block recursion is
// between the nested helpers themselves.
// The span is the DYNSEND2 widening analysis:
// a bare local assigned fresh objects of two
// unrelated classes (direct X():New shapes
// only, Seq tails included) keeps the Dyn
// tagged slot instead of narrowing to the
// first class. Scope-aware: each Stmt::Local
// opens a binding, an assignment charges its
// class to the innermost binding of that name,
// and bindings are keyed by (name, declaration
// line); a same-name same-line collision falls
// back to never widened. Every body-owning
// Stmt variant is walked (If, While, For,
// ForEach, ForEachMulti, Switch, Try).
// Alternatives studied and left: real_main
// still needs a non-self-referential span;
// check_stmts still needs the enum-observe
// design; emit_asm_inner is the large
// remaining span; discover_root_params is a
// similar-sized whole body for a later round.
// DESIGN (whole body as one helper): the
// nested fresh_obj_class/block/walk helpers
// and the final filter are one analysis;
// splitting walk from the filter would scatter
// the widening rule across files. The whole
// body input is already exactly the caller's:
// stmts in, the widened (name, line) set out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same slice. There is no return or continue
// in the span, and its one break exits the
// body's own innermost-scope search loop, so
// it is internal to the moved body; the set
// result is the
// helper's, as before. The one closure (the
// declaration counter passed to
// visit_stmts_ref) captures only the body's
// own decls map. No thread-locals or statics
// are touched directly: class_find and
// class_is_a read the class table exactly as
// before, in the same order.
// Free names via super::: types Expr and Stmt,
// helpers class_find, class_is_a and
// visit_stmts_ref.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{class_find, class_is_a, visit_stmts_ref, Expr, Stmt};

pub(crate) fn object_dyn_slots_dispatch(stmts: &[Stmt]) -> std::collections::HashSet<(String, usize)> {
fn fresh_obj_class(e: &Expr) -> Option<u32> {
    match e {
        Expr::Seq(es) => es.last().and_then(fresh_obj_class),
        Expr::Send(recv, name, _) if name.eq_ignore_ascii_case("new") => match &**recv {
            Expr::Call(cls, _) | Expr::Var(cls) => class_find(cls),
            _ => None,
        },
        _ => None,
    }
}
fn block(stmts: &[Stmt], scopes: &mut Vec<Vec<(String, usize)>>, seen: &mut std::collections::HashMap<(String, usize), Vec<u32>>, body: &[Stmt]) {
    let _ = stmts; scopes.push(Vec::new()); walk(body, scopes, seen); scopes.pop();
}
// DYNSEND2c: bindings are keyed by (name, declaration line). If two
// declarations of one name ever carry the same line (no known producer:
// the preprocessor gives each expanded statement its own line; not
// proven impossible), the key is ambiguous, so both fall back to the
// published static behaviour (never widened) instead of being merged.
fn walk(stmts: &[Stmt], scopes: &mut Vec<Vec<(String, usize)>>, seen: &mut std::collections::HashMap<(String, usize), Vec<u32>>) {
    for s in stmts {
        match s {
            Stmt::Local(n, id, e) => {
                if let Some(ci) = fresh_obj_class(e) { seen.entry((id.clone(), *n)).or_default().push(ci); }
                scopes.last_mut().expect("function scope").push((id.clone(), *n));
            }
            Stmt::Assign(_, id, e) => {
                if let Some(ci) = fresh_obj_class(e) {
                    for sc in scopes.iter().rev() {
                        if let Some((_, dl)) = sc.iter().rev().find(|(nm, _)| nm == id) {
                            seen.entry((id.clone(), *dl)).or_default().push(ci);
                            break;
                        }
                    }
                }
            }
            Stmt::If(_, _, t, el) => { block(stmts, scopes, seen, t); block(stmts, scopes, seen, el); }
            Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => block(stmts, scopes, seen, b),
            Stmt::Switch(_, _, arms, otherwise) => {
                for (_, _, b) in arms { block(stmts, scopes, seen, b); }
                if let Some((_, ob)) = otherwise { block(stmts, scopes, seen, ob); }
            }
            Stmt::Try(_, b, c, f) => {
                block(stmts, scopes, seen, b);
                if let Some((_, cb)) = c { block(stmts, scopes, seen, cb); }
                if let Some(fb) = f { block(stmts, scopes, seen, fb); }
            }
            _ => {}
        }
    }
}
let mut seen = std::collections::HashMap::new();
walk(stmts, &mut vec![Vec::new()], &mut seen);
let mut decls: std::collections::HashMap<(String, usize), usize> = std::collections::HashMap::new();
visit_stmts_ref(stmts, &mut |st| if let Stmt::Local(n, id, _) = st { *decls.entry((id.clone(), *n)).or_default() += 1; }, &mut |_| {});
seen.into_iter().filter(|(k, _)| decls.get(k).copied().unwrap_or(0) <= 1).filter(|(_, v)| v.iter().any(|&a| v.iter().any(|&b| a != b && !class_is_a(a, b) && !class_is_a(b, a)))).map(|(k, _)| k).collect()
}
