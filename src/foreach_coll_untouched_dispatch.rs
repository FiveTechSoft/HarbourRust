// foreach_coll_untouched_dispatch, extracted from
// hbc.rs in round 282 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-281: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of foreach_coll_untouched, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can
// be touched), no odd-quote lines and no raw
// or multiline string literals. The inverse
// check in move282.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Re-measured after round 281:
// foreach_coll_untouched is 55 lines (a one-line
// signature, a 53-line body and the closing
// brace) with two call sites -- the single
// FOR EACH arm in hbc.rs itself and the
// multi-collection arm in
// check_stmt_foreach_multi_loop -- plus seven
// recursive call lines in the body; the wrapper
// keeps the name and signature exact, so both
// callers and the recursion are unchanged.
// The span is the single "collection untouched"
// predicate for FOR EACH admission: the loop
// borrows the collection's (pointer, count)
// pair, so any body statement that reassigns
// it, sets its elements, compounds through an
// index, grows it through the mutating array
// or hash builtins (statement or expression
// form), hands an element to a user function,
// passes it by reference, or captures it in a
// block literal makes the predicate false, at
// any nesting depth (if / while / for / nested
// for each / switch recurse). Reads, len and
// ValType on an element, and mutations of
// OTHER collections pass. The rejection text
// stays with the callers; this span only
// classifies.
// Alternatives studied and left: real_main
// still needs a non-self-referential span;
// check_stmts still needs the enum-observe
// design; emit_asm_inner is the large
// remaining span; object_dyn_slots and
// discover_root_params are similar-sized whole
// bodies for later rounds.
// DESIGN (whole body as one helper): the
// predicate is one statement match plus its
// nested expr_ok helper, sharing only the two
// parameters; splitting any arm out would
// thread the collection name through a new
// signature for no gain. The whole-body inputs
// are already exactly the callers': the body
// statements and the collection name in, the
// untouched verdict out.
// EQUIVALENCE: every arm runs in the original
// order exactly once; nothing is evaluated in
// the caller beyond passing the same slice and
// name. The two early returns sit inside the
// nested expr_ok fn and return from it exactly
// as before; there is no break or continue and
// no return from the outer predicate. The
// recursive calls resolve to the wrapper in
// hbc.rs via super::, which forwards with the
// same arguments, so recursion depth and
// evaluation order are unchanged. The closures
// in the body capture only the parameters. No
// thread-locals or statics are touched: the
// predicate is pure.
// Free names via super::: types Expr and Stmt,
// helpers expr_mentions and is_builtin, and
// the wrapper foreach_coll_untouched.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{expr_mentions, foreach_coll_untouched, is_builtin, Expr, Stmt};

pub(crate) fn foreach_coll_untouched_dispatch(stmts: &[Stmt], name: &str) -> bool {
fn expr_ok(e: &Expr, name: &str) -> bool {
    match e {
        Expr::Seq(es) => es.iter().all(|e| expr_ok(e, name)),
        Expr::Set(v, r) => *v != name && expr_ok(r, name),
        Expr::Call(id, args) => {
            if (["aadd","asize","hb_hsetdef","hb_hset","hb_hdel","hb_hclear","hb_hfill","hb_hmerge","hb_hcopy","hb_hsetcasematch","hb_hdelat"].iter().any(|b|is_builtin(id,b)))
                && matches!(args.first(), Some(Expr::Var(v)) if v == name)
            {
                return false;
            }
            // Passing a[i] of the loop's root to a user function hands
            // the callee a borrow it may grow through: the current
            // element's Dyn view could dangle. Rejected like the
            // direct mutations above (safe named rejection).
            if !is_builtin(id, "len") && !is_builtin(id, "valtype")
                && args.iter().any(|a| matches!(a, Expr::Index(r, _) | Expr::Index2(r, _, _) | Expr::Index3(r, _, _, _) | Expr::Index4(r, ..) if r == name))
            {
                return false;
            }
            args.iter().all(|a| expr_ok(a, name))
        }
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a,b) | Expr::LOr(a,b) => expr_ok(a, name) && expr_ok(b, name),
        Expr::LNot(e)=>expr_ok(e,name),
        Expr::ByRef(v)=>v!=name,
        Expr::BlockLit(..) if expr_mentions(e,name)=>false,
        Expr::Send(r,_,args)=>expr_ok(r,name)&&args.iter().all(|a|expr_ok(a,name)),
        Expr::IdxCompound(id, ie, _, re) => id != name && expr_ok(ie, name) && expr_ok(re, name),
        _ => true,
    }
}
stmts.iter().all(|s| match s {
    Stmt::Assign(_, id, e) => id != name && expr_ok(e, name),
    Stmt::ArrSet(_, id, ie, e) | Stmt::ArrSet2(_, id, ie, e, _) | Stmt::ArrSet3(_, id, ie, e, _, _) | Stmt::ArrSet4(_, id, ie, e, ..) => id != name && expr_ok(ie, name) && expr_ok(e, name),
    Stmt::AAdd(_, id, _) | Stmt::ASize(_, id, _) | Stmt::AAddSub(_, id, _, _) | Stmt::ASizeSub(_, id, _, _) | Stmt::AAddSub2(_, id, _, _, _) | Stmt::ASizeSub2(_, id, _, _, _) | Stmt::AAddSub3(_, id, ..) | Stmt::ASizeSub3(_, id, ..) => id != name,
    Stmt::AIns(_, id, _) | Stmt::ADel(_, id, _) | Stmt::AFill(_, id, ..) => id != name,
    Stmt::HClear(_,id)|Stmt::HDel(_,id,_)|Stmt::HDelAt(_,id,_)|Stmt::HFill(_,id,_)|Stmt::HSet(_,id,_,_)|Stmt::HSetCaseMatch(_,id,_)=>id!=name,
    Stmt::HMerge(_,a,b)|Stmt::HCopy(_,a,b,_,_)=>a!=name&&b!=name,
    Stmt::SendStmt(_, e) => expr_ok(e, name),
    Stmt::If(_, c, a, b) => expr_ok(c, name) && foreach_coll_untouched(a, name) && foreach_coll_untouched(b, name),
    Stmt::While(_, c, b) => expr_ok(c, name) && foreach_coll_untouched(b, name),
    Stmt::For(_, _, a, b, c, body) => expr_ok(a, name) && expr_ok(b, name) && expr_ok(c,name) && foreach_coll_untouched(body, name),
    Stmt::ForEach(_, _, c, body, _) => expr_ok(c, name) && foreach_coll_untouched(body, name),
    Stmt::ForEachMulti(_, _, cs, body, _) => cs.iter().all(|c| expr_ok(c, name)) && foreach_coll_untouched(body, name),
    Stmt::Print(_, items, _) => items.iter().all(|i| expr_ok(i, name)),
    Stmt::Ret(_, Some(e)) => expr_ok(e, name),
    Stmt::CallStmt(_, e) => expr_ok(e, name),
    Stmt::Switch(_, sel, arms, otherwise) => {
        expr_ok(sel, name)
            && arms.iter().all(|(_, _, b)| foreach_coll_untouched(b, name))
            && otherwise.as_ref().map_or(true, |(_, b)| foreach_coll_untouched(b, name))
    }
    _ => true,
})
}
