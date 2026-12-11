// hb_mutexcreate / hb_mutexlock / hb_mutexunlock / hb_mutexeval /
// hb_mutexnotify / hb_mutexnotifyall / hb_mutexsubscribenow /
// hb_threadonce / hb_mutexsubscribe / hb_mutexqueueinfo arms of
// `cg_expr_inner`, extracted from hbc.rs in round 69 (2026-12-08).
// Forty-fourth split of src/hbc.rs, same method as rounds 14-68: the
// code moved verbatim, comments included. This is the contiguous run
// right after the round-68 thread run, lines 17573-17983 of the old
// hbc.rs: 9 arms, 10 builtin names, 410 lines. The mutex family:
// hb_mutexcreate makes a mutex (tag 14 Dyn); hb_mutexlock locks with
// an optional F64 timeout in seconds (ms in %rsi, -1 = wait forever);
// hb_mutexunlock unlocks; hb_mutexeval locks, evaluates a zero-arg
// block and unlocks, returning the block's integer; hb_mutexnotify /
// hb_mutexnotifyall marshal a value like a hb_threadStart argument
// and enqueue (notify) or broadcast it (notifyAll); hb_mutexsubscribenow
// and hb_mutexsubscribe wait for a queued/broadcast value and store it
// into a @variable, freeing the slot's previous payload first (a
// broadcast payload is cloned/retained before the store; a timeout
// leaves the @variable untouched); hb_threadonce claims a futex control
// casilla and runs a block once (winner) or returns .F. (losers);
// hb_mutexqueueinfo reads waiter/queue counts under the queue spinlock
// and stores them into @count variables (1-arg form returns .T.).
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where `hb_mutexcreate` stood
// preserves match order exactly. No builtin name of the run appears
// in any other top-level arm guard of `cg_expr_inner` (checked by
// program over the top-level arms; each name hits exactly one guard,
// this one). The fourteen earlier dispatcher `handles` disjunctions do
// not include these names. No `return`/`break`/`continue` in the span,
// so no dispatcher-return equivalence argument is needed. Free
// identifiers: `cg_expr`, `cg_f64_load`, `cg_i64_tagged`,
// `cg_dyn_clone_if_str`, `dyn_expr_owned`, `expr_ty`, `fresh_lbl`,
// `is_builtin`, `obj_fresh` (all via `super::`), the `CLASSES`
// thread-local (via `super::`, same pattern as `BLOCK_CAPTURES` in
// round 61), and the AST/codegen types `CgLocal`, `Expr`, `Sig`,
// `Target`, `Ty`.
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

use super::{cg_dyn_clone_if_str, cg_expr, cg_f64_load, cg_i64_tagged, dyn_expr_owned, expr_ty, fresh_lbl, is_builtin, obj_fresh, CLASSES, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the mutex builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_mutexcreate")
        || is_builtin(id, "hb_mutexlock")
        || is_builtin(id, "hb_mutexunlock")
        || is_builtin(id, "hb_mutexeval")
        || is_builtin(id, "hb_mutexnotify")
        || is_builtin(id, "hb_mutexnotifyall")
        || is_builtin(id, "hb_mutexsubscribenow")
        || is_builtin(id, "hb_threadonce")
        || is_builtin(id, "hb_mutexsubscribe")
        || is_builtin(id, "hb_mutexqueueinfo")
}

