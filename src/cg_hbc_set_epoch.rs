// The `hbc_set_epoch` (`SET EPOCH TO <year>`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 96 (2026-12-09). Split
// of src/hbc.rs, same method as rounds 14-95: the code moved verbatim.
// This is the single arm L15916-15920 (5 lines), confirmed by
// ~/workspace/hr-gate96/audit96.py -- the figure inherited from the
// round-95 note was exact (unlike hb_cstr, 34 lines not 61,
// and padr, 24 not 73).
// Separability audit (before touching anything; audit96.py): the arm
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
// `cg_hbc_set_decimals` dispatcher and the round-95 `cg_hbc_set_datefmt`
// dispatcher -- all disjoint from `hbc_set_epoch`, and no other
// dispatcher `handles` mentions it (the other `hbc_set_epoch` mentions
// are the parser construction at L2526, the `type_expr` guard at L7988,
// the `apply_moves` guard at L13829 and the `expr_ty` guard at L17046 --
// different functions, not this match; filtered by the exact guard text
// `id=="hbc_set_epoch"`, round-91 lesson). 0 `return` / 0 `break` /
// `continue`; brace balance 2/2; no nested fns; no closures; no
// `process::exit`. The one line the scanner blanks is the `//` comment
// at L15917 (comments are blanked, not a string continuation), so no
// round-79 dedent hazard: all 3 body lines start with 12 spaces. Free
// identifiers all resolve via `super::`: type `Expr` (enum variants
// `Expr::Int` resolve through it); `format!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93, 94 and 95, unlike rounds 90/92 -- the dispatcher
// takes NO `id` parameter, and `handles` is the plain `==` of the
// original guard (not `is_builtin`: the guard was a plain equality, and
// the semantics must stay byte-identical; round-93 lesson).
// (b) the body uses `env`, `sigs`, `strs` and `target` ZERO times (it
// only touches `args` and `out`), so -- as in rounds 94 and 95 -- they
// are underscore-prefixed (`_env`, `_sigs`, `_strs`, `_target`) to keep
// the uniform dispatcher signature without raising the warning count
// (round-93 lesson: the `_id` precedent in cg_cell_inc.rs /
// cg_valtype.rs, round-74). `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson). There are no closures at all.
// (d) all 3 body lines start with 12 spaces, so the dedent strips the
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
// the arm stood (after the `hbc_quit` arm, before the `hbc_set_century`
// arm), so guard order is unchanged. The `cg_expr_inner` match DOES
// close as the last statement of the function (match closes L16211, fn
// L16212, per audit96.py) -- the round-88 correction to the round-87
// note, re-confirmed here; a `return` in a moved body would have been
// equivalent after all; this body has 0 returns either way.
// Coverage note (round-92 lesson): the parser only ever builds this
// call with an `Expr::Int` argument (`SET EPOCH TO <year>` validates the
// literal 0..=9999 at L2518-2526), so the `Expr::Int` branch is exercised
// by the SET EPOCH programs in the gate list (tests/set-epoch/,
// tests/setdate-bb/programs/setdate_epoch_only.prg,
// setdate_epoch_parse.prg, tests/ctod-bb/programs/ctod_order_epoch.prg,
// tests/datever/datever.prg) and by probe96.prg, a direct
// `hbc_set_epoch( 1950 )` call (rc 0, `movq $1950, .Ldate_epoch(%rip)`
// emitted once, verified on the before binary). The `_ => unreachable!()`
// fallback is unreachable in any accepted program: the `type_expr`
// guard at L7988-7990 rejects a direct call with a non-Int argument,
// verified on the before binary with probe96-var.prg
// (`hbc_set_epoch( n )` with a variable -> rc 1, "internal SET
// DATE/CENTURY store expects one integer") -- the round-95 prediction
// for this arm, now confirmed the same way round 95 confirmed
// `hbc_set_datefmt` and round 94 confirmed `hbc_set_decimals`.
// 
use super::{CgLocal, Expr, Sig, Target};

/// True when `id` is exactly `hbc_set_epoch` (plain `==`, as the guard was).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `hbc_quit` arm, before the `hbc_set_century` arm).
pub(crate) fn handles(id: &str) -> bool {
    id == "hbc_set_epoch"
}

/// Codegen for `SET EPOCH TO <year>`: the moved arm, verbatim.
pub(crate) fn cg_hbc_set_epoch_builtin(args: &Vec<Expr>, _env: &[CgLocal], _sigs: &[Sig], _strs: &mut Vec<String>, out: &mut String, _target: Target) {
    // The parser guarantees an integer literal in 0..=9999.
    let v = match &args[0] { Expr::Int(v) => v.parse::<i64>().expect("SET EPOCH literal validated by the parser"), _ => unreachable!() };
    out.push_str(&format!("    movq ${}, .Ldate_epoch(%rip)\n", v));
}
