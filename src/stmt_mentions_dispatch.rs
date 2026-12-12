// stmt_mentions_dispatch, extracted from
// hbc.rs in round 271 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-270: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of stmt_mentions, one level shallower here).
// No exempt lines: no blank lines, no column-0
// lines, no line ending with a backslash (so no
// backslash continuation can be touched), no
// odd-quote lines and no raw or multiline string
// literals. The inverse check in move271.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 270: stmt_mentions is
// 104 lines (body 102) with nine call lines in
// hbc.rs, five crate:: call lines in
// module_static and two call lines in
// real_main_prepare (which imports it via
// super::); the wrapper keeps the name and type
// every call line uses. Indirect recursion: the
// body recurses into nested statement lists
// through stmts_mention, which calls the
// stmt_mentions wrapper, exactly as before.
// The span is the whole mention predicate: does
// a statement mention a name, arm by arm over
// every Stmt variant -- declarations, print and
// return, try/catch/finally, if/while/switch,
// assignment and memvar set, the hash mutators,
// array element writes at four depths, self and
// send sets, call statements, the array
// mutators and sub-array forms, and for /
// for-each / for-each-multi with their loop
// variables, bounds and bodies. Short-circuit
// order inside each arm is part of the predicate
// only through purity: every operand is a pure
// name comparison or a recursive mention test.
// Alternatives studied and left: emit_block (88)
// is a clean whole-body candidate but smaller
// and carries thread-local codegen state;
// real_main (393) still needs a
// non-self-referential span (pos borrows args /
// default_output); check_stmts (935) still needs
// the enum-observe design for its post-match
// observe; emit_asm_inner is the large remaining
// span and would need a separable contiguous
// sub-span study.
// stmt_mentions goes now because it is the
// largest remaining clean whole-body candidate
// and the purest: no thread-locals, no returns,
// no break or continue, no side effects at all.
// DESIGN (whole body as one helper): the match
// is exhaustive over Stmt, so splitting arms
// across files would break exhaustiveness
// checking at one site and scatter the
// per-variant mention rules. Moving the whole
// body keeps every arm in the original order.
// EQUIVALENCE: the match evaluates in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. There is no return, break or
// continue in the span, and no thread-local is
// read or written. Closures capture only the
// name parameter. Free names via super:::
// fns expr_mentions, stmts_mention; type Stmt.
// NAME SHARING: module and fn share the name, so
// the caller qualifies to the module path
// (round-200 precedent).

use super::{expr_mentions, stmts_mention, Stmt};

