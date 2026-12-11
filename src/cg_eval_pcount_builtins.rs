// eval / pcount / hb_pvalue arms of `cg_expr_inner`, extracted from
// hbc.rs in round 73 (2026-12-08). Split of src/hbc.rs, same method as
// rounds 14-72: the code moved verbatim, comments included. This is the
// contiguous run right after the round-72 bit/misc run, lines
// 17617-17699 of the old hbc.rs: eval, pcount, hb_pvalue -- 3 match
// arms, 3 builtin names, 83 lines.
//
// Separability audit (before touching anything): the run is contiguous,
// so one dispatch arm placed where `eval` stood preserves match order
// exactly. Each name occurs exactly once in `cg_expr_inner`, in its
// own guard (checked by program over the 87 top-level arms;
// ~/workspace/hr-gate73/audit73.py), and no earlier dispatcher
// `handles` disjunction includes any of them (no other module mentions
// the three names). No `return`, `break` or `continue` in the span, so
// no dispatcher-return equivalence argument is needed. Free helpers
// are `cg_dyn_clone_if_str`, `cg_expr`, `cg_i64_tagged`, `expr_ty`,
// `fresh_lbl`, `i64_meta_ref` and `is_builtin` (all via `super::`),
// plus the thread-locals `CUR_FN` and `PCOUNT_FRAME_OFF` and the
// AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
// (`cg_func` appears once in the span but only inside a comment.)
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
use super::{cg_dyn_clone_if_str, cg_expr, cg_i64_tagged, expr_ty, fresh_lbl, i64_meta_ref, is_builtin, CUR_FN, PCOUNT_FRAME_OFF, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the eval / pcount / hb_pvalue builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "eval") || is_builtin(id, "pcount") || is_builtin(id, "hb_pvalue")
}

/// Codegen for the builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_eval_pcount_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "eval") {
            // eval(b, a1..an): evaluate ALL arguments left to right (extras
            // are discarded afterwards, matching probe c7b), push the first
            // k as call arguments, then call the block pointer indirectly
            // with the standard convention.
            let k = match expr_ty::expr_ty(&args[0], env, sigs) { Ty::Block(k, _) => k, _ => unreachable!("checked") };
            for a in &args[1..] {
                if let Expr::Str(sv) = a {
                    let idx = strs.len();
                    strs.push(sv.clone());
                    out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n    mov ${}, %edx\n", idx, sv.as_bytes().len()));
                } else {
                    cg_expr(a, env, sigs, strs, out, target);
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
            if args.len() - 1 > k {
                out.push_str(&format!("    add ${}, %rsp\n", 16 * (args.len() - 1 - k)));
            }
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    mov %rax, %r11\n    test $1, %r11\n    jz 8f\n    dec %r11\n    mov 8(%r11), %r10\n    lea 16(%r11,%r10), %r10\n    mov (%r11), %r11\n8:\n    call *%r11\n");
            if k > 0 {
                out.push_str(&format!("    add ${}, %rsp\n", 16 * k));
            }
    } else if is_builtin(id,"pcount") {
            let off=PCOUNT_FRAME_OFF.with(|v|v.get());assert!(off>0,"PCount frame missing");
            out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov $1, %edx\n",off));
    } else if is_builtin(id, "hb_pvalue") {
            // hb_PValue(n) (multiarg): the n-th declared parameter of the
            // enclosing function as a Dyn casilla in rax=tag, rdx=payload;
            // an out-of-range index is NIL (tag 1). Integers tag 0 in
            // place, logicals tag 3, strings are COPIED to an owned tag-4
            // payload (the parameter keeps its own slot; a printed
            // temporary is freed by the `?` path, an assigned Dyn local at
            // the epilogue - hk259 ownership), a Dyn parameter shares its
            // casilla with the same string-clone contract as the call
            // boundary. `@`-received parameters load through the owner's
            // slot. The checker guarantees the index is I64/Dyn and every
            // declared parameter is Dyn-representable.
            let k = fresh_lbl();
            cg_expr(&args[0], env, sigs, strs, out, target);
            if expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn {
                out.push_str("    call hbc_dyn_to_i64\n");
            }
            let cur = CUR_FN.with(|c| c.borrow().clone());
            let nparams = sigs.iter().find(|v| v.name == cur).map(|s| s.params.len()).unwrap_or(0);
            for i in 0..nparams {
                out.push_str(&format!("    cmp ${}, %rax\n    je .Lpv{}_{}\n", i + 1, k, i));
            }
            out.push_str(&format!("    mov $1, %eax\n    xor %edx, %edx\n    jmp .Lpve{}\n", k));
            for i in 0..nparams {
                // Parameters are the first frame slots, in declaration
                // order (cg_func).
                let v = env[i].clone();
                out.push_str(&format!(".Lpv{}_{}:\n", k, i));
                match v.ty {
                    Ty::I64 => {out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n", v.off,v.off-8));cg_i64_tagged(out);},
                    Ty::F64 => {
                        out.push_str(&format!("    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    call hbc_float_new\n",v.off,v.off-8));
                    }
                    Ty::Bool => out.push_str(&format!("    mov -{}(%rbp), %rdx\n    mov $3, %eax\n", v.off)),
                    Ty::RefI64 => {
                        out.push_str(&format!("    mov -{}(%rbp), %r10\n    mov (%r10), %rax\n",v.off));
                        if i64_meta_ref(&v) {out.push_str("    mov 8(%r10), %rdx\n");cg_i64_tagged(out);}else{out.push_str("    mov %rax, %rdx\n    xor %eax, %eax\n");}
                    },
                    Ty::Str | Ty::StrOwn => {
                        out.push_str(&format!("    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n", v.off, v.off - 8));
                    }
                    Ty::RefStrOwn => {
                        out.push_str(&format!("    mov -{}(%rbp), %r10\n    mov (%r10), %rdi\n    mov 8(%r10), %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n", v.off));
                    }
                    Ty::Dyn => {
                        out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n", v.off, v.off - 8));
                        cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                    }
                    other => unreachable!("the checker rejects hb_PValue over parameter type {:?}", other),
                }
                out.push_str(&format!("    jmp .Lpve{}\n", k));
            }
            out.push_str(&format!(".Lpve{}:\n", k));
    }
}
