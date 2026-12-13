// round_lowering_gap_dispatch, extracted from
// hbc.rs in round 280 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-279: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of round_lowering_gap, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can
// be touched), no odd-quote lines and no raw
// or multiline string literals. The inverse
// check in move280.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Re-measured after round 279:
// round_lowering_gap is 58 lines (a one-line
// signature, a 56-line body and the closing
// brace) with two external call lines, in
// type_expr_call_replicateround (the checker
// rejects) and cg_mod_chr_round_builtins (the
// codegen arm asserts the same predicate), plus
// one in hbc.rs itself from val_lowering_gap;
// the wrapper keeps the name, signature and
// the &dyn Fn parameter exact, so all three
// callers and the recursion are unchanged.
// The span is the single "has expression-
// position lowering" classifier for Round
// argument admission: literals and plain
// variable reads pass, a whole static array
// (read, inline assign or ++/-- step), a
// non-empty array or hash literal, a ::name
// field read and a by-reference form outside a
// call argument list have no lowering and are
// reported by description; every composite
// form recurses at every depth, with call_arg
// marking positions inside another call's or
// send's argument list, where @x / @f() do
// have lowering. The admission rule and its
// error text stay with the callers; this span
// only classifies.
// Alternatives studied and left: the arena
// loop_members accumulation fix (round-279
// finding) is a behaviour change for a
// dedicated fix round, not a verbatim split;
// real_main still needs a non-self-referential
// span; check_stmts still needs the
// enum-observe design; emit_asm_inner is the
// large remaining span.
// DESIGN (whole body as one helper): the
// classifier is one match whose arms share
// only the three parameters; splitting any
// arm out would thread the predicate closure
// and the call_arg flag through a new
// signature for no gain. The whole body
// inputs are already exactly the callers':
// the expression, the static-array predicate
// and the call_arg flag in, the optional gap
// description out.
// EQUIVALENCE: every arm runs in the original
// order exactly once; nothing is evaluated in
// the caller beyond passing the same
// references and flag. The single early
// return (the call_arg by-reference
// admission) returns from this helper exactly
// as it returned from the original function;
// there is no break or continue. The
// recursive calls resolve to the wrapper in
// hbc.rs via super::, which forwards with the
// same arguments, so recursion depth and
// evaluation order are unchanged. The
// closures in the body capture only the
// parameters. No thread-locals or statics are
// touched: the classifier is pure.
// Free names via super::: type Expr and the
// wrapper round_lowering_gap.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{round_lowering_gap, Expr};

pub(crate) fn round_lowering_gap_dispatch(e: &Expr, is_static_arr: &dyn Fn(&str) -> bool, call_arg: bool) -> Option<&'static str> {
if call_arg {
    match e {
        Expr::ByRef(_) | Expr::FuncRef(_) => return None,
        _ => {}
    }
}
match e {
    Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_)
    | Expr::Nil | Expr::Log(_) | Expr::DArrNew | Expr::SelfObj => None,
    Expr::Var(name) => {
        if is_static_arr(name) { Some("a whole static-array argument") } else { None }
    }
    Expr::RefEval(name) => {
        if is_static_arr(name) { Some("a whole static-array argument") } else { None }
    }
    Expr::Inc(name, ..) => {
        if is_static_arr(name) { Some("a ++/-- step over a whole static array") } else { None }
    }
    Expr::Seq(es) => es.iter().find_map(|x| round_lowering_gap(x, is_static_arr, false)),
    Expr::Bin(_, l, r) | Expr::Cmp(_, l, r) | Expr::LAnd(l, r) | Expr::LOr(l, r) => {
        round_lowering_gap(l, is_static_arr, false).or_else(|| round_lowering_gap(r, is_static_arr, false))
    }
    Expr::LNot(x) => round_lowering_gap(x, is_static_arr, false),
    Expr::Set(name, x) => {
        if is_static_arr(name) { Some("an inline assign to a whole static array") }
        else { round_lowering_gap(x, is_static_arr, false) }
    }
    Expr::Index(_, i) => round_lowering_gap(i, is_static_arr, false),
    Expr::Index2(_, a, b) => {
        round_lowering_gap(a, is_static_arr, false).or_else(|| round_lowering_gap(b, is_static_arr, false))
    }
    Expr::Index3(_, a, b, c) => {
        round_lowering_gap(a, is_static_arr, false)
            .or_else(|| round_lowering_gap(b, is_static_arr, false))
            .or_else(|| round_lowering_gap(c, is_static_arr, false))
    }
    Expr::Index4(_, a, b, c, d) => {
        round_lowering_gap(a, is_static_arr, false)
            .or_else(|| round_lowering_gap(b, is_static_arr, false))
            .or_else(|| round_lowering_gap(c, is_static_arr, false))
            .or_else(|| round_lowering_gap(d, is_static_arr, false))
    }
    Expr::IdxCompound(_, i, _, x) => {
        round_lowering_gap(i, is_static_arr, false).or_else(|| round_lowering_gap(x, is_static_arr, false))
    }
    Expr::Call(_, cargs) => cargs.iter().find_map(|a| round_lowering_gap(a, is_static_arr, true)),
    Expr::Send(obj, _, margs) => {
        round_lowering_gap(obj, is_static_arr, false)
            .or_else(|| margs.iter().find_map(|a| round_lowering_gap(a, is_static_arr, true)))
    }
    Expr::BlockLit(_, _, body) => body.iter().find_map(|x| round_lowering_gap(x, is_static_arr, false)),
    Expr::ArrLit(_) => Some("a non-empty array literal argument"),
    Expr::HashLit(_) => Some("a hash literal argument"),
    Expr::SelfGet(_) => Some("a `::name` field read argument"),
    Expr::ByRef(_) | Expr::FuncRef(_) => Some("a by-reference argument form"),
}
}
