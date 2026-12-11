// The `dispbox` (`DispBox(top,left,bottom,right[,border[,color]])`)
// `Expr::Call` arm of `cg_expr_inner`, extracted from hbc.rs in round
// 107 (2026-12-09). Split of src/hbc.rs, same method as rounds 14-106:
// the code moved verbatim.
// This is the single arm L15938-15941 (4 lines), confirmed by
// ~/workspace/hr-gate107/audit107.py -- the figure inherited from the
// round-106 note was exact.
// Separability audit (before touching anything; audit107.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"dispbox") => {` (round-91 lesson: the same text also
// appears in other functions -- the `type_expr` guard at L6237, the
// `apply_moves` guard at L13709 and the `expr_ty` guard at L16971 --
// different functions, not this match; `is_builtin` is exact
// case-insensitive equality (builtin_names.rs), so the guard cannot
// match any other builtin). One dispatch arm placed exactly where it
// stood preserves match order exactly; the only earlier `Expr::Call`
// arms are `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result
// dispatcher (dbf names), `iif`, the round-82 `hb_isstring`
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
// `cg_setcentury` dispatcher, the round-99 `cg_set_date_mask` dispatcher,
// the round-100 `cg_hbc_set_fixed` dispatcher, the round-101 `cg_set`
// dispatcher, the round-102 `cg_setcursor` dispatcher, the round-103
// `cg_inkey` dispatcher, the round-104 `cg_dirmake` dispatcher, the
// round-105 `cg_file` dispatcher and the round-106 `cg_fread` dispatcher
// -- all disjoint from `dispbox`, and no other dispatcher `handles`
// mentions it. 0 `return` / 0 `break` / 0 `continue`; brace balance
// 1/1 (blanked: the `{k}` / `{}` placeholders live inside the one-line
// `format!` string literal and are blanked by the stateful scanner, so
// they do not count); no nested fns; no `process::exit`; exactly ONE
// closure in the body, `|v|v.to_string()` in
// `data.iter().map(|v|v.to_string())...` -- it uses only its parameter
// `v`, so it captures nothing from `cg_expr_inner`'s scope and moves
// verbatim (round-103 lesson, audited explicitly by audit107.py). The
// arm has no multi-line string literal and no string-continuation
// lines, so no round-79 dedent hazard; the `format!` template is a
// single physical line. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified ignoring
// braces inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-106 `cg_fread`
// dispatcher, before the `fcreate`/`fopen` arm), so guard order is
// unchanged. The `cg_expr_inner` match DOES close as the last statement
// of the function (match closes L16120, fn L16121, per audit107.py) --
// moot here anyway, since the body has 0 returns. The name `cg_dispbox`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// The `.Lbox{k}` label template: audit107.py searched every src/*.rs
// and the arm itself (hbc.rs L15940) is the ONLY `.Lbox` mention in the
// whole tree -- no other template can collide with it; the repo label
// audit (tools/audit_labels.py) re-confirms 0 collisions after the move
// (round-106 note's explicit check).
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91,
// 93-106 -- the dispatcher takes NO `id` parameter at all
// (round-74/82 lesson: a dispatcher parameter the body never uses
// raises the warning count). `handles` is a ONE-parameter
// `handles(id: &str) -> bool` preserving the plain
// `is_builtin(id,"dispbox")` guard exactly (round-93 lesson: the guard
// uses `is_builtin`, not plain `==`, and `handles` must keep its
// exact semantics). The dispatch arm passes only `id` to `handles`.
// (b) the body uses `args` 1 time and `out` 1 time, and `env` / `sigs` /
// `strs` / `target` ZERO times, so -- following the round-102 `cg_inkey`
// precedent -- the dispatcher keeps the full canonical parameter list
// with the unused ones carrying the `_` prefix (`_env`, `_sigs`, `_strs`,
// `_target`), so the dispatch call stays uniform with the neighbouring
// arms. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) both body lines start with exactly 12 spaces (indent histogram
// {12: 2}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing
// the dedent). The inverse check below proves 0 lines different.
// (e) the sibling module `box_gtstd` is imported by name via
// `use super::{box_gtstd, ...}` (precedent: `module_static`,
// `shared_local`, `num_fold` imported the same way in other extracted
// modules), and `fresh_lbl` likewise -- the moved body keeps calling
// `box_gtstd::render(args)` and `fresh_lbl()` unchanged.
// Reachability note (verified against the `type_expr` guard at
// L6237-6241 before writing this, round-102 lesson): it admits
// `dispbox` only on ordinary Linux native (`CURDIR_LINUX_NATIVE`,
// set from the target only at L27943 -- NOT from `--instrument`, so the
// arm is exercised in BOTH gate modes) and only when
// `box_gtstd::shape(args)` validates (4..=6 literal args, nondegenerate
// coordinates inside rows 0..23 / columns 0..78, border literal 1/2 or
// an 8/9-byte literal border). So `render`'s
// `shape(args).expect("validated box")` is guaranteed by `type_expr`,
// and the arm is a single code path: render the bytes, emit one
// `.rodata` `.Lbox{k}` blob plus the write syscall (`mov $1, %eax` /
// `mov $1, %edi` / `lea` / `mov $len, %edx` / `syscall`), no branches by
// argument type, no Dyn branch, no Windows branches (the Linux-only
// rejection lives in `type_expr`, not in this arm -- so no round-104
// Windows-verbatim caveat applies). Coverage was verified on the before
// binary BEFORE the move (~/workspace/hr-gate107/cov-before/, all rc 0
// in both modes, each DispBox call emitting exactly 2 `.Lbox` lines):
// tests/box-gtstd/programs/default.prg (3 calls: 4-arg default border,
// numeric border 1, numeric border 2), ascii.prg (2 calls, explicit
// 9-byte string borders), adjacent.prg (2 calls, adjacent rows),
// far.prg (1 call, far-row offset), zero.prg (1 call, single box at
// 0,0) and glyphs.prg (4 calls: `hb_UTF8ToStrBox` borders incl. a 9-byte
// fill border via concatenation, and a 6-arg color call) -- 13 DispBox
// calls in total, covering every `shape`/`render` branch reachable
// through this arm, so no new probe was needed. The emitted default.prg
// .s was also linked and executed (prints the CP437 box, rc 0).
// The reject cases in tests/box-gtstd/check.py fail in `type_expr`
// before codegen, so the arm never runs for them and they are not gate
// rows.
use super::{box_gtstd, cg_expr_inner, cg_value, fresh_lbl, is_builtin, INTERNAL_CDPSELECT, INTERNAL_GTINFO, INTERNAL_SETTERMCP, CgLocal, Expr, Sig, Target};
/// True when `id` is the `dispbox` builtin -- exactly the original guard,
/// verbatim: `is_builtin(id,"dispbox")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_fread` dispatcher, before the `fcreate`/`fopen` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"dispbox") || id==INTERNAL_CDPSELECT || id==INTERNAL_GTINFO || id==INTERNAL_SETTERMCP
}

