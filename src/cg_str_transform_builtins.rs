// String-transform builtin arms of `cg_expr_inner`, extracted from
// hbc.rs in round 57 (2026-12-08). Thirty-third split of src/hbc.rs,
// same method as rounds 14-56: the code moved verbatim, comments
// included. This is the contiguous run of arms right after the
// round-56 hb_bat-family run, lines 17479-17620 of the old hbc.rs:
// replicate, the Dyn-trim guard + trim family (ltrim/rtrim/alltrim/
// trim), upper/lower, the Dyn left/right guard + left/right,
// strdiff, atrepl -- 8 match arms, 11 distinct builtin names,
// 142 lines.
//
// Separability audit (before touching anything): no `return`,
// `break` or `continue` in the run; no builtin name of the run
// appears in any other arm guard of `cg_expr_inner` (checked by
// program); the run is contiguous, so one dispatch arm placed
// where replicate stood preserves match order exactly. The one
// `"lower"` hit outside the run (line 15539) is a synthetic
// `Expr::Call("lower"...)` built inside the `@dynchain` arm body,
// not a guard, so it cannot shadow or be shadowed. The Dyn guards
// keep their position before the plain trim / left-right arms, so
// their priority is unchanged. Free identifiers: `cg_value`,
// `cg_expr`, `expr_ty`, `expr_has_call`, `cg_dyn_string_unary`,
// `cg_dyn_string_slice`, `cg_dyn_count_or_zero`, `fresh_lbl`,
// `is_builtin` (all via `super::`) and the AST/codegen types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain; bodies stay byte-identical (12-space indent
// kept), and the two one-line Dyn-guard arms stay one line.
// `handles` is the disjunction of the 11 distinct builtin names,
// used as the guard of the single replacement arm in
// `cg_expr_inner`. No guard was parenthesised in match-guard
// position, so no `unused_parens` tweak was needed (unlike
// round 55).
use super::{cg_dyn_count_or_zero, cg_dyn_string_slice, cg_dyn_string_unary, cg_expr, cg_value, expr_has_call, expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the string-transform builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "replicate")
        || is_builtin(id, "lower")
        || is_builtin(id, "upper")
        || is_builtin(id, "alltrim")
        || is_builtin(id, "trim")
        || is_builtin(id, "ltrim")
        || is_builtin(id, "rtrim")
        || is_builtin(id, "left")
        || is_builtin(id, "right")
        || is_builtin(id, "strdiff")
        || is_builtin(id, "atrepl")
}

