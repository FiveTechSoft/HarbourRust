// Strtran/space builtin arms of `cg_expr_inner`, extracted from
// hbc.rs in round 60 (2026-12-08). Thirty-fifth split of src/hbc.rs,
// same method as rounds 14-59: the code moved verbatim, comments
// included. This is the contiguous run of arms right after the
// round-58 num/at run, lines 17507-17540 of the old hbc.rs:
// strtran, space -- 2 match arms, 2 distinct builtin names, 34 lines.
//
// Separability audit (before touching anything): no `return`,
// `break` or `continue` in the run; neither name appears in any
// other arm guard of `cg_expr_inner` (checked by program; the
// five earlier dispatcher `handles` disjunctions do not include
// them, and the only other `is_builtin(id,"strtran")` /
// `is_builtin(id,"space")` hits in hbc.rs are in other functions,
// not guards of this match). The run is contiguous, so one
// dispatch arm placed where strtran stood preserves match order
// exactly. Free identifiers: `cg_value`, `cg_expr`,
// `cg_f64_operand`, `expr_ty`, `expr_has_call`, `is_builtin`
// (all via `super::`) and the AST/codegen types `CgLocal`,
// `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain; bodies stay byte-identical (12-space indent
// kept). Both arms are multi-line, so no one-liner self-closing
// issue (round-54/57 bug) and no parenthesised guards, so no
// `unused_parens` tweak (unlike round 55).
use super::{cg_expr, cg_f64_operand, cg_value, expr_has_call, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the strtran/space builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "strtran") || is_builtin(id, "space")
}

/// Codegen for the strtran/space builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_strtran_space_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {

    if is_builtin(id,"strtran") {
            // Snapshot all earlier borrowed strings before any later effects,
            // including numeric start/count calls; owned temporaries stay live.
            out.push_str("    sub $96, %rsp\n");
            let mut release=[false;3];
            for i in 0..args.len().min(3) {
                let owned=expr_ty::expr_ty(&args[i],env,sigs)==Ty::StrOwn && !matches!(&args[i],Expr::Var(_));
                cg_value::cg_value(&args[i],env,sigs,strs,out,target);
                let snapshot=!owned && args[i+1..].iter().any(expr_has_call);
                release[i]=owned || snapshot;
                if snapshot { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n"); }
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            }
            if args.len()==2 { out.push_str("    movq $0, 32(%rsp)\n    movq $0, 40(%rsp)\n"); }
            if args.len()>3 { cg_expr(&args[3],env,sigs,strs,out,target); out.push_str("    mov %rax, 48(%rsp)\n"); }
            if args.len()>4 { cg_expr(&args[4],env,sigs,strs,out,target); out.push_str("    mov %rax, 56(%rsp)\n"); }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %r8\n    mov 40(%rsp), %r9\n");
            if args.len()>3 {
                out.push_str("    mov 48(%rsp), %r10\n");
                if args.len()>4 { out.push_str("    mov 56(%rsp), %r11\n"); }
                else { out.push_str("    mov $-1, %r11\n"); }
                out.push_str("    call hbc_strtran_limit\n");
            } else { out.push_str("    call hbc_strtran\n"); }
            out.push_str("    mov %rax, 64(%rsp)\n    mov %rdx, 72(%rsp)\n");
            for i in 0..3 { if release[i] { out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16)); } }
            out.push_str("    mov 64(%rsp), %rax\n    mov 72(%rsp), %rdx\n    add $96, %rsp\n");
    } else if is_builtin(id,"space") {
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::F64 {
                cg_f64_operand(&args[0],env,sigs,strs,out,target);
                out.push_str("    call hbc_space_count_f64\n");
            } else { cg_expr(&args[0],env,sigs,strs,out,target); }
            out.push_str("    mov %rax, %rdi\n    call hbc_space\n");
    }
}
