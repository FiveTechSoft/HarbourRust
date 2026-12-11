// cg_stmt_try, extracted from hbc.rs in round 213
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-212: the code moved verbatim, modulo a
// four-space dedent of the code lines (the match sits
// one level shallower here). The arm carries multiline
// string literals whose continuations sit at
// indentation 0/4 (41 of 118 lines); those moved
// byte-verbatim and only the 77 code lines dedented
// (round-211 lesson: a uniform dedent would corrupt
// the emitted assembler). The inverse check in
// move213.py re-indents the code lines and compares 0
// lines different, before writing hbc.rs.
// Fifth arm extraction from cg_stmts, the statement
// dispatcher: the Stmt::Try arm (118 lines), the
// TRY/CATCH/FINALLY and BEGIN SEQUENCE/RECOVER/ALWAYS
// machinery on the runtime sequence stack. The variant
// is disjoint from every other arm, so a single
// replacement arm where the Try arm stood preserves
// match order and exhaustiveness exactly (a handles
// guard would break exhaustiveness: cg_stmts has no
// wildcard arm, round-209 lesson). A plain BEGIN
// SEQUENCE pushes the break-only handler, the WITH
// form and TRY push the full one; the FINALLY body is
// emitted once as a local subroutine both paths call;
// a TRY without CATCH re-enters the unwind after its
// FINALLY; a CATCH without a variable consumes and
// releases the pending exception; an undeclared catch
// variable gets a fresh Dyn slot in lockstep with
// layout_locals. It takes the next label id, and arms
// the enum-object try counter around the body.
// FREE NAMES: types CgFrame, CgLocal, Sig, Stmt,
// Target, Ty; fns cg_stmts, fresh_lbl; const PLAIN_SEQ;
// thread-locals CLASSES, ENUM_OBJ_EMIT, ENUM_OBJ_TRY.
// All resolve via super::. cg_stmts is mutually
// recursive with this fn, fine across modules.
// No return/break/continue in code; 6 closures capture
// only arm parameters/locals and the thread-locals.
// NAME SHARING: module and fn share the name, so the
// one replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    cg_stmts, fresh_lbl, CgFrame, CgLocal, Sig, Stmt, Target, Ty,
    CLASSES, ENUM_OBJ_EMIT, ENUM_OBJ_TRY, PLAIN_SEQ,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_try(s: &Stmt, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::Try(tn, body, catch, finally) => {
            let plain_seq = *tn & PLAIN_SEQ != 0;
            // TRY/CATCH/FINALLY on a runtime sequence stack (Harbour
            // BEGIN SEQUENCE semantics, oracle-measured): hbc_seq_push
            // saves the frame context and the handler address; a runtime
            // error (the throwable helpers) or Break() unwinds to the
            // innermost handler, running intermediate FINALLY code. The
            // FINALLY body is emitted ONCE as a local subroutine: the
            // normal path and the handler path both `call` it (Harbour
            // ALWAYS). A TRY without CATCH re-enters the unwind after
            // its FINALLY (the exception stays on the exception stack).
            let id = *label;
            *label += 1;
            let handler = format!(".Ltryh_{}_{}", fname, id);
            let fin = format!(".Ltryf_{}_{}", fname, id);
            let end = format!(".Ltrye_{}_{}", fname, id);
            if let Some(fbody) = finally {
                out.push_str(&format!("    jmp .Ltrym_{}_{}
{}:
", fname, id, fin));
                let mark = env.len();
                cg_stmts(fbody, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names);
                env.truncate(mark);
                out.push_str("    ret
");
                out.push_str(&format!(".Ltrym_{}_{}:
", fname, id));
            }
            out.push_str(&format!("    lea {}(%rip), %rdi
    call {}
", handler, if plain_seq { "hbc_seq_push_bo" } else { "hbc_seq_push" }));
            if ENUM_OBJ_EMIT.with(|v| !v.borrow().is_empty()) { ENUM_OBJ_TRY.with(|c| c.set(c.get() + 1)); }
            let mark = env.len();
            cg_stmts(body, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names);
            env.truncate(mark);
            out.push_str("    call hbc_seq_pop
");
            if ENUM_OBJ_EMIT.with(|v| !v.borrow().is_empty()) { ENUM_OBJ_TRY.with(|c| c.set(c.get() - 1)); }
            if finally.is_some() {
                out.push_str(&format!("    call {}
", fin));
            }
            out.push_str(&format!("    jmp {}
", end));
            out.push_str(&format!("{}:
", handler));
            if let Some((var, cbody)) = catch {
                let mark = env.len();
                if let Some(v) = var {
                    // Auto-declared catch variable, in lockstep with
                    // layout_locals: a fresh Dyn slot the prologue
                    // zeroed; CatchBind stores the pending exception.
                    if !env.iter().any(|x| x.name == *v) {
                        *frame += 16;
                        env.push(CgLocal { name: v.clone(), ty: Ty::Dyn, off: *frame });
                    }
                }
                if var.is_none() {
                    // A CATCH without a variable still CONSUMES the
                    // pending exception (Harbour RECOVER without USING):
                    // pop it and release it exactly like a Dyn slot at
                    // scope exit (float payload, owned string, owned
                    // Dyn-cell array, object reference). Without the pop
                    // the entry stayed on the exception stack and 256
                    // bare catches overflowed it (oracle pCATCH6 vs
                    // pCATCH7; Harbour survives 300 bare RECOVERs).
                    let xk = fresh_lbl();
                    out.push_str(&format!("    call hbc_seq_exc_take
    call hbc_float_release
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Lxda{}
    mov %rdx, %rdi
    test %rdi, %rdi
    jz .Lxdx{}
    call hbc_freestr
    jmp .Lxdx{}
.Lxda{}:
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    jne .Lxdb{}
    mov %rdx, %rdi
    test %rdi, %rdi
    jz .Lxdx{}
    mov -8(%rdi), %rsi
    call hbc_dfree
    jmp .Lxdx{}
.Lxdb{}:
", xk, xk, xk, xk, xk, xk, xk, xk));
                    if CLASSES.with(|c| !c.borrow().is_empty()) {
                        out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@
    jne .Lxdx{}
    mov %rdx, %rdi
    test %rdi, %rdi
    jz .Lxdx{}
    call hrobj_release
", xk, xk));
                    }
                    out.push_str(&format!(".Lxdx{}:
", xk));
                }
                cg_stmts(cbody, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names);
                env.truncate(mark);
                if finally.is_some() {
                    out.push_str(&format!("    call {}
", fin));
                }
                out.push_str(&format!("    jmp {}
", end));
            } else {
                if finally.is_some() {
                    out.push_str(&format!("    call {}
", fin));
                }
                out.push_str("    jmp hbc_seq_unwind
");
            }
            out.push_str(&format!("{}:
", end));
        }
        _ => unreachable!("cg_stmt_try: only Try reaches here"),
    }
}