/// Codegen for the string-transform builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_str_transform_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {

    if is_builtin(id,"replicate") {
            let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            // An owned temporary already stays live through the count call.
            // Borrowed values need retention when later evaluation can mutate
            // their owner. Pure scalar counts preserve the existing fast path.
            let snapshot=!temp && expr_has_call(&args[1]);
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            if snapshot {
                out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
            cg_expr(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_replicate\n");
            if temp || snapshot {
                out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n");
            }
            out.push_str("    add $32, %rsp\n");
    } else if ["lower","upper","alltrim","trim","ltrim","rtrim"].iter().any(|b|is_builtin(id,b)) && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn { cg_dyn_string_unary(id,&args[0],env,sigs,strs,out,target);
    } else if ["ltrim", "rtrim", "alltrim", "trim"].iter().any(|b| is_builtin(id,b)) {
            let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
            let mode=if is_builtin(id,"ltrim") {1} else if is_builtin(id,"alltrim") {3} else {2};
            out.push_str(&format!("    mov ${}, %edx\n    call hbc_trim\n",mode));
            if temp {
                out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n");
            }
            out.push_str("    add $32, %rsp\n");
        // ERP string batch (issue #1): Upper/Lower borrow their input and
        // return an owned copy; Left/Right/SubStr snapshot the source into
        // an owned copy before later arguments evaluate; At returns the
        // 1-based position; Int/Abs are register arithmetic.
    } else if ["upper", "lower"].iter().any(|b| is_builtin(id,b)) {
            let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
            out.push_str(if is_builtin(id,"upper") { "    call hbc_upper\n" } else { "    call hbc_lower\n" });
            if temp {
                out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n");
            }
            out.push_str("    add $32, %rsp\n");
    } else if ["left","right"].iter().any(|b|is_builtin(id,b)) && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn { cg_dyn_string_slice(id,&args[0],&args[1],env,sigs,strs,out,target);
    } else if ["left", "right"].iter().any(|b| is_builtin(id,b)) {
            // Snapshot the source into an owned copy before the count
            // argument can mutate or reassign its owner, matching Harbour's
            // retained argument value (the SubStr pattern of 76d027c). The
            // source evaluates first, the count second: Harbour's
            // left-to-right order. The result owns its copy.
            let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            // Literal-only proof: later numeric operands cannot execute code or
            // mutate the source. Unknown/effectful expressions keep the exact
            // snapshot fallback below. Fresh owned sources still need release.
            if args[1..].iter().all(|e|matches!(e,Expr::Int(_))) {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    sub $48, %rsp\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
                cg_expr(&args[1],env,sigs,strs,out,target);
                out.push_str("    mov %rax, %rdx\n    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n");
                out.push_str(if is_builtin(id,"left") { "    call hbc_left\n" } else { "    call hbc_right\n" });
                if temp {
                    out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov 8(%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n");
                }
                out.push_str("    add $48, %rsp\n");
            } else {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
                if temp { out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n"); }
                if expr_ty::expr_ty(&args[1],env,sigs)==Ty::Dyn {
                    // DC1: extract a Dyn count by value; the plain path read
                    // the tag as the count. Left keeps Harbour's argument
                    // error for a non-numeric count (registered difference);
                    // Right defaults it to 0 (oracle dc_str_r/dc_log_r).
                    cg_dyn_count_or_zero(&args[1],env,sigs,strs,out,target);
                    let k=fresh_lbl();
                    if is_builtin(id,"left") {
                        out.push_str(&format!("    test %rcx, %rcx\n    je .Ldcvalid{k}\n    mov 8(%rsp), %rdi\n    call hbc_freestr\n    add $48, %rsp\n    jmp hbc_type_error\n.Ldcvalid{k}:\n"));
                    }
                } else { cg_expr(&args[1],env,sigs,strs,out,target); }
                out.push_str("    mov %rax, %rdx\n    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n");
                out.push_str(if is_builtin(id,"left") { "    call hbc_left\n" } else { "    call hbc_right\n" });
                out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov 8(%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $48, %rsp\n");
            }
    } else if is_builtin(id,"strdiff") {
            // StrDiff(cText1, cText2 [, nReplace [, nDelete [, nInsert]]]):
            // texts are snapshotted into owned copies; a NIL or absent weight
            // is the default (replace 3, delete 6, insert 1, measured).
            out.push_str("    sub $128, %rsp\n");
            for k in 0..2usize {
                let a=&args[k];
                let temp=expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_));
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str("    mov %rax, 96(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",16*k,16*k+8));
                if temp { out.push_str("    mov 96(%rsp), %rdi\n    call hbc_freestr\n"); }
            }
            for k in 2..5usize {
                let off=32+8*(k-2);
                let dflt=[3,6,1][k-2];
                match args.get(k) {
                    None | Some(Expr::Nil) => out.push_str(&format!("    movq ${}, {}(%rsp)\n",dflt,off)),
                    Some(a) => {
                        cg_value::cg_value(a,env,sigs,strs,out,target);
                        out.push_str(&format!("    mov %rax, {}(%rsp)\n",off));
                    }
                }
            }
            out.push_str("    mov %rsp, %rdi\n    call hbc_strdiff_linux\n    mov %rax, 104(%rsp)\n");
            for k in 0..2usize { out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",16*k)); }
            out.push_str("    mov 104(%rsp), %rax\n    xor %edx, %edx\n    add $128, %rsp\n");
    } else if is_builtin(id,"atrepl") {
            // AtRepl(cSearch, cText, cRepl [, nCount [, lOnlyNth [, nIgnore]]]):
            // the three strings are snapshotted into owned copies; a NIL
            // count or ignore is 0 and a NIL mode is false (measured: NIL and
            // 0 behave alike for count and ignore).
            out.push_str("    sub $128, %rsp\n");
            for k in 0..3usize {
                let a=&args[k];
                let temp=expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_));
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str("    mov %rax, 96(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",16*k,16*k+8));
                if temp { out.push_str("    mov 96(%rsp), %rdi\n    call hbc_freestr\n"); }
            }
            for k in 3..6usize {
                let off=48+8*(k-3);
                match args.get(k) {
                    None | Some(Expr::Nil) => out.push_str(&format!("    movq $0, {}(%rsp)\n",off)),
                    Some(a) => {
                        cg_value::cg_value(a,env,sigs,strs,out,target);
                        if k==4 { out.push_str("    test %rax, %rax\n    setne %al\n    movzbl %al, %eax\n"); }
                        out.push_str(&format!("    mov %rax, {}(%rsp)\n",off));
                    }
                }
            }
            out.push_str("    mov %rsp, %rdi\n    call hbc_atrepl_linux\n    mov %rax, 104(%rsp)\n    mov %rdx, 112(%rsp)\n");
            for k in 0..3usize { out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",16*k)); }
            out.push_str("    mov 104(%rsp), %rax\n    mov 112(%rsp), %rdx\n    add $128, %rsp\n");
    }
}
