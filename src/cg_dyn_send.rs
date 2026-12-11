// The `&dyn#` `Expr::Send` arm of `cg_expr_inner`, extracted from
// hbc.rs in round 136 (2026-12-09). Split of src/hbc.rs, same method
// as rounds 14-135: the code moved verbatim. This is the single arm
// L15613-L15621 pre-move (9 lines: 1 guard, 7-line body, 1 closing
// line, 1 name), confirmed by ~/workspace/hr-gate136/audit136.py --
// the figure inherited from the round-135 note (L15613) was exact.
// Separability audit (before touching anything; audit136.py): the arm
// is a single contiguous run among the top-level `Send` arms, found
// by exact guard text; 0 `return` / 0 `break` / 0 `continue`; exactly
// ONE closure -- `|m|` in the `DYN_SEND_LOWER` lookup -- which
// captures only `name` (a dispatcher parameter) and `ci` (a body
// local), so it moves verbatim (round-120 lesson: closures move only
// when they capture solely dispatcher parameters and body locals).
// Braces 3/3 in the span. The body uses `recv` 1, `name` 1, `env` 2,
// `sigs` 2, `strs` 1, `out` 1 and `target` 1 times -- every parameter
// is used, so NONE carries the `_` prefix. The third pattern field
// is `_`, so the dispatcher takes NO `args`. Bare `e` ZERO times, so
// NO extra `e` parameter (round-77/79/80/84 lesson). Free names:
// `expr_ty`, `DYN_SEND_LOWER`, `cg_expr_inner`, `Ty` -- all imported
// by name via `use super::{...}` (precedent: cg_send.rs imports
// `cg_expr_inner` and `expr_ty`; cg_hbc_quit.rs imports a
// thread-local by name). The same guard text also appears in
// `expr_ty` (hbc.rs L16507), a mirror arm that types the lowered
// expr -- that arm is NOT moved here; the audit restricts the guard
// search to the `cg_expr_inner` span.
// Forced deviations from the usual dispatcher shape:
// (a) the guard inspects ONLY `name`, so `handles` is the plain
// one-parameter form `handles(name: &str) -> bool` (round-115
// precedent) and the dispatcher does NOT take `id` (there is no `id`
// in a `Send` pattern at all).
// (b) the dispatcher takes `recv` as `&Expr` plus `name`, `env`,
// `sigs`, `strs`, `out`, `target` -- seven values, no `args`, no `e`.
// `name` is `&String`, not `&str`: the body clones it into the
// `(String, u32)` map key (`name.clone()`), and `&str::clone` would
// give `&str`. `handles` still takes `&str` (the call site passes
// `&String`, which deref-coerces).
// (c) the dispatch arm is placed exactly where the arm stood --
// after the `cg_dynchain` dispatch arm, before the `cg_send`
// dispatch arm -- preserving match order. That order matters:
// `cg_send::handles()` takes no arguments, so the `&dyn#` arm must
// stay before it. No CODE mention of `"&dyn#"` exists in any
// src/cg_*.rs dispatcher, so no earlier `handles` claims these sends.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): the AST still holds the `Send` when it
// reaches codegen -- `type_expr` (hbc.rs L9901) admits the send,
// calls `lower_dyn_send` (L5825) and stashes the lowered
// `@dynchain`/`@dynchain_d` Call in `DYN_SEND_LOWER` keyed by
// `(name, ci)`, but does NOT rewrite the AST. So every
// `obj:&name(...)` site reaches this arm, which replays the lowered
// expr through `cg_expr_inner` (landing in the `cg_dynchain`
// dispatcher, round 135). `expr_ty` L16507 mirrors it: a `Send`
// with a `&dyn#` name types as the lowered expr, or `Ty::Dyn` when
// no lowering is stashed. The feature is Linux-only -- `lower_dyn_send`
// L5829 rejects it at compile time on Windows/Mach-O/LLVM.
// The next arm after the splice is printed by move136.py.
use super::{cg_expr_inner, expr_ty, CgLocal, DYN_SEND_LOWER, Expr, Sig, Target, Ty};

/// True when `name` starts with `&dyn#` -- exactly the original
/// guard, verbatim: `name.starts_with("&dyn#")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_dynchain` dispatch arm, before the `cg_send`
/// dispatch arm).
pub(crate) fn handles(name: &str) -> bool {
    name.starts_with("&dyn#")
}

/// Codegen for `obj:&name(...)` dynamic sends: the moved arm,
/// verbatim -- look up the lowering stashed by `type_expr` and replay
/// it through `cg_expr_inner`.
pub(crate) fn cg_dyn_send_builtin(recv: &Expr, name: &String, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    match expr_ty::expr_ty(recv, env, sigs) {
        Ty::Obj(ci) => {
            let l = DYN_SEND_LOWER.with(|m| m.borrow().get(&(name.clone(), ci)).cloned()).expect("dynamic send lowered while typing");
            cg_expr_inner(&l, env, sigs, strs, out, target);
        }
        _ => unreachable!("dynamic send receiver typed as a class"),
    }
}
