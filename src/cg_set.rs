// The generic `set` (`Set(5, ...)` / `Set(5)` epoch) `Expr::Call`
// arm of `cg_expr_inner`, extracted from hbc.rs in round 101
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-100: the code
// moved verbatim.
// This is the single arm L15926-15931 (6 lines), confirmed by
// ~/workspace/hr-gate101/audit101.py -- the figure inherited from the
// round-100 note was exact (unlike hb_cstr, 34 lines not 61,
// and padr, 24 not 73).
// Separability audit (before touching anything; audit101.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text `is_builtin(id,"set") =>`
// (round-91 lesson: the same text also appears in the `hbc_set_fixed`
// guard at L15925 -- with `||` before and `&& matches!` after -- and in
// other functions: the `type_expr` guard at L8008, the `apply_moves`
// guard at L13828 and the `expr_ty` guard at L17026 -- different
// functions, not this match). One dispatch arm placed exactly where it
// stood preserves match order exactly; the only earlier `Expr::Call`
// arms are `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result
// dispatcher (dbf names), `iif`, the round-82 `hb_isstring` dispatcher,
// the round-81 `isnumeric`/`isarray` dispatcher, `valtype`, the
// `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs` (Dyn),
// `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64)
// and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher, the
// `str`/`hb_ntos` arm, the round-84 `cg_substr` dispatcher, the round-85
// `cg_padr` dispatcher, the round-86 `cg_hb_atokens` dispatcher, the
// round-87 `cg_hb_jsonencode` dispatcher, the round-88 `cg_hb_jsondecode`
// dispatcher, the round-89 `cg_ctod` dispatcher, the round-90
// `cg_hb_flink` dispatcher, the round-91 `cg_transform` dispatcher, the
// round-92 `cg_hb_sha1` dispatcher, the round-93 `cg_hrbase_wait`
// dispatcher, the round-94 `cg_hbc_set_decimals` dispatcher, the
// round-95 `cg_hbc_set_datefmt` dispatcher, the round-96 `cg_hbc_set_epoch`
// dispatcher, the round-97 `cg_hbc_set_century` dispatcher, the round-98
// `cg_setcentury` dispatcher, the round-99 `cg_set_date_mask` dispatcher
// (Int("4") only, disjoint from Int("5")) and the round-100
// `cg_hbc_set_fixed` dispatcher (Int("2") only, disjoint from Int("5"))
// -- all disjoint from the generic `set` arm, and no other dispatcher
// `handles` mentions it. 0 `return` / 0 `break` / 0 `continue`; brace
// balance 2/2; no nested fns; no closures; no `process::exit`. The two
// lines the blanker reports as string-continuation lines are the two
// `//` comments (blanked by the scanner); every body line starts with
// 12 spaces, so no round-79 dedent hazard. Free identifiers all resolve
// via `super::`: type `Expr` (variant `Expr::Int` resolves through it);
// `is_builtin` (re-exported from builtin_names.rs, as in
// cg_hb_isstring.rs) is used by the guard, which lives in `handles`;
// `format!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91, 93-99
// -- the dispatcher takes NO `id` parameter at all (round-74/82 lesson:
// a dispatcher parameter the body never uses raises the warning count).
// `handles` is a ONE-parameter `handles(id: &str) -> bool` preserving the
// plain `is_builtin(id,"set")` guard exactly (round-93 lesson: the guard
// uses `is_builtin`, not plain `==`, and `handles` must keep its exact
// semantics). The dispatch arm passes only `id` to `handles`.
// (b) the body uses `env`, `sigs`, `strs` and `target` ZERO times (it
// only touches `args` and `out`), so -- as in rounds 93-100 -- they are
// underscore-prefixed (`_env`, `_sigs`, `_strs`, `_target`) to keep the
// uniform dispatcher signature without raising the warning count
// (round-93 lesson). `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson). There are no closures at all.
// (d) all 4 body lines start with 12 spaces, so the dedent strips the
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
// sits exactly where the arm stood (after the round-100 `hbc_set_fixed`
// dispatcher, before the `setcursor` arm -- which MUST stay after it,
// since `set` with first arg Int("5") would otherwise match nothing
// else, and the `setcursor` guard is a different id), so guard order is
// unchanged. The `cg_expr_inner` match DOES close as the last statement
// of the function (match closes L16188, fn L16189, per audit101.py) --
// moot here anyway, since the body has 0 returns. The name `cg_set`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// Reachability note: `SET EPOCH TO n` does NOT reach this arm -- the
// parser builds `hbc_set_epoch` for it (L2531, round-96 arm). This arm
// is reached only by direct `Set(5, ...)` / `Set(5)` calls (and the
// `_SET_EPOCH` macro, = 5, in tests/set-epoch/macro.prg). Per the
// `type_expr` guard at L8008-8012, the only other `set` calls an accepted
// program can hold are Int("2") (round-100 dispatcher, earlier) and
// Int("4") date-mask (round-99 dispatcher, earlier), so in accepted
// programs this arm sees exactly Int("5"). The `if let Some(Expr::Int(v))`
// no-write path is NOT a `_ => default` fallback: it is the defined
// behaviour for NIL / absent second arg (read-only, returns the previous
// epoch), and the `type_expr` guard at L8011 rejects every other value
// kind -- the rounds 94-98 pattern, exercised by the limit fixtures in
// the gate list (`Set(5, n)` with a variable -> rc 1, "Set epoch value
// requires NIL or an integer literal0..9999").
// Coverage note (round-92 lesson): the gate list already exercises every
// reachable branch, verified on the before binary BEFORE the move:
// tests/set-epoch/epoch.prg (21 `.Ldate_epoch` hits: stores $1950 x2,
// $2001, $0, $9999 plus reads), tests/set-epoch/epoch-only.prg (7 hits:
// store $1980, reads, `Set(5, NIL)` no-op), so NO new probes were needed
// -- unlike round 100. The rejection probe
// tests/set-epoch/limit-runtime.prg (`Set(5, n)`) is also in the list
// (rc 1 on both sides, compared via .rc/.stderr by the gate).
// 
use super::{is_builtin, CgLocal, Expr, Sig, Target};

/// True when `id` is the `set` builtin -- exactly the original guard,
/// verbatim: `is_builtin(id,"set")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `hbc_set_fixed` dispatcher, before the `setcursor` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"set")
}

/// Codegen for `Set(5, ...)` / `Set(5)` (epoch): the moved arm, verbatim.
pub(crate) fn cg_set_builtin(args: &Vec<Expr>, _env: &[CgLocal], _sigs: &[Sig], _strs: &mut Vec<String>, out: &mut String, _target: Target) {
    // Source checker admits only selector5 and literal/NIL values.
    // Set returns the previous epoch, including on a NIL no-op.
    out.push_str("    mov .Ldate_epoch(%rip), %rax\n    xor %edx, %edx\n");
    if let Some(Expr::Int(v))=args.get(1) {out.push_str(&format!("    movq ${}, .Ldate_epoch(%rip)\n",v));}
}
