// The `hb_memoread` (`hb_MemoRead(path)`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 111 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-110: the code moved
// verbatim.
// This is the single arm L15946-15952 (7 lines), confirmed by
// ~/workspace/hr-gate111/audit111.py -- the figure inherited from the
// round-110 note was exact (the L15949-15955 range in the round-110
// module header was a stale pre-splice estimate, corrected here per
// the round-109 lesson: re-verify line ranges in the tree before
// citing them).
// Separability audit (before touching anything; audit111.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"hb_memoread") => {` (round-91 lesson: the same text
// also appears in other functions -- the `type_expr` guard at L6246,
// the apply-moves guard at L13850 and the `expr_ty` guard at L16953 --
// different functions, not this match; `is_builtin` is exact
// case-insensitive equality (builtin_names.rs), so the guard cannot
// match `fread`, `fcreate`, `fopen`, `fwrite` or `freadstr`, whose own
// arms sit elsewhere).
// One dispatch arm placed exactly where it stood preserves match order
// exactly; the only earlier `Expr::Call` arms are `@dynchain`/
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
// round-109 `cg_fwrite` dispatcher and the round-110 `cg_fclose`
// dispatcher -- all disjoint from `hb_memoread`, and no other
// dispatcher `handles` mentions it. 0 `return` / 0 `break` /
// 0 `continue`; brace balance 2/2 (blanked: the `{}`-free templates
// live inside string literals and are blanked by the stateful scanner;
// the 2 real braces are the arm `{` and the `if temp {...}`); no nested
// fns; no `process::exit`; ZERO closures in the body (round-105 lesson:
// guard `||`s are not closures either, and this guard has none; the
// `matches!` in the body is a macro, round-109 lesson, not a closure).
// The arm has no multi-line string literal and no string-continuation
// lines, so no round-79 dedent hazard; all 3 `push_str` templates are
// single physical lines. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified ignoring
// braces inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-110 `cg_fclose`
// dispatcher, before the `freadstr` arm), so guard order is
// unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16101, fn L16102, per audit111.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_hb_memoread`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// The `hbc_fileio_memoread` template: audit111.py searched every
// src/*.rs and the arm itself (hbc.rs L15949) is the ONLY emitter --
// the only other mention is the runtime-linker `contains` check at
// L26908, which links `memoread_linux.s` when the template is present
// and emits nothing itself; the repo label audit
// (tools/audit_labels.py) re-confirms 0 collisions after the move.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91,
// 93-99, 101-104 and 106-110 -- the dispatcher goes WITHOUT `id`
// (round-110's inherited figure was exact). `handles` still takes
// `id: &str` (the guard needs it), but the builtin fn does not.
// (b) the body uses `args` 1, `env` 2, `sigs` 2, `strs` 1, `out` 4 and
// `target` 1 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) all 5 body lines start with exactly 12 spaces (indent histogram
// {12: 5}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing
// the dedent). The inverse check below proves 0 lines different.
// (e) `cg_value`, `expr_ty` and `is_builtin` are imported by name via
// `use super::{...}` (precedent: `cg_file` imports `cg_value` and
// `expr_ty`, `cg_fread` imports `cg_expr` and `expr_ty`, all the same
// way); `Ty` and `Expr` likewise (needed for `Ty::StrOwn` and
// `Expr::Var` in the `matches!`).
// Reachability note (verified against the `type_expr` guard at
// L6246-6250 before writing this, round-102 lesson): it admits
// `hb_memoread` only on ordinary Linux native (`CURDIR_LINUX_NATIVE`,
// set from the target only -- NOT from `--instrument`, so the arm is
// exercised in BOTH gate modes) with the decimal-local profile and
// outside macro context, and only with exactly 1 argument of type
// `Str`|`StrOwn`; the `expr_ty` guard at L16953 returns `Ty::StrOwn`.
// So `args[0]` is always present and typed, and the arm has two branch
// dimensions, both covered on the before binary BEFORE the move
// (~/workspace/hr-gate111/cov-before/, covcheck111.py, all rc 0 in
// both modes, sites classified positionally by the `hbc_freestr`
// between each `call hbc_fileio_memoread` and its `add $32,%rsp`,
// round-108 lesson):
// (1) the temp branch -- 3 sites: tests/memoread/boundary.prg L4
// (`hb_MemoRead(AllTrim(...))`) and the new probes
// ~/workspace/hr-gate111/probes/probe111-temp.prg (concatenation
// `"..."+"..."` and `AllTrim(...)`, 2 sites). The first covcheck111
// run hypothesised 7 sites for binary.prg and FAILED on it; the
// corrected count (6) was verified against the emitted .s, not
// assumed -- the mr_read body site is a Var, not a second literal.
// (2) the non-temp branch -- 11 sites: tests/memoread/binary.prg (6:
// mr_read-body Var, 4 literals, Var p), boundary.prg (2 literals),
// runtime-size.prg (1 literal) and probe111-false.prg (1 literal +
// 1 Var).
// The limit-* fixtures in tests/memoread/ fail in `type_expr` before
// codegen, so the arm never runs for them and they are not gate rows.
// The `freadstr` arm (L15948-15952 after the splice, verified in the spliced lines by move111.py -- not a pre-splice estimate) is the NEXT candidate (round 112): 5 lines, single `is_builtin(id,"freadstr")` guard, body uses `id` 0 times (dispatcher WITHOUT id), Dyn branch (`hbc_dyn_to_i64`) over `args[0]` and an `Expr::Int` literal branch over `args[1]`.
use super::{cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is `hb_memoread` -- exactly the original guard, verbatim:
/// `is_builtin(id,"hb_memoread")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_fclose` dispatcher, before the `freadstr` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"hb_memoread")
}

/// Codegen for `hb_MemoRead(path)`: the moved arm, verbatim.
/// The path is evaluated with `cg_value`; a StrOwn non-Var argument is
/// a temp and is freed with `hbc_freestr` after the call. The path
/// descriptor goes in `%rdi`/`%rsi` for `hbc_fileio_memoread`, which
/// returns the file contents as a StrOwn in `%rax`/`%rdx`.
pub(crate) fn cg_hb_memoread_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let a=&args[0];let temp=expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_));
    cg_value::cg_value(a,env,sigs,strs,out,target);
    out.push_str("    sub $32,%rsp\n    mov %rax,(%rsp)\n    mov %rax,%rdi\n    mov %rdx,%rsi\n    call hbc_fileio_memoread\n    mov %rax,8(%rsp)\n    mov %rdx,16(%rsp)\n");
    if temp {out.push_str("    mov (%rsp),%rdi\n    call hbc_freestr\n");}
    out.push_str("    mov 8(%rsp),%rax\n    mov 16(%rsp),%rdx\n    add $32,%rsp\n");
}