/// Codegen for the mutex builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_mutex_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "hb_mutexcreate") {
            out.push_str("    call hbc_mutex_create
    mov %rax, %rdx
    mov $14, %eax
");
    } else if is_builtin(id, "hb_mutexlock") {
            // The mutex waits on the stack: f64 literal loading clobbers rdi.
            cg_expr(&args[0], env, sigs, strs, out, target);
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
    call hbc_mutex_lock
    xor %edx, %edx
");
    } else if is_builtin(id, "hb_mutexunlock") {
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    mov %rdx, %rdi
    call hbc_mutex_unlock
    xor %edx, %edx
");
    } else if is_builtin(id, "hb_mutexeval") {
            // lock; eval the zero-argument block; unlock; the block's
            // integer return is the expression's value (mt10/mt11).
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    sub $32, %rsp
    mov %rdx, (%rsp)
    mov %rdx, %rdi
    mov $-1, %rsi
    call hbc_mutex_lock
");
            cg_expr(&args[1], env, sigs, strs, out, target);
            out.push_str("    mov %rax, %r11
    test $1, %r11
    jz 8f
    dec %r11
    mov 8(%r11), %r10
    lea 16(%r11,%r10), %r10
    mov (%r11), %r11
8:
    call *%r11
    mov %rax, 8(%rsp)
    mov (%rsp), %rdi
    call hbc_mutex_unlock
    mov 8(%rsp), %rax
    add $32, %rsp
    xor %edx, %edx
");
    } else if is_builtin(id, "hb_mutexnotify") || is_builtin(id, "hb_mutexnotifyall") {
            // Marshal the value like a hb_threadStart argument (owned Dyn
            // pair: strings deep-copied, objects retained); the helper
            // enqueues (notify) or broadcasts it (notifyAll).
            let l = fresh_lbl();
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp
    mov %rdx, (%rsp)
");
            if args.len() == 2 {
                let a = &args[1];
                let ta = expr_ty::expr_ty(a, env, sigs);
                if let Expr::Str(s) = a {
                    // Literal: intern and copy to an owned payload (cg_expr
                    // never sees Expr::Str).
                    let idx = strs.len();
                    strs.push(s.clone());
                    out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n", idx, s.as_bytes().len()));
                } else {
                cg_expr(a, env, sigs, strs, out, target);
                match ta {
                    Ty::I64 => cg_i64_tagged(out),
                    Ty::Bool => out.push_str("    mov %rax, %rdx
    mov $3, %eax
"),
                    Ty::Dyn => {
                        if !dyn_expr_owned::dyn_expr_owned(a) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
                        if !CLASSES.with(|c| c.borrow().is_empty()) {
                            out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@
    jne .Lmxnoobj{}
    sub $32, %rsp
    mov %rax, 8(%rsp)
    mov %rdx, 16(%rsp)
    mov %rdx, %rdi
    call hrobj_retain
    mov 8(%rsp), %rax
    mov 16(%rsp), %rdx
    add $32, %rsp
.Lmxnoobj{}:
", l, l));
                        }
                    },
                    Ty::Obj(_) => {
                        if !obj_fresh::obj_fresh(a, env, sigs) {
                            out.push_str("    sub $16, %rsp
    mov %rax, (%rsp)
    mov %rax, %rdi
    call hrobj_retain
    mov (%rsp), %rax
    add $16, %rsp
");
                        }
                        out.push_str("    mov %rax, %rdx
    mov $13, %eax
");
                    },
                    Ty::Str | Ty::StrOwn => {
                        let temp = ta == Ty::StrOwn && !matches!(a, Expr::Var(_));
                        if temp {
                            out.push_str("    sub $32, %rsp
    mov %rax, 8(%rsp)
    mov %rdx, 16(%rsp)
    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_strcpy
    mov %rax, 24(%rsp)
    mov 8(%rsp), %rdi
    call hbc_freestr
    mov 24(%rsp), %rdx
    add $32, %rsp
    mov $4, %eax
");
                        } else {
                            out.push_str("    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_strcpy
    mov %rax, %rdx
    mov $4, %eax
");
                        }
                    },
                    _ => unreachable!("checked"),
                }
                }
            } else {
                out.push_str("    mov $1, %eax
    xor %edx, %edx
");
            }
            let helper = if is_builtin(id, "hb_mutexnotifyall") { "hbc_mutex_notify_all" } else { "hbc_mutex_notify" };
            out.push_str(&format!("    mov %rax, %rsi
    mov (%rsp), %rdi
    add $16, %rsp
    call {}
    mov $1, %eax
    xor %edx, %edx
", helper));
    } else if is_builtin(id, "hb_mutexsubscribenow") {
            // hbc_mutex_subscribe(rdi=mutex, rsi=ms) -> rax = 0 timeout /
            // 1 queued value / 2 broadcast value, rdx = tag, rcx = payload.
            // A broadcast payload belongs to the MutexBlock: cloned here
            // before the store (strings strcpy, objects retained when
            // classes are active); a queued payload moves with its node.
            // A timeout leaves the @variable untouched (mt13/mt14).
            let vn = if let Expr::ByRef(vn) = &args[2] { vn.clone() } else { unreachable!("checked") };
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp
    mov %rdx, (%rsp)
");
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
            out.push_str("    mov (%rsp), %rdi
    add $16, %rsp
    call hbc_mutex_subscribenow
");
            let l = fresh_lbl();
            let var = env.iter().rev().find(|x| x.name == *vn).expect("checked");
            out.push_str(&format!("    test %rax, %rax
    jz .Lmxs_done{}
    cmp $2, %rax
    jne .Lmxs_own{}
    @HBC_TAG_KIND@cmp $4, %rdx@HBC_TAG_END@
    jne .Lmxs_nstr{}
    mov %rcx, %rdi
    mov -8(%rcx), %rsi
    call hbc_strcpy
    mov %rax, %rcx
.Lmxs_nstr{}:
", l, l, l, l));
            if !CLASSES.with(|c| c.borrow().is_empty()) {
                out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %rdx@HBC_TAG_END@
    jne .Lmxs_nobj{}
    mov %rcx, %rdi
    call hrobj_retain
.Lmxs_nobj{}:
", l, l));
            }
            // Free the slot's previous payload, then store the pair.
            out.push_str(&format!(".Lmxs_own{}:
    sub $32, %rsp
    mov %rdx, (%rsp)
    mov %rcx, 8(%rsp)
    mov -{}(%rbp), %rax
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Lmxs_nf{}
    mov -{}(%rbp), %rdi
    call hbc_freestr
.Lmxs_nf{}:
", l, var.off, l, var.off - 8, l));
            out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    call hbc_float_release\n",var.off,var.off-8));
            if !CLASSES.with(|c| c.borrow().is_empty()) {
                out.push_str(&format!("    mov -{}(%rbp), %rax
    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@
    jne .Lmxs_nfo{}
    mov -{}(%rbp), %rdi
    call hrobj_release
.Lmxs_nfo{}:
", var.off, l, var.off - 8, l));
            }
            out.push_str(&format!("    mov (%rsp), %rdx
    mov 8(%rsp), %rcx
    add $32, %rsp
    mov %rdx, -{}(%rbp)
    mov %rcx, -{}(%rbp)
    mov $1, %eax
.Lmxs_done{}:
    xor %edx, %edx
", var.off, var.off - 8, l));
    } else if is_builtin(id, "hb_threadonce") {
            // hb_threadOnce(@control [, bBlock]) -> logical (F4 oracles
            // ton01/ton02/ton03). The control casilla is the futex
            // state word: a LOCAL Dyn is addressed in-frame (tag at
            // -off, payload at -off+8); a NIL STATIC is a RefDyn slot
            // holding the casilla's address. hbc_thread_once_enter
            // claims the slot (winner runs the block in its own thread
            // with the same `call *%r11` shape as hb_mutexEval, then
            // publishes .T. through hbc_thread_once_done; the block's
            // return is discarded); losers slept on the futex and
            // return .F.. The 1-arg form claims without a block
            // (hbc_thread_once_claim, oracle ton03).
            let vn = if let Expr::ByRef(vn) = &args[0] { vn.clone() } else { unreachable!("checked") };
            let var = env.iter().rev().find(|x| x.name == *vn).expect("checked");
            if var.ty == Ty::RefDyn {
                out.push_str(&format!("    mov -{}(%rbp), %rdi\n", var.off));
            } else {
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n", var.off));
            }
            if args.len() == 1 {
                out.push_str("    call hbc_thread_once_claim\n    xor %edx, %edx\n");
            } else {
                let l = fresh_lbl();
                out.push_str(&format!("    sub $32, %rsp\n    mov %rdi, (%rsp)\n    call hbc_thread_once_enter\n    test %rax, %rax\n    jz .Loce_done{}\n", l));
                cg_expr(&args[1], env, sigs, strs, out, target);
                out.push_str(&format!("    mov %rax, %r11\n    test $1, %r11\n    jz 8f\n    dec %r11\n    mov 8(%r11), %r10\n    lea 16(%r11,%r10), %r10\n    mov (%r11), %r11\n8:\n    call *%r11\n    mov (%rsp), %rdi\n    call hbc_thread_once_done\n    mov $1, %eax\n.Loce_done{}:\n    add $32, %rsp\n    xor %edx, %edx\n", l));
            }
    } else if is_builtin(id, "hb_mutexsubscribe") {
            // hbc_mutex_subscribe(rdi=mutex, rsi=ms) -> rax = 0 timeout /
            // 1 queued value / 2 broadcast value, rdx = tag, rcx = payload.
            // A broadcast payload belongs to the MutexBlock: cloned here
            // before the store (strings strcpy, objects retained when
            // classes are active); a queued payload moves with its node.
            // A timeout leaves the @variable untouched (mt13/mt14).
            let vn = if let Expr::ByRef(vn) = &args[2] { vn.clone() } else { unreachable!("checked") };
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp
    mov %rdx, (%rsp)
");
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
            out.push_str("    mov (%rsp), %rdi
    add $16, %rsp
    call hbc_mutex_subscribe
");
            let l = fresh_lbl();
            let var = env.iter().rev().find(|x| x.name == *vn).expect("checked");
            out.push_str(&format!("    test %rax, %rax
    jz .Lmxs_done{}
    cmp $2, %rax
    jne .Lmxs_own{}
    @HBC_TAG_KIND@cmp $4, %rdx@HBC_TAG_END@
    jne .Lmxs_nstr{}
    mov %rcx, %rdi
    mov -8(%rcx), %rsi
    call hbc_strcpy
    mov %rax, %rcx
.Lmxs_nstr{}:
", l, l, l, l));
            if !CLASSES.with(|c| c.borrow().is_empty()) {
                out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %rdx@HBC_TAG_END@
    jne .Lmxs_nobj{}
    mov %rcx, %rdi
    call hrobj_retain
.Lmxs_nobj{}:
", l, l));
            }
            // Free the slot's previous payload, then store the pair.
            out.push_str(&format!(".Lmxs_own{}:
    sub $32, %rsp
    mov %rdx, (%rsp)
    mov %rcx, 8(%rsp)
    mov -{}(%rbp), %rax
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Lmxs_nf{}
    mov -{}(%rbp), %rdi
    call hbc_freestr
.Lmxs_nf{}:
", l, var.off, l, var.off - 8, l));
            out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    call hbc_float_release\n",var.off,var.off-8));
            if !CLASSES.with(|c| c.borrow().is_empty()) {
                out.push_str(&format!("    mov -{}(%rbp), %rax
    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@
    jne .Lmxs_nfo{}
    mov -{}(%rbp), %rdi
    call hrobj_release
.Lmxs_nfo{}:
", var.off, l, var.off - 8, l));
            }
            out.push_str(&format!("    mov (%rsp), %rdx
    mov 8(%rsp), %rcx
    add $32, %rsp
    mov %rdx, -{}(%rbp)
    mov %rcx, -{}(%rbp)
    mov $1, %eax
.Lmxs_done{}:
    xor %edx, %edx
", var.off, var.off - 8, l));
    } else if is_builtin(id, "hb_mutexqueueinfo") {
            // hbc_mutex_queue_info(rdi=mutex) -> rax = waiter count,
            // rdx = queued values (read under the queue spinlock).
            // 3-arg form: each count lands in its @variable as a Dyn
            // runtime-int casilla (tag 0), freeing any old string or
            // object payload first (hb_mutexSubscribe's store pattern).
            // 1-arg form: .T. (f03/mt18).
            cg_expr(&args[0], env, sigs, strs, out, target);
            if args.len() == 3 {
                out.push_str("    mov %rdx, %rdi
    sub $48, %rsp
    call hbc_mutex_queue_info
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
");
                for (k, a) in args[1..].iter().enumerate() {
                    let vn = if let Expr::ByRef(vn) = a { vn.clone() } else { unreachable!("checked") };
                    let var = env.iter().rev().find(|x| x.name == *vn).expect("checked");
                    let l = fresh_lbl();
                    out.push_str(&format!("    mov {}(%rsp), %rax
    mov %rax, 16(%rsp)
    mov -{}(%rbp), %rax
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Lmqi_nf{}
    mov -{}(%rbp), %rdi
    call hbc_freestr
.Lmqi_nf{}:
", 8 * k, var.off, l, var.off - 8, l));
                    out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    call hbc_float_release\n",var.off,var.off-8));
                    if !CLASSES.with(|c| c.borrow().is_empty()) {
                        out.push_str(&format!("    mov -{}(%rbp), %rax
    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@
    jne .Lmqi_nfo{}
    mov -{}(%rbp), %rdi
    call hrobj_release
.Lmqi_nfo{}:
", var.off, l, var.off - 8, l));
                    }
                    out.push_str(&format!("    mov 16(%rsp), %rax
    mov %rax, -{}(%rbp)
    movq $0, -{}(%rbp)
", var.off - 8, var.off));
                }
                out.push_str("    add $48, %rsp
");
            }
            out.push_str("    mov $1, %eax
    xor %edx, %edx
");
    }
}
