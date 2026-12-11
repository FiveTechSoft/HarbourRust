// The `hbc_set_century` (`SET CENTURY ON/OFF`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 97 (2026-12-09). Split
// of src/hbc.rs, same method as rounds 14-96: the code moved verbatim.
// This is the single arm L15918-15921 (4 lines), confirmed by
// ~/workspace/hr-gate97/audit97.py -- the figure inherited from the
// round-96 note was exact (unlike hb_cstr, 34 lines not 61,
// and padr, 24 not 73).
// Separability audit (before touching anything; audit97.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), so one dispatch arm placed exactly where it stood preserves
// match order exactly; the only earlier `Expr::Call` arms are `@dynchain`/
// `@dynchain_d` (disjoint ids), the dbf-result dispatcher (dbf names),
// `iif`, the round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the `__defaultnil`/
// `hb_default` and `hb_defaultvalue` arms, `abs` (Dyn), `min`/`max`
// (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64) and `hb_ntos`
// (Dyn), the round-83 `hb_cstr` dispatcher, the `str`/`hb_ntos` arm, the
// round-84 `cg_substr` dispatcher, the round-85 `cg_padr` dispatcher, the
// round-86 `cg_hb_atokens` dispatcher, the round-87 `cg_hb_jsonencode`
// dispatcher, the round-88 `cg_hb_jsondecode` dispatcher, the round-89
// `cg_ctod` dispatcher, the round-90 `cg_hb_flink` dispatcher, the
// round-91 `cg_transform` dispatcher, the round-92 `cg_hb_sha1`
// dispatcher, the round-93 `cg_hrbase_wait` dispatcher, the round-94
// `cg_hbc_set_decimals` dispatcher, the round-95 `cg_hbc_set_datefmt`
// dispatcher and the round-96 `cg_hbc_set_epoch` dispatcher -- all
// disjoint from `hbc_set_century`, and no other dispatcher `handles`
// mentions it (the other `hbc_set_century` mentions are the parser
// constructions at L2543/L2548, the `type_expr` guard at L7989, the
// `apply_moves` guard at L13830 and the `expr_ty` guard at L17043 --
// different functions, not this match; filtered by the exact guard text
// `id=="hbc_set_century"`, round-91 lesson). 0 `return` / 0 `break` /
// `continue`; brace balance 2/2; no nested fns; no closures; no
// `process::exit`. No string-continuation lines, so no round-79 dedent
// hazard: both body lines start with 12 spaces. Free identifiers all
// resolve via `super::`: type `Expr` (enum variant `Expr::Int` resolves
// through it); `format!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93, 94, 95 and 96, unlike rounds 90/92 -- the
// dispatcher takes NO `id` parameter, and `handles` is the plain `==`
// of the original guard (not `is_builtin`: the guard was a plain
// equality, and the semantics must stay byte-identical; round-93 lesson).
// (b) the body uses `env`, `sigs`, `strs` and `target` ZERO times (it
// only touches `args` and `out`), so -- as in rounds 94, 95 and 96 --
// they are underscore-prefixed (`_env`, `_sigs`, `_strs`, `_target`) to
// keep the uniform dispatcher signature without raising the warning
// count (round-93 lesson: the `_id` precedent in cg_cell_inc.rs /
// cg_valtype.rs, round-74). `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson).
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
// needed -- the match keeps its round-75 final `Expr::Call(_, _) =>
// unreachable!(...)` arm. The single dispatch arm sits exactly where
// the arm stood (after the round-96 `hbc_set_epoch` dispatcher, before
// the `__setcentury` arm), so guard order is unchanged. The
// `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16208, fn L16209, per audit97.py) -- the
// round-88 correction to the round-87 note, re-confirmed here; a
// `return` in a moved body would have been equivalent after all; this
// body has 0 returns either way.
// Coverage note (round-92 lesson): the parser only ever builds this
// call with an `Expr::Int` argument (`SET CENTURY ON` -> Int("1"),
// `SET CENTURY OFF` -> Int("0"), at L2543/L2548), so the `Expr::Int`
// branch is exercised by the SET CENTURY programs in the gate list
// (tests/set-century/, tests/set-date-command/literal.prg,
// tests/set-dateformat/standard.prg and words.prg,
// tests/setdate-bb/programs/setdate_empty.prg and
// setter_only_century_off.prg, tests/t814_set_century_neg.prg,
// tests/date-iso-mask/iso.prg, tests/datever/datever.prg,
// tests/timestamp-phase2/state.prg) and by probe97.prg, a direct
// `hbc_set_century( 1 )` call (rc 0, `mov $1, %edi` +
// `call hbc_date_set_century` emitted, verified on the before binary).
// The `_ => 0` fallback is unreachable in any accepted program: the
// `type_expr` guard at L7989 rejects a direct call with a non-Int
// argument, verified on the before binary with probe97-var.prg
// (`hbc_set_century( n )` with a variable -> rc 1, "internal SET
// DATE/CENTURY store expects one integer") -- the round-96 prediction
// for this arm, now confirmed the same way round 96 confirmed
// `hbc_set_epoch`, round 95 confirmed `hbc_set_datefmt` and round 94
// confirmed `hbc_set_decimals`.
// 
use super::{CgLocal, Expr, Sig, Target};

/// True when `id` is exactly `hbc_set_century` (plain `==`, as the guard was).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `hbc_set_epoch` dispatcher, before the `__setcentury` arm).
pub(crate) fn handles(id: &str) -> bool {
    id == "hbc_set_century"
}

/// Codegen for `SET CENTURY ON/OFF`: the moved arm, verbatim.
pub(crate) fn cg_hbc_set_century_builtin(args: &Vec<Expr>, _env: &[CgLocal], _sigs: &[Sig], _strs: &mut Vec<String>, out: &mut String, _target: Target) {
    let v = match &args[0] { Expr::Int(v) => v.parse::<i64>().unwrap_or(0), _ => 0 };
    out.push_str(&format!("    mov ${}, %edi\n    call hbc_date_set_century\n", v));
}
