// Remaining hb_h* arms of `cg_expr_inner`, extracted from hbc.rs in
// round 70 (2026-12-08). Forty-third split of src/hbc.rs, same method
// as rounds 14-69: the code moved verbatim, comments included. This is
// the contiguous run right after the round-69 mutex run, lines
// 17575-17801 of the old hbc.rs: hb_hscan, hb_hkeyat, hb_hvalueat,
// hb_hget, hb_hgetdef, hb_hsetdef, hb_hclone, hb_hvalues -- 8 match
// arms, 8 builtin names, 227 lines. The first four hash arms
// (hb_hkeys, hb_hhaskey, hb_hpos, hb_hcasematch) were already moved in
// round 66 to cg_hash_builtins.rs; these are the remaining eight, all
// sharing the key-first-then-slot-by-address pattern with the
// registered clean bound-error exit on a miss or out-of-range
// position. hb_hgetdef returns the saved default Dyn cells on a miss
// (or NIL with no default); hb_hsetdef applies the measured
// add/keep/overwrite rules; hb_hclone and hb_hvalues deep-copy into a
// NEW block the caller owns.
// 
// Separability audit (before touching anything): the run is contiguous,
// so one dispatch arm placed where hb_hscan stood preserves match order
// exactly. No builtin name of the run appears in any other top-level
// arm guard of `cg_expr_inner` (checked by program over the 106
// top-level arms; each name hits exactly one guard, inside the span,
// and has no other quoted occurrence in the function). The thirteen
// earlier dispatcher `handles` disjunctions do not include any of these
// names. No `return`/`break`/`continue` in the span, so no
// dispatcher-return equivalence argument is needed. Free identifiers:
// `cg_value`, `cg_i64_tagged`, `cg_dyn_clone_if_str`,
// `cg_dyn_stack_release`, `dyn_expr_owned`, `expr_ty`, `is_builtin`
// (all via `super::`), and the AST/codegen types `CgLocal`, `Expr`,
// `Sig`, `Target`, `Ty`.
// 
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id, args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one if/else
// chain; bodies stay byte-identical (12-space indent kept). No guard
// was parenthesised, so no `unused_parens` tweak was needed (unlike
// round 55), and every chain line is on its own line with its own
// trailing newline (round-60 lesson). The chain and the function are
// both closed (round-67 lesson); brace balance of the new module is
// checked on code lines only, comments excluded (round-68 lesson).

use super::{cg_dyn_clone_if_str, cg_dyn_stack_release, cg_i64_tagged, cg_value, dyn_expr_owned, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the remaining hash builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_hscan")
        || is_builtin(id, "hb_hkeyat")
        || is_builtin(id, "hb_hvalueat")
        || is_builtin(id, "hb_hget")
        || is_builtin(id, "hb_hgetdef")
        || is_builtin(id, "hb_hsetdef")
        || is_builtin(id, "hb_hclone")
        || is_builtin(id, "hb_hvalues")
}

