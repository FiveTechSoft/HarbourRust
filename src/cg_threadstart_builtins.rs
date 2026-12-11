// hb_threadstart arm of `cg_expr_inner`, extracted from hbc.rs in
// round 67 (2026-12-08). Forty-second split of src/hbc.rs, same method
// as rounds 14-66: the code moved verbatim, comments included. This is
// the single arm right after the round-66 hash run, lines 17569-17814 of
// the old hbc.rs: hb_threadstart -- 1 match arm, 1 builtin name, 246
// lines. It is a giant on its own: the marshal block (88 + 16*cells
// bytes, tid slot written by hbc_thread_boot), the static-name path
// (published static/lifted path byte for byte) and the dynamic-name
// path (runtime name lookup, ASCII case-fold, 63-byte cap, fail closed
// on unknown names), literal argument marshalling (Str/Int/Log/Nil as
// explicit Dyn casillas), the Dyn/Obj/Str/StrOwn argument paths, and
// the per-function thunk generation (THUNK_TEXT, once per referenced
// function: converts the marshalled Dyn casillas to the callee's
// parameter convention and normalises its return to a Dyn casilla).
//
// Separability audit (before touching anything): the arm is a single
// contiguous arm, so one dispatch arm placed where `hb_threadstart`
// stood preserves match order exactly. No builtin name of the run
// appears in any other top-level arm guard of `cg_expr_inner` (checked
// by program over the 146 top-level arms; "hb_threadstart" hits exactly
// one guard, this one). The eleven earlier dispatcher `handles`
// disjunctions do not include "hb_threadstart". No `return`/`break`/
// `continue` in the span (the only "return" is inside a comment), so
// no dispatcher-return equivalence argument is needed. Free
// identifiers: `cg_dyn_clone_if_str`, `cg_expr`, `cg_i64_tagged`,
// `cg_value`, `dyn_expr_owned`, `expr_ty`, `fresh_lbl`, `is_builtin`,
// `obj_fresh`, `thread_sig_supported` (all via `super::`), the
// `CLASSES` and `THUNK_TEXT` thread-locals (via `super::`, same pattern
// as `BLOCK_CAPTURES` in round 61), and the AST/codegen types `CgLocal`,
// `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: the arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` of one if/else chain with a single branch;
// the body stays byte-identical (12-space indent kept). No guard was
// parenthesised, so no `unused_parens` tweak was needed (unlike round
// 55), and every chain line is on its own line with its own trailing
// newline (round-60 lesson).

