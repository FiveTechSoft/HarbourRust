// The `ctod` `Expr::Call` cluster of `cg_expr_inner`, extracted
// from hbc.rs in round 89 (2026-12-09). Split of src/hbc.rs, same method
// as rounds 14-88: the code moved verbatim, comments included. This is
// the Dyn arm L15885-15893 (9 lines) plus the plain arm L15894-15900
// (7 lines), 16 lines total (confirmed by
// ~/workspace/hr-gate89/audit89.py, exactly as the round-88 note said --
// unlike hb_cstr, which was 34 lines not 61, and padr, 24 not 73):
// `CTOD(s)` converts a string to a date via `hbc_ctod` (ptr,len); a Dyn
// first argument is snapshotted, checked for the string tag, and the
// snapshot released; a StrOwn non-variable source is held on the stack
// across the call and freed after it.
// Separability audit (before touching anything;
// ~/workspace/hr-gate89/audit89.py): the cluster appears exactly once as
// top-level arms of the `cg_expr_inner` match (123 arms), so one dispatch
// arm placed exactly where the Dyn arm stood preserves match order
// exactly; the only earlier `Expr::Call` arms are `@dynchain`/
// `@dynchain_d` (disjoint ids), the dbf-result dispatcher (dbf names),
// `iif`, the round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the
// `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs` (Dyn),
// `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64)
// and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher, the
// `str`/`hb_ntos` arm, the round-84 `cg_substr` dispatcher, the
// round-85 `cg_padr` dispatcher, the round-86 `cg_hb_atokens`
// dispatcher, the round-87 `cg_hb_jsonencode` dispatcher and the
// round-88 `cg_hb_jsondecode` dispatcher -- all disjoint from `ctod`,
// and no other dispatcher `handles` mentions this name (the other
// `ctod` mentions are a name table in src/ident_check.rs, type pinning
// in src/pin_params.rs, and the valtype codegen in src/cg_valtype.rs --
// different functions, not this match). 0 `return` / 0
// `break`/`continue`; brace balance 4/4; no nested fns; no closures at
// all, so no `e` shadowing question arises. The 1 line the scanner
// blanks is a `//` comment, not a multiline string-literal
// continuation, so no round-79 dedent hazard: every body line starts
// with 12 spaces.
// Free identifiers all resolve via `super::`: fns `cg_data_value`,
// `cg_dyn_stack_release`, `cg_value`, `expr_ty`, `fresh_lbl` (private
// fns of hbc.rs, visible to its child modules); re-export `is_builtin`
// (hbc.rs L96 `pub(crate) use builtin_names::{...}`); types `CgLocal`,
// `Expr`, `Sig`, `Target`, `Ty` (enum variants `Ty::Dyn`, `Ty::StrOwn`
// and `Expr::Var` resolve through them); `format!`/`matches!` are std
// macros.
// Forced deviations from the usual dispatcher shape:
// (a) the cluster is two arms with different guards, so -- as in the
// round-84 `substr` cluster -- the dispatcher keeps the Dyn-first order
// internally: `handles(id)` is just `is_builtin(id, "ctod")` (the
// guard, unparenthesised, round-54/78 lesson) and the body opens with
// `if args.len()==1 && expr_ty(&args[0],env,sigs)==Ty::Dyn` (the Dyn
// guard text verbatim, minus the `is_builtin` part already in
// `handles`), Dyn body in the `if` branch, plain body in the `else`
// branch. Guard order is unchanged, and the plain arm's `args[0]`
// indexing behaves exactly as before (in the original match the plain
// arm also indexed `args[0]` with no length check). Both arms have
// guards, so no final `unreachable!` arm is needed -- the match keeps
// its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm. The
// single dispatch arm sits exactly where the Dyn arm stood (after the
// `cg_hb_jsondecode` dispatcher, before the `hb_flink` arm), so guard
// order is unchanged.
// (b) the bodies use `id` ZERO times, so the dispatcher takes NO `id`
// parameter at all (round-74 lesson in its strongest form, as in rounds
// 82-88: an unused parameter would raise warnings 9 -> 10; omitting it
// keeps the build at 9 warnings with no rename). `args` keeps the exact
// bound type `&Vec<Expr>` (round-76 lesson).
// (c) the bodies use bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson). There are no closures
// in either body at all.
// (d) every body line starts with 12 spaces, so the dedent strips 4
// spaces from each line (12 -> 8, inside the `if`/`else` branches --
// not the usual 8, because the Dyn-first `if` adds one nesting level;
// the round-79/81 lesson still applies: no string-continuation lines
// to protect). The inverse check below proves 0 lines different for
// both bodies. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner).
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16328, fn L16329, per audit89.py) -- the
// round-88 correction to the round-87 note, re-confirmed here; a
// `return` in a moved body would have been equivalent after all; these
// bodies have 0 returns either way.
//
use super::{cg_data_value, cg_dyn_stack_release, cg_value, expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `ctod`. Positional: the dispatcher must
/// stay exactly where the Dyn arm stood (after the `cg_hb_jsondecode`
/// dispatcher, before the `hb_flink` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "ctod")
}

/// Codegen for `CTOD`: the moved cluster, verbatim.
pub(crate) fn cg_ctod_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if args.len()==1 && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
        // Dyn string snapshot -> hbc_ctod (ptr,len) -> release the snapshot.
        let k=fresh_lbl();cg_data_value(&args[0],env,sigs,strs,out,target);
        out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $4, %al\n    jne .Ldctod_limit{k}\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_ctod\n"));
        out.push_str("    mov %rax, 16(%rsp)\n");cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
        out.push_str(&format!("    mov 16(%rsp), %rax\n    add $32, %rsp\n    jmp .Ldctod_end{k}\n.Ldctod_limit{k}:\n"));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);let msg="Limit: CTOD of a dynamic value requires a string in this increment\n";let si=strs.len();strs.push(msg.to_string());
        out.push_str(&format!("    add $32, %rsp\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldctod_pr{k}\n    lea .LseqD_roundarg(%rip), %rsi\n    jmp hbc_seq_throw_error\n.Ldctod_pr{k}:\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldctod_end{k}:\n",msg.len()));
    } else {
        let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        if temp { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"); }
        out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_ctod\n");
        if temp { out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    add $16, %rsp\n"); }
    }
}
