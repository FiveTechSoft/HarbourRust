// String-builtin arms of `cg_expr_inner`, extracted from hbc.rs
// in round 54 (2026-12-08). Thirtieth split of src/hbc.rs, same
// method as rounds 14-53: the code moved verbatim, comments
// included. This is the contiguous run of one-arg (plus a few
// two-arg) string builtins, lines 17473-17659 of the old hbc.rs:
// hb_hextonum, hb_base64decode, hb_strformat, hb_base64encode,
// asciisum, charlist (Nil arm + plain arm), charnot,
// hb_asciiupper, hb_asciilower, hb_strtohex, hb_numtohex,
// hb_dirsepadd/del/oos, hb_hextostr, hb_fnameextset,
// hb_fnameextsetdef, hb_fnameext, hb_fnamenameext, hb_fnamename,
// hb_fnamedir, hb_fnamesplit, getenv, hb_fileexists/hb_direxists,
// hb_strisutf8 -- 26 match arms, 187 lines.
//
// Separability audit (before touching anything): no `return`,
// `break` or `continue` in the run; no builtin name of the run
// appears in any other arm of `cg_expr_inner` (checked by
// program); the run is contiguous, so one dispatch arm placed
// where hb_hextonum stood preserves match order exactly.
// Free identifiers: `cg_value`, `cg_expr`, `cg_data_value`,
// `cg_strformat`, `cg_dyn_free_old`, `cg_dyn_stack_release`,
// `expr_ty`, `fresh_lbl`, `is_builtin` (all via `super::`) and
// the AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain, bodies dedented 4 spaces (the one-line
// hb_strformat arm stays one line). `handles` is the disjunction
// of the 26 distinct builtin names, used as the guard of the
// single replacement arm in `cg_expr_inner`. The charlist Nil
// arm keeps its position before the plain charlist arm, so its
// priority is unchanged.
use super::{cg_data_value, cg_dyn_free_old, cg_dyn_stack_release, cg_expr, cg_strformat, cg_value, expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the string builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_hextonum")
        || is_builtin(id, "hb_base64decode")
        || is_builtin(id, "hb_strformat")
        || is_builtin(id, "hb_base64encode")
        || is_builtin(id, "asciisum")
        || is_builtin(id, "charlist")
        || is_builtin(id, "charnot")
        || is_builtin(id, "hb_asciiupper")
        || is_builtin(id, "hb_asciilower")
        || is_builtin(id, "hb_strtohex")
        || is_builtin(id, "hb_numtohex")
        || is_builtin(id, "hb_dirsepadd")
        || is_builtin(id, "hb_dirsepdel")
        || is_builtin(id, "hb_dirseptoos")
        || is_builtin(id, "hb_hextostr")
        || is_builtin(id, "hb_fnameextset")
        || is_builtin(id, "hb_fnameextsetdef")
        || is_builtin(id, "hb_fnameext")
        || is_builtin(id, "hb_fnamenameext")
        || is_builtin(id, "hb_fnamename")
        || is_builtin(id, "hb_fnamedir")
        || is_builtin(id, "hb_fnamesplit")
        || is_builtin(id, "getenv")
        || is_builtin(id, "hb_fileexists")
        || is_builtin(id, "hb_direxists")
        || is_builtin(id, "hb_strisutf8")
}

