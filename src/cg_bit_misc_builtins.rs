// Bit / min-max / empty / procname / hb_eol / hb_memcheck arms of
// `cg_expr_inner`, extracted from hbc.rs in round 72 (2026-12-08).
// Split of src/hbc.rs, same method as rounds 14-71: the code moved
// verbatim, comments included. This is the contiguous run right after
// the round-71 afill/array run, lines 17579-17691 of the old hbc.rs:
// is_bitindex (hb_bittest/hb_bitset/hb_bitreset), is_bitop
// (hb_bitand/hb_bitor/hb_bitxor/hb_bitnot), min/max, empty,
// procname/procline, hb_eol, hb_memcheck -- 7 match arms, 14 builtin
// names, 113 lines.
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where `is_bitindex` stood
// preserves match order exactly. No builtin name of the run appears
// in any other top-level arm guard of `cg_expr_inner` AFTER the span,
// and no earlier dispatcher `handles` disjunction includes any of
// them (checked by program over the 93 top-level arms). One caveat,
// order-preserving: `min`/`max` ALSO have an earlier Dyn guard at
// line 16819 (`(is_builtin(id,"min") || is_builtin(id,"max")) &&
// args.len()==2 && expr_ty(e,env,sigs)==Ty::Dyn`, via cg_dyn_minmax),
// which sits BEFORE the span and still wins first for Dyn args -- the
// dispatcher sits exactly where the old 17614 arm stood, so nothing
// changes for Dyn or non-Dyn min/max. The other quoted occurrences of
// the names inside the function are all inside the span (arm bodies).
// No `return`, `break` or `continue` in the span, so no
// dispatcher-return equivalence argument is needed. Free helpers are
// `cg_concat_drop`, `cg_dyn_int_trunc`, `cg_dyn_stack_release`,
// `cg_expr`, `cg_f64_load`, `cg_value`, `dyn_expr_owned`, `expr_ty`,
// `fresh_lbl`, `is_bitindex`, `is_bitop`, `is_builtin` and
// `timestamp::{known, scalar_empty}` (all via `super::`), plus the
// thread-locals `CURDIR_LINUX_NATIVE`, `DBF_USED`,
// `DECIMAL_LOCAL_PROFILE`, `MACRO_CONTEXT` and the AST/codegen types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if guard => open-brace ... close-brace` becomes
// a branch `if guard open-brace ...` of one if/else chain; bodies stay
// byte-identical (12-space indent kept). No guard was parenthesised,
// so no `unused_parens` tweak was needed (unlike round 55), and every
// chain line is on its own line with its own trailing newline (round
// 60 lesson). The chain and the function are both closed (round-67
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson).
use super::{cg_concat_drop, cg_dyn_int_trunc, cg_dyn_stack_release, cg_expr, cg_f64_load, cg_value, dyn_expr_owned, expr_ty, fresh_lbl, is_bitindex, is_bitop, is_builtin, timestamp, CURDIR_LINUX_NATIVE, DBF_USED, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the bit / min-max / empty / procname / hb_eol / hb_memcheck builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_bitindex(id) || is_bitop(id)
        || is_builtin(id, "min") || is_builtin(id, "max")
        || is_builtin(id, "empty")
        || is_builtin(id, "procname") || is_builtin(id, "procline")
        || is_builtin(id, "hb_eol") || is_builtin(id, "hb_memcheck") || super::builtin_names::is_posix_getpid(id)
        || super::builtin_names::is_nwuid_fallback(id)
        || super::builtin_names::is_ft_setdate(id) || super::builtin_names::is_ft_settime(id)
}

