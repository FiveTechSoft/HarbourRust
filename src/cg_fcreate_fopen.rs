// The `fcreate`/`fopen` (`FCreate(path)` / `FOpen(path)`) `Expr::Call`
// arm of `cg_expr_inner`, extracted from hbc.rs in round 108
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-107:
// the code moved verbatim.
// This is the single arm L15940-15947 (8 lines), confirmed by
// ~/workspace/hr-gate108/audit108.py -- the figure inherited from the
// round-107 note was exact.
// Separability audit (before touching anything; audit108.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact COMPOUND guard text
// `is_builtin(id,"fcreate") || is_builtin(id,"fopen") => {`
// (round-91 lesson: the same text also appears in other functions --
// the `type_expr` guard at L6249/L6255, the `apply_moves` guard at
// L13848 and the `expr_ty` guard at L16973 -- different functions, not
// this match; `is_builtin` is exact case-insensitive equality
// (builtin_names.rs), so the guard cannot match `fread`, `fwrite`,
// `fclose`, `freadstr` or `hb_memoread`, whose own arms sit elsewhere).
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
// the round-106 `cg_fread` dispatcher and the round-107 `cg_dispbox`
// dispatcher -- all disjoint from `fcreate`/`fopen`, and no other
// dispatcher `handles` mentions them. 0 `return` / 0 `break` /
// 0 `continue`; brace balance 4/4 (blanked: the `{}` placeholder lives
// inside the one-line `format!` string literal and is blanked by the
// stateful scanner, while `{578}` / `{0}` are real code braces of the
// inline `if`); no nested fns; no `process::exit`; ZERO closures in
// the body -- the single `||` the whole-span scan reports is the
// guard's logical OR (round-105 lesson: guard `||`s are not closures,
// and they are counted only because the span includes the guard line).
// The arm has no multi-line string literal and no string-continuation
// lines, so no round-79 dedent hazard; both `push_str` templates are
// single physical lines. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified ignoring
// braces inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-107 `cg_dispbox`
// dispatcher, before the `fwrite` arm), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16118, fn L16119, per audit108.py) -- moot
// here anyway, since the body has 0 returns. The name
// `cg_fcreate_fopen` has no double underscore, so no round-98
// `non_snake_case` hazard. The `hbc_fileio_open` template: audit108.py
// searched every src/*.rs and the arm itself (hbc.rs L15944) is the
// ONLY `hbc_fileio_open` mention in the whole tree -- no other template
// can collide with it; the repo label audit (tools/audit_labels.py)
// re-confirms 0 collisions after the move.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` EXACTLY ONCE (L15944:
// `if is_builtin(id,"fcreate"){578}else if let Some(Expr::Int(v))=args.get(1) {v.parse::<i64>().unwrap_or(0)}else{0}`), so -- like rounds 90,
// 92, 100 and 105 -- the dispatcher DOES take `id: &str` (it is not
// cloned, so `&str`, not `&String` -- round-75 lesson). `handles` is a
// ONE-parameter `handles(id: &str) -> bool` preserving the COMPOUND
// guard `is_builtin(id,"fcreate") || is_builtin(id,"fopen")`
// character by character, with NO added parentheses (round-54 lesson:
// parenthesised guards trip `unused_parens` in `if` position; the
// round-105 `cg_file` precedent keeps a compound `||` guard verbatim
// in `handles`). The dispatch arm passes `id` to both `handles` and
// the builtin fn.
// (b) the body uses `args` 1, `env` 2, `sigs` 2, `strs` 1, `out` 5 and
// `target` 1 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) all 6 body lines start with exactly 12 spaces (indent histogram
// {12: 6}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing
// the dedent). The inverse check below proves 0 lines different.
// (e) `cg_value`, `expr_ty` and `is_builtin` are imported by name via
// `use super::{...}` (precedent: `cg_file` imports `cg_value` and
// `expr_ty`, `cg_fread` imports `expr_ty`, all the same way); `Ty`
// and `Expr` likewise (needed for `Ty::StrOwn` / `Expr::Var`).
// Reachability note (verified against the `type_expr` guard at
// L6249-6263 before writing this, round-102 lesson): it admits
// `fcreate`/`fopen` only on ordinary Linux native
// (`CURDIR_LINUX_NATIVE`, set from the target only -- NOT from
// `--instrument`, so the arm is exercised in BOTH gate modes) and only
// with exactly 1 argument of type `Str` or `StrOwn` (the `expr_ty`
// guard at L16973 returns `Ty::I64` for both). So `args[0]` is always
// present and typed, and the arm has three branch dimensions, all
// covered on the before binary BEFORE the move
// (~/workspace/hr-gate108/cov-before/, covcheck108.py, all rc 0 in
// both modes, sites classified positionally by the preceding
// `mov $578/%edx` vs `mov $0, %edx` and by the `hbc_freestr` right
// after the `mov %rax, 8(%rsp)` store): (1) the open-mode flag --
// `fcreate` emits `mov $578, %edx`, `fopen` emits `mov $0, %edx`;
// (2) the `temp` branch -- a `StrOwn` NON-`Var` argument
// (`FCreate(Lower("OWN.DAT"))` in tests/fileio-linux/programs/
// ownership.prg, `FCreate(Replicate("a",4097))` in bounds.prg) emits
// the `hbc_freestr` after the open; (3) the no-`freestr` path --
// string literals (basic.prg, paths.prg), a `Var` holding a `StrOwn`
// (`FCreate(s)` in paths.prg, where `s := "probe"+Chr(0)+"ignored"`),
// and a user function returning `Ty::Str` (`FCreate(PathName(c))` in
// effects.prg -- `PathName` is a user fn returning a literal, so
// `temp` is false; the first covcheck expectation for it was wrong
// and was corrected against the emitted .s, not assumed). No new
// probe was needed: the 6 tests/fileio-linux/programs/*.prg fixtures
// (basic, bounds, consumption, effects, ownership, paths) plus
// tests/memoread/binary.prg (1 `FOpen`, plus a second
// `hbc_fileio_open` site from another arm -- `mov $2048,%edx` +
// `mov %rax,%r12` -- which the positional check excludes as
// OTHER-ARM) and the fread/flink fixtures already in the gate list
// cover every branch. The reject cases in tests/fileio-linux/reject/
// fail in `type_expr` before codegen, so the arm never runs for them
// and they are not gate rows.
// The `fwrite` arm (now L15942-15951, after the splice) is the NEXT
// candidate (round 109):
// 10 lines, single `is_builtin(id,"fwrite")` guard, body uses `id` 0
// times (dispatcher WITHOUT id), Dyn handle branch via
// `hbc_dyn_to_i64`.
use super::{cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is `fcreate` or `fopen` -- exactly the original
/// compound guard, verbatim, no added parentheses:
/// `is_builtin(id,"fcreate") || is_builtin(id,"fopen")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_dispbox` dispatcher, before the `fwrite` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"fcreate") || is_builtin(id,"fopen")
}