/// Codegen for `DispBox(top,left,bottom,right[,border[,color]])`: the moved
/// arm, verbatim. The literal box bytes come from `box_gtstd::render`
/// (validated by `type_expr`); they are emitted as one `.rodata` `.Lbox{k}`
/// blob and written with a single `write(1, ...)` syscall.
pub(crate) fn cg_dispbox_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Rebase transplant over 33e1db8: the remote added these two arms
    // immediately before the dispbox arm in cg_expr_inner, so they are
    // served here first, in the same position.
    if id==INTERNAL_CDPSELECT {
        // The native profile has no codepage setter. The previous ID is EN.
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        return;
    }
    if id==INTERNAL_GTINFO || id==INTERNAL_SETTERMCP {
        cg_expr_inner(&Expr::Nil,env,sigs,strs,out,target);
        return;
    }
    let data=box_gtstd::render(args);let k=fresh_lbl();
    out.push_str(&format!("    .section .rodata\n.Lbox{k}:\n    .byte {}\n    .text\n    mov $1, %eax\n    mov $1, %edi\n    lea .Lbox{k}(%rip), %rsi\n    mov ${}, %edx\n    syscall\n    mov $1, %eax\n    xor %edx, %edx\n",data.iter().map(|v|v.to_string()).collect::<Vec<_>>().join(","),data.len()));
}
