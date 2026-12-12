// borrow_stmts_ok_dispatch, extracted from
// hbc.rs in round 277 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-276: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of borrow_stmts_ok, one level shallower here).
// No exempt lines: no blank lines, no column-0
// lines, no line ending with a backslash (so no
// backslash continuation can be touched), no
// odd-quote lines and no raw or multiline string
// literals. The inverse check in move277.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 276: borrow_stmts_ok
// is 77 lines (body 75 under a one-line
// signature) with six recursive call lines in
// its If/While/For/ForEach/ForEachMulti arms
// and one external call line (the
// borrowed-parameter escape post-pass); the
// wrapper keeps the name and type all seven
// call lines use, and the recursion resolves
// through the wrapper via super::, one extra
// delegating frame per nesting level, same
// arguments, same result.
// The span is the borrowed-parameter escape
// scan for one function body: it walks the
// statements and returns the line of the first
// use that would let the borrow escape or
// reseat it (0 mapped to 1 by the early
// return), or None when every use is in place.
// Local/Static/Assign/MemvarSet may not bind
// the parameter nor store a borrow-tainted
// expression; Print may show the parameter
// itself but nothing tainted; Ret may not
// return taint; ArrSet/ArrSet2/3/4 write
// through the borrow when index and value are
// clean; SelfSet/SendStmt/CallStmt and the
// AAdd/ASize/AIns/ADel/AFill/AAddSub/ASizeSub
// families check their value expressions;
// If/While/For/ForEach/ForEachMulti check
// their conditions, loop variables and
// collections, then recurse into the bodies
// in order. Expression taint is borrow_expr_ok,
// unchanged in hbc.rs.
// Alternatives studied and left: real_main
// (393) still needs a non-self-referential span
// (pos borrows args / default_output);
// check_stmts (935) still needs the
// enum-observe design for its post-match
// observe; emit_asm_inner (3,357) is the large
// remaining span and would need a separable
// contiguous sub-span study.
// DESIGN (whole body as one helper): the scan
// is one match over statement kinds sharing
// pname and the first-bad-line result;
// splitting any arm out would thread those
// through a new signature for no gain. The
// whole body inputs are already exactly the
// caller's: stmts and pname in, the optional
// bad line out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. The one early return leaves
// the helper with the same value it left the
// original fn; there is no break or continue.
// No side effects and no thread-locals: the
// span only reads the statement tree and calls
// borrow_expr_ok and the wrapper, in the same
// short-circuit order as before.
// Free names via super::: types Expr, Stmt;
// fns borrow_expr_ok, borrow_stmts_ok (the
// wrapper, for the recursion).
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{borrow_expr_ok, borrow_stmts_ok, Expr, Stmt};

pub(crate) fn borrow_stmts_ok_dispatch(stmts: &[Stmt], pname: &str) -> Option<usize> {
for s in stmts {
    let bad = match s {
        Stmt::Local(n, id, e) | Stmt::Static(n, id, e) => {
            if id == pname || !borrow_expr_ok(e, pname) { Some(*n) } else { None }
        }
        Stmt::Print(n, items, _) => {
            let ok = items.iter().all(|i| matches!(i, Expr::Var(v) if v == pname) || borrow_expr_ok(i, pname));
            if ok { None } else { Some(*n) }
        }
        Stmt::Ret(n, Some(e)) => if borrow_expr_ok(e, pname) { None } else { Some(*n) },
        Stmt::Assign(n, id, e) | Stmt::MemvarSet(n, _, id, e) => {
            if id == pname || !borrow_expr_ok(e, pname) { Some(*n) } else { None }
        }
        Stmt::ArrSet(n, id, ie, e) => {
            // p[i] := v writes THROUGH the borrow: allowed.
            if !borrow_expr_ok(ie, pname) || !borrow_expr_ok(e, pname) || (id == pname && false) { Some(*n) } else { None }
        }
        Stmt::ArrSet2(n, id, a, b, e) | Stmt::ArrSet3(n, id, a, b, e, ..) => {
            let _ = id;
            if !borrow_expr_ok(a, pname) || !borrow_expr_ok(b, pname) || !borrow_expr_ok(e, pname) { Some(*n) } else { None }
        }
        Stmt::ArrSet4(n, id, a, b, c, d, e) => {
            let _ = id;
            if !borrow_expr_ok(a, pname) || !borrow_expr_ok(b, pname) || !borrow_expr_ok(c, pname) || !borrow_expr_ok(d, pname) || !borrow_expr_ok(e, pname) { Some(*n) } else { None }
        }
        Stmt::SelfSet(_, _, e) | Stmt::SendStmt(_, e) | Stmt::CallStmt(_, e) => if borrow_expr_ok(e, pname) { None } else { Some(0) },
        Stmt::SendSet(n, r, _, e) => {
            if !borrow_expr_ok(r, pname) || !borrow_expr_ok(e, pname) { Some(*n) } else { None }
        }
        Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) | Stmt::AAddSub(_, _, _, e) | Stmt::ASizeSub(_, _, _, e) => {
            if borrow_expr_ok(e, pname) { None } else { Some(0) }
        }
        Stmt::AIns(_, _, e) | Stmt::ADel(_, _, e) => {
            if borrow_expr_ok(e, pname) { None } else { Some(0) }
        }
        Stmt::AFill(n, _, e, se, ce) => {
            let ok = borrow_expr_ok(e, pname)
                && se.as_ref().map_or(true, |x| borrow_expr_ok(x, pname))
                && ce.as_ref().map_or(true, |x| borrow_expr_ok(x, pname));
            if ok { None } else { Some(*n) }
        }
        Stmt::AAddSub3(n, _, a, b, c, e) | Stmt::ASizeSub3(n, _, a, b, c, e) => {
            if !borrow_expr_ok(a, pname) || !borrow_expr_ok(b, pname) || !borrow_expr_ok(c, pname) || !borrow_expr_ok(e, pname) { Some(*n) } else { None }
        }
        Stmt::AAddSub2(_, _, a, b, e) | Stmt::ASizeSub2(_, _, a, b, e) => {
            if borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname) && borrow_expr_ok(e, pname) { None } else { Some(0) }
        }
        Stmt::If(n, c, a, b) => {
            if !borrow_expr_ok(c, pname) { Some(*n) }
            else if let Some(m) = borrow_stmts_ok(a, pname) { Some(m) }
            else { borrow_stmts_ok(b, pname) }
        }
        Stmt::While(n, c, b) => {
            if !borrow_expr_ok(c, pname) { Some(*n) } else { borrow_stmts_ok(b, pname) }
        }
        Stmt::For(n, lv, a, b, c, body) => {
            if lv == pname || !borrow_expr_ok(a, pname) || !borrow_expr_ok(b, pname) || !borrow_expr_ok(c,pname) { Some(*n) }
            else { borrow_stmts_ok(body, pname) }
        }
        Stmt::ForEach(n, lv, coll, body, _) => {
            // FOR EACH over (or into) a borrowed parameter: deferred.
            if lv == pname || !borrow_expr_ok(coll, pname) { Some(*n) }
            else { borrow_stmts_ok(body, pname) }
        }
        Stmt::ForEachMulti(n, vs, colls, body, _) => {
            if vs.iter().any(|lv| lv == pname) || colls.iter().any(|c| !borrow_expr_ok(c, pname)) { Some(*n) }
            else { borrow_stmts_ok(body, pname) }
        }
        _ => None,
    };
    if let Some(m) = bad {
        return Some(if m == 0 { 1 } else { m });
    }
}
None
}