/// Codegen for `FCreate(path)` / `FOpen(path)`: the moved arm, verbatim.
/// The path is evaluated with `cg_value`; a temporary `StrOwn` result
/// (non-`Var`) is freed with `hbc_freestr` after the open. The open-mode
/// flag passed in `%edx` is 578 for `fcreate`, 0 for `fopen`; the
/// handle comes back in `%rax` with `%rdx` cleared. The checker admits a
/// two-argument FOpen only when its second operand folds to mode 2,
/// which maps to Linux O_RDWR without create, truncate or sharing flags.
/// FCreate with an explicit zero attribute uses the same flags as before.
pub(crate) fn cg_fcreate_fopen_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id,"fcreate") && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    call hbc_fileio_create_dyn_path\n");
        return;
    }
    let a=&args[0]; let temp=expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_));
    cg_value::cg_value(a,env,sigs,strs,out,target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
    if is_builtin(id,"fopen") && args.len()==2 && !matches!(&args[1],Expr::Int(_)) {
        out.push_str("    mov %rdx, 16(%rsp)\n");
        cg_value::cg_value(&args[1],env,sigs,strs,out,target);
        out.push_str("    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 16(%rsp), %rsi\n    call hbc_fileio_open_mode\n    mov %rax, 8(%rsp)\n");
    } else {
        out.push_str(&format!("    mov ${}, %edx\n    call {}\n    mov %rax, 8(%rsp)\n",if is_builtin(id,"fcreate"){578}else if let Some(Expr::Int(v))=args.get(1) {v.parse::<i64>().unwrap_or(-1)}else{0},if is_builtin(id,"fopen") {"hbc_fileio_open_mode"} else {"hbc_fileio_open"}));
    }
    if temp {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
    out.push_str("    mov 8(%rsp), %rax\n    xor %edx, %edx\n    add $32, %rsp\n");
}
