// borrow_readonly_args_dispatch, extracted
// from hbc.rs in round 286 (2026-12-12). Split
// of src/hbc.rs, same method as rounds
// 14-285: the code moved verbatim, modulo a
// uniform four-space dedent (the span was the
// whole body of borrow_readonly_args, one
// level shallower here). No exempt lines: no
// blank lines, no column-0 lines, no line
// ending with a backslash (so no backslash
// continuation can be touched), no odd-quote
// lines and no raw or multiline string
// literals. The inverse check in move286.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 285:
// borrow_readonly_args is 54 lines (a one-line
// signature, a 52-line body and the closing
// brace) with one production call site, in
// real_main_prepare via super::, gated on the
// BORROW-1 retry mark; the wrapper keeps the
// name and signature exact, so the caller is
// unchanged. No unit test calls it directly.
// The span is the BORROW-1 second-attempt
// rewrite: a bare local argument becomes
// @var when the callee parameter is provably
// read-only (never written, by-ref'd,
// incremented, captured or sent), the caller
// variable is a declared non-static non-for
// local not mentioned by any codeblock or by
// a sibling argument. Duplicate or INIT
// callees are excluded wholesale.
// No thread-locals or statics are touched:
// the read-only map, the duplicate set and
// the per-caller declaration sets are all
// body locals, so nothing shared moves.
// Alternatives studied and left:
// narrow_bare_date_locals is the same size
// but carries an early return, two
// thread-local profile gates and nested
// helpers, so this cleaner body goes first;
// real_main still needs a non-self-
// referential span; check_stmts still needs
// the enum-observe design; emit_asm_inner
// is the large remaining span.
// DESIGN (whole body as one helper): the
// read-only analysis and the argument
// rewrite are one pass pair over the same
// function list; splitting them would
// publish the intermediate map for no gain.
// The whole-body input is already exactly
// the caller's: the function list in,
// rewritten in place, nothing out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing
// the same list. There is no return or
// break in the span, and its one continue
// skips INIT callers inside the body's own
// rewrite loop, so it is internal to the
// moved body. The closures capture only
// the body's own locals and parameters
// (the write-target and mention scans, the
// declaration collectors and the mutating
// call visitor over ro/decl/stat/forv/
// blocks), as before.
// Free names via super::: types Expr, Func
// and Stmt, fns expr_mentions,
// stmt_write_targets, visit_stmts_mut and
// visit_stmts_ref.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{expr_mentions, stmt_write_targets, visit_stmts_mut, visit_stmts_ref, Expr, Func, Stmt};

pub(crate) fn borrow_readonly_args_dispatch(funcs: &mut Vec<Func>) {
let mut ro: std::collections::HashMap<String, Vec<bool>> = std::collections::HashMap::new();
let mut dup: std::collections::HashSet<String> = std::collections::HashSet::new();
for f in funcs.iter() {
    let key = f.name.to_ascii_lowercase();
    if f.init || ro.contains_key(&key) { dup.insert(key.clone()); }
    let mut flags = Vec::new();
    for p in &f.params {
        let bad = std::cell::Cell::new(false);
        visit_stmts_ref(&f.stmts, &mut |st| { if stmt_write_targets(st).iter().any(|n| n.eq_ignore_ascii_case(p)) { bad.set(true); } }, &mut |e| {
            match e {
                Expr::ByRef(n) | Expr::RefEval(n) | Expr::Inc(n, _, _) if n.eq_ignore_ascii_case(p) => bad.set(true),
                Expr::BlockLit(..) | Expr::Send(..) | Expr::FuncRef(_) => { if expr_mentions(e, p) { bad.set(true); } }
                _ => {}
            }
        });
        flags.push(!bad.get());
    }
    ro.insert(key, flags);
}
for d in &dup { ro.remove(d); }
for f in funcs.iter_mut() {
    if f.init { continue; }
    let mut decl: std::collections::HashSet<String> = f.params.iter().map(|p| p.to_ascii_lowercase()).collect();
    let mut stat: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut blocks: Vec<Expr> = Vec::new();
    let mut forv: std::collections::HashSet<String> = std::collections::HashSet::new();
    visit_stmts_ref(&f.stmts, &mut |st| {
        match st {
            Stmt::For(_, n, ..) => { forv.insert(n.to_ascii_lowercase()); }
            Stmt::Local(_, n, _) => { decl.insert(n.to_ascii_lowercase()); }
            Stmt::Static(_, n, _) | Stmt::MemvarSet(_, _, n, _) | Stmt::MemvarDecl(_, _, n) | Stmt::MemvarUse(_, n) => { stat.insert(n.to_ascii_lowercase()); }
            _ => {}
        }
    }, &mut |e| { if let Expr::BlockLit(..) = e { blocks.push(e.clone()); } });
    visit_stmts_mut(&mut f.stmts, &mut |e, _| {
        if let Expr::Call(id, args) = e {
            if let Some(flags) = ro.get(&id.to_ascii_lowercase()) {
                let snapshot = args.clone();
                for (i, a) in args.iter_mut().enumerate() {
                    if let Expr::Var(v) = a {
                        let lv = v.to_ascii_lowercase();
                        if i < flags.len() && flags[i] && decl.contains(&lv) && !stat.contains(&lv) && !forv.contains(&lv)
                            && !blocks.iter().any(|b| expr_mentions(b, v))
                            && snapshot.iter().enumerate().all(|(j, o)| j == i || matches!(o, Expr::Str(_) | Expr::Int(_)) || !expr_mentions(o, v)) {
                            *a = Expr::ByRef(v.clone());
                        }
                    }
                }
            }
        }
    });
}
}