use super::{cg_dyn_clone_if_str, cg_expr, cg_i64_tagged, cg_value, dyn_expr_owned, expr_ty, fresh_lbl, is_builtin, obj_fresh, thread_sig_supported, CLASSES, THUNK_TEXT, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` names the hb_threadstart builtin handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_threadstart")
}

/// Codegen for the hb_threadstart builtin in `handles`: the moved arm, verbatim.
pub(crate) fn cg_threadstart_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "hb_threadstart") {
            // Marshal: block [0 state|8 rtag|16 rpay|24 ncells|32 thunk|
            // 40 stack|48 stacksz|56 tls|64 flags|72 next|80 tid|88..
            // casillas]. The tid slot is written by hbc_thread_boot
            // (gettid(2), F3: hb_threadID).
            // Each argument becomes a Dyn casilla (strings deep-copied,
            // objects retained); the thunk converts to the callee's
            // convention on the new thread.
            let l = fresh_lbl();
            // AST lifting remains authoritative for blocks and known
            // literal names. Only the string expressions it leaves intact
            // enter this runtime-name path; no new block ABI is introduced.
            let static_name = match &args[0] {
                Expr::FuncRef(f) => Some(f.clone()), _ => None,
            };
            let dynamic_name = static_name.is_none();
            let targets: Vec<(String, Vec<Ty>, Option<Ty>, bool)> = sigs.iter()
                .filter(|sg|static_name.as_ref().map(|n|n==&sg.name).unwrap_or_else(||thread_sig_supported(sg)))
                .map(|sg|(sg.name.clone(),sg.params.clone(),sg.ret,sg.nil_ret_only)).collect();
            let provided = args.len() - 1;
            let cells = provided.max(targets.iter().map(|t|t.1.len()).max().unwrap_or(0));
            let bsz = 88 + 16 * cells;
            if dynamic_name {
                out.push_str("    sub $32, %rsp\n");
                cg_value::cg_value(&args[0], env, sigs, strs, out, target);
                out.push_str("    mov %rdx, 24(%rsp)\n");
                if !(expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_))) {
                    // Snapshot before later arguments can free its source.
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                }
                out.push_str("    mov %rax, 16(%rsp)\n");
                out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n    mov %rax, (%rsp)\n    movq ${}, 24(%rax)\n",bsz,cells));
            } else {
                // Preserve the published static/lifted path byte for byte.
                out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    movq ${}, 24(%rax)\n    lea hbc_thunk_{}(%rip), %r11\n    mov %r11, 32(%rax)\n",bsz,cells,targets[0].0));
            }
            for (i, a) in args[1..].iter().enumerate() {
                let ta = expr_ty::expr_ty(a, env, sigs);
                // F3 (a): literal arguments marshal as explicit Dyn
                // casillas, no cg_expr (Expr::Str is unreachable there,
                // and Expr::Int leaves the format half of the i64
                // channel stale - the literal pins its own tag here).
                if let Expr::Str(s) = a {
                    // Intern and copy to an owned payload, the same
                    // pattern as hb_mutexNotify's literal.
                    let idx = strs.len();
                    strs.push(s.clone());
                    out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n", idx, s.as_bytes().len()));
                } else if let Expr::Int(v) = a {
                    out.push_str(&format!("    mov ${}, %rdx\n    mov $9, %eax\n", v));
                } else if let Expr::Log(b) = a {
                    out.push_str(&format!("    mov ${}, %rdx\n    mov $3, %eax\n", if *b { 1 } else { 0 }));
                } else if matches!(a, Expr::Nil) {
                    out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");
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
                            out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    jne .Lthnoobj{}\n    sub $32, %rsp\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov %rdx, %rdi\n    call hrobj_retain\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n.Lthnoobj{}:\n", l, l));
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
                out.push_str(&format!("    mov (%rsp), %r11
    mov %rax, {}(%r11)
    mov %rdx, {}(%r11)
", 88 + 16 * i, 96 + 16 * i));
            }
            for i in provided..cells {
                out.push_str(&format!("    mov (%rsp), %r11
    movq $1, {}(%r11)
    movq $0, {}(%r11)
", 88 + 16 * i, 96 + 16 * i));
            }
            if dynamic_name {
                // All actual arguments have now run, before name lookup, as
                // in Harbour. ASCII case-fold without modifying the source.
                // the name lookup stops at NUL/space/tab or 63 bytes.
                out.push_str(&format!("    mov 16(%rsp), %r10\n    xor %ecx, %ecx\n.Lthnamelen_{}:\n    cmp 24(%rsp), %rcx\n    jae .Lthnamelen_done_{}\n    cmp $63, %rcx\n    jae .Lthnamelen_done_{}\n    movzbq (%r10,%rcx), %r11\n    test %r11, %r11\n    jz .Lthnamelen_done_{}\n    cmp $32, %r11\n    je .Lthnamelen_done_{}\n    cmp $9, %r11\n    je .Lthnamelen_done_{}\n    inc %rcx\n    jmp .Lthnamelen_{}\n.Lthnamelen_done_{}:\n    mov %rcx, 24(%rsp)\n",l,l,l,l,l,l,l,l));
                for (j, (name, _, _, _)) in targets.iter().enumerate() {
                    out.push_str(&format!("    mov 16(%rsp), %r10\n    cmpq ${}, 24(%rsp)\n    jne .Lthname_{}_{}\n",name.len(),l,j));
                    for (i,ch) in name.bytes().enumerate() {
                        out.push_str(&format!("    movzbq {}(%r10), %r11\n",i));
                        if ch.is_ascii_lowercase() {
                            out.push_str(&format!("    cmp $65, %r11\n    jb .Lthcase_{}_{}_{}\n    cmp $90, %r11\n    ja .Lthcase_{}_{}_{}\n    add $32, %r11\n.Lthcase_{}_{}_{}:\n",l,j,i,l,j,i,l,j,i));
                        }
                        out.push_str(&format!("    cmp ${}, %r11\n    jne .Lthname_{}_{}\n",ch,l,j));
                    }
                    out.push_str(&format!("    mov (%rsp), %r10\n    lea hbc_thunk_{}(%rip), %r11\n    mov %r11, 32(%r10)\n    jmp .Lthselected_{}\n.Lthname_{}_{}:\n",name,l,l,j));
                }
                // Unknown/incompatible names fail closed. Full Harbour
                // substitution/recovery is not part of the thread ABI.
                let msg = "hb_threadStart: unknown or unsupported function name\n";
                let idx=strs.len(); strs.push(msg.to_string());
                out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n    mov ${}, %edx\n    call hbc_eprint_str\n    jmp hbc_panic_exit\n.Lthselected_{}:\n",idx,msg.len(),l));
                out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");
            }
            out.push_str(&format!("    mov (%rsp), %rdi
    call hbc_thread_start
    add ${}, %rsp
    test %rax, %rax
    jz .Lthf{}
    mov %rax, %rdx
    mov $14, %eax
    jmp .Lthd{}
.Lthf{}:
    mov $1, %eax
    xor %edx, %edx
.Lthd{}:
", if dynamic_name {32} else {16}, l, l, l, l));
            // Thunk (generated once per referenced function): converts the
            // marshaled Dyn casillas to the callee's parameter convention
            // and normalizes its return to a Dyn casilla for the joiner.
            for (fname, params, ret, nil_ret_only) in &targets {
            let nparams=params.len();
            THUNK_TEXT.with(|t| {
                let mut v = t.borrow_mut();
                if !v.iter().any(|(n, _)| n == fname) {
                    let mut th = String::new();
                    th.push_str(&format!(".text\nhbc_thunk_{}:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    mov %rdi, %rbx
", fname));
                    for (i, pt) in params.iter().enumerate() {
                        match pt {
                            Ty::Dyn => th.push_str(&format!("    mov {}(%rbx), %rax
    mov {}(%rbx), %rdx
    sub $16, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
", 88 + 16 * i, 96 + 16 * i)),
                            Ty::I64 => th.push_str(&format!("    mov {}(%rbx), %rax
    mov {}(%rbx), %rdx
    call hbc_dyn_to_i64
    sub $16, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
", 88 + 16 * i, 96 + 16 * i)),
                            Ty::Obj(_) => th.push_str(&format!("    mov {}(%rbx), %rax
    sub $16, %rsp
    mov %rax, (%rsp)
    movq $0, 8(%rsp)
", 96 + 16 * i)),
                            _ => unreachable!("checked"),
                        }
                    }
                    th.push_str(&format!("    call hbc_fn_{}\n",fname));
                    if nparams > 0 { th.push_str(&format!("    add ${}, %rsp
", 16 * nparams)); }
                    if *nil_ret_only || (*ret).is_none() { th.push_str("    mov $1, %eax
    xor %edx, %edx
"); }
                    else {
                        match (*ret).unwrap() {
                            Ty::I64 => th.push_str("    mov %rax, %r11
    imul $9, %rdx, %rax
    mov %r11, %rdx
"),
                            Ty::Bool => th.push_str("    mov %rax, %rdx
    mov $3, %eax
"),
                            Ty::Dyn => {},
                            Ty::Str => th.push_str("    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_strcpy
    mov %rax, %rdx
    mov $4, %eax
"),
                            Ty::StrOwn => th.push_str("    sub $32, %rsp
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
"),
                            Ty::Obj(_) => th.push_str("    mov %rax, %rdx
    mov $13, %eax
"),
                            _ => unreachable!("checked"),
                        }
                    }
                    th.push_str("    pop %r12
    pop %rbx
    pop %rbp
    ret
");
                    v.push((fname.clone(), th));
                }
            });
            }
    }
}
