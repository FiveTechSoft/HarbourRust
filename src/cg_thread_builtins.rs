// hb_threadjoin / hb_threadwait / hb_threadself / hb_threadid /
// hb_threadismain / hb_threaddetach / hb_threadwaitforall arms of
// `cg_expr_inner`, extracted from hbc.rs in round 68 (2026-12-08).
// Forty-third split of src/hbc.rs, same method as rounds 14-67: the
// code moved verbatim, comments included. This is the contiguous run
// right after the round-67 hb_threadstart arm, lines 17571-17698 of
// the old hbc.rs: 7 arms, 7 builtin names, 128 lines. The thread
// family: hb_threadjoin grabs the worker result (and, with a ByRef
// second argument, stores it into the variable, releasing the slot's
// previous payload first); hb_threadwait waits on a handle with an
// optional F64 timeout in seconds; hb_threadself / hb_threadid /
// hb_threadismain are one-call arms; hb_threaddetach detaches;
// hb_threadwaitforall waits for every started thread.
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where `hb_threadjoin` stood
// preserves match order exactly. No builtin name of the run appears
// in any other top-level arm guard of `cg_expr_inner` (checked by
// program over the top-level arms; each name hits exactly one guard,
// this one; the only other textual hit of "hb_threadwait" is the
// substring inside the "hb_threadwaitforall" guard). The twelve
// earlier dispatcher `handles` disjunctions do not include these
// names. No `return`/`break`/`continue` in the span, so no
// dispatcher-return equivalence argument is needed. Free identifiers:
// `cg_expr`, `cg_f64_load`, `expr_ty`, `fresh_lbl`, `is_builtin`
// (all via `super::`), the `CLASSES` thread-local (via `super::`,
// same pattern as `BLOCK_CAPTURES` in round 61), and the AST/codegen
// types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `else if <guard> { ... }` of one if/else
// chain; the bodies stay byte-identical (12-space indent kept). No
// guard was parenthesised, so no `unused_parens` tweak was needed
// (unlike round 55), and every chain line is on its own line with
// its own trailing newline (round-60 lesson). The chain and the
// function are both closed (round-67 lesson: verify brace balance
// of the new module before compiling).

use super::{cg_expr, cg_f64_load, expr_ty, fresh_lbl, is_builtin, CLASSES, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the thread builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_threadjoin")
        || is_builtin(id, "hb_threadwait")
        || is_builtin(id, "hb_threadself")
        || is_builtin(id, "hb_threadid")
        || is_builtin(id, "hb_threadismain")
        || is_builtin(id, "hb_threaddetach")
        || is_builtin(id, "hb_threadwaitforall")
}

/// Codegen for the thread builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_thread_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "hb_threadjoin") {
            // hbc_thread_join_grab: rdi=handle -> rax=ok, rdx=result tag,
            // rcx=result payload (fresh ownership for the caller).
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    mov %rdx, %rdi
    call hbc_thread_join_grab
");
            if let Some(Expr::ByRef(vn)) = args.get(1) {
                let var = env.iter().rev().find(|x| x.name == *vn).expect("checked");
                let lf = fresh_lbl();
                let lo = fresh_lbl();
                // Release the slot's previous payload before overwriting
                // (owned string, or object when classes are active).
                out.push_str(&format!("    sub $32, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
    mov %rcx, 16(%rsp)
    mov -{}(%rbp), %rax
    cmp $4, %rax
    jne .Lthj{}
    mov -{}(%rbp), %rdi
    call hbc_freestr
.Lthj{}:
", var.off, lf, var.off - 8, lf));
                out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    call hbc_float_release\n", var.off, var.off - 8));
                if !CLASSES.with(|c| c.borrow().is_empty()) {
                    out.push_str(&format!("    mov -{}(%rbp), %rax
    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@
    jne .Lthjo{}
    mov -{}(%rbp), %rdi
    call hrobj_release
.Lthjo{}:
", var.off, lo, var.off - 8, lo));
                }
                out.push_str(&format!("    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    mov 16(%rsp), %rcx
    add $32, %rsp
    mov %rdx, -{}(%rbp)
    mov %rcx, -{}(%rbp)
", var.off, var.off - 8));
            } else {
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, %rax\n    mov %rcx, %rdx\n    call hbc_float_release\n    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rax\n    add $32, %rsp\n");
                // Discarded result: free an owned-string payload.
                let l2 = fresh_lbl();
                out.push_str(&format!("    cmp $4, %rdx
    jne .Lthx{}
    sub $16, %rsp
    mov %rax, (%rsp)
    mov %rcx, %rdi
    call hbc_freestr
    mov (%rsp), %rax
    add $16, %rsp
.Lthx{}:
", l2, l2));
            }
            out.push_str("    xor %edx, %edx
");
    } else if is_builtin(id, "hb_threadwait") {
            cg_expr(&args[0], env, sigs, strs, out, target);
            // The handle waits on the stack: f64 literal loading clobbers rdi.
            out.push_str("    sub $16, %rsp
    mov %rdx, (%rsp)
");
            if args.len() == 2 {
                if expr_ty::expr_ty(&args[1], env, sigs) == Ty::F64 {
                    cg_f64_load(&args[1], env, sigs, strs, out, target);
                    out.push_str("    mov $1000, %rax
    cvtsi2sd %rax, %xmm1
    mulsd %xmm1, %xmm0
    cvttsd2si %xmm0, %rsi
");
                } else {
                    cg_expr(&args[1], env, sigs, strs, out, target);
                    out.push_str("    imul $1000, %rax, %rsi
");
                }
            } else {
                out.push_str("    mov $-1, %rsi
");
            }
            out.push_str("    mov (%rsp), %rdi
    add $16, %rsp
    call hbc_thread_wait
    xor %edx, %edx
");
    } else if is_builtin(id, "hb_threadself") {
            out.push_str("    call hbc_thread_self
    mov %rax, %rdx
    mov $14, %eax
");
    } else if is_builtin(id, "hb_threadid") {
            // No argument: this thread's kernel tid (gettid(2)). With a
            // handle: the tid the worker stored at boot (offset 80).
            if args.is_empty() {
                out.push_str("    call hbc_thread_id
");
            } else {
                cg_expr(&args[0], env, sigs, strs, out, target);
                out.push_str("    mov %rdx, %rdi
    call hbc_thread_id_of
");
            }
            out.push_str("    xor %edx, %edx
");
    } else if is_builtin(id, "hb_threadismain") {
            let _ = args;
            out.push_str("    call hbc_thread_is_main
    xor %edx, %edx
");
    } else if is_builtin(id, "hb_threaddetach") {
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    mov %rdx, %rdi
    call hbc_thread_detach
    xor %edx, %edx
");
    } else if is_builtin(id, "hb_threadwaitforall") {
            out.push_str("    call hbc_thread_waitall
    mov $1, %eax
    xor %edx, %edx
");
    }
}
