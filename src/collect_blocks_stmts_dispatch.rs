// collect_blocks_stmts_dispatch, extracted
// from hbc.rs in round 295 (2026-12-13).
// Split of src/hbc.rs, same method as
// rounds 14-294: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// collect_blocks_stmts, one level
// shallower here). No blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation
// can be touched), no odd-quote lines and
// no raw or multiline string literals.
// The inverse check in move295.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (197e71f plus the uncommitted rounds
// 292-294; rounds 278-291 already in
// remote as 4fd2940): collect_blocks_stmts
// is 44 lines (one-line signature,
// 42-line body, closing brace), the
// round-294 candidate; real_main 407,
// check_stmts 970 and emit_asm_inner
// 3,379 remain pending, and set_numeric,
// lower_dyn_send, emit_class_runtime and
// bare_local_stores_only, each 43, are the
// next whole-body candidates seen.
// One production call site, in
// cg_func_dispatch (collecting the block
// literals of a function before emitting
// them after it), which keeps calling the
// hbc.rs wrapper with name and signature
// exact, so the caller is unchanged. No
// unit test calls it directly. The body
// recurses 11 times through the hbc.rs
// wrapper, imported via super:: (the
// round-262/293 precedent), so every
// recursive step takes the same path as
// before.
// The span is the statement walk that
// collects every codeblock literal in a
// function in deterministic order: Try
// body/catch/finally recurse in that
// order; expression-bearing statements
// (Local/Static/Assign/MemvarSet, hash
// and array stores at one to four index
// levels, Print, Ret, send/call
// statements, AAdd/ASize/AIns/ADel/AFill
// and their sub forms, Break) hand each
// expression to collect_blocks_expr in
// source order; If/While/For/ForEach/
// ForEachMulti/Switch walk condition or
// selector expressions first, then their
// nested statement lists in order;
// MemvarDecl/MemvarUse/CatchBind/HClear/
// HMerge/Ret-none/Exit/Loop collect
// nothing. The collected (id, params,
// body) triples land in out in walk
// order, which fixes the emission order
// of the hbc_blk functions after the
// owner.
// DESIGN (whole body as one helper): the
// match is one exhaustive statement-kind
// table; splitting by statement family
// would scatter the collection order
// across files. The whole-body inputs
// are already exactly the caller's: the
// statement slice and the out vector.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same references.
// There is no return, break or continue
// and no closure. No thread-local or
// static is touched; the only effects are
// pushes into out (inside
// collect_blocks_expr) in the same order
// and number as before.
// Free names via super::: types Expr and
// Stmt, fns collect_blocks_expr and
// collect_blocks_stmts (the wrapper, for
// the recursion).
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{collect_blocks_expr, collect_blocks_stmts, Expr, Stmt};

pub(crate) fn collect_blocks_stmts_dispatch(stmts: &[Stmt], out: &mut Vec<(usize, Vec<String>, Vec<Expr>)>) {
for s in stmts {
    match s {
        Stmt::MemvarDecl(..)|Stmt::MemvarUse(..)=>{},
        Stmt::Try(_, b, c, f) => {
            collect_blocks_stmts(b, out);
            if let Some((_, cb)) = c { collect_blocks_stmts(cb, out); }
            if let Some(fb) = f { collect_blocks_stmts(fb, out); }
        }
        Stmt::CatchBind(..) => {}
        Stmt::Break(_, e) => collect_blocks_expr(e, out),
        Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e) => collect_blocks_expr(e, out),
        Stmt::HDel(_, _, e) => { collect_blocks_expr(e, out); }
        Stmt::HDelAt(_, _, e) => { collect_blocks_expr(e, out); }
        Stmt::HClear(_, _) => {}
        Stmt::HFill(_, _, e) => { collect_blocks_expr(e, out); }
        Stmt::HSet(_, _, ke, ve) => { collect_blocks_expr(ke, out); collect_blocks_expr(ve, out); }
        Stmt::HSetCaseMatch(_, _, e) => { collect_blocks_expr(e, out); }
        Stmt::HMerge(_, _, _) => {}
        Stmt::HCopy(_, _, _, se, ce) => { if let Some(e) = se { collect_blocks_expr(e, out); } if let Some(e) = ce { collect_blocks_expr(e, out); } }
        Stmt::ArrSet(_, _, ie, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(e, out); }
        Stmt::Print(_, es, _) => { for e in es { collect_blocks_expr(e, out); } }
        Stmt::Ret(_, Some(e)) => collect_blocks_expr(e, out),
        Stmt::SelfSet(_, _, e) | Stmt::SendStmt(_, e) | Stmt::CallStmt(_, e) => collect_blocks_expr(e, out),
        Stmt::SendSet(_, o, _, e) => { collect_blocks_expr(o, out); collect_blocks_expr(e, out); }
        Stmt::Ret(_, None) | Stmt::Exit(_) | Stmt::Loop(_) => {}
        Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) => collect_blocks_expr(e, out),
        Stmt::AIns(_, _, e) | Stmt::ADel(_, _, e) => collect_blocks_expr(e, out),
        Stmt::AFill(_, _, e, se, ce) => { collect_blocks_expr(e, out); if let Some(x) = se { collect_blocks_expr(x, out); } if let Some(x) = ce { collect_blocks_expr(x, out); } }
        Stmt::ArrSet2(_, _, ie, ie2, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(e, out); }
        Stmt::ArrSet3(_, _, ie, ie2, ie3, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(ie3, out); collect_blocks_expr(e, out); }
        Stmt::ArrSet4(_, _, ie, ie2, ie3, ie4, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(ie3, out); collect_blocks_expr(ie4, out); collect_blocks_expr(e, out); }
        Stmt::AAddSub(_, _, ie, e) | Stmt::ASizeSub(_, _, ie, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(e, out); }
        Stmt::AAddSub2(_, _, ie, ie2, e) | Stmt::ASizeSub2(_, _, ie, ie2, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(e, out); }
        Stmt::AAddSub3(_, _, ie, ie2, ie3, e) | Stmt::ASizeSub3(_, _, ie, ie2, ie3, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(ie3, out); collect_blocks_expr(e, out); }
        Stmt::If(_, c, a, b) => { collect_blocks_expr(c, out); collect_blocks_stmts(a, out); collect_blocks_stmts(b, out); }
        Stmt::While(_, c, body) => { collect_blocks_expr(c, out); collect_blocks_stmts(body, out); }
        Stmt::For(_, _, a, b, c, body) => { collect_blocks_expr(a, out); collect_blocks_expr(b, out); collect_blocks_expr(c,out); collect_blocks_stmts(body, out); }
        Stmt::ForEach(_, _, c, body, _) => { collect_blocks_expr(c, out); collect_blocks_stmts(body, out); }
        Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { collect_blocks_expr(c, out); } collect_blocks_stmts(body, out); }
        Stmt::Switch(_, sel, arms, otherwise) => { collect_blocks_expr(sel, out); for (_, _, b) in arms { collect_blocks_stmts(b, out); } if let Some((_, ob)) = otherwise { collect_blocks_stmts(ob, out); } }
    }
}
}