/// Codegen for the remaining hash builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_hash_scan_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "hb_hscan") {
            // hb_HScan(h, value [, start]): the value evaluates first
            // (borrowed), normalized to the Dyn pair rsi=tag,
            // rdx=payload (a plain integer gets tag 0); then the start
            // (rcx: 0 = scan from the first entry - omitted, NIL and an
            // explicit 0 all mean the same to the oracle, hk179/hk182);
            // then the slot by address. Returns rax = the 1-based
            // insertion-order position or 0 (hk178-hk183).
            cg_value::cg_value(&args[1], env, sigs, strs, out, target);
            if expr_ty::expr_ty(&args[1], env, sigs) == Ty::I64 {
                cg_i64_tagged(out);
            }
            if expr_ty::expr_ty(&args[1], env, sigs) == Ty::Bool {
                out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            if args.len() == 3 && !matches!(&args[2], Expr::Nil) {
                cg_value::cg_value(&args[2], env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rcx\n");
            } else {
                out.push_str("    xor %ecx, %ecx\n");
            }
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    call hbc_hscan\n", var.off));
            } else {
                unreachable!("checked: hb_HScan takes a hash variable");
            }
    } else if is_builtin(id, "hb_hkeyat") {
            // hb_HKeyAt(h, n): the position evaluates first, then the
            // slot by address. hbc_hkeyat returns the stored key
            // ptr/len or 0 out of range, which takes the registered
            // clean bound-error exit (BASE/1187 dialog family -
            // hk184). The key is COPIED out with hbc_strcpy: the
            // caller owns an independent copy that survives the hash.
            cg_value::cg_value(&args[1], env, sigs, strs, out, target);
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                out.push_str(&format!("    mov %rax, %rsi\n    lea -{}(%rbp), %rdi\n    call hbc_hkeyat\n", var.off));
            } else {
                unreachable!("checked: hb_HKeyAt takes a hash variable");
            }
            out.push_str("    test %rax, %rax\n    je 83f\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    jmp 84f\n83:\n    call hbc_bound_error\n84:\n");
    } else if is_builtin(id, "hb_hvalueat") {
            // hb_HValueAt(h, n): the position evaluates first, then
            // the slot by address. hbc_hvalueat returns the entry's
            // {tag, payload} pointer or 0 out of range, which takes
            // the registered clean bound-error exit (hk185). Returns
            // rax = tag, rdx = payload (the value is only read).
            cg_value::cg_value(&args[1], env, sigs, strs, out, target);
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                out.push_str(&format!("    mov %rax, %rsi\n    lea -{}(%rbp), %rdi\n    call hbc_hvalueat\n", var.off));
            } else {
                unreachable!("checked: hb_HValueAt takes a hash variable");
            }
            out.push_str("    test %rax, %rax\n    je 85f\n    mov (%rax), %rcx\n    mov 8(%rax), %rdx\n    mov %rcx, %rax\n    jmp 86f\n85:\n    call hbc_bound_error\n86:\n");
            // The hash keeps its payload; the builtin call returns an owned copy.
            cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
    } else if is_builtin(id, "hb_hget") {
            // hb_HGet(h, key [, default]): key first (borrowed), then
            // the slot by address; hbc_hget returns the entry's
            // {tag, payload} pointer or 0 on a miss, which takes the
            // registered clean bound-error exit (hk158a/b/d). The
            // default IS evaluated after the key and its value
            // discarded (hk158f1/f2/f3: effects fire even on a miss,
            // before the error). Returns rax = tag, rdx = payload.
            cg_value::cg_value(&args[1], env, sigs, strs, out, target);
            let temp_key = expr_ty::expr_ty(&args[1], env, sigs) == Ty::StrOwn && !matches!(&args[1], Expr::Var(_));
            if temp_key {
                // An owned key copy (e.g. hb_HGet(h, keys[i])): the
                // lookup borrows it; free it right after hbc_hget
                // returns (same pattern as the h[k] read).
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            } else {
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
            if args.len() == 3 {
                // The default is EVALUATED after the key and its value
                // discarded (hk158f1/f2/f3).
                cg_value::cg_value(&args[2], env, sigs, strs, out, target);
            }
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                if temp_key {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hget\n    mov %rax, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rax\n    add $32, %rsp\n", var.off));
                } else {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    call hbc_hget\n", var.off));
                }
            } else {
                unreachable!("checked: hb_HGet takes a hash variable");
            }
            out.push_str("    test %rax, %rax\n    je 81f\n    mov (%rax), %rcx\n    mov 8(%rax), %rdx\n    mov %rcx, %rax\n    jmp 82f\n81:\n    call hbc_bound_error\n82:\n");
            // The hash keeps its payload; the builtin call returns an owned copy.
            cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
    } else if is_builtin(id, "hb_hgetdef") {
            // hb_HGetDef(h, key [, default]): hbc_hget does the lookup
            // (borrowed hash and key); a miss is NOT an error here -
            // the default's saved Dyn cells are returned instead (or
            // NIL when no default was given), and the key is never
            // added (hk194). The default evaluates after the key,
            // before the lookup. Returns rax = tag, rdx = payload.
            cg_value::cg_value(&args[1], env, sigs, strs, out, target);
            let temp_key = expr_ty::expr_ty(&args[1], env, sigs) == Ty::StrOwn && !matches!(&args[1], Expr::Var(_));
            if temp_key {
                out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            } else {
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
            if args.len() == 3 {
                cg_value::cg_value(&args[2], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[2], env, sigs) == Ty::Dyn {
                    // Snapshot a borrowed default; an owned call result moves in.
                    if !dyn_expr_owned::dyn_expr_owned(&args[2]) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
                    out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
                } else if expr_ty::expr_ty(&args[2], env, sigs) == Ty::Bool {
                    // A logical: tag 3, payload 0/1.
                    out.push_str("    movq $3, 16(%rsp)\n    mov %rax, 24(%rsp)\n");
                } else {
                    // A pure i64 is 8 bytes: materialize its Dyn pair
                    // (tag 0, payload = value).
                    out.push_str("    movq $0, 16(%rsp)\n    mov %rax, 24(%rsp)\n");
                }
            } else {
                // No default: a miss yields NIL (tag 1, payload 0).
                out.push_str("    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n");
            }
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                if temp_key {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hget\n    mov %rax, 32(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n", var.off));
                } else {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hbc_hget\n", var.off));
                }
            } else {
                unreachable!("checked: hb_HGetDef takes a hash variable");
            }
            let addend = if temp_key { 48 } else { 32 };
            out.push_str("    test %rax, %rax\n    je 81f\n    mov (%rax), %rcx\n    mov 8(%rax), %rdx\n    mov %rcx, %rax\n");
            cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
            // Preserve the hit while releasing the unused owned default.
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_dyn_stack_release::cg_dyn_stack_release(out,32,false);
            out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    jmp 82f\n81:\n    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n");
            out.push_str(&format!("82:\n    add ${}, %rsp\n", addend));
    } else if is_builtin(id, "hb_hsetdef") {
            // hb_HSetDef(h, key [, default]): key first (borrowed),
            // then the default's Dyn cells (a pure i64 is materialized
            // as tag 0; no default becomes a NIL cell) plus the has_def
            // flag, then the slot by address; hbc_hsetdef applies the
            // measured add/keep/overwrite rules (hk196/hk196b/hk196d).
            // Returns rax = tag, rdx = payload.
            cg_value::cg_value(&args[1], env, sigs, strs, out, target);
            let temp_key = expr_ty::expr_ty(&args[1], env, sigs) == Ty::StrOwn && !matches!(&args[1], Expr::Var(_));
            if temp_key {
                out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            } else {
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
            if args.len() == 3 {
                cg_value::cg_value(&args[2], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[2], env, sigs) == Ty::Dyn {
                    if !dyn_expr_owned::dyn_expr_owned(&args[2]) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
                    out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
                } else if expr_ty::expr_ty(&args[2], env, sigs) == Ty::Bool {
                    out.push_str("    movq $3, 16(%rsp)\n    mov %rax, 24(%rsp)\n");
                } else {
                    // Match the numeric display tag every other hash
                    // write uses, so hbc_hsetdef's stored-tag
                    // comparison keeps a present integer (t592).
                    cg_i64_tagged(out);
                    out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
                }
            } else {
                // No default: the cell is NIL (tag 1, payload 0); the
                // helper only writes it when the key is absent (hk196b)
                // and never overwrites a present key with it (hk196d).
                out.push_str("    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n");
            }
            let has_def = args.len() == 3;
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                // r8 (has_def) is set right before the call: the def
                // evaluation above may clobber it, nothing below does.
                let setflag = if has_def { "    mov $1, %r8d\n" } else { "    xor %r8d, %r8d\n" };
                if temp_key {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    lea 16(%rsp), %rcx\n{}    call hbc_hsetdef\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n", var.off, setflag));
                } else {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    lea 16(%rsp), %rcx\n{}    call hbc_hsetdef\n", var.off, setflag));
                }
            } else {
                unreachable!("checked: hb_HSetDef takes a hash variable");
            }
            // The hash keeps its payload; the builtin call returns an owned copy.
            cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
            if args.len()==3 && expr_ty::expr_ty(&args[2],env,sigs)==Ty::Dyn { cg_dyn_stack_release::cg_dyn_stack_release(out,16,true); }
            out.push_str(if temp_key { "    add $48, %rsp\n" } else { "    add $32, %rsp\n" });
    } else if is_builtin(id, "hb_hclone") {
            // hb_HClone(h): the helper deep-copies every entry into a
            // NEW block the caller owns (hk166: fully independent);
            // the source slot is passed by address and never mutated.
            // Returns rax = data pointer, rdx = count.
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_hclone\n", var.off));
            } else {
                unreachable!("checked: hb_HClone takes a hash variable");
            }
    } else if is_builtin(id, "hb_hvalues") {
            // hb_HValues(h): the helper copies every value cell into a
            // NEW array the caller owns; the hash slot is passed by
            // address and never mutated. Returns rax = data pointer,
            // rdx = count.
            if let Expr::Var(v) = &args[0] {
                let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_hvalues\n", var.off));
            } else {
                unreachable!("checked: hb_HValues takes a hash variable");
            }
    }
}
