// The `fwrite` (`FWrite(handle, string)`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 109 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-108: the code moved
// verbatim.
// This is the single arm L15942-15951 (10 lines), confirmed by
// ~/workspace/hr-gate109/audit109.py -- the figure inherited from the
// round-108 note was exact (the L15948-15957 range in the round-108
// module header was a stale pre-splice estimate, corrected here).
// Separability audit (before touching anything; audit109.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"fwrite") => {` (round-91 lesson: the same text also
// appears in other functions -- the `type_expr` guard at L6252/L6256
// and the `expr_ty` guard at L16967 -- different functions, not this
// match; `is_builtin` is exact case-insensitive equality
// (builtin_names.rs), so the guard cannot match `fread`, `fcreate`,
// `fopen`, `fclose`, `freadstr` or `hb_memoread`, whose own arms sit
// elsewhere).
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
// dispatcher and the round-108 `cg_fcreate_fopen` dispatcher -- all
// disjoint from `fwrite`, and no other dispatcher `handles` mentions
// it. 0 `return` / 0 `break` / 0 `continue`; brace balance 3/3
// (blanked: the `{}`-free templates live inside string literals and
// are blanked by the stateful scanner; the 3 real braces are the arm
// `{`, the Dyn `if {...}` and the temp `if {...}`); no nested fns; no
// `process::exit`; ZERO closures in the body -- the single `matches!`
// in the temp line is a macro, not a closure (round-105 lesson: guard
// `||`s are not closures either, and this guard has none).
// The arm has no multi-line string literal and no string-continuation
// lines, so no round-79 dedent hazard; all three `push_str` templates
// are single physical lines. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified ignoring
// braces inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-108
// `cg_fcreate_fopen` dispatcher, before the `fclose` arm), so guard
// order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16112, fn L16113, per audit109.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_fwrite` has
// no double underscore, so no round-98 `non_snake_case` hazard. The
// `hbc_fileio_write` template: audit109.py searched every src/*.rs and
// the arm itself (hbc.rs L15948) is the ONLY `hbc_fileio_write` mention
// in the whole tree -- no other template can collide with it; the repo
// label audit (tools/audit_labels.py) re-confirms 0 collisions after
// the move.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91,
// 93-99, 101-104 and 106-107 -- the dispatcher goes WITHOUT `id`
// (round-108's inherited figure was exact). `handles` still takes
// `id: &str` (the guard needs it), but the builtin fn does not.
// (b) the body uses `args` 3, `env` 4, `sigs` 4, `strs` 2, `out` 7 and
// `target` 2 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) all 8 body lines start with exactly 12 spaces (indent histogram
// {12: 8}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing
// the dedent). The inverse check below proves 0 lines different.
// (e) `cg_expr`, `cg_value`, `expr_ty` and `is_builtin` are imported
// by name via `use super::{...}` (precedent: `cg_fread` imports
// `cg_expr` and `expr_ty`, `cg_file` imports `cg_value` and
// `expr_ty`, all the same way); `Ty` and `Expr` likewise (needed for
// `Ty::Dyn` / `Ty::StrOwn` / `Expr::Var`).
// Reachability note (verified against the `type_expr` guard at
// L6250-6263 before writing this, round-102 lesson): it admits
// `fwrite` only on ordinary Linux native (`CURDIR_LINUX_NATIVE`, set
// from the target only -- NOT from `--instrument`, so the arm is
// exercised in BOTH gate modes) and only with exactly 2 arguments:
// arg0 an `I64` handle or a `Dyn` variable (runtime-checked via
// `hbc_dyn_to_i64`), arg1 a typed string (`Str` or `StrOwn`); the
// `expr_ty` guard at L16967 returns `Ty::I64`. So `args[0]` and
// `args[1]` are always present and typed, and the arm has two branch
// dimensions, both covered on the before binary BEFORE the move
// (~/workspace/hr-gate109/cov-before/, covcheck109.py, all rc 0 in
// both modes, sites classified positionally by the `hbc_freestr`
// right after each `call hbc_fileio_write`, round-108 lesson):
// (1) the Dyn-handle branch -- the new probe
// ~/workspace/hr-gate109/probes/probe109-dyn.prg (`LOCAL h,s:="hello"`,
// `h:=-1`, `? FWrite(h,s)`, probe106-dyn pattern) emits exactly 1
// `call hbc_dyn_to_i64` for its 1 `call hbc_fileio_write` in both
// modes (no fixture has a Dyn handle: every fixture handle comes
// from `FCreate`/`FOpen`, an `Int` literal, or `Handle(a)` returning
// -1); (2) the `temp` branch -- a `StrOwn` NON-`Var` second argument
// (the `"abc"+Chr(0)+"def"` concatenation in
// tests/fileio-linux/programs/basic.prg, the concatenation in
// consumption.prg, `Upper("abc")` in ownership.prg) emits the
// `hbc_freestr` after the write; the no-`freestr` path -- string
// literals (`FWrite(-1,"a")` in basic.prg, `"new"`/`"x"` in
// paths.prg), a `Var` holding a `StrOwn` (`FWrite(h,s)` in bounds.prg),
// and a user function returning `Ty::Str` (`FWrite(Handle(a),Text(b))`
// in effects.prg -- `Text` returns a literal, so `temp` is false;
// the expectation was verified against the emitted .s, not assumed).
// The reject cases in tests/fileio-linux/reject/ fail in `type_expr`
// before codegen, so the arm never runs for them and they are not
// gate rows.
// The `fclose` arm (L15952-15956 before the splice) is the NEXT
// candidate (round 110): 5 lines, single `is_builtin(id,"fclose")`
// guard, body uses `id` 0 times (dispatcher WITHOUT id), Dyn handle
// branch via `hbc_dyn_to_i64`.
use super::{cg_expr, cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is `fwrite` -- exactly the original guard, verbatim:
/// `is_builtin(id,"fwrite")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_fcreate_fopen` dispatcher, before the `fclose` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"fwrite")
}

/// Codegen for `FWrite(handle, string)`: the moved arm, verbatim.
/// The handle is evaluated with `cg_expr` (a `Dyn` variable is
/// converted with `hbc_dyn_to_i64`); the string is evaluated with
/// `cg_value` and a temporary `StrOwn` result (non-`Var`) is freed
/// with `hbc_freestr` after the write. The byte count comes back in
/// `%rax` with `%rdx` cleared.
pub(crate) fn cg_fwrite_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(&args[0],env,sigs,strs,out,target);
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");}
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n");
    if expr_ty::expr_ty(&args[1],env,sigs)==Ty::Dyn {
        cg_value::cg_value(&args[1],env,sigs,strs,out,target);
        out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_fileio_write_dyn_data\n    mov %rax, 24(%rsp)\n");
        super::cg_dyn_stack_release::cg_dyn_stack_release(out,8,false);
        out.push_str("    mov 24(%rsp), %rax\n    xor %edx, %edx\n    add $32, %rsp\n");
        return;
    }
    let a=&args[1];let temp=expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_));
    cg_value::cg_value(a,env,sigs,strs,out,target);
    out.push_str("    mov %rax, 8(%rsp)\n    mov %rax, %rsi\n    mov (%rsp), %rdi\n    call hbc_fileio_write\n    mov %rax, 16(%rsp)\n");
    if temp {out.push_str("    mov 8(%rsp), %rdi\n    call hbc_freestr\n");}
    out.push_str("    mov 16(%rsp), %rax\n    xor %edx, %edx\n    add $32, %rsp\n");
}
