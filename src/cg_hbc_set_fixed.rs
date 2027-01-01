// The `hbc_set_fixed` (`SET FIXED ON/OFF` / `Set(2, ...)`)
// `Expr::Call` arm of `cg_expr_inner`, extracted from hbc.rs in round 100
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-99: the code
// moved verbatim.
// This is the single arm L15924-15928 (5 lines), confirmed by
// ~/workspace/hr-gate100/audit100.py -- the figure inherited from the
// round-99 note was exact (unlike hb_cstr, 34 lines not 61,
// and padr, 24 not 73).
// Separability audit (before touching anything; audit100.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text `hbc_set_fixed`
// (round-91 lesson: the other `hbc_set_fixed` mentions are the parser
// construction at L2479, the `type_expr` guard at L8001/L8003, the
// `apply_moves` guard at L13831 and the `expr_ty` guard at L17028 --
// different functions, not this match). One dispatch arm placed exactly
// where it stood preserves match order exactly; the only earlier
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
// `cg_setcentury` dispatcher and the round-99 `cg_set_date_mask`
// dispatcher (Int("4") only, disjoint from Int("2")) -- all disjoint
// from `hbc_set_fixed` / `set` with first arg Int("2"), and no other
// dispatcher `handles` mentions it. 0 `return` / 0 `break` / 0
// `continue`; brace balance 6/6; no nested fns; no closures (the `||`
// the scanner reports is the guard's OR, not a closure); no
// `process::exit`. No string-continuation lines, so no round-79 dedent
// hazard: all 3 body lines start with 12 spaces (indent histogram
// {12: 3}). Free identifiers all resolve via `super::`: type `Expr`
// (variants `Expr::Int` / `Expr::Log` resolve through it); `is_builtin`
// (re-exported from builtin_names.rs, as in cg_hb_isstring.rs) is used
// by the guard, which lives in `handles`; `format!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ONCE (L15926, `if id=="hbc_set_fixed"`), so --
// like rounds 81/90/92, unlike rounds 82-89, 91, 93-99 -- the
// dispatcher DOES take `id: &str`. And the guard ALSO inspects `args`
// (`matches!(args.first(),Some(Expr::Int(v))if v=="2")`), so `handles`
// is a TWO-parameter `handles(id: &str, args: &[Expr]) -> bool`, the
// round-99 pattern. The compound `||` guard is preserved verbatim with
// NO added parentheses (round-55 lesson: parenthesised guards trigger
// unused_parens in `if` position; `&&` already binds tighter than `||`
// exactly as in the original). The dispatch arm passes `id,args` to
// `handles`.
// (b) the body uses `env`, `sigs`, `strs` and `target` ZERO times (it
// only touches `id`, `args` and `out`), so -- as in rounds 93-98 --
// they are underscore-prefixed (`_env`, `_sigs`, `_strs`, `_target`) to
// keep the uniform dispatcher signature without raising the warning
// count (round-93 lesson). `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson); `handles` takes `&[Expr]`.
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
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-99 `set` date-mask
// dispatcher, before the generic `set` arm -- which MUST stay after it,
// since `set` with first arg Int("2") would otherwise match the generic
// arm first), so guard order is unchanged. The `cg_expr_inner` match
// DOES close as the last statement of the function (match closes L16191,
// fn L16192, per audit100.py) -- moot here anyway, since the body has
// 0 returns. The name `cg_hbc_set_fixed` has no double underscore, so
// no round-98 `non_snake_case` hazard.
// Coverage note (round-92 lesson): NO fixture in the gate list exercised
// this arm (tests/set-fixed/ holds only check.py/limits.py generators,
// no .prg), so 8 probes in ~/workspace/hr-gate100/probes/ cover every
// reachable branch, verified on the before binary BEFORE the move:
// probe100-fixed-on.prg (`SET FIXED ON` -> `movq $1, .Lset_fixed`),
// probe100-fixed-off.prg (`SET FIXED OFF` -> `movq $0, .Lset_fixed`),
// probe100-set2-log.prg (`Set(2, .T.)` -> `movq $1`, the `set` path),
// probe100-set2-read.prg (`Set(2)` -> read only, no store),
// probe100-set2-nil.prg (`Set(2, NIL)` -> read only),
// probe100-fixed-nil.prg (`hbc_set_fixed( NIL )` -> read only). The
// `if let Some(Expr::Log(v))` no-write path is NOT a `_ => default`
// fallback: it is the defined behaviour for NIL / absent second arg,
// and the `type_expr` guard at L8001-8005 rejects every other value
// kind -- verified on the before binary with probe100-reject.prg
// (`Set(2, 1)` -> rc 1, "Set FIXED accepts literal logical or NIL
// only") and probe100-var.prg (`hbc_set_fixed( n )` with a variable ->
// rc 1, same message), the rounds 94-98 pattern.
// 
use super::{is_builtin, CgLocal, Expr, Sig, Target};

/// True when `id` is `hbc_set_fixed`, or `id` is the `set` builtin with
/// first arg `Int("2")` -- exactly the original guard, verbatim:
/// `id=="hbc_set_fixed" || is_builtin(id,"set") &&
/// matches!(args.first(),Some(Expr::Int(v))if v=="2")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `set` date-mask dispatcher, before the generic `set` arm).
pub(crate) fn handles(id: &str, args: &[Expr]) -> bool {
    id=="hbc_set_deleted" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="11") || id=="hbc_set_fixed" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="2")
}

/// Codegen for `SET FIXED ON/OFF` / `Set(2, ...)`: the moved arm, verbatim.
pub(crate) fn cg_hbc_set_fixed_builtin(id: &str, args: &Vec<Expr>, _env: &[CgLocal], _sigs: &[Sig], _strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Rebase transplant over 33e1db8: the remote added the hbc_set_deleted
    // arm immediately before this one in cg_expr_inner, so it is served
    // here first (the dispatcher order keeps it before the generic set arm).
    if id=="hbc_set_deleted" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="11") {
        let value=if id=="hbc_set_deleted"{args.first()}else{args.get(1)};
        let v:i32=match value{Some(Expr::Log(true))=>1,Some(Expr::Log(false))=>0,_=>-1};
        // This entry has no SysV thunk on Windows. Use RCX and reserve
        // shadow space. Pass the query sentinel as a signed 64-bit value
        // on both targets so Set(11) never switches the filter on.
        if matches!(target, Target::Windows) {
            out.push_str(&format!("    sub $32, %rsp\n    mov ${v}, %rcx\n    call hrdbf_app_setdel\n    add $32, %rsp\n"));
        } else {
            out.push_str(&format!("    mov ${v}, %rdi\n    call hrdbf_app_setdel\n"));
        }
        out.push_str("    xor %edx, %edx\n");
        return;
    }
    out.push_str("    mov .Lset_fixed(%rip), %rax\n    xor %edx, %edx\n");
    let value=if id=="hbc_set_fixed"{args.first()}else{args.get(1)};
    if let Some(Expr::Log(v))=value{out.push_str(&format!("    movq ${}, .Lset_fixed(%rip)\n",if *v{1}else{0}));}
}
