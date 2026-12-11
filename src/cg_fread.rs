// The `fread` (`FRead(handle, @buffer, count)`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 106 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-105: the code moved
// verbatim.
// This is the single arm L15936-15942 (7 lines), confirmed by
// ~/workspace/hr-gate106/audit106.py -- the figure inherited from the
// round-105 note was exact.
// Separability audit (before touching anything; audit106.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"fread") => {` (round-91 lesson: the same text also
// appears in another function -- the `type_expr` guard at L6222 --
// a different function, not this match; `is_builtin` is exact
// case-insensitive equality (builtin_names.rs), so the guard cannot
// match `freadstr`, whose own arm sits at L15977). One dispatch arm
// placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arms are `@dynchain`/`@dynchain_d`
// (disjoint ids), the dbf-result dispatcher (dbf names), `iif`, the
// round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the
// `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
// (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64),
// `hb_ntos` (F64) and `hb_ntos` (Dyn), the round-83 `hb_cstr`
// dispatcher, the `str`/`hb_ntos` arm, the round-84 `cg_substr`
// dispatcher, the round-85 `cg_padr` dispatcher, the round-86
// `cg_hb_atokens` dispatcher, the round-87 `cg_hb_jsonencode`
// dispatcher, the round-88 `cg_hb_jsondecode` dispatcher, the
// round-89 `cg_ctod` dispatcher, the round-90 `cg_hb_flink`
// dispatcher, the round-91 `cg_transform` dispatcher, the round-92
// `cg_hb_sha1` dispatcher, the round-93 `cg_hrbase_wait` dispatcher,
// the round-94 `cg_hbc_set_decimals` dispatcher, the round-95
// `cg_hbc_set_datefmt` dispatcher, the round-96 `cg_hbc_set_epoch`
// dispatcher, the round-97 `cg_hbc_set_century` dispatcher, the
// round-98 `cg_setcentury` dispatcher, the round-99 `cg_set_date_mask`
// dispatcher, the round-100 `cg_hbc_set_fixed` dispatcher, the
// round-101 `cg_set` dispatcher, the round-102 `cg_setcursor`
// dispatcher, the round-103 `cg_inkey` dispatcher, the round-104
// `cg_dirmake` dispatcher and the round-105 `cg_file` dispatcher --
// all disjoint from `fread`, and no other dispatcher `handles`
// mentions it. 0 `return` / 0 `break` / 0 `continue`; brace balance
// 5/5; no nested fns; no `process::exit`; exactly ONE closure in the
// body, `|v|v.name==*vn` in `env.iter().rev().find(...)` -- it uses
// only its parameter `v` and `vn`, a local bound on the previous line
// INSIDE the moved body, so it captures nothing from
// `cg_expr_inner`'s scope and moves verbatim (round-103 lesson,
// audited explicitly by audit106.py). The `Dyn` marker is a one-line
// `if expr_ty(...)==Ty::Dyn {out.push_str(...)}` (L15938), with no
// return / process::exit. The arm has no multi-line string literal
// and no string-continuation lines, so no round-79 dedent hazard.
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner). The arm
// has a guard, so no final `unreachable!` arm is needed -- the match
// keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)`
// arm. The single dispatch arm sits exactly where the arm stood
// (after the round-105 `cg_file` dispatcher, before the `dispbox`
// arm), so guard order is unchanged. The `cg_expr_inner` match DOES
// close as the last statement of the function (match closes L16125,
// fn L16126, per audit106.py) -- moot here anyway, since the body
// has 0 returns. The name `cg_fread` has no double underscore, so no
// round-98 `non_snake_case` hazard.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91,
// 93-105 -- the dispatcher takes NO `id` parameter at all
// (round-74/82 lesson: a dispatcher parameter the body never uses
// raises the warning count). `handles` is a ONE-parameter
// `handles(id: &str) -> bool` preserving the plain
// `is_builtin(id,"fread")` guard exactly (round-93 lesson: the guard
// uses `is_builtin`, not plain `==`, and `handles` must keep its
// exact semantics). The dispatch arm passes only `id` to `handles`.
// (b) the body uses `args` 4 times, `env` 3, `sigs` 2, `strs` 1,
// `out` 3 and `target` 1 time, so NONE of them carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) all body lines start with exactly 12 spaces (indent histogram
// {12: 5}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing
// the dedent). The inverse check below proves 0 lines different.
// Reachability note (verified against the `type_expr` guard at
// L6222-6236 before writing this, round-102 lesson): it admits
// `fread` with exactly three arguments; handle I64 or a Dyn Var;
// buffer `@owned_local_string` (ByRef, StrOwn, not byref/ro/static,
// not a module binding); count a literal Int in 0..1048576. So the
// `if let Expr::Int(n)` else-branch (emit nothing) is unreachable in
// admitted code, and `unreachable!("checked")` / `.expect("checked")`
// move verbatim -- both are guaranteed by `type_expr`, which rejects
// a non-ByRef buffer and looks the variable up in `env` first. The
// two code paths are therefore: I64 handle (plain `cg_expr`, no dyn
// call) and Dyn handle Var (`call hbc_dyn_to_i64`), then the read
// call with `mov $n, %edx`. Both paths are exercised by fixtures
// already in the gate list plus one new probe (round-92 lesson,
// verified on the before binary BEFORE the move):
// tests/fread-linux/programs/contract.prg (4x `hbc_fileio_read`, I64
// handle), edge.prg (5x), boundary.prg (43x), copy.prg (5x),
// order.prg (1x) and ownership.prg (4x) -- 62 `FRead` calls, all
// with I64 handles -- plus probe106-dyn in
// ~/workspace/hr-gate106/probes/ (Dyn handle Var: `LOCAL h` then
// `h:=-1`, 1x `call hbc_dyn_to_i64` immediately followed by the
// `hbc_fileio_read` call sequence, rc 0 in both modes). The 65
// `hbc_dyn_to_i64` calls in boundary.prg's .s come from other arms
// (Dyn literal materialisation in `?` output items), not from
// `FRead` -- the probe's adjacency check is what pins the fread
// Dyn branch. The reject fixtures nested-array.prg / nested-hash.prg
// exercise the `type_expr` rejection before codegen. There are no
// Windows branches in this arm, so no round-104 Windows-verbatim
// caveat applies.
use super::{cg_expr, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `fread` builtin -- exactly the original guard,
/// verbatim: `is_builtin(id,"fread")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_file` dispatcher, before the `dispbox` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"fread")
}

/// Codegen for `FRead(handle, @buffer, count)`: the moved arm, verbatim.
/// A Dyn handle variable is converted with `hbc_dyn_to_i64` first; the
/// buffer is an owned local string (`@var`, looked up in `env`); the
/// literal count goes in `%edx` and the call is `hbc_fileio_read`.
pub(crate) fn cg_fread_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(&args[0],env,sigs,strs,out,target);
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");}
    let vn=if let Expr::ByRef(v)=&args[1] {v} else {unreachable!("checked")};
    let v=env.iter().rev().find(|v|v.name==*vn).expect("checked");
    if let Expr::Int(n)=&args[2] {out.push_str(&format!("    mov %rax, %rdi\n    mov -{}(%rbp), %rsi\n    mov -{}(%rbp), %r8\n    mov ${}, %edx\n    call hbc_fileio_read\n",v.off,v.off-8,n));}
}
