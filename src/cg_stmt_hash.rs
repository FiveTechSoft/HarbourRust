// cg_stmt_hash, extracted from hbc.rs in round 219
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-218: the code moved verbatim, modulo a
// four-space dedent of the 131 code lines (the match
// sits one level shallower here); the 3 multiline-string
// continuations in the HSetCaseMatch arm (indent 0/4)
// move byte-verbatim, so the emitted assembler is
// unchanged (round-211 lesson). The inverse check in
// move219.py re-indents and compares 0 lines different,
// before writing hbc.rs.
// Eleventh arm extraction from cg_stmts, the statement
// dispatcher: the hash run HSet, HMerge, HCopy,
// HSetCaseMatch, HDel, HClear, HFill, HDelAt, eight
// contiguous arms moved together. No arm carries a
// guard. A single or-pattern replacement arm where HSet
// stood; match order and exhaustiveness are preserved
// exactly (a handles guard would break exhaustiveness:
// cg_stmts has no wildcard arm, round-209 lesson).
// hb_HSet (key first, then value; owned key temporary
// freed after the call), hb_HMerge (source wins, keeps
// position), hb_HCopy (start then count, start 0 becomes
// 1, negative start is the clean bound error),
// hb_HSetCaseMatch (logical flag writes the header flag,
// integer flag evaluated and ignored), hb_HDel (owned
// key temporary freed after the call), hb_HClear (keeps
// the CaseMatch flag under the logical profile),
// hb_HFill (value normalized to the Dyn pair), and
// hb_HDelAt (out of range is the clean bound error).
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns cg_i64_tagged,
// hash_case_logical_profile; sibling modules
// cg_dbf_scalar_container, cg_dyn_stack_release,
// cg_value, dyn_expr_owned, expr_ty. All resolve via
// super::.
// No return/break/continue in code; 10 closures capture
// only arm parameters and locals.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    cg_dbf_scalar_container, cg_dyn_stack_release,
    cg_i64_tagged, cg_value, dyn_expr_owned, expr_ty,
    hash_case_logical_profile, CgFrame, CgLocal, Expr,
    Sig, Stmt, Target, Ty,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_hash(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::HSet(_, id, ke, ve) => {
            // hb_HSet(h, key, value): KEY first, THEN the value
            // (probe hk161 - the OPPOSITE order of h[k] := v, h4).
            // hbc_hput copies both; an owned key temporary is freed
            // right after the call (same pattern as the h[k] write).
            let var = env.iter().rev().find(|x| x.name == *id).expect("checked");
            cg_value::cg_value(ke, env, sigs, strs, out, target);
            let temp_key = expr_ty::expr_ty(ke, env, sigs) == Ty::StrOwn && !matches!(ke, Expr::Var(_));
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_value::cg_value(ve, env, sigs, strs, out, target);
            if matches!(ve,Expr::Str(_)) { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n"); }
            if expr_ty::expr_ty(ve, env, sigs) == Ty::I64 {
                cg_i64_tagged(out);
            }
            if expr_ty::expr_ty(ve, env, sigs) == Ty::Bool {
                out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    mov %rsp, %rcx\n    call hbc_hput\n", var.off));
            if (expr_ty::expr_ty(ve,env,sigs)==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(ve)) || matches!(ve,Expr::Str(_)) { cg_dyn_stack_release::cg_dyn_stack_release(out,0,false); }
            out.push_str("    add $16, %rsp\n");
            if temp_key {
                out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");
            }
            out.push_str("    add $16, %rsp\n");
        }
        Stmt::HMerge(_, id, s) => {
            // hb_HMerge(dst, src): both slots by address (borrowed);
            // hbc_hmerge upserts every src entry in insertion order
            // through hbc_hput - the source WINS on overlap and keeps
            // its position (hk164), new keys append at the end, an
            // empty source is a no-op (hk165).
            let dst = env.iter().rev().find(|x| x.name == *id).expect("checked");
            let src = env.iter().rev().find(|x| x.name == *s).expect("checked");
            out.push_str(&format!("    lea -{}(%rbp), %rdi\n    lea -{}(%rbp), %rsi\n    call hbc_hmerge\n", dst.off, src.off));
        }
        Stmt::HCopy(_, id, s2, se, ce) => {
            // hb_HCopy(src, dst [, start [, count]]): start
            // evaluates first, then count (left to right), then
            // both slots by address (borrowed). start 0/missing
            // becomes 1 (hk195); a NEGATIVE start is Harbour's
            // BASE/1123 dialog family (hk195d) - the registered
            // clean bound-error exit, never a compat target. count
            // missing = to the end (-1); count 0 and start > len
            // are no-ops; a long count clips at len (hk195b/hk195c).
            let src = env.iter().rev().find(|x| x.name == *id).expect("checked");
            let dst = env.iter().rev().find(|x| x.name == *s2).expect("checked");
            out.push_str("    sub $16, %rsp\n");
            match se {
                Some(e) => {
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    out.push_str("    cmp $1, %rax\n    jge 83f\n    test %rax, %rax\n    jnz 84f\n    mov $1, %eax\n    jmp 83f\n84:\n    call hbc_bound_error\n83:\n");
                }
                None => out.push_str("    mov $1, %eax\n"),
            }
            out.push_str("    mov %rax, (%rsp)\n");
            match ce {
                Some(e) => { cg_value::cg_value(e, env, sigs, strs, out, target); }
                None => out.push_str("    mov $-1, %rax\n"),
            }
            out.push_str(&format!("    mov %rax, %rcx\n    lea -{}(%rbp), %rdi\n    lea -{}(%rbp), %rsi\n    mov (%rsp), %rdx\n    add $16, %rsp\n    call hbc_hcopy\n", src.off, dst.off));
        }
        Stmt::HSetCaseMatch(_, id, e) => {
            // hb_HSetCaseMatch(h, flag): the flag evaluates first,
            // then the slot address; the helper writes the header
            // flag (allocating a header-only block when the hash has
            // no block yet - hk176's empty-flagged case).
            let var = env.iter().rev().find(|x| x.name == *id).expect("checked");
            if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                cg_value::cg_value(e, env, sigs, strs, out, target);
                out.push_str(&format!("    mov %rax, %rsi
    lea -{}(%rbp), %rdi
    call hbc_hsetcasematch
", var.off));
            } else if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                // An integer flag is evaluated for its effects and ignored.
                cg_value::cg_value(e, env, sigs, strs, out, target);
            }
        }
        Stmt::HDel(_, id, e) => {
            // hb_HDel: key first (borrowed - hbc_hdel only reads it),
            // then the slot address; the helper frees the hash-owned
            // key copy and shifts the remaining entries down,
            // preserving insertion order (hk155/hk156). An OWNED key
            // temporary (e.g. hb_HDel(h, keys[i])) is freed right
            // after the call (leak found and fixed in iteration 53;
            // t545).
            let var = env.iter().rev().find(|x| x.name == *id).expect("checked");
            cg_value::cg_value(e, env, sigs, strs, out, target);
            let temp_key = expr_ty::expr_ty(e, env, sigs) == Ty::StrOwn && !matches!(e, Expr::Var(_));
            if temp_key {
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hdel\n    mov (%rsp), %rdi\n    call hbc_freestr\n    add $32, %rsp\n", var.off));
            } else {
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hdel\n    add $16, %rsp\n", var.off));
            }
        }
        Stmt::HClear(_, id) => {
            let var = env.iter().rev().find(|x| x.name == *id).expect("checked");
            let helper=if hash_case_logical_profile() {"hbc_hclear_keepcase"}else{"hbc_hclear"};
            out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call {}\n",var.off,helper));
        }
        Stmt::HFill(_, id, e) => {
            // hb_HFill: the value evaluates first, normalized to
            // the Dyn pair rsi=tag, rdx=payload (a plain integer
            // gets tag 0); then the slot by address. The helper
            // writes the pair into every entry (hk192).
            let var = env.iter().rev().find(|x| x.name == *id).expect("checked");
            cg_value::cg_value(e, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(e,env,sigs,out);
            if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                cg_i64_tagged(out);
            }
            if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %rsi\n");
            out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_hfill\n", var.off));
            if expr_ty::expr_ty(e,env,sigs)==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(e) {cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
            out.push_str("    add $16, %rsp\n");
        }
        Stmt::HDelAt(_, id, e) => {
            // hb_HDelAt: position first, then the slot address;
            // the helper frees the hash-owned key copy and shifts
            // the remaining entries down, preserving insertion
            // order (hk187/hk190). rax = 0 (out of range) takes
            // the registered clean bound-error exit (Harbour's
            // BASE/1187 dialog hangs headless - hk189, the
            // dialogo-sin-oraculo family).
            let var = env.iter().rev().find(|x| x.name == *id).expect("checked");
            cg_value::cg_value(e, env, sigs, strs, out, target);
            out.push_str(&format!("    mov %rax, %rsi\n    lea -{}(%rbp), %rdi\n    call hbc_hdelat\n    test %rax, %rax\n    jne 87f\n    call hbc_bound_error\n87:\n", var.off));
        }
        _ => unreachable!("cg_stmt_hash: only hash HSet..HDelAt arms reach here"),
    }
}
