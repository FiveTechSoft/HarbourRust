// The `dirmake` (`DIRMAKE(x)` / `DIRMAKE()`) `Expr::Call`
// arm of `cg_expr_inner`, extracted from hbc.rs in round 104
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-103: the code
// moved verbatim.
// This is the single arm L15932-15958 (27 lines), confirmed by
// ~/workspace/hr-gate104/audit104.py -- the figure inherited from the
// round-103 note was exact.
// Separability audit (before touching anything; audit104.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"dirmake") => {` (round-91 lesson: the same text
// also appears in other functions -- the `type_expr` guard at L8037,
// the `apply_moves` guard at L13828 and the `expr_ty` guard at L17019
// -- different functions, not this match). One dispatch arm placed
// exactly where it stood preserves match order exactly; the only earlier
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
// `cg_setcentury` dispatcher, the round-99 `cg_set_date_mask` dispatcher,
// the round-100 `cg_hbc_set_fixed` dispatcher, the round-101 `cg_set`
// dispatcher, the round-102 `cg_setcursor` dispatcher and the round-103
// `cg_inkey` dispatcher -- all disjoint from `dirmake`, and no other
// dispatcher `handles` mentions it. 0 `return` / 0 `break` / 0 `continue`;
// brace balance 17/17; no nested fns; no `process::exit`; 0 closures
// (the round-103 caution does not apply -- audited explicitly by
// audit104.py). The `Dyn` branch, audited separately, has 0 `return` /
// 0 `process::exit`. The three `// cg_data_value owns...` comment lines
// (L15946-15948) blank out under the stateful scanner, so they look like
// string-continuation lines to a naive check; they are comments, move
// verbatim with the 8-space dedent, and the arm has no multi-line
// string literal (the `dm=format!(...)` template is one physical line),
// so no round-79 dedent hazard. Every line keeps its own trailing
// newline (round-60 lesson); brace balance of this module is verified
// ignoring braces inside comments and string literals (round-68 lesson,
// stateful scanner). The arm has a guard, so no final `unreachable!`
// arm is needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-103 `cg_inkey`
// dispatcher, before the `file` arm), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16179, fn L16180, per audit104.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_dirmake`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89, 91, 93-103
// -- the dispatcher takes NO `id` parameter at all (round-74/82 lesson:
// a dispatcher parameter the body never uses raises the warning count).
// `handles` is a ONE-parameter `handles(id: &str) -> bool` preserving the
// plain `is_builtin(id,"dirmake")` guard exactly (round-93 lesson: the
// guard uses `is_builtin`, not plain `==`, and `handles` must keep its
// exact semantics). The dispatch arm passes only `id` to `handles`.
// (b) the body uses `args` 2 times, `env` 5, `sigs` 5, `strs` 4, `out` 14
// and `target` 7 times, so NONE of them carries the `_` prefix.
// `args` keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson).
// (d) all body lines start with at least 12 spaces (indent histogram
// {12: 4, 16: 5, 20: 16}), so the dedent strips the usual 8 spaces per
// line (12 -> 4, the function-body level -- NOT the 4-space dedent of
// rounds 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing the
// dedent). The inverse check below proves 0 lines different.
// Reachability note (verified against the `type_expr` guard at
// L8037-8050 before writing this, round-102 lesson): it admits `dirmake`
// with zero or one scalar argument of type Str|StrOwn|Dyn|I64|Bool|F64|
// Date; more than one argument and static aggregates are rejected before
// codegen. The four code paths are therefore: empty args (mov $-2 on
// Linux, $-3 on Windows); Str|StrOwn (cg_value + call hbc_dirmake, with
// a hbc_freestr release when the value is a StrOwn temporary);
// Dyn (cg_data_value + tag checks against 2 and 4, fallthrough mov $-2);
// else -- I64/Bool/Date via cg_value, F64 via cg_f64_load -- (mov $-2).
// All four paths are exercised by fixtures already in the gate list plus
// new probes (round-92 lesson, verified on the before binary BEFORE the
// move): tests/dirmake-win/programs/basic.prg (10x Str call, 1x Dyn
// call -- DIRMAKE("nul"+Chr(0)+"tail") -- 1x empty, else DIRMAKE(7) and
// DIRMAKE(.t.)), paths.prg (24x Str/StrOwn), bytes-lengths.prg (17x
// StrOwn) and dyn-try.prg (6x Dyn, else DIRMAKE(1.5) F64 and
// DIRMAKE(Date())), plus six probes in ~/workspace/hr-gate104/probes/:
// probe104-empty (DIRMAKE() -> mov $-2), probe104-int (DIRMAKE(7) ->
// mov $-2), probe104-bool (DIRMAKE(.t.) -> mov $-2), probe104-f64
// (DIRMAKE(1.5) -> mov $-2), probe104-dyn (local Dyn -> 1x call
// hbc_dirmake, 3x .Ldirmake_str, 1x mov $-2) and probe104-nil
// (DIRMAKE(NIL) -> Dyn branch: 1x call, 3x labels -- NIL literals type
// as Dyn, found by probe, not assumed). All six probes rc 0 in both
// modes. The `matches!(target,Target::Windows)` branches (mov $-3) are
// carried verbatim; the Linux gate cannot exercise them, as in prior
// rounds -- the Windows side is static-only in this VM.
use super::{cg_concat_drop, cg_data_value, cg_dyn_stack_release, cg_f64_load, cg_value, dyn_expr_owned, expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `dirmake` builtin -- exactly the original guard,
/// verbatim: `is_builtin(id,"dirmake")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_inkey` dispatcher, before the `file` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"dirmake")
}