/// Codegen for the builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_bit_misc_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_bitindex(id) {
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {cg_dyn_int_trunc(&args[0],env,sigs,strs,out,target);} else {
            cg_expr(&args[0],env,sigs,strs,out,target);}
            let op = if is_builtin(id,"hb_bittest") {"bt"} else if is_builtin(id,"hb_bitset") {"bts"} else {"btr"};
            if let Expr::Int(v)=&args[1] {
                let bit=v.parse::<u32>().expect("checked");
                out.push_str(&format!("    {} ${}, %rax\n",op,bit));
            } else {
                // Only a checked I64 or local Dyn variable reaches this arm. Its load
                // cannot allocate or throw; no owned temporary crosses it.
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[1],env,sigs,strs,out,target);
                if expr_ty::expr_ty(&args[1],env,sigs)==Ty::Dyn {
                    let k=fresh_lbl();
                    // Borrow an integer tag only. No F64 truncation and no
                    // untyped payload reinterpretation. Restore the spill
                    // before entering the existing type-error route.
                    out.push_str(&format!("    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@\n    je .Lbidxok{k}\n    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@\n    je .Lbidxok{k}\n    add $16, %rsp\n    jmp hbc_type_error\n.Lbidxok{k}:\n    mov %rdx, %rax\n"));
                }
                out.push_str(&format!("    mov %rax, %rcx\n    mov (%rsp), %rax\n    add $16, %rsp\n    {} %rcx, %rax\n",op));
            }
            if is_builtin(id,"hb_bittest") { out.push_str("    setc %al\n    movzbq %al, %rax\n"); }
    } else if is_bitop(id) {
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {cg_dyn_int_trunc(&args[0],env,sigs,strs,out,target);}else{cg_expr(&args[0], env, sigs, strs, out, target);}
            if is_builtin(id,"hb_bitnot") { out.push_str("    not %rax\n"); }
            else {
                for a in &args[1..] {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    if expr_ty::expr_ty(a,env,sigs)==Ty::Dyn {cg_dyn_int_trunc(a,env,sigs,strs,out,target);}else{cg_expr(a, env, sigs, strs, out, target);}
                    let op = if is_builtin(id,"hb_bitand") {"and"} else if is_builtin(id,"hb_bitor") {"or"} else {"xor"};
                    out.push_str(&format!("    {} (%rsp), %rax\n    add $16, %rsp\n",op));
                }
            }
    } else if is_builtin(id, "min") || is_builtin(id, "max") {
            let k = fresh_lbl();
            if expr_ty::expr_ty(&args[0], env, sigs) == Ty::F64 {
                cg_f64_load(&args[0], env, sigs, strs, out, target);
                out.push_str("    sub $32, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rdi, 8(%rsp)\n");
                cg_f64_load(&args[1], env, sigs, strs, out, target);
                out.push_str("    movsd (%rsp), %xmm1\n    ucomisd %xmm0, %xmm1\n");
                let jump = if is_builtin(id, "min") { "jbe" } else { "jae" };
                // Ordered ties choose the FIRST item, including decimal metadata.
                out.push_str(&format!("    jp .Lmm_done{}\n    {} .Lmm_first{}\n    jmp .Lmm_done{}\n.Lmm_first{}:\n    movsd (%rsp), %xmm0\n    mov 8(%rsp), %rdi\n.Lmm_done{}:\n    add $32, %rsp\n", k,jump,k,k,k,k));
            } else {
                cg_expr(&args[0], env, sigs, strs, out, target);
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[1], env, sigs, strs, out, target);
                out.push_str("    mov (%rsp), %r10\n    cmp %rax, %r10\n");
                let jump = if is_builtin(id, "min") { "jle" } else { "jge" };
                out.push_str(&format!("    {} .Lmm_first{}\n    jmp .Lmm_done{}\n.Lmm_first{}:\n    mov %r10, %rax\n.Lmm_done{}:\n    add $16, %rsp\n", jump,k,k,k,k));
            }
    } else if is_builtin(id, "empty") {
            let e = &args[0];
            let t = expr_ty::expr_ty(e, env, sigs);
            match t {
                Ty::F64 => {
                    cg_f64_load(e, env, sigs, strs, out, target);
                    out.push_str("    xorpd %xmm1, %xmm1\n    ucomisd %xmm1, %xmm0\n    sete %al\n    setnp %dl\n    and %dl, %al\n    movzbq %al, %rax\n");
                }
                Ty::Str | Ty::StrOwn => {
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    let tmp = t == Ty::StrOwn && !matches!(e, Expr::Var(_));
                    if tmp { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"); }
                    let k = fresh_lbl();
                    out.push_str(&format!("    mov %rax, %r10\n    mov %rdx, %rcx\n    mov $1, %eax\n.Lempty_loop{}:\n    test %rcx, %rcx\n    jz .Lempty_done{}\n    movzbl (%r10), %edx\n    cmp $32, %edx\n    je .Lempty_next{}\n    cmp $9, %edx\n    je .Lempty_next{}\n    cmp $10, %edx\n    je .Lempty_next{}\n    cmp $13, %edx\n    jne .Lempty_bad{}\n.Lempty_next{}:\n    inc %r10\n    dec %rcx\n    jmp .Lempty_loop{}\n.Lempty_bad{}:\n    xor %eax, %eax\n.Lempty_done{}:\n", k,k,k,k,k,k,k,k,k,k));
                    if tmp { out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    add $16, %rsp\n"); }
                }
                Ty::Arr(k) => { out.push_str(&format!("    mov ${}, %eax\n", if k == 0 {1} else {0})); }
                Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash => {
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    out.push_str("    test %rdx, %rdx\n    sete %al\n    movzbq %al, %rax\n");
                }
                Ty::Dyn => {
                    if timestamp::scalar_empty() || (CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) && !DBF_USED.with(|v|v.get()) && !timestamp::known(e) && matches!(e,Expr::Var(_))){
                        cg_value::cg_value(e,env,sigs,strs,out,target);
                        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_ts_empty\n    mov %rax, 16(%rsp)\n");
                        if dyn_expr_owned::dyn_expr_owned(e){cg_concat_drop::cg_concat_drop(out,0);}
                        out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n    cmp $2, %rax\n    je hbc_type_error\n");
                    }else if timestamp::known(e){
                        cg_value::cg_value(e,env,sigs,strs,out,target);
                        out.push_str("    cmp $17, %rax\n    jne hbc_type_error\n    test %rdx, %rdx\n    sete %al\n    movzbq %al, %rax\n");
                    }else if DBF_USED.with(|v|v.get()) {
                        cg_value::cg_value(e,env,sigs,strs,out,target);
                        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrdbf_app_empty\n");
                        if dyn_expr_owned::dyn_expr_owned(e) { cg_dyn_stack_release::cg_dyn_stack_release(out,0,true); }
                        out.push_str("    add $16, %rsp\n");
                    }else{out.push_str("    mov $1, %eax\n");}
                }
                Ty::Block(..) => { cg_expr(e, env, sigs, strs, out, target); out.push_str("    xor %eax, %eax\n"); }
                Ty::I64 | Ty::Bool | Ty::Date => {
                    cg_expr(e, env, sigs, strs, out, target);
                    out.push_str("    test %rax, %rax\n    sete %al\n    movzbq %al, %rax\n");
                }
                _ => unreachable!("checked Empty shape"),
            }
    } else if is_builtin(id, "procname") || is_builtin(id,"procline") {
            if let Some(level) = args.first() { cg_expr(level,env,sigs,strs,out,target); }
            else { out.push_str("    xor %eax, %eax\n"); }
            out.push_str(if is_builtin(id,"procname") { "    call hbc_procname\n" } else { "    call hbc_procline\n" });
    } else if is_builtin(id, "hb_eol") {
            let eol = if matches!(target, Target::Windows) { "\r\n" } else { "\n" };
            let ix = strs.len(); strs.push(eol.to_string());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n    mov ${}, %edx\n", ix, eol.len()));
    } else if super::builtin_names::is_posix_getpid(id) {
        // Native Linux x86-64 __NR_getpid. The syscall clobbers rcx/r11.
        out.push_str("    push %rcx\n    push %r11\n    mov $39, %eax\n    syscall\n    pop %r11\n    pop %rcx\n");
    } else if super::builtin_names::is_nwuid_fallback(id) {
        if let Some(arg) = args.first().filter(|arg| !matches!(arg, Expr::Nil)) {
            cg_expr(arg, env, sigs, strs, out, target);
        }
        let ix = strs.len();
        strs.push(String::new());
        out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n    xor %edx, %edx\n", ix));
    } else if super::builtin_names::is_ft_setdate(id) {
        if let Some(arg) = args.first().filter(|arg| !matches!(arg, Expr::Nil)) {
            cg_expr(arg, env, sigs, strs, out, target);
        }
        // The native hbnf fallback does not change the clock.
        out.push_str("    xor %eax, %eax\n");
    } else if super::builtin_names::is_ft_settime(id) {
        if let Some(arg) = args.first().filter(|arg| !matches!(arg, Expr::Nil)) {
            let temp = expr_ty::expr_ty(arg, env, sigs) == Ty::StrOwn && !matches!(arg, Expr::Var(_));
            cg_value::cg_value(arg, env, sigs, strs, out, target);
            if temp {
                out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n");
            }
        }
        out.push_str("    xor %eax, %eax\n");
    } else if is_builtin(id, "hb_memcheck") {
            // alloc/free balance counters (test harness only).
            out.push_str("    mov hbc_mem_allocs(%rip), %rax\n    sub hbc_mem_frees(%rip), %rax\n");
    }
}
