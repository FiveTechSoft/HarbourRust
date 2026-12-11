// The `freadstr` (`FReadStr(handle, count)`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 112 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-111: the code moved
// verbatim.
// This is the single arm L15948-15952 (5 lines), confirmed by
// ~/workspace/hr-gate112/audit112.py -- the figure inherited from the
// round-111 note was exact.
// Separability audit (before touching anything; audit112.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"freadstr") => {` (round-91 lesson: the same text
// also appears in other functions -- the `type_expr` guard at L6255,
// L6265 and L6266 and the `expr_ty` guard at L16949 -- different
// functions, not this match; `is_builtin` is exact case-insensitive
// equality (builtin_names.rs), so the guard cannot match `fread`,
// `fcreate`, `fopen` or `fwrite`, whose own arms/dispatchers sit
// elsewhere, and no other dispatcher's `handles` mentions
// `freadstr`).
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
// round-109 `cg_fwrite` dispatcher, the round-110 `cg_fclose`
// dispatcher and the round-111 `cg_hb_memoread` dispatcher -- all
// disjoint from `freadstr`. 0 `return` / 0 `break` / 0 `continue`;
// brace balance 3/3 (blanked: the `{}`-free template lives inside a
// string literal and is blanked by the stateful scanner; the 3 real
// braces are the arm `{`, the single-line Dyn `if {...}` and the
// single-line `if let ... {...}`); no nested fns; no `process::exit`;
// ZERO closures in the body (the guard has no `||` either, round-105
// lesson; the body has no `matches!` at all).
// The arm has no multi-line string literal and no string-continuation
// lines, so no round-79 dedent hazard; the `format!` template is a
// single physical line. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified ignoring
// braces inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-111
// `cg_hb_memoread` dispatcher, before the `cg_str_builtins`
// dispatcher), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16096, fn L16097, per audit112.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_freadstr`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// The `hbc_fileio_readstr` template: audit112.py searched every
// src/*.rs and the arm itself (hbc.rs L15951) is the ONLY mention in
// the whole tree -- there is no runtime-linker `contains` check for it
// (unlike `hbc_fileio_memoread` in round 111); the repo label audit
// (tools/audit_labels.py) re-confirms 0 collisions after the move.
// (Audit-script caveat, noted not hidden: the blanked-text branch
// marker check in audit112.py reports `hbc_fileio_readstr` MISSING
// because the template lives inside a `format!` string literal that
// the stateful scanner blanks; the raw span line L15951 confirms it
// is present.)
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91,
// 93-99, 101-104 and 106-111 -- the dispatcher goes WITHOUT `id`.
// `handles` still takes `id: &str` (the guard needs it), but the
// builtin fn does not.
// (b) the body uses `args` 3, `env` 2, `sigs` 2, `strs` 1, `out` 3 and
// `target` 1 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) all 3 body lines start with exactly 12 spaces (indent histogram
// {12: 3}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing
// the dedent). The inverse check below proves 0 lines different.
// (e) `cg_expr`, `expr_ty` and `is_builtin` are imported by name via
// `use super::{...}` (precedent: `cg_fclose` imports `cg_expr` and
// `expr_ty`, `cg_fwrite` imports `cg_expr`, `cg_value` and `expr_ty`,
// all the same way); `Ty` and `Expr` likewise (needed for `Ty::Dyn`
// and `Expr::Int`).
// Reachability note (verified against the `type_expr` guard at
// L6253-6266 before writing this, round-102 lesson): it admits
// `freadstr` only on ordinary Linux native (`CURDIR_LINUX_NATIVE`,
// set from the target only -- NOT from `--instrument`, so the arm is
// exercised in BOTH gate modes), with exactly 2 arguments; `args[0]`
// must be `I64` or a Dyn `Var` (L6259-6260: the Dyn exception applies
// only to `i==0` and `Expr::Var`); `args[1]` must be an `Expr::Int`
// literal in 1..1048576 (L6265); the `expr_ty` guard at L16949 returns
// `Ty::StrOwn`. So `args[0]` and `args[1]` are always present and
// typed, and the arm has two branch dimensions, both covered on the
// before binary BEFORE the move (~/workspace/hr-gate112/cov-before/,
// covcheck112.py, all rc 0 in both modes, sites classified
// positionally by the `call hbc_dyn_to_i64` immediately before the
// `mov %rax, %rdi` of each `call hbc_fileio_readstr`, round-108
// lesson -- 37 sites in total):
// (1) the Dyn branch -- 26 sites: tests/fileio-linux/programs/paths.prg
// (3), tests/flink-linux/programs/io-state.prg (1: `h:=r`, both Dyn),
// tests/fread-linux/programs/boundary.prg (21) and the new probe
// ~/workspace/hr-gate112/probes/probe112-dyn.prg (1: `LOCAL h, s :=
// "hello"`, `h:=-1`). The first covcheck112 run hypothesised
// io-state [False, False] and boundary all-False and FAILED on both;
// the corrected counts were verified against the emitted .s, not
// assumed -- a `LOCAL h` with no initializer is Dyn and assignments
// (`h:=FCreate(...)`, `h:=FOpen(...)`, `h:=r`) do NOT narrow it
// (round-110 lesson, re-confirmed here).
// (2) the non-Dyn branch -- 11 sites: tests/fileio-linux/programs/
// basic.prg (3, incl. the literal `FReadStr(-1,7)`), bounds.prg (2),
// consumption.prg (3), ownership.prg (2) and io-state.prg (1: the
// literal `FReadStr(-1,1)`).
// The `if let Expr::Int(v)=&args[1]` branch always matches in
// admitted programs: the `type_expr` guard (L6265) rejects any
// non-literal count before codegen, so the no-emit fallthrough is
// unreachable via `type_expr` and has no probe; the code still moves
// verbatim, so the semantics are preserved regardless.
// The next inline arm after the splice is L15955-15958 (verified in the spliced lines by move112.py -- not a pre-splice estimate): `Expr::Call(id, args) if is_output_call(id) => {` -- the NEXT candidate (round 113); audit its separability (return/break/continue, closures, id uses, branch coverage) before moving it.
use super::{cg_expr, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is `freadstr` -- exactly the original guard, verbatim:
/// `is_builtin(id,"freadstr")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_hb_memoread` dispatcher, before the `cg_str_builtins`
/// dispatcher).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"freadstr")
}

/// Codegen for `FReadStr(handle, count)`: the moved arm, verbatim.
/// The handle is evaluated with `cg_expr`; a Dyn handle is converted
/// with `hbc_dyn_to_i64` first. The count is an `Expr::Int` literal
/// (guaranteed by `type_expr`, see the header); the handle goes in
/// `%rdi` and the count in `%esi` for `hbc_fileio_readstr`, which
/// returns the bytes read as a StrOwn in `%rax`/`%rdx`.
pub(crate) fn cg_freadstr_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(&args[0],env,sigs,strs,out,target);
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");}
    if let Expr::Int(v)=&args[1] {out.push_str(&format!("    mov %rax, %rdi\n    mov ${}, %esi\n    call hbc_fileio_readstr\n",v));}
}
