// The `is_output_call` (`QOut`/`QQOut`/`OutStd`/`OutErr`) `Expr::Call`
// arm of `cg_expr_inner`, extracted from hbc.rs in round 113 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-112: the code moved
// verbatim.
// This is the single arm L15955-15958 (4 lines), confirmed by
// ~/workspace/hr-gate113/audit113.py -- the figure inherited from the
// round-112 note was exact.
// Separability audit (before touching anything; audit113.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `Expr::Call(id, args) if is_output_call(id) => {` (round-91 lesson).
// `is_output_call` is defined once, in builtin_names.rs:45, as
// `["qout", "qqout", "outstd", "outerr"].iter().any(|v| is_builtin(id, v))`;
// `is_builtin` is exact case-insensitive equality, so the guard cannot
// match any other builtin, and no other dispatcher's `handles` mentions
// `is_output_call` (audit113.py searched every src/*.rs for
// `is_output_call` + `handles`). The other `is_output_call(id)`
// mentions in hbc.rs (L5505, L5880, L6001, L6112, L6735, L7235, L8085,
// L10300, L10301, L13882, L16862) are in other functions, not this
// match. One dispatch arm placed exactly where it stood preserves match
// order exactly; the only earlier `Expr::Call` arms are `@dynchain`/
// `@dynchain_d` (disjoint ids), the dbf-result dispatcher (dbf names),
// `iif`, the round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the `__defaultnil`/
// `hb_default` and `hb_defaultvalue` arms, `abs` (Dyn), `min`/`max`
// (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64) and `hb_ntos`
// (Dyn), the round-83 `hb_cstr` dispatcher, the `str`/`hb_ntos` arm,
// the round-84 `cg_substr` dispatcher, the round-85 `cg_padr`
// dispatcher, the round-86 `cg_hb_atokens` dispatcher, the round-87
// `cg_hb_jsonencode` dispatcher, the round-88 `cg_hb_jsondecode`
// dispatcher, the round-89 `cg_ctod` dispatcher, the round-90
// `cg_hb_flink` dispatcher, the round-91 `cg_transform` dispatcher,
// the round-92 `cg_hb_sha1` dispatcher, the round-93 `cg_hrbase_wait`
// dispatcher, the round-94 `cg_hbc_set_decimals` dispatcher, the
// round-95 `cg_hbc_set_datefmt` dispatcher, the round-96
// `cg_hbc_set_epoch` dispatcher, the round-97 `cg_hbc_set_century`
// dispatcher, the round-98 `cg_setcentury` dispatcher, the round-99
// `cg_set_date_mask` dispatcher, the round-100 `cg_hbc_set_fixed`
// dispatcher, the round-101 `cg_set` dispatcher, the round-102
// `cg_setcursor` dispatcher, the round-103 `cg_inkey` dispatcher, the
// round-104 `cg_dirmake` dispatcher, the round-105 `cg_file` dispatcher,
// the round-106 `cg_fread` dispatcher, the round-107 `cg_dispbox`
// dispatcher, the round-108 `cg_fcreate_fopen` dispatcher, the
// round-109 `cg_fwrite` dispatcher, the round-110 `cg_fclose`
// dispatcher, the round-111 `cg_hb_memoread` dispatcher and the
// round-112 `cg_freadstr` dispatcher, plus the `cg_str_builtins`,
// `cg_char_builtins`, `cg_bin_builtins`, `cg_str_transform_builtins`
// and `cg_num_at_builtins` dispatchers -- all disjoint from the four
// output names. 0 `return` / 0 `break` / 0 `continue`; brace balance
// 1/1; no nested fns; no `process::exit`; ZERO closures in the body
// (the guard has no `||` either, round-105 lesson; the `&&` in the
// body line is logical AND, not a closure). The arm has no multi-line
// string literal and no string-continuation lines, so no round-79
// dedent hazard. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the `cg_num_at_builtins`
// dispatcher, before the `asc` (Dyn) arm), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16093, fn L16094, per audit113.py) -- moot
// here anyway, since the body has 0 returns. The name
// `cg_is_output_call` has no double underscore, so no round-98
// `non_snake_case` hazard.
// (Audit-script caveat, noted not hidden: the blanked-text branch
// marker check in audit113.py reports `is_builtin(id, "qout")`,
// `is_builtin(id, "qqout")`, `is_builtin(id, "outerr")` and the
// `mov $1, %eax` template MISSING because they live inside string
// literals that the stateful scanner blanks; the raw span lines
// L15956-15957 confirm all of them are present.)
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` FOUR times, so -- like rounds 90, 92, 100,
// 105 and 108 -- the dispatcher TAKES `id: &str` (no clone, so not
// `id: &String`, round-75 lesson). `handles` also takes `id: &str`
// (the guard needs it).
// (b) the body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 2 and
// `target` 1 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) both body lines start with exactly 12 spaces (indent histogram
// {12: 2}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing
// the dedent). The inverse check below proves 0 lines different.
// (e) `cg_print_items`, `is_builtin` and `is_output_call` are imported
// by name via `use super::{...}` (precedent: `cg_fclose` imports
// `cg_expr` and `expr_ty`, `cg_fwrite` imports `cg_expr`, `cg_value`
// and `expr_ty`, all the same way); `CgLocal`, `Expr`, `Sig` and
// `Target` likewise.
// Reachability note (verified against the `type_expr` guard before
// writing this, round-102 lesson): the guard at hbc.rs L6735 exempts
// output calls from the argument-type check
// (`Expr::Call(id, _) if ... is_output_call(id) || ... => {}` -- any
// arity, any argument types), and `expr_ty` at L16862 returns
// `Ty::Dyn` for them, so the arm is exercised in BOTH gate modes (no
// target gate anywhere on this path). The arm has one branch
// dimension -- the four builtin names, which map to the
// (inline, raw, stderr) triple passed to `cg_print_items`:
// `qout` (false, false, false), `qqout` (true, false, false),
// `outstd` (true, true, false), `outerr` (true, true, true). All
// four are covered on the before binary BEFORE the move
// (~/workspace/hr-gate113/cov-before/, covcheck113.py, all rc 0 in
// both modes, one probe per name with a single Dyn item -- `LOCAL v`
// with no initializer is Dyn, round-110 lesson -- classified
// positionally by three markers in the emitted .s, round-108 lesson):
// `call hbc_print_nl` iff !inline (qout only); the `cg_print_items`
// `movq $N, hbc_console_mode(%rip)` write ($1 iff !stderr && !raw --
// qout, qqout -- else $0); and the Dyn arm's `mov $N, %edx`
// immediately before `call hbc_date_render` (1 qout/qqout, 0 outstd,
// 2 outerr). The first covcheck113 run FAILED on console_mode for
// qout/qqout: the .s carries FOUR `hbc_console_mode` writes (the
// gtstd_close epilogue, the `cg_print_items` head write, the
// unconditional $0 reset at the end of `cg_print_items`, and the
// program epilogue) and the classifier had taken the last one; the
// corrected classifier takes the write at the head of the print
// sequence (one of the next 4 lines is the item load
// `mov 0(%rsp), %rax`), verified against the emitted .s, not assumed.
// The next inline arm after the splice is L15957-15967 (verified in the spliced lines by move113.py -- not a pre-splice estimate): `Expr::Call(id, args) if is_builtin(id, "asc") && expr_ty(&args[0], env, sigs) == Ty::Dyn => {` -- the NEXT candidate (round 114); audit its separability (return/break/continue, closures, id uses, branch coverage) before moving it.
use super::{cg_print_items, is_builtin, is_output_call, CgLocal, Expr, Sig, Target};
/// True when `id` is one of the four output builtins -- exactly the
/// original guard, verbatim: `is_output_call(id)`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_num_at_builtins` dispatcher, before the `asc` (Dyn)
/// arm).
pub(crate) fn handles(id: &str) -> bool {
    is_output_call(id)
}

/// Codegen for `QOut` / `QQOut` / `OutStd` / `OutErr`: the moved arm,
/// verbatim. The (inline, raw, stderr) triple is derived from the name:
/// `qout` prints a newline first, `qqout` does not, `outstd`/`outerr`
/// write raw, and `outerr` goes to stderr. The call itself evaluates
/// to NIL (`mov $1, %eax; xor %edx, %edx`).
pub(crate) fn cg_is_output_call_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_print_items::cg_print_items(args, !is_builtin(id, "qout"), !is_builtin(id, "qout") && !is_builtin(id, "qqout"), is_builtin(id, "outerr"), env, sigs, strs, out, target);
    out.push_str("    mov $1, %eax\n    xor %edx, %edx\n"); // NIL tag/payload.
}