/// Codegen for the string builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_str_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id,"hb_hextonum") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_hextonum_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_base64decode") {
        cg_data_value(&args[0],env,sigs,strs,out,target);
        let k=fresh_lbl();
        out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $4, %al\n    jne .Lbdi_limit{k}\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_base64decode_linux\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n"));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
        out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $32, %rsp\n    jmp .Lbdi_done{k}\n.Lbdi_limit{k}:\n"));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
        // Oracle parity: a non-string Dyn value decodes as an empty string.
        out.push_str(&format!("    add $32, %rsp\n    xor %esi, %esi\n    call hbc_stralloc\n    xor %edx, %edx\n.Lbdi_done{k}:\n"));
    } else if is_builtin(id,"hb_strformat") {cg_strformat(args,env,sigs,strs,out,target);
    } else if is_builtin(id,"hb_base64encode") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_base64_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"asciisum") {
        if matches!(&args[0],Expr::Nil) {
            out.push_str("    xor %eax, %eax\n");
        } else {
            let temp = expr_ty::expr_ty(&args[0], env, sigs) == Ty::StrOwn && !matches!(&args[0], Expr::Var(_));
            cg_value::cg_value(&args[0], env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_asciisum_linux\n");
            if temp {
                out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n");
            }
            out.push_str("    add $16, %rsp\n");
        }
    } else if is_builtin(id,"charlist") && matches!(&args[0],Expr::Nil) {
        out.push_str("    xor %esi, %esi\n    call hbc_stralloc\n    xor %edx, %edx\n");
    } else if is_builtin(id,"charlist") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_charlist_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"charnot") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_charnot_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_asciiupper") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_asciiupper_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_asciilower") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_asciilower_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_strtohex") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strtohex_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_numtohex") {
        // hb_NumToHex(n [, width]) (oracles nth/nth2/nth3): integer
        // arguments only; hbc_numtohex_linux owns the masking,
        // padding and two's-complement rendering rules.
        cg_expr(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
        if args.len()==2 {
            cg_expr(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rsi\n    mov $1, %edx\n");
        } else {
            out.push_str("    xor %esi, %esi\n    xor %edx, %edx\n");
        }
        out.push_str("    mov (%rsp), %rdi\n    add $16, %rsp\n    call hbc_numtohex_linux\n");
    } else if is_builtin(id,"hb_dirsepadd") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_dirsepadd_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_dirsepdel") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_dirsepdel_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_dirseptoos") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_dirseptoos_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_hextostr") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_hextostr_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fnameextset") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        cg_value::cg_value(&args[1],env,sigs,strs,out,target);
        out.push_str("    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_fnameextset_linux\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fnameextsetdef") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        cg_value::cg_value(&args[1],env,sigs,strs,out,target);
        out.push_str("    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_fnameextsetdef_linux\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fnameext") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $0, %edx\n    call hbc_fname_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fnamenameext") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $3, %edx\n    call hbc_fname_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fnamename") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $1, %edx\n    call hbc_fname_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fnamedir") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $2, %edx\n    call hbc_fname_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fnamesplit") {
        // hb_FNameSplit(cPath, @cDir, @cName, @cExt, @cDrive) -> NIL
        // (oracles p1-p4): the path is COPIED before the output
        // slots release their old payloads (a slot may alias the
        // path), each present `@` slot (a LOCAL Dyn; statics,
        // parameters and repeated variables are named rejections)
        // is overwritten with a tag-4 owned string, absent slots
        // pass 0. The call itself is NIL (tag 1).
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        let mut fns_offs: Vec<usize> = Vec::new();
        for i in 1..=4 {
            if let Some(Expr::ByRef(vn)) = args.get(i) {
                let var = env.iter().rev().find(|x| x.name == *vn).expect("checked");
                fns_offs.push(var.off);
                out.push_str(&format!("    lea -{}(%rbp), %rax\n    mov %rax, {}(%rsp)\n", var.off, 16 + i*8));
            } else {
                out.push_str(&format!("    movq $0, {}(%rsp)\n", 16 + i*8));
            }
        }
        for off in &fns_offs { cg_dyn_free_old::cg_dyn_free_old(out, *off); }
        out.push_str("    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    mov 32(%rsp), %rcx\n    mov 40(%rsp), %r8\n    mov 48(%rsp), %r9\n    call hbc_fnamesplit_linux\n");
        out.push_str("    mov 8(%rsp), %rdi\n    call hbc_freestr\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    add $64, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
    } else if is_builtin(id,"getenv") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_getenv_linux\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_fileexists")||is_builtin(id,"hb_direxists") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov ${}, %edx\n    call hbc_pathexists_linux\n    mov %rax, 8(%rsp)\n",if is_builtin(id,"hb_direxists"){1}else{0}));
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    xor %edx, %edx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_strisutf8") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strisutf8_linux\n    mov %rax, 8(%rsp)\n");
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 8(%rsp), %rax\n    xor %edx, %edx\n    add $32, %rsp\n");
    }
}
