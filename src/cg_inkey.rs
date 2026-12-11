// The `inkey` (`Inkey(n)` / `Inkey()` / `Inkey(0)`) `Expr::Call`
// arm of `cg_expr_inner`, extracted from hbc.rs in round 103
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-102: the code
// moved verbatim.
// This is the single arm L15930-15934 (5 lines), confirmed by
// ~/workspace/hr-gate103/audit103.py -- the figure inherited from the
// round-102 note was exact.
// Separability audit (before touching anything; audit103.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"inkey") => {` (round-91 lesson: the same text
// also appears in other functions -- the `type_expr` guard at L8022,
// the `apply_moves` guard at L13838 and the `expr_ty` guard at L17022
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
// the round-100 `cg_hbc_set_fixed` dispatcher, the round-101 `cg_set`
// dispatcher and the round-102 `cg_setcursor` dispatcher -- all disjoint
// from `inkey`, and no other dispatcher `handles` mentions it. 0 `return`
// / 0 `break` / 0 `continue`; brace balance 3/3; no nested fns; no
// `process::exit`. No string-continuation lines, so no round-79 dedent
// hazard: all three body lines start with 12 spaces (indent histogram
// {12: 3}). Free identifiers all resolve via `super::`: `num_fold`
// (as in expr_low.rs, `use super::{num_fold, ...}`); type `Expr`
// (variant `Expr::Call` resolves through it only in the head, which
// lives in `handles`); `is_builtin` (re-exported from builtin_names.rs,
// as in cg_hb_isstring.rs) is used only by the guard, which lives in
// `handles`; `format!` is std. Forced deviations from the usual
// dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91, 93-102
// -- the dispatcher takes NO `id` parameter at all (round-74/82 lesson:
// a dispatcher parameter the body never uses raises the warning count).
// `handles` is a ONE-parameter `handles(id: &str) -> bool` preserving the
// plain `is_builtin(id,"inkey")` guard exactly (round-93 lesson: the
// guard uses `is_builtin`, not plain `==`, and `handles` must keep its
// exact semantics). The dispatch arm passes only `id` to `handles`.
// (b) the body uses `args` 2 times and `out` 2 times; `env`, `sigs`,
// `strs` and `target` ZERO times, so they carry the `_` prefix
// (`_env`, `_sigs`, `_strs`, `_target`). `args` keeps the exact bound
// type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson).
// (d) the body contains TWO closures -- the round-103 caution, audited
// explicitly by audit103.py: `|a|num_fold::num_lit(a).map_or(false,
// |(x,_)|x==0.0)` (identifiers: a, false, map_or, num_fold, num_lit, x)
// and `|a|num_fold::inkey_literal_ms(a).expect("INKEY literal validated")`
// (identifiers: a, expect, inkey_literal_ms, num_fold, unwrap_or).
// Each takes `a` as its own parameter (bound by `map_or`/`map` on
// `args.first()`); neither mentions `args`, `env`, `sigs`, `strs`,
// `out`, `target`, `id` or `e` from the enclosing scope, so neither
// captures anything outside the moved body and both move verbatim.
// (e) all three body lines start with 12 spaces, so the dedent strips
// the usual 8 spaces per line (12 -> 4, the function-body level -- NOT
// the 4-space dedent of rounds 84/89, where the body sat inside an extra
// `if`; the round-89 lesson still applies: verify the real indent level
// before fixing the dedent). The inverse check below proves 0 lines
// different. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-102 `cg_setcursor`
// dispatcher, before the `dirmake` arm), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16182, fn L16183, per audit103.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_inkey`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// Reachability note (verified against the `type_expr` guard at
// L8022-8036 before writing this, round-102 lesson): it admits `inkey`
// with zero or one argument; a single argument must be a numeric
// literal from 0.01 to 86400 seconds, or literal zero (blocking, Linux
// ordinary only). Negative, NIL, non-numeric and runtime (variable)
// timeouts are rejected before codegen, so the `.expect("INKEY literal
// validated")` cannot fail on an accepted program, and the `blocking`
// test (`num_lit(a) == 0.0`) matches the guard's own blocking
// definition. Both branches are exercised by fixtures already in the
// gate list plus new probes (round-92 lesson, verified on the before
// binary BEFORE the move): tests/cursor-stdin/programs/keys.prg (4x
// `call hbc_inkey_block_linux`: Inkey(0), Inkey(0.0), Inkey(0),
// Inkey(0)) and tests/pty1/ok/p_inkey.prg (1x blocking) cover the
// blocking branch; the timeout branch had NO fixture in the list, so
// probes were created in ~/workspace/hr-gate103/probes/ and verified
// on the before binary first: probe103-timeout.prg (Inkey(0.5) ->
// `mov $500, %rdi` + `call hbc_inkey`), probe103-noarg.prg (Inkey()
// -> `mov $0, %rdi` + `call hbc_inkey`), probe103-fold.prg
// (Inkey(0.1+0.1) -> folded `mov $200, %rdi` + `call hbc_inkey`),
// plus probe103-block.prg / probe103-block-f.prg re-covering the
// blocking branch (1x each). All five probes rc 0 in both modes.
// 
use super::{is_builtin, num_fold, CgLocal, Expr, Sig, Target};

/// True when `id` is the `inkey` builtin -- exactly the original guard,
/// verbatim: `is_builtin(id,"inkey")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_setcursor` dispatcher, before the `dirmake` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"inkey")
}

/// Codegen for `Inkey(n)` / `Inkey()` / `Inkey(0)`: the moved arm, verbatim.
/// A zero literal blocks on Linux stdin (`hbc_inkey_block_linux`); any
/// other admitted form waits `ms` milliseconds (`hbc_inkey`).
pub(crate) fn cg_inkey_builtin(args: &Vec<Expr>, _env: &[CgLocal], _sigs: &[Sig], _strs: &mut Vec<String>, out: &mut String, _target: Target) {
    let blocking=args.first().map_or(false,|a|num_fold::num_lit(a).map_or(false,|(x,_)|x==0.0));
    if blocking {out.push_str("    call hbc_inkey_block_linux\n    xor %edx, %edx\n");}
    else {let ms=args.first().map(|a|num_fold::inkey_literal_ms(a).expect("INKEY literal validated")).unwrap_or(0);out.push_str(&format!("    mov ${}, %rdi\n    call hbc_inkey\n    xor %edx, %edx\n",ms));}
}
