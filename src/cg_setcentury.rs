// The `__setcentury` (`__SetCentury(...)`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 98 (2026-12-09). Split
// of src/hbc.rs, same method as rounds 14-97: the code moved verbatim.
// The module is named `cg_setcentury` (not `cg___setcentury`): the
// triple-underscore spelling trips rustc's `non_snake_case` lint, which
// suggests exactly `cg_setcentury`; the header keeps the `__setcentury`
// builtin name wherever it refers to the Harbour call itself.
// This is the single arm L15920-15925 (6 lines), confirmed by
// ~/workspace/hr-gate98/audit98.py -- the figure inherited from the
// round-97 note was exact (unlike hb_cstr, 34 lines not 61,
// and padr, 24 not 73).
// Separability audit (before touching anything; audit98.py): the arm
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
// dispatcher, the round-96 `cg_hbc_set_epoch` dispatcher and the
// round-97 `cg_hbc_set_century` dispatcher -- all disjoint from
// `__setcentury`, and no other dispatcher `handles` mentions it (the
// other `__setcentury` mentions are the `type_expr` guard at L7994, the
// `apply_moves` guard at L13824 and the `expr_ty` guard at L17042 --
// different functions, not this match; filtered by the exact guard text
// `is_builtin(id,"__setcentury")`, round-91 lesson). 0 `return` / 0
// `break` / `continue`; brace balance 5/5; no nested fns; no closures; no
// `process::exit`. No string-continuation lines, so no round-79 dedent
// hazard: all 4 body lines start with 12 spaces. Free identifiers all
// resolve via `super::`: type `Expr` (enum variants `Expr::Log` /
// `Expr::Str` resolve through it); `is_builtin` (re-exported from
// builtin_names.rs, as in cg_hb_isstring.rs); `format!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93, 94, 95, 96 and 97, unlike rounds 90/92 -- the
// dispatcher takes NO `id` parameter, and `handles` is the `is_builtin`
// of the original guard (not a plain `==`: the guard used `is_builtin`,
// and the semantics must stay byte-identical; round-93 lesson --
// `is_builtin` is case-insensitive and honours USER_FUNC_NAMES).
// (b) the body uses `env`, `sigs`, `strs` and `target` ZERO times (it
// only touches `args` and `out`), so -- as in rounds 94, 95, 96 and 97 --
// they are underscore-prefixed (`_env`, `_sigs`, `_strs`, `_target`) to
// keep the uniform dispatcher signature without raising the warning
// count (round-93 lesson: the `_id` precedent in cg_cell_inc.rs /
// cg_valtype.rs, round-74). `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson).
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
// needed -- the match keeps its round-75 final `Expr::Call(_, _) =>
// unreachable!(...)` arm. The single dispatch arm sits exactly where
// the arm stood (after the round-97 `hbc_set_century` dispatcher, before
// the `set` date-mask arm), so guard order is unchanged. The
// `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16206, fn L16207, per audit98.py -- the
// round-97 figures were L16208/L16209, shifted by the 2 lines round 97
// removed; re-confirmed here); a `return` in a moved body would have
// been equivalent after all; this body has 0 returns either way.
// Coverage note (round-92 lesson): the parser never builds this call --
// `SET CENTURY ON/OFF` lowers to `hbc_set_century` (L2543/L2548), so the
// arm is reached only by a direct `__setcentury(...)` call, whose
// `type_expr` guard at L7994-7998 admits zero or one literal
// Str/Log/Int/NIL argument. BOTH branches are exercised by probes on
// the before binary (all rc 0): the change branch by probe98-log-t
// (`.T.` -> mov $1,%edi + call hbc_date_set_century), probe98-log-f
// (`.F.` -> mov $0,%edi), probe98-str-off (`"OFF"` -> mov $0,%edi) and
// probe98-str-on (`"on"` -> mov $1,%edi, case-insensitive); the
// no-change branch by probe98-noarg (no argument), probe98-nil (NIL),
// probe98-int (`1`, an Int literal -> `_ => None`) and
// probe98-str-other (`"foo"`, a Str that is neither on nor off ->
// `_ => None`) -- each emitting exactly one
// `call hbc_date_get_century`, zero `call hbc_date_set_century`, and
// `mov $1,%edx`. Unlike the hbc_set_* fallbacks of rounds 94-97, the
// `_ => None` fallback here IS reachable in accepted programs (Int and
// off-list Str literals pass the L7994 guard), so it is covered, not
// merely argued unreachable. Every probe also emits
// `call hbc_date_get_century` + `mov $1,%edx` exactly once.
// 
use super::{is_builtin, CgLocal, Expr, Sig, Target};

/// True when `id` is the `__setcentury` builtin (`is_builtin`, as the guard was).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `hbc_set_century` dispatcher, before the `set` date-mask arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "__setcentury")
}

/// Codegen for `__SetCentury(...)`: the moved arm, verbatim.
pub(crate) fn cg_setcentury_builtin(args: &Vec<Expr>, _env: &[CgLocal], _sigs: &[Sig], _strs: &mut Vec<String>, out: &mut String, _target: Target) {
    out.push_str("    call hbc_date_get_century\n");
    let change=match args.first(){Some(Expr::Log(v))=>Some(*v),Some(Expr::Str(s))if s.eq_ignore_ascii_case("on")=>Some(true),Some(Expr::Str(s))if s.eq_ignore_ascii_case("off")=>Some(false),_=>None};
    if let Some(v)=change {out.push_str(&format!("    sub $16,%rsp\n    mov %rax,(%rsp)\n    mov ${},%edi\n    call hbc_date_set_century\n    mov (%rsp),%rax\n    add $16,%rsp\n",if v{1}else{0}));}
    out.push_str("    mov $1,%edx\n");
}
