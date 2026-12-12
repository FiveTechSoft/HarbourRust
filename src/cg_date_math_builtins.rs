// Date/math builtin arms of `cg_expr_inner`, extracted
// from hbc.rs in round 63 (2026-12-08). Thirty-ninth split of
// src/hbc.rs, same method as rounds 14-62: the code moved verbatim,
// comments included. This is the contiguous run of arms right after
// the round-61 pad/val run and the round-62 aclone/atail/asort run,
// lines 17561-17628 of the old hbc.rs: day/month/dow, cdow/cmonth,
// dtoc, sqrt/exp/log, tone, hb_idlesleep -- 6 match arms, 11 builtin
// names, 68 lines.
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where day stood preserves
// match order exactly. No builtin name of the run appears in any
// other top-level arm guard of `cg_expr_inner` (checked by program
// over the 156 top-level arms). The eight earlier dispatcher
// `handles` disjunctions do not include any of these names. No
// `return`/`break`/`continue` in the span. Free identifiers:
// `cg_value`, `cg_f64_operand`, `expr_ty`, `dyn_expr_owned`,
// `fresh_lbl`, `is_builtin` (all via `super::`), the `CLASSES`
// thread-local (via `super::`, same pattern as BLOCK_CAPTURES in
// round 61), and the AST/codegen types `CgLocal`, `Expr`, `Sig`,
// `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain; bodies stay byte-identical (12-space indent kept).
// No guard was parenthesised, so no `unused_parens` tweak was needed
// (unlike round 55), and every chain line is on its own line with its
// own trailing newline (round 60 lesson).
use super::{cg_f64_operand, cg_value, dyn_expr_owned, expr_ty, fresh_lbl, is_builtin, CLASSES, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the date/math builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    super::builtin_names::is_workdays(id) || ["day", "month", "dow"].iter().any(|b| is_builtin(id, b))
        || ["cdow", "cmonth"].iter().any(|b| is_builtin(id, b))
        || is_builtin(id, "dtoc")
        || ["sqrt", "exp", "log"].iter().any(|b| is_builtin(id, b))
        || is_builtin(id, "tone")
        || is_builtin(id, "hb_idlesleep") || super::builtin_names::is_ft_sleep(id)
}

/// Codegen for the date/math builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_date_math_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if super::builtin_names::is_workdays(id) {
        // Packed dates are scalar snapshots. Save the left value before
        // emitting the right expression, which can call user code.
        cg_value::cg_value(&args[0], env, sigs, strs, out, target);
        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
        cg_value::cg_value(&args[1], env, sigs, strs, out, target);
        out.push_str("    mov %rax, %rsi\n    mov (%rsp), %rdi\n    add $16, %rsp\n    call hbc_ft_workdays\n");
    } else if ["day","month","dow"].iter().any(|b|is_builtin(id,b)) {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, %rdi
    call hbc_{}
    xor %edx, %edx
", id.to_lowercase()));
    } else if ["cdow","cmonth"].iter().any(|b|is_builtin(id,b)) {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, %rdi
    call hbc_{}
    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_strcpy
", id.to_lowercase()));
    } else if is_builtin(id,"dtoc") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi
    call hbc_dtoc
");
    } else if ["sqrt","exp","log"].iter().any(|b|is_builtin(id,b)) {
            cg_f64_operand(&args[0],env,sigs,strs,out,target);
            out.push_str(&format!("    call hbc_math_{}
", id.to_lowercase()));
    } else if is_builtin(id,"tone") {
            // GTSTD ignores pitch, but a checked frequency variable is read.
            if matches!(&args[0], Expr::Var(_)) {
                cg_value::cg_value(&args[0], env, sigs, strs, out, target);
            }
            cg_f64_operand(&args[1],env,sigs,strs,out,target);
            out.push_str("    call hbc_tone_linux\n    mov $1, %eax\n    xor %edx, %edx\n");
    } else if is_builtin(id,"hb_idlesleep") || super::builtin_names::is_ft_sleep(id) {
            // Both dispatch sides: a typed numeric feeds xmm0 directly; a
            // Dyn unpacks by kind (float pair through hbc_float_unpack,
            // int tags convert, NIL/other tags default to 0 like hb_parnd).
            // An OWNED Dyn temporary (Call/Send/SelfGet/memvar/Seq tail)
            // is released by the standard protocol after the seconds are
            // extracted: hbc_float_release for heap floats, hbc_freestr
            // for tag-4 owned strings. Borrowed Vars never release.
            match args.first() {
                None => out.push_str("    xorpd %xmm0, %xmm0\n"),
                Some(a) if expr_ty::expr_ty(a,env,sigs)==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(a) => {
                    cg_value::cg_value(a,env,sigs,strs,out,target);
                    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    out.push_str("    mov %rax, %rcx\n    and $255, %rcx\n    cmp $5, %rcx\n    jne 660f\n    call hbc_float_unpack\n    jmp 662f\n660:\n    test %rax, %rax\n    je 661f\n    cmp $9, %rax\n    je 661f\n    xorpd %xmm0, %xmm0\n    jmp 662f\n661:\n    cvtsi2sd %rdx, %xmm0\n662:\n");
                    out.push_str("    movsd %xmm0, 16(%rsp)\n");
                    // Full-kind release of the owned temporary, mirroring
                    // cg_dyn_free_old: heap floats via hbc_float_release,
                    // tag 4 string via hbc_freestr, tag 8 owned Dyn array
                    // via hbc_dfree (count header), tag 13 object via
                    // hrobj_release when classes are in the program.
                    out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_release\n");
                    let k = fresh_lbl();
                    if CLASSES.with(|c| !c.borrow().is_empty()) {
                        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lida{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lidz{}\n    call hbc_freestr\n    jmp .Lidz{}\n.Lida{}:\n    @HBC_TAG_KIND@cmpq $8, (%rsp)@HBC_TAG_END@\n    jne .Lidb{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lidz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n    jmp .Lidz{}\n.Lidb{}:\n    @HBC_TAG_KIND@cmpq $13, (%rsp)@HBC_TAG_END@\n    jne .Lidz{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lidz{}\n    call hrobj_release\n.Lidz{}:\n", k, k, k, k, k, k, k, k, k, k, k));
                    } else {
                        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lida{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lidz{}\n    call hbc_freestr\n    jmp .Lidz{}\n.Lida{}:\n    @HBC_TAG_KIND@cmpq $8, (%rsp)@HBC_TAG_END@\n    jne .Lidz{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lidz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Lidz{}:\n", k, k, k, k, k, k, k));
                    }
                    out.push_str("    movsd 16(%rsp), %xmm0\n    add $32, %rsp\n");
                }
                Some(a) if expr_ty::expr_ty(a,env,sigs)==Ty::Dyn => {
                    cg_value::cg_value(a,env,sigs,strs,out,target);
                    out.push_str("    mov %rax, %rcx\n    and $255, %rcx\n    cmp $5, %rcx\n    jne 660f\n    call hbc_float_unpack\n    jmp 662f\n660:\n    test %rax, %rax\n    je 661f\n    cmp $9, %rax\n    je 661f\n    xorpd %xmm0, %xmm0\n    jmp 662f\n661:\n    cvtsi2sd %rdx, %xmm0\n662:\n");
                }
                Some(a) => cg_f64_operand(a,env,sigs,strs,out,target),
            }
            out.push_str("    call hbc_idlesleep\n    mov $1, %eax\n    xor %edx, %edx\n");
    }
}
