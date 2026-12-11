// mod/chr/round builtin arms of `cg_expr_inner`, extracted
// from hbc.rs in round 64 (2026-12-08). Fortieth split of
// src/hbc.rs, same method as rounds 14-63: the code moved verbatim,
// comments included. This is the contiguous run of arms right after
// the round-63 date/math run, lines 17563-17660 of the old hbc.rs:
// mod, chr, round -- 3 match arms, 3 builtin names, 98 lines.
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where mod stood preserves
// match order exactly. No builtin name of the run appears in any
// other top-level arm guard of `cg_expr_inner` (checked by program
// over the 151 top-level arms). The nine earlier dispatcher
// `handles` disjunctions do not include any of these names. Free
// identifiers: `cg_div_operand`, `cg_expr`, `cg_f64_load`,
// `cg_f64_operand`, `cg_round_discard_arg`, `expr_ty`, `is_builtin`,
// `round_lowering_gap` (all via `super::`), and the AST/codegen
// types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain; bodies stay byte-identical (12-space indent kept).
// No guard was parenthesised, so no `unused_parens` tweak was needed
// (unlike round 55), and every chain line is on its own line with its
// own trailing newline (round-60 lesson).
//
// Documented nuance: the single `return;` in the span (round arm,
// fewer than two args or a statically non-numeric evaluated arg)
// now returns from the dispatcher instead of from `cg_expr_inner`;
// equivalent because the match is the last statement of
// `cg_expr_inner` (its closing `}` is immediately followed by the
// function's `}`, lines 20245-20246), same argument as the val arm
// in round 61 and the five returns in round 62.
use super::{cg_div_operand, cg_expr, cg_f64_load, cg_f64_operand, cg_round_discard_arg, expr_ty, is_builtin, round_lowering_gap, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the mod/chr/round builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "mod") || is_builtin(id, "chr") || is_builtin(id, "round")
}

/// Codegen for the mod/chr/round builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_mod_chr_round_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id,"mod") {
            // A Dyn dividend is unpacked by kind with the error DEFERRED
            // (flag in rax, like the division operand): Harbour evaluates
            // both arguments before validating the first one's type.
            let dyn0=expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn;
            if dyn0 { cg_div_operand(&args[0],env,sigs,strs,out,target); } else { cg_f64_operand(&args[0],env,sigs,strs,out,target); out.push_str("    xor %eax, %eax\n"); }
            out.push_str("    mov %rax, %rdi
    mov $10, %eax
    shl $16, %rax
    or %rcx, %rax
    sub $32, %rsp
    movsd %xmm0, (%rsp)
    mov %rax, 8(%rsp)
    mov %rdi, 16(%rsp)
");
            cg_f64_operand(&args[1],env,sigs,strs,out,target);
            out.push_str("    movsd %xmm0, %xmm1
    movsd (%rsp), %xmm0
    mov 8(%rsp), %rdi
    mov 16(%rsp), %rax
    add $32, %rsp
    test %rax, %rax
    jne hbc_type_error
    call hbc_math_mod
");
    } else if is_builtin(id, "chr") {
            if expr_ty::expr_ty(&args[0], env, sigs) == Ty::F64 {
                cg_f64_load(&args[0], env, sigs, strs, out, target);
                out.push_str("    cvttsd2si %xmm0, %rax\n");
            } else {
            cg_expr(&args[0], env, sigs, strs, out, target);
            }
            out.push_str("    mov %rax, %rdi\n    call hbc_chr\n");
    } else if is_builtin(id, "round") {
            // Clean-room Round: the helper returns the f64 pair convention
            // (xmm0 = value, rdi = packed dec | length<<16), like any
            // float-returning call. Fewer than two args or a statically
            // non-numeric evaluated arg emit a runtime "Argument error"
            // throw (catchable by BEGIN SEQUENCE); extras beyond the second
            // arg are evaluated for their effects and their values are
            // ignored.
            // Admission invariant: the type checker applies
            // round_lowering_gap UNCONDITIONALLY to every argument of
            // every Round call, so nothing without expression lowering
            // can reach this arm. Assert the SAME classifier here - one
            // shared definition, no per-path filters to drift apart.
            // Reaching the panic means a checker bug, never user input
            // that compiled.
            for a in args.iter() {
                if let Some(gap) = round_lowering_gap(a, &|nm: &str| env.iter().any(|l| l.name == nm && matches!(l.ty, Ty::Arr(_))), false) {
                    panic!("internal checker bug: `round` argument with {} reached codegen (type_expr applies round_lowering_gap to every Round argument)", gap);
                }
            }
            let numeric = |t: Ty| matches!(t, Ty::I64 | Ty::F64 | Ty::NumLocal | Ty::Dyn);
            let t0 = if args.is_empty() { Ty::I64 } else { expr_ty::expr_ty(&args[0], env, sigs) };
            let t1 = if args.len() < 2 { Ty::I64 } else { expr_ty::expr_ty(&args[1], env, sigs) };
            if args.len() < 2 || !numeric(t0) || !numeric(t1) || (args.len() >= 1 && matches!(&args[0], Expr::Nil)) || (args.len() >= 2 && matches!(&args[1], Expr::Nil)) {
                // EVERY argument still evaluates in order (their effects
                // happen; the values are discarded and owned temporaries
                // released) through cg_round_discard_arg, the same helper
                // the valid path uses for its extras.
                for (i, a) in args.iter().enumerate() {
                    let t = if i == 0 { t0 } else if i == 1 { t1 } else { expr_ty::expr_ty(a, env, sigs) };
                    cg_round_discard_arg(a, t, env, sigs, strs, out, target);
                }
                out.push_str("    call hbc_round_arg_error\n    xor %eax, %eax\n    cvtsi2sd %rax, %xmm0\n    mov $655370, %rdi\n");
                return;
            }
            let dyn0 = t0 == Ty::Dyn;
            if dyn0 { cg_div_operand(&args[0],env,sigs,strs,out,target); } else { cg_f64_operand(&args[0],env,sigs,strs,out,target); out.push_str("    xor %eax, %eax\n"); }
            out.push_str("    sub $32, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rax, 8(%rsp)\n");
            if t1 == Ty::F64 {
                cg_f64_load(&args[1], env, sigs, strs, out, target);
                out.push_str("    cvttsd2siq %xmm0, %rdi\n");
            } else {
                cg_expr(&args[1], env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rdi\n");
            }
            out.push_str("    movsd (%rsp), %xmm0\n    mov 8(%rsp), %rax\n    add $32, %rsp\n");
            // Extras beyond the second argument are EVALUATED for their
            // effects (Harbour VM argument order; the oracle cannot
            // distinguish - L_1064's third argument is a literal - so
            // this is a chosen model, pinned in round_probes_fixes.prg),
            // their values discarded with the same release protocol as
            // the invalid path, BEFORE the Dyn tag check so every
            // argument's effects also precede the runtime Argument error.
            if args.len() > 2 {
                out.push_str("    sub $32, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rax, 8(%rsp)\n    mov %rdi, 16(%rsp)\n");
                for a in args.iter().skip(2) {
                    let t = expr_ty::expr_ty(a, env, sigs);
                    cg_round_discard_arg(a, t, env, sigs, strs, out, target);
                }
                out.push_str("    movsd (%rsp), %xmm0\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdi\n    add $32, %rsp\n");
            }
            out.push_str("    test %rax, %rax\n    jne hbc_type_error\n    call hbc_round\n");
    }
}
