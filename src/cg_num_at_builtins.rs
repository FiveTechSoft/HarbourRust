// Num/at builtin arms of `cg_expr_inner`, extracted from
// hbc.rs in round 58 (2026-12-08). Thirty-fourth split of src/hbc.rs,
// same method as rounds 14-57: the code moved verbatim, comments
// included. This is the contiguous run of arms right after the
// round-57 string-transform run, lines 17481-17563 of the old hbc.rs:
// numtoken, hb_at, at, int, abs -- 5 match arms, 5 distinct builtin
// names, 83 lines.
//
// Separability audit (before touching anything): no `return`,
// `break` or `continue` in the run; the run is contiguous, so one
// dispatch arm placed where numtoken stood preserves match order
// exactly. One difference from rounds 54-57: the name "abs" DOES
// appear in one other arm guard of `cg_expr_inner`, the Dyn-specific
// arm at old line 16803 (`is_builtin(id,"abs") &&
// expr_ty(&args[0],env,sigs)==Ty::Dyn`). That arm precedes the run
// and is strictly more specific, so order is unchanged: a Dyn abs
// still hits 16803 first, and no arm between 17481 and the old abs
// arm (17549) matches "abs" (hb_at/at/int guards are name-specific).
// No arm between 16803 and 17481 matches any of the 5 names either
// (checked by program; the four earlier dispatcher `handles`
// disjunctions do not include them). Free identifiers: `cg_value`,
// `cg_f64_operand`, `cg_dyn_int_trunc`, `cg_hb_at`, `expr_ty`,
// `is_builtin` (all via `super::`) and the AST/codegen types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain; bodies stay byte-identical (12-space indent
// kept), and the one-line hb_at arm stays one line -- written as
// `} else if <guard> { <stmt>;` with NO closing brace, so the next
// `} else if` closes it (round-54/57 one-liner bug: a self-closed
// one-liner leaves an extra `}` for the next branch). `handles` is
// the disjunction of the 5 distinct builtin names, used as the
// guard of the single replacement arm in `cg_expr_inner`. No guard
// was parenthesised in match-guard position, so no `unused_parens`
// tweak was needed (unlike round 55).
use super::{cg_dyn_int_trunc, cg_f64_operand, cg_hb_at, cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the num/at builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "numtoken")
        || is_builtin(id, "hb_at") || super::builtin_names::is_hb_rat(id)
        || is_builtin(id, "at")
        || is_builtin(id, "int")
        || is_builtin(id, "abs")
}

/// Codegen for the num/at builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_num_at_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {

    if is_builtin(id,"numtoken") {
            // NumToken(cStr [, cDelims [, nSkip]]): string arguments are
            // snapshotted into owned copies (evaluation order, like At);
            // a NIL literal or an absent argument is ptr 0 / len 0 (the
            // runtime maps empty delimiters to the default set).
            out.push_str("    sub $64, %rsp\n");
            for k in 0..2usize {
                let po=16*k; let lo=16*k+8;
                match args.get(k) {
                    None | Some(Expr::Nil) => {
                        out.push_str(&format!("    movq $0, {}(%rsp)\n    movq $0, {}(%rsp)\n",po,lo));
                    }
                    Some(a) => {
                        let temp=expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_));
                        cg_value::cg_value(a,env,sigs,strs,out,target);
                        out.push_str("    mov %rax, 48(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                        out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",po,lo));
                        if temp { out.push_str("    mov 48(%rsp), %rdi\n    call hbc_freestr\n"); }
                    }
                }
            }
            match args.get(2) {
                None | Some(Expr::Nil) => out.push_str("    movq $0, 32(%rsp)\n"),
                Some(a) => {
                    cg_value::cg_value(a,env,sigs,strs,out,target);
                    out.push_str("    mov %rax, 32(%rsp)\n");
                }
            }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %r8\n    call hbc_numtoken_linux\n    mov %rax, 40(%rsp)\n");
            out.push_str("    cmpq $0, (%rsp)\n    je 1f\n    mov (%rsp), %rdi\n    call hbc_freestr\n1:\n");
            out.push_str("    cmpq $0, 16(%rsp)\n    je 2f\n    mov 16(%rsp), %rdi\n    call hbc_freestr\n2:\n");
            out.push_str("    mov 40(%rsp), %rax\n    xor %edx, %edx\n    add $64, %rsp\n");
    } else if super::builtin_names::is_hb_rat(id) { cg_hb_at(args,env,sigs,strs,out,target,true);
    } else if is_builtin(id,"hb_at") { cg_hb_at(args,env,sigs,strs,out,target,false);
    } else if is_builtin(id,"at") {
            // At(search, text): Harbour evaluates the arguments left to
            // right, so the SEARCH runs first; snapshot it into an owned
            // copy before the text expression can mutate or reassign its
            // owner (the SubStr retained-source pattern of 76d027c). The
            // text evaluates last and stays borrowed for the call - no
            // user code runs after it. rdi/rsi = search, rdx/rcx = text.
            let stemp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            let ttemp=expr_ty::expr_ty(&args[1],env,sigs)==Ty::StrOwn && !matches!(&args[1],Expr::Var(_));
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
            if stemp { out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n"); }
            cg_value::cg_value(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, 24(%rsp)\n    mov %rdx, 32(%rsp)\n    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    mov 32(%rsp), %rcx\n    call hbc_at\n    mov %rax, 40(%rsp)\n");
            if ttemp { out.push_str("    mov 24(%rsp), %rdi\n    call hbc_freestr\n"); }
            out.push_str("    mov 8(%rsp), %rdi\n    call hbc_freestr\n    mov 40(%rsp), %rax\n    xor %edx, %edx\n    add $48, %rsp\n");
    } else if is_builtin(id,"int") {
            // Int(n): truncation toward zero. The i64 form is the
            // identity; the f64 form converts with cvttsd2si and drops
            // the packed display metadata.
            match expr_ty::expr_ty(&args[0],env,sigs) {
                Ty::Dyn => cg_dyn_int_trunc(&args[0],env,sigs,strs,out,target),
                Ty::F64 => {
                    cg_f64_operand(&args[0],env,sigs,strs,out,target);
                    out.push_str("    cvttsd2si %xmm0, %rax\n    xor %edx, %edx\n");
                }
                _ => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                }
            }
    } else if is_builtin(id,"abs") {
            // Abs(n): the type is preserved; i64 negates conditionally,
            // f64 clears the sign bit of the value pair and keeps the
            // packed metadata.
            match expr_ty::expr_ty(&args[0],env,sigs) {
                Ty::F64 => {
                    cg_f64_operand(&args[0],env,sigs,strs,out,target);
                    super::cg_abs_narrow_width(out);
                    out.push_str("    movq %xmm0, %rax\n    movabs $0x7FFFFFFFFFFFFFFF, %rcx\n    and %rcx, %rax\n    movq %rax, %xmm0\n");
                }
                _ => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, %rcx\n    neg %rcx\n    test %rax, %rax\n    cmovs %rcx, %rax\n");
                }
            }
    }
}
