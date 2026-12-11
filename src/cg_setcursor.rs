// The `setcursor` (`SetCursor(n)` / `SetCursor()`) `Expr::Call`
// arm of `cg_expr_inner`, extracted from hbc.rs in round 102
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-101: the code
// moved verbatim.
// This is the single arm L15928-15931 (4 lines), confirmed by
// ~/workspace/hr-gate102/audit102.py -- the figure inherited from the
// round-101 note was exact.
// Separability audit (before touching anything; audit102.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"setcursor") => {` (round-91 lesson: the same text
// also appears in other functions -- the `type_expr` guard at L8015,
// the `apply_moves` guard at L13830 and the `expr_ty` guard at L17024
// -- different functions, not this match). One dispatch arm placed
// exactly where it stood preserves match order exactly; the only earlier
// `Expr::Call` arms are `@dynchain`/`@dynchain_d` (disjoint ids), the
// dbf-result dispatcher (dbf names), `iif`, the round-82 `hb_isstring`
// dispatcher, the round-81 `isnumeric`/`isarray` dispatcher, `valtype`,
// the `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
// (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos`
// (F64) and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher, the
// `str`/`hb_ntos` arm, the round-84 `cg_substr` dispatcher, the round-85
// `cg_padr` dispatcher, the round-86 `cg_hb_atokens` dispatcher, the
// round-87 `cg_hb_jsonencode` dispatcher, the round-88 `cg_hb_jsondecode`
// dispatcher, the round-89 `cg_ctod` dispatcher, the round-90
// `cg_hb_flink` dispatcher, the round-91 `cg_transform` dispatcher, the
// round-92 `cg_hb_sha1` dispatcher, the round-93 `cg_hrbase_wait`
// dispatcher, the round-94 `cg_hbc_set_decimals` dispatcher, the
// round-95 `cg_hbc_set_datefmt` dispatcher, the round-96 `cg_hbc_set_epoch`
// dispatcher, the round-97 `cg_hbc_set_century` dispatcher, the round-98
// `cg_setcentury` dispatcher, the round-99 `cg_set_date_mask` dispatcher,
// the round-100 `cg_hbc_set_fixed` dispatcher and the round-101 `cg_set`
// dispatcher -- all disjoint from `setcursor`, and no other dispatcher
// `handles` mentions it. 0 `return` / 0 `break` / 0 `continue`; brace
// balance 3/3; no nested fns; no closures; no `process::exit`. No
// string-continuation lines, so no round-79 dedent hazard: both body
// lines start with 12 spaces (indent histogram {12: 2}). Free
// identifiers all resolve via `super::`: `cg_expr` (as in
// cg_set_date_mask.rs), type `Expr` (variant `Expr::Call` resolves
// through it only in the head, which lives in `handles`); `is_builtin`
// (re-exported from builtin_names.rs, as in cg_hb_isstring.rs) is used
// only by the guard, which lives in `handles`; `Some`/`Option` are std.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91, 93-101
// -- the dispatcher takes NO `id` parameter at all (round-74/82 lesson:
// a dispatcher parameter the body never uses raises the warning count).
// `handles` is a ONE-parameter `handles(id: &str) -> bool` preserving the
// plain `is_builtin(id,"setcursor")` guard exactly (round-93 lesson: the
// guard uses `is_builtin`, not plain `==`, and `handles` must keep its
// exact semantics). The dispatch arm passes only `id` to `handles`.
// (b) the body uses `args`, `env`, `sigs`, `strs`, `out` AND `target`
// (1, 1, 1, 1, 3 and 1 bare uses), so -- unlike rounds 93-101 -- NONE
// of them is underscore-prefixed; the uniform signature stays as-is.
// `args` keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson). There are no closures at all.
// (d) both body lines start with 12 spaces, so the dedent strips the
// usual 8 spaces per line (12 -> 4, the function-body level -- NOT the
// 4-space dedent of rounds 84/89, where the body sat inside an extra
// `if`; the round-89 lesson still applies: verify the real indent level
// before fixing the dedent). The inverse check below proves 0 lines
// different. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-101 `cg_set`
// dispatcher, before the `inkey` arm), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16184, fn L16185, per audit102.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_setcursor`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// Reachability note: the `type_expr` guard at L8015 admits `SetCursor`
// with zero or one argument typing as I64 (literal or variable -- the
// modes.prg fixture uses a FOR-loop variable `SetCursor(i)`), and the
// `expr_ty` guard at L17024 types it I64; a non-I64 argument is rejected
// before codegen. The with-arg branch therefore sees any I64 expression
// and `cg_expr` emits it generally. Both branches are exercised by
// fixtures already in the gate list (round-92 lesson, verified on the
// before binary BEFORE the move): tests/cursor-stdin/programs/modes.prg
// (3x `call hbc_cursor_set`, 4x `mov hbc_cursor_mode`, variable-arg form)
// and tests/cursor-stdin/programs/order.prg (1x set, 3x mode, including
// the effectful-argument form `SetCursor(Mode(p))`), so NO new probes
// were needed -- unlike round 100.
// 
use super::{cg_expr, is_builtin, CgLocal, Expr, Sig, Target};

/// True when `id` is the `setcursor` builtin -- exactly the original guard,
/// verbatim: `is_builtin(id,"setcursor")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_set` dispatcher, before the `inkey` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"setcursor")
}

/// Codegen for `SetCursor(n)` / `SetCursor()`: the moved arm, verbatim.
pub(crate) fn cg_setcursor_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if let Some(a)=args.first(){cg_expr(a,env,sigs,strs,out,target);out.push_str("    mov %rax, %rdi\n    call hbc_cursor_set\n");}
    else {out.push_str("    mov hbc_cursor_mode(%rip), %rax\n    xor %edx, %edx\n");}
}
