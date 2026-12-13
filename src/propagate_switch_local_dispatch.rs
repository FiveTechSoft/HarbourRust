// propagate_switch_local_dispatch,
// extracted from hbc.rs in round 288
// (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-287: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// propagate_switch_local, one level
// shallower here). No exempt lines: no
// blank lines, no column-0 lines, no line
// ending with a backslash (so no backslash
// continuation can be touched), no odd-quote
// lines and no raw or multiline string
// literals. The inverse check in move288.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 287:
// propagate_switch_local and
// rewrite_field_stmts are both 51 lines;
// propagate_switch_local was chosen: it has
// no thread-locals or statics, its nested
// scalar/read_only helpers ride along, and
// its only free names are the Expr/Stmt
// types and visit_stmts_mut. It is a
// one-line signature, a 49-line body and
// the closing brace, with one production
// call site, in real_main_prepare via
// super::; the wrapper keeps the name and
// signature exact, so the caller is
// unchanged. No unit test calls it directly.
// The span is the switch-local string
// propagation: when a function's first
// statement declares an integer LOCAL, a
// later top-level store gives that same
// local a string literal (no macro '&')
// and the next statement switches on it,
// and everything before the store is
// read-only for the slot (scalar prints,
// scalar switches, exit/return-none, or
// independent literal PRIVATE setup) and
// everything after is read-only or a
// further string-literal store to the same
// local, the stores are removed and every
// read of the local is replaced by the
// literal in force at that point. That is
// what lets an integer-typed local switch
// on, and print, string literals.
// Alternatives studied and left:
// rewrite_field_stmts is also 51 but reads
// the FIELD_MAP thread-local and hb_rdd()
// and recurses; mark_dynplus_rec and
// prepare_variadic_headers are 50;
// real_main still needs a non-self-
// referential span; check_stmts still needs
// the enum-observe design; emit_asm_inner
// is the large remaining span.
// DESIGN (whole body as one helper): the
// pattern scan, the prefix/after read-only
// audits and the store removal are one
// pass over the same statement list;
// splitting them would publish the
// in-force literal state for no gain. The
// whole-body input is already exactly the
// caller's: the statement list in, rewritten
// in place, nothing out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing
// the same list. There is no return; the
// single break ends the body's own scan
// loop after the first propagation, and
// the four continues are internal to that
// loop (the two let-else pattern guards
// and the name/'&' and read-only audit guards). The closure
// passed to visit_stmts_mut captures only
// the body locals name and value, as
// before. No thread-locals or statics are
// touched.
// Free names via super::: types Expr and
// Stmt, and fn visit_stmts_mut.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{visit_stmts_mut, Expr, Stmt};

pub(crate) fn propagate_switch_local_dispatch(body: &mut Vec<Stmt>) {
fn scalar(e: &Expr, name: &str) -> bool {
    match e {
        Expr::Int(_) | Expr::Str(_) | Expr::Nil => true,
        Expr::Var(v) => v == name,
        Expr::Bin('+', a, b) => scalar(a, name) && scalar(b, name),
        _ => false,
    }
}
fn read_only(body: &[Stmt], name: &str) -> bool {
    body.iter().all(|s| match s {
        Stmt::Print(_, items, _) => items.iter().all(|e| scalar(e, name)),
        Stmt::Switch(_, e, arms, other) => scalar(e, name)
            && arms.iter().all(|(_, _, b)| read_only(b, name))
            && other.as_ref().map_or(true, |(_, b)| read_only(b, name)),
        Stmt::Exit(_) | Stmt::Ret(_, None) => true,
        _ => false,
    })
}
for i in 0..body.len() {
    let (before, after) = body.split_at_mut(i);
    let [Stmt::Assign(_, name, Expr::Str(text)), Stmt::Switch(_, Expr::Var(sel), ..), ..] = after else { continue };
    let [Stmt::Local(_, first, Expr::Int(_)), prefix @ ..] = before else { continue };
    if name != sel || name != first || text.contains('&') { continue; }
    let (name, mut value) = (name.clone(), text.clone());
    // The prefix is likewise restricted: no reference, mutation or
    // call can observe the slot. Independent literal PRIVATE setup is
    // allowed, but no macro source or binding with the local's name.
    if !prefix.iter().all(|st| match st {
        Stmt::MemvarUse(_, v) => v != &name,
        Stmt::MemvarSet(_, true, v, Expr::Str(s)) => v != &name && !s.contains('&'),
        _ => read_only(std::slice::from_ref(st), &name),
    }) || !after.iter().all(|st| match st {
        Stmt::Assign(_, v, Expr::Str(text)) => v == &name && !text.contains('&'),
        _ => read_only(std::slice::from_ref(st), &name),
    }) { continue; }
    let mut stores = Vec::new();
    for (offset, st) in after.iter_mut().enumerate() {
        if let Stmt::Assign(_, _, Expr::Str(text)) = st {
            value = text.clone();
            stores.push(i + offset);
        } else {
            visit_stmts_mut(std::slice::from_mut(st), &mut |e, _| {
                if matches!(e, Expr::Var(v) if v == &name) { *e = Expr::Str(value.clone()); }
            });
        }
    }
    for j in stores.into_iter().rev() { body.remove(j); }
    break;
}
}