pub(crate) fn stmt_mentions_dispatch(s: &Stmt, name: &str) -> bool {
match s {
    Stmt::MemvarDecl(_,_,id)|Stmt::MemvarUse(_,id)=>id==name,
    Stmt::Local(_, id, e) | Stmt::Static(_, id, e) => id == name || expr_mentions(e, name),
    Stmt::Print(_, items, _) => items.iter().any(|e| expr_mentions(e, name)),
    Stmt::Ret(_, Some(e)) => expr_mentions(e, name),
    Stmt::Ret(_, None) | Stmt::Exit(_) | Stmt::Loop(_) => false,
    Stmt::Try(_, b, c, f) => {
        stmts_mention(b, name)
            || c.as_ref().map_or(false, |(v, cb)| v.as_deref() == Some(name) || stmts_mention(cb, name))
            || f.as_ref().map_or(false, |fb| stmts_mention(fb, name))
    }
    Stmt::CatchBind(_, v) => v == name,
    Stmt::Break(_, e) => expr_mentions(e, name),
    Stmt::If(_, c, a, b) => {
        expr_mentions(c, name) || stmts_mention(a, name) || stmts_mention(b, name)
    }
    Stmt::While(_, c, b) => expr_mentions(c, name) || stmts_mention(b, name),
    Stmt::Switch(_, sel, arms, otherwise) => {
        expr_mentions(sel, name)
            || arms.iter().any(|(_, _, b)| stmts_mention(b, name))
            || otherwise.as_ref().map_or(false, |(_, b)| stmts_mention(b, name))
    }
    Stmt::Assign(_, id, e) | Stmt::MemvarSet(_, _, id, e) => id == name || expr_mentions(e, name),
    Stmt::HDel(_, id, e) | Stmt::HDelAt(_, id, e) | Stmt::HFill(_, id, e) => {
        id == name || expr_mentions(e, name)
    }
    Stmt::HClear(_, id) => id == name,
    Stmt::HMerge(_, a, b) => a == name || b == name,
    Stmt::HCopy(_, a, b, start, count) => {
        a == name
            || b == name
            || start.as_ref().map_or(false, |e| expr_mentions(e, name))
            || count.as_ref().map_or(false, |e| expr_mentions(e, name))
    }
    Stmt::HSet(_, id, k, v) => {
        id == name || expr_mentions(k, name) || expr_mentions(v, name)
    }
    Stmt::HSetCaseMatch(_, id, f) => id == name || expr_mentions(f, name),
    Stmt::ArrSet(_, id, i, e) => {
        id == name || expr_mentions(i, name) || expr_mentions(e, name)
    }
    Stmt::ArrSet2(_, id, i, j, e) => {
        id == name
            || expr_mentions(i, name)
            || expr_mentions(j, name)
            || expr_mentions(e, name)
    }
    Stmt::ArrSet3(_, id, i, j, k, e) => {
        id == name
            || expr_mentions(i, name)
            || expr_mentions(j, name)
            || expr_mentions(k, name)
            || expr_mentions(e, name)
    }
    Stmt::ArrSet4(_, id, i, j, k, l, e) => {
        id == name
            || expr_mentions(i, name)
            || expr_mentions(j, name)
            || expr_mentions(k, name)
            || expr_mentions(l, name)
            || expr_mentions(e, name)
    }
    Stmt::SelfSet(_, _, e) => expr_mentions(e, name),
    Stmt::SendSet(_, r, _, e) => expr_mentions(r, name) || expr_mentions(e, name),
    Stmt::SendStmt(_, e) | Stmt::CallStmt(_, e) => expr_mentions(e, name),
    Stmt::AAdd(_, id, e) | Stmt::ASize(_, id, e) | Stmt::AIns(_, id, e) | Stmt::ADel(_, id, e) => id == name || expr_mentions(e, name),
    Stmt::AFill(_, id, e, se, ce) => {
        id == name
            || expr_mentions(e, name)
            || se.as_ref().map_or(false, |x| expr_mentions(x, name))
            || ce.as_ref().map_or(false, |x| expr_mentions(x, name))
    }
    Stmt::AAddSub(_, id, i, e) | Stmt::ASizeSub(_, id, i, e) => {
        id == name || expr_mentions(i, name) || expr_mentions(e, name)
    }
    Stmt::AAddSub2(_, id, i, j, e) | Stmt::ASizeSub2(_, id, i, j, e) => {
        id == name
            || expr_mentions(i, name)
            || expr_mentions(j, name)
            || expr_mentions(e, name)
    }
    Stmt::AAddSub3(_, id, i, j, k, e) | Stmt::ASizeSub3(_, id, i, j, k, e) => {
        id == name
            || expr_mentions(i, name)
            || expr_mentions(j, name)
            || expr_mentions(k, name)
            || expr_mentions(e, name)
    }
    Stmt::For(_, lv, a, b, c, body) => {
        lv == name
            || expr_mentions(c,name)
            || expr_mentions(a, name)
            || expr_mentions(b, name)
            || stmts_mention(body, name)
    }
    Stmt::ForEach(_, lv, c, body, _) => {
        lv == name || expr_mentions(c, name) || stmts_mention(body, name)
    }
    Stmt::ForEachMulti(_, vs, cs, body, _) => {
        vs.iter().any(|lv| lv == name) || cs.iter().any(|c| expr_mentions(c, name)) || stmts_mention(body, name)
    }
}
}
