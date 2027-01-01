// The `fclose` (`FClose(handle)`) `Expr::Call` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 110 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-109: the code moved
// verbatim.
// This is the single arm L15944-15948 (5 lines), confirmed by
// ~/workspace/hr-gate110/audit110.py -- the figure inherited from the
// round-109 note was exact (the L15952-15956 range in the round-109
// module header was a stale pre-splice estimate, corrected here per
// the round-109 lesson: re-verify line ranges in the tree before
// citing them).
// Separability audit (before touching anything; audit110.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"fclose") => {` (round-91 lesson: the same text also
// appears in other functions -- the `type_expr` guard at L6264 and
// the `expr_ty` guard at L16958 -- different functions, not this
// match; `is_builtin` is exact case-insensitive equality
// (builtin_names.rs), so the guard cannot match `fread`, `fcreate`,
// `fopen`, `fwrite`, `freadstr` or `hb_memoread`, whose own arms sit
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
// dispatcher, the round-108 `cg_fcreate_fopen` dispatcher and the
// round-109 `cg_fwrite` dispatcher -- all disjoint from `fclose`, and
// no other dispatcher `handles` mentions it. 0 `return` / 0 `break` /
// 0 `continue`; brace balance 2/2 (blanked: the `{}`-free templates
// live inside string literals and are blanked by the stateful scanner;
// the 2 real braces are the arm `{` and the Dyn `if {...}`); no nested
// fns; no `process::exit`; ZERO closures in the body (round-105 lesson:
// guard `||`s are not closures either, and this guard has none).
// The arm has no multi-line string literal and no string-continuation
// lines, so no round-79 dedent hazard; both `push_str` templates are
// single physical lines. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified ignoring
// braces inside comments and string literals (round-68 lesson, stateful
// scanner). The arm has a guard, so no final `unreachable!` arm is
// needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-109 `cg_fwrite`
// dispatcher, before the `hb_memoread` arm), so guard order is
// unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16104, fn L16105, per audit110.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_fclose` has
// no double underscore, so no round-98 `non_snake_case` hazard. The
// `hbc_fileio_close` template: audit110.py searched every src/*.rs and
// the arm itself (hbc.rs L15947) is the ONLY `hbc_fileio_close` mention
// in the whole tree -- no other template can collide with it; the repo
// label audit (tools/audit_labels.py) re-confirms 0 collisions after
// the move.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91,
// 93-99, 101-104 and 106-109 -- the dispatcher goes WITHOUT `id`
// (round-109's inherited figure was exact). `handles` still takes
// `id: &str` (the guard needs it), but the builtin fn does not.
// (b) the body uses `args` 2, `env` 2, `sigs` 2, `strs` 1, `out` 3 and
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
// `use super::{...}` (precedent: `cg_fread` imports `cg_expr` and
// `expr_ty`, `cg_file` imports `cg_value` and `expr_ty`, all the same
// way); `Ty` and `Expr` likewise (needed for `Ty::Dyn`).
// Reachability note (verified against the `type_expr` guard at
// L6251-6264 before writing this, round-102 lesson): it admits
// `fclose` only on ordinary Linux native (`CURDIR_LINUX_NATIVE`, set
// from the target only -- NOT from `--instrument`, so the arm is
// exercised in BOTH gate modes) and only with exactly 1 argument:
// arg0 an `I64` handle or a `Dyn` variable (runtime-checked via
// `hbc_dyn_to_i64`); the `expr_ty` guard at L16958 returns `Ty::Bool`.
// So `args[0]` is always present and typed, and the arm has two branch
// dimensions, both covered on the before binary BEFORE the move
// (~/workspace/hr-gate110/cov-before/, covcheck110.py, all rc 0 in
// both modes, sites classified positionally by the `hbc_dyn_to_i64`
// in the 6 lines before each `call hbc_fileio_close`, round-108
// lesson):
// (1) the Dyn-handle branch -- the new probe
// ~/workspace/hr-gate110/probes/probe110-dyn.prg (`LOCAL h,s:="hello"`,
// `h:=-1`, `? FClose(h)`, probe109-dyn pattern) emits exactly 1
// `call hbc_dyn_to_i64` for its 1 `call hbc_fileio_close` in both
// modes; AND tests/fileio-linux/programs/paths.prg takes the Dyn
// branch at all 5 close sites (dyn_total=10: 5 closes + 2 writes +
// 3 readstrs, every handle use Dyn), because `LOCAL h, s := <string>`
// makes `h` Dyn and `h:=FCreate(s)` does NOT narrow it -- assignment
// does not update the tracked type. The first covcheck110 run
// hypothesised all-False for paths.prg and FAILED on it; the corrected
// expectation was verified against the emitted .s (each close has the
// `call hbc_dyn_to_i64` 2 lines above it, right after the Dyn Var
// tag/payload load), not assumed.
// (2) the non-Dyn branch -- 11 close sites across the other 5
// fixtures, all with no `hbc_dyn_to_i64` before them: basic.prg (4,
// incl. the `FClose(-1)` Int literal), bounds.prg (2), consumption.prg
// (2), effects.prg (1, `FClose(FCreate(...))`), ownership.prg (2,
// loop body, one site each). In these fixtures the handle comes from
// `FCreate`/`FOpen` assigned to a fresh `LOCAL h:=...` (typed I64 by
// the initializer) or from an Int literal.
// The reject case in tests/fileio-linux/reject/nested-hash.prg
// (`FClose(FCreate(Take(h)))`) fails in `type_expr` before codegen,
// so the arm never runs for it and it is not a gate row.
// The `hb_memoread` arm (L15949-15955 before the splice) is the NEXT
// candidate (round 111): 7 lines, single `is_builtin(id,
// "hb_memoread")` guard, body uses `id` 0 times (dispatcher WITHOUT
// id), `temp`/`freestr` shape over `args[0]`.
use super::{cg_value, cg_expr, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is `fclose` -- exactly the original guard, verbatim:
/// `is_builtin(id,"fclose")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_fwrite` dispatcher, before the `hb_memoread` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"fclose")
}

