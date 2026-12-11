// Hash builtin arms of `cg_expr_inner`, extracted from hbc.rs in
// round 66 (2026-12-08). Forty-second split of src/hbc.rs, same method
// as rounds 14-65: the code moved verbatim, comments included. This is
// the contiguous run of arms right after the round-65 `len` arm, lines
// 17567-17641 of the old hbc.rs: hb_hkeys, hb_hhaskey, hb_hpos,
// hb_hcasematch -- 4 match arms, 4 builtin names, 75 lines. The big
// hb_threadstart arm (246 lines) follows immediately and is NOT moved;
// neither are the other hb_h* arms (hb_hscan, hb_hkeyat, hb_hvalueat,
// hb_hget, hb_hgetdef, hb_hsetdef, hb_hclone, hb_hvalues), which are
// separate arms much later in `cg_expr_inner` (old lines 18426+).
//
// Separability audit (before touching anything): the run is contiguous,
// so one dispatch arm placed where hb_hkeys stood preserves match order
// exactly. No builtin name of the run appears in any other top-level
// arm guard of `cg_expr_inner` (checked by program over the 106
// top-level arms; each name hits exactly one guard, inside the span,
// and has no other occurrence in the function). The eleven earlier
// dispatcher `handles` disjunctions do not include any of these names.
// No `return`/`break`/`continue` in the span. Free identifiers:
// `cg_hash_key`, `cg_value`, `expr_ty`, `is_builtin`,
// `hash_case_logical_profile` (all via `super::`), the
// `HASH_I64_LITERAL` thread-local (via `super::`, same pattern as
// BLOCK_CAPTURES in round 61), and the AST/codegen types `CgLocal`,
// `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id, args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one if/else
// chain; bodies stay byte-identical (12-space indent kept). No guard
// was parenthesised, so no `unused_parens` tweak was needed (unlike
// round 55), and every chain line is on its own line with its own
// trailing newline (round-60 lesson).
use super::{cg_hash_key, cg_value, expr_ty, hash_case_logical_profile, is_builtin, HASH_I64_LITERAL, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the hash builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_hkeys")
        || is_builtin(id, "hb_hhaskey")
        || is_builtin(id, "hb_hpos")
        || is_builtin(id, "hb_hcasematch")
}

/// Codegen for the hash builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_hash_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "hb_hkeys") {
            // hb_HKeys(h): the helper copies every key into a NEW array
            // the caller owns; the hash slot is passed by address and
            // never mutated. Returns rax = data pointer, rdx = count.
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call {}\n", var.off, if HASH_I64_LITERAL.with(|v|v.get()) {"hbc_hkeys_dyn"} else {"hbc_hkeys"}));
            } else {
                unreachable!("checked: hb_HKeys takes a hash variable");
            }
    } else if is_builtin(id, "hb_hhaskey") {
            // hb_HHasKey(h, key): the key evaluates first (borrowed),
            // then the hash slot goes by address. Returns rax = 1/0.
            // An owned key temporary (e.g. hb_HHasKey(h, keys[i])) is
            // freed right after the call - the helper only reads it
            // (leak found and fixed in iteration 52; t544).
            cg_hash_key(&args[1], env, sigs, strs, out, target);
            let temp_key = expr_ty::expr_ty(&args[1], env, sigs) == Ty::StrOwn && !matches!(&args[1], Expr::Var(_));
            if temp_key {
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            } else {
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
                if let Expr::Var(v) = &args[0] {
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    if temp_key {
                        out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hhaskey\n    movzbq %al, %rax\n    xor %edx, %edx\n    mov %rax, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rax\n    add $32, %rsp\n", var.off));
                    } else {
                        out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hhaskey\n    movzbq %al, %rax\n    xor %edx, %edx\n    add $16, %rsp\n", var.off));
                    }
                } else {
                    unreachable!("checked: hb_HHasKey takes a hash variable");
                }
    } else if is_builtin(id, "hb_hpos") {
            // hb_HPos(h, key): the key evaluates first (borrowed),
            // then the hash slot goes by address. Returns rax = the
            // 1-based live position or 0 (hk162/hk163). An owned key
            // temporary is freed right after the call (the helper only
            // reads it).
            cg_value::cg_value(&args[1], env, sigs, strs, out, target);
            let temp_key = expr_ty::expr_ty(&args[1], env, sigs) == Ty::StrOwn && !matches!(&args[1], Expr::Var(_));
            if temp_key {
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            } else {
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                if temp_key {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hpos\n    mov %rax, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rax\n    add $32, %rsp\n", var.off));
                } else {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hpos\n    add $16, %rsp\n", var.off));
                }
            } else {
                unreachable!("checked: hb_HPos takes a hash variable");
            }
    } else if is_builtin(id, "hb_hcasematch") {
            let v=match &args[0] {Expr::Var(v)=>v,_=>unreachable!("checked hash slot")};
            let var=env.iter().rev().find(|x|x.name==*v).expect("checked");
            if !hash_case_logical_profile() {
                // Default dialect preserves the old emission exactly.
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_hcasematch\n",var.off));
            }else if args.len()==2 {
                // All argument effects precede the observed old flag. Keep
                // the new flag and old result across possible allocation.
                cg_value::cg_value(&args[1],env,sigs,strs,out,target);
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_hcasematch\n    mov %rax, 8(%rsp)\n    mov (%rsp), %rsi\n    lea -{}(%rbp), %rdi\n    call hbc_hsetcasematch\n    mov 8(%rsp), %rax\n    add $16, %rsp\n    xor %edx, %edx\n",var.off,var.off));
            }else{
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_hcasematch\n    xor %edx, %edx\n",var.off));
            }
    }
}
