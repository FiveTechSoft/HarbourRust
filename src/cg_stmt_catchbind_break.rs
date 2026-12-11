// cg_stmt_catchbind_break, extracted from hbc.rs in
// round 214 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-213: the code moved verbatim,
// modulo a four-space dedent of the code lines (the
// match sits one level shallower here). The arms carry
// multiline string literals whose continuations sit at
// indentation 0/4 (50 of 129 lines); those moved
// byte-verbatim and only the 79 code lines dedented
// (round-211 lesson: a uniform dedent would corrupt
// the emitted assembler). The inverse check in
// move214.py re-indents the code lines and compares 0
// lines different, before writing hbc.rs.
// Sixth arm extraction from cg_stmts, the statement
// dispatcher: the contiguous Stmt::CatchBind (13
// lines) and Stmt::Break (116 lines) arms, moved
// together. The variants are disjoint from every other
// arm, so a single or-pattern replacement arm where
// CatchBind stood preserves match order and
// exhaustiveness exactly (a handles guard would break
// exhaustiveness: cg_stmts has no wildcard arm,
// round-209 lesson). CatchBind releases the catch
// slot's previous value and takes the pending
// exception into it. Break crosses its value as the
// pending exception: a borrowed Dyn is cloned by kind
// (float/string/array, objects retained when classes
// exist) because the exception is the sole owner, an
// owned Dyn temporary transfers, an integer is tagged,
// a string crosses owned (literal copied, owned
// variable moved out and nulled); breaking out of an
// object FOR EACH frees the hidden enum slot first.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns cg_i64_tagged, fresh_lbl;
// thread-locals CLASSES, ENUM_OBJ_EMIT, ENUM_OBJ_TRY;
// sibling modules cg_dyn_free_old, cg_value, expr_ty,
// dyn_expr_owned. All resolve via super::.
// No return/break/continue in code; 6 closures capture
// only arm parameters/locals and the thread-locals.
// NAME SHARING: module and fn share the name, so the
// one replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    cg_dyn_free_old, cg_i64_tagged, cg_value, dyn_expr_owned, expr_ty,
    fresh_lbl, CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty,
    CLASSES, ENUM_OBJ_EMIT, ENUM_OBJ_TRY,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_catchbind_break(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::CatchBind(_, var) => {
            let off = env.iter().rev().find(|v| v.name == *var).expect("checked").off;
            // The catch slot may still own the exception (or any other
            // value) from an earlier round of a loop: release it like
            // every other store into a Dyn slot before the new
            // exception takes over (a bare store leaked N-1 cells).
            cg_dyn_free_old::cg_dyn_free_old(out, off);
            out.push_str("    call hbc_seq_exc_take
");
            out.push_str(&format!("    mov %rax, -{}(%rbp)
    mov %rdx, -{}(%rbp)
", off, off - 8));
        }
        Stmt::Break(_, e) => {
            match expr_ty::expr_ty(e, env, sigs) {
                Ty::Dyn => {
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    if !dyn_expr_owned::dyn_expr_owned(e) {
                    // The pending exception is the SOLE owner of its
                    // value: CatchBind hands it to the catch slot and a
                    // bare CATCH discards it, and the Dyn-slot epilogue
                    // releases owned payloads too. A Dyn pair from a Var
                    // or borrowed cell SHARES the source slot's owned
                    // payload, so copy it: owned floats
                    // (hbc_float_clone), owned strings (hbc_strcpy),
                    // owned Dyn-cell arrays (hbc_darrclone), objects
                    // (retain). Scalars and borrowed/shared views carry
                    // no ownership.
                    // (oracle pCATCH9/pCATCH10: double-free segfault at
                    // function exit before this copy)
                    // An OWNED temporary (Call/Send/SelfGet/memvar/Seq
                    // tail, per dyn_expr_owned) is TRANSFERRED instead:
                    // the exception slot takes over the fresh payload,
                    // no clone and no release (reviewer CATCH v1:
                    // unconditional clone leaked the temporary - probes
                    // pCATCH12/13/14 balance-guard rc=99 pre-fix).
                    let brk = fresh_lbl();
                    out.push_str(&format!("    call hbc_float_clone
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Lbrka{}
    mov %rdx, %rdi
    mov -8(%rdx), %rsi
    call hbc_strcpy
    mov %rax, %rdx
    mov $4, %eax
    jmp .Lbrkd{}
.Lbrka{}:
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    jne .Lbrkb{}
    mov %rdx, %rdi
    call hbc_darrclone
    mov %rax, %rdx
    mov $8, %eax
    jmp .Lbrkd{}
.Lbrkb{}:
", brk, brk, brk, brk, brk, brk));
                    if CLASSES.with(|c| !c.borrow().is_empty()) {
                        out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@
    jne .Lbrkd{}
    sub $32, %rsp
    mov %rax, 8(%rsp)
    mov %rdx, 16(%rsp)
    mov %rdx, %rdi
    call hrobj_retain
    mov 8(%rsp), %rax
    mov 16(%rsp), %rdx
    add $32, %rsp
", brk));
                    }
                    out.push_str(&format!(".Lbrkd{}:
", brk));
                    }
                }
                Ty::I64 => {
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    cg_i64_tagged(out);
                }
                Ty::Str | Ty::StrOwn => {
                    // The value crosses as an OWNED string (tag 4): a
                    // literal is copied; an owned variable is handed
                    // over and its slot nulled (move, like a return).
                    let src_var = if let Expr::Var(src) = e {
                        env.iter().rev().find(|x| x.name == *src && x.ty == Ty::StrOwn).map(|x| x.off)
                    } else { None };
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    if expr_ty::expr_ty(e,env,sigs)==Ty::Str {
                        out.push_str("    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_strcpy
");
                    }
                    if let Some(off) = src_var {
                        out.push_str(&format!("    movq $0, -{}(%rbp)
    movq $0, -{}(%rbp)
", off, off - 8));
                    }
                    out.push_str("    mov %rax, %rdx
    mov $4, %eax
");
                }
                _ => unreachable!("checked"),
            }
            if ENUM_OBJ_TRY.with(|c| c.get()) == 0 {
                if let Some((_, _, xh, _, _, _, _)) = ENUM_OBJ_EMIT.with(|v| v.borrow().last().cloned()) {
                    // BREAK unwinds past the loop WITHOUT __enumStop
                    // (oracle: obj_break): free the hidden slot's
                    // current value (its clone / retained reference)
                    // so the unwind does not leak it. The pre-loop
                    // value still lives in the outer slot (never
                    // written), so `x` reads restored after RECOVER.
                    out.push_str("    sub $32, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
");
                    cg_dyn_free_old::cg_dyn_free_old(out, xh);
                    out.push_str(&format!("    movq $0, -{}(%rbp)
    movq $0, -{}(%rbp)
", xh, xh - 8));
                    out.push_str("    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    add $32, %rsp
");
                }
            }
            out.push_str("    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_seq_break
");
        }
        _ => unreachable!("cg_stmt_catchbind_break: only CatchBind/Break reach here"),
    }
}