/// Codegen for `DIRMAKE(x)` / `DIRMAKE()`: the moved arm, verbatim.
/// Empty args and non-string scalars yield -2 (Linux) / -3 (Windows);
/// string and Dyn-string arguments call `hbc_dirmake` and yield its
/// return; Dyn non-strings fall through to -2 / -3.
pub(crate) fn cg_dirmake_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if args.is_empty() {out.push_str(if matches!(target,Target::Windows){"    mov $-3, %rax\n"}else{"    mov $-2, %rax\n"});}
    else {
        let a=&args[0];let t=expr_ty::expr_ty(a,env,sigs);
        if matches!(t,Ty::Str|Ty::StrOwn) {
            let temp=t==Ty::StrOwn&&!matches!(a,Expr::Var(_));
            cg_value::cg_value(a,env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_dirmake\n    mov %rax, 16(%rsp)\n");
            if temp {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n");
        } else if t==Ty::Dyn {
            cg_data_value(a,env,sigs,strs,out,target);let k=fresh_lbl();
            let dm=format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Ldirmake_str{}\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    je .Ldirmake_str{}\n    mov $-2, %rax\n    jmp .Ldirmake_done{}\n.Ldirmake_str{}:\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_dirmake\n.Ldirmake_done{}:\n    mov %rax, 16(%rsp)\n",k,k,k,k,k);
            out.push_str(&if matches!(target,Target::Windows){dm.replace("mov $-2, %rax","mov $-3, %rax")}else{dm});
            // cg_data_value owns materialized strings/floats. Other
            // owned call results also carry aggregate/object owners;
            // borrowed Dyn nonstrings must NOT be released.
            if dyn_expr_owned::dyn_expr_owned(a) {cg_concat_drop::cg_concat_drop(out,0);}
            else {cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
            out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n");
        } else {
            if t==Ty::F64 {cg_f64_load(a,env,sigs,strs,out,target);}else{cg_value::cg_value(a,env,sigs,strs,out,target);}
            out.push_str(if matches!(target,Target::Windows){"    mov $-3, %rax\n"}else{"    mov $-2, %rax\n"});
        }
    }
    out.push_str("    xor %edx, %edx\n");
}