/// Codegen for `FClose(handle)`: the moved arm, verbatim.
/// The handle is evaluated with `cg_expr` (a `Dyn` variable is
/// converted with `hbc_dyn_to_i64`); the resulting descriptor goes in
/// `%rdi` for `hbc_fileio_close`, which returns a Bool in `%rax`.
pub(crate) fn cg_fclose_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(&args[0],env,sigs,strs,out,target);
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");}
    out.push_str("    mov %rax, %rdi\n    call hbc_fileio_close\n");
}

// FCommit follows Harbour's NIL return contract.
pub(crate) fn cg_position_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(&args[0],env,sigs,strs,out,target);
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");}
    if is_builtin(id,"fcommit") {
        out.push_str("    mov %rax, %rdi\n    call hbc_fileio_commit\n    mov $1, %eax\n    xor %edx, %edx\n");
        return;
    }
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n");
    cg_expr(&args[1],env,sigs,strs,out,target);
    out.push_str("    mov %rax, 8(%rsp)\n");
    if args.len()==3 {cg_expr(&args[2],env,sigs,strs,out,target);} else {out.push_str("    xor %eax, %eax\n");}
    out.push_str("    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    add $32, %rsp\n    call hbc_fileio_seek\n");
}

pub(crate) fn cg_admin_builtin(id: &str,args: &Vec<Expr>,env: &[CgLocal],sigs: &[Sig],strs: &mut Vec<String>,out: &mut String,target: Target) {
    out.push_str("    sub $64, %rsp\n");
    for (i,a) in args.iter().enumerate() {
        cg_value::cg_value(a,env,sigs,strs,out,target);
        out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
    }
    out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n");
    if is_builtin(id,"frename") {out.push_str("    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hbc_fileio_rename\n");}
    else if is_builtin(id,"dirremove") {out.push_str("    call hbc_fileio_dirremove\n");}
    else if is_builtin(id,"dirchange") {out.push_str("    call hbc_fileio_dirchange\n");}
    else {out.push_str("    call hbc_fileio_erase\n");}
    out.push_str("    mov %rax, 48(%rsp)\n");
    for (i,a) in args.iter().enumerate() {if super::expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)){out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));}}
    out.push_str("    mov 48(%rsp), %rax\n    xor %edx, %edx\n    add $64, %rsp\n");
}

pub(crate) fn cg_lock_builtin(id: &str,args: &Vec<Expr>,env: &[CgLocal],sigs: &[Sig],strs: &mut Vec<String>,out: &mut String,target: Target) {
    out.push_str("    sub $32, %rsp\n");
    for (i,a) in args.iter().enumerate() {cg_expr(a,env,sigs,strs,out,target); if i==0 && expr_ty::expr_ty(a,env,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");} out.push_str(&format!("    mov %rax, {}(%rsp)\n",i*8));}
    out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    out.push_str(if is_builtin(id,"hb_flock") {"    call hbc_fileio_lock\n"} else {"    call hbc_fileio_unlock\n"});
}
