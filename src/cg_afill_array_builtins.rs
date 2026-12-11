// Array-constructor arms of `cg_expr_inner`, extracted from hbc.rs in
// round 71 (2026-12-08). Split of src/hbc.rs, same method as rounds
// 14-70: the code moved verbatim, comments included. This is the
// contiguous run of arms right after the round-70 hb_h* run, lines
// 17577-17666 of the old hbc.rs: afill, array -- 2 match arms, 2
// builtin names, 90 lines.
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where `afill` stood preserves
// match order exactly. No builtin name of the run appears in any other
// top-level arm guard of `cg_expr_inner` (checked by program over the
// 94 top-level arms; each name hits exactly one guard, inside the
// span, and has no other occurrence in the function). The fifteen
// earlier dispatcher `handles` disjunctions do not include either
// name. Free helpers are `cg_expr`, `cg_i64_tagged`, `expr_ty`,
// `fresh_lbl`, `is_builtin` and `vas::emit_flat`, all via `super::`,
// plus the AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
// No `return`, `break` or `continue` in the span.
//
// Round-4 history, watched on this move: the afill template once
// emitted `.Lft` plus k and `.Lft2` plus k, which collided when k=4
// made `.Lft2`+4 equal `.Lft`+24; round 4 renamed the second family
// to `.Lftb`. The moved afill arm uses only `.Lafnew_loop` and
// `.Lafnew_done` (the post-round-4 shape); no `.Lft` template is in
// the span, and the move keeps every label string byte-identical.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if guard => open-brace ... close-brace` becomes
// a branch `if guard open-brace ...` of one if/else chain; bodies stay
// byte-identical (12-space indent kept). Neither guard was
// parenthesised, so no `unused_parens` tweak was needed (unlike round
// 55), and every chain line is on its own line with its own trailing
// newline (round 60 lesson). The chain and the function are both
// closed (round 67 lesson); brace balance of this module is verified
// ignoring braces inside comments and string literals (round 68
// lesson).
use super::{cg_expr, cg_i64_tagged, expr_ty, fresh_lbl, is_builtin, vas, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the array-constructor builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "afill") || is_builtin(id, "array")
}

/// Codegen for the array-constructor builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_afill_array_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id,"afill") {
            // Own MIT fresh Array(n) scalar fill. The constructor owns its
            // buffer; constants cannot throw or alias after allocation.
            cg_expr(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            match &args[1] {
                Expr::Int(_) => {cg_expr(&args[1],env,sigs,strs,out,target);cg_i64_tagged(out);},
                Expr::Log(b) => out.push_str(&format!("    mov $3, %rax\n    mov ${}, %rdx\n",if *b{1}else{0})),
                Expr::Nil => out.push_str("    mov $1, %eax\n    xor %edx, %edx\n"),
                _=>unreachable!("checked AFill constant"),
            }
            let k=fresh_lbl();
            out.push_str(&format!("    mov (%rsp), %r10\n    mov 8(%rsp), %rcx\n    test %rcx, %rcx\n    jle .Lafnew_done{k}\n.Lafnew_loop{k}:\n    mov %rax, (%r10)\n    mov %rdx, 8(%r10)\n    add $16, %r10\n    dec %rcx\n    jne .Lafnew_loop{k}\n.Lafnew_done{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"));
    } else if is_builtin(id, "array") {
            // Array(n): Dyn-element array with n NIL slots (oracle m10).
            // Array(n, m): n children of m NILs each (oracle m3). The
            // dimensions evaluate left to right; the value comes back as
            // {ptr, len} from a temporary slot (the caller owns the move).
            if args.len() == 1 {
                cg_expr(&args[0], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    sub $16, %rsp\n    movq $0, (%rsp)\n    movq $0, 8(%rsp)\n");
                vas::emit_flat(out, "    mov %rax, %rsi\n    mov %rsp, %rdi\n    mov $16, %edx\n    xor %ecx, %ecx\n    call hbc_asize\n");
                out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
            } else if args.len() == 2 {
                cg_expr(&args[0], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[1], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[1], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    mov %rax, %rdx\n    mov (%rsp), %rsi\n    add $16, %rsp\n");
                out.push_str("    sub $16, %rsp\n    movq $0, (%rsp)\n    movq $0, 8(%rsp)\n");
                out.push_str("    mov %rsp, %rdi\n    call hbc_arraym\n");
                out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
            } else if args.len() == 3 {
                // Array(n, m, k): dimensions left to right, then the
                // composed constructor (oracle pr7).
                cg_expr(&args[0], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[1], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[1], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[2], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[2], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    mov %rax, %rcx\n    mov (%rsp), %rdx\n    add $16, %rsp\n    mov (%rsp), %rsi\n    add $16, %rsp\n");
                out.push_str("    sub $16, %rsp\n    movq $0, (%rsp)\n    movq $0, 8(%rsp)\n");
                out.push_str("    mov %rsp, %rdi\n    call hbc_array3m\n");
                out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
            } else {
                // Array(n, m, k, l): dimensions left to right, then the
                // composed constructor (hk103).
                cg_expr(&args[0], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[1], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[1], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[2], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[2], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(&args[3], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[3], env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                out.push_str("    mov %rax, %r8\n    mov (%rsp), %rcx\n    add $16, %rsp\n    mov (%rsp), %rdx\n    add $16, %rsp\n    mov (%rsp), %rsi\n    add $16, %rsp\n");
                out.push_str("    sub $16, %rsp\n    movq $0, (%rsp)\n    movq $0, 8(%rsp)\n");
                out.push_str("    mov %rsp, %rdi\n    call hbc_array4m\n");
                out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
            }
    }
}
