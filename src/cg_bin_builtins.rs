// Binary-string and OS-path builtin arms of `cg_expr_inner`,
// extracted from hbc.rs in round 56 (2026-12-08). Thirty-second split
// of src/hbc.rs, same method as rounds 14-55: the code moved verbatim,
// comments included. This is the contiguous run of single-family arms
// right after the round-55 char*/word* run, lines 17477-17560 of the
// old hbc.rs: hb_bat/hb_brat, hb_bsubstr, hb_bleft/hb_bright, hb_blen,
// hb_dirbase, hb_diskspace, hb_osfilemask, hb_osdriveseparator, hb_ps,
// hb_libname, os, curdir -- 12 match arms, 14 distinct builtin names,
// 84 lines.
//
// Separability audit (before touching anything): no `return`,
// `break` or `continue` in the run; no builtin name of the run
// appears in any other arm of `cg_expr_inner` (checked by
// program); the run is contiguous, so one dispatch arm placed
// where hb_bat stood preserves match order exactly.
// Free identifiers: `cg_value`, `expr_ty`, `is_builtin`, `fresh_lbl`
// (all via `super::`) and the AST/codegen types `CgLocal`, `Expr`,
// `Sig`, `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args|_) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain, bodies dedented 4 spaces. `handles` is the
// disjunction of the 14 distinct builtin names, used as the guard
// of the single replacement arm in `cg_expr_inner`. No guard was
// parenthesised in match-guard position, so no `unused_parens`
// tweak was needed (unlike round 55).
use super::{cg_value, expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the binary-string / OS-path builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_bat")
        || is_builtin(id, "hb_brat")
        || is_builtin(id, "hb_bsubstr")
        || is_builtin(id, "hb_bleft")
        || is_builtin(id, "hb_bright")
        || is_builtin(id, "hb_blen")
        || is_builtin(id, "hb_dirbase")
        || is_builtin(id, "hb_diskspace")
        || is_builtin(id, "hb_osfilemask")
        || is_builtin(id, "hb_osdriveseparator")
        || is_builtin(id, "hb_ps")
        || is_builtin(id, "hb_libname")
        || is_builtin(id, "os")
        || is_builtin(id, "curdir")
}

/// Codegen for the binary-string / OS-path builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_bin_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id,"hb_bat")||is_builtin(id,"hb_brat") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_value::cg_value(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n");
            out.push_str(if is_builtin(id,"hb_brat"){"    call hbc_brat_linux\n"}else{"    call hbc_bat_linux\n"});
            out.push_str("    add $32, %rsp\n    xor %edx, %edx\n");
    } else if is_builtin(id,"hb_bsubstr") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_value::cg_value(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, 16(%rsp)\n");
            if args.len()==3 {cg_value::cg_value(&args[2],env,sigs,strs,out,target);out.push_str("    mov %rax, %rcx\n");}else{out.push_str("    mov $0x7fffffffffffffff, %rcx\n");}
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    call hbc_bsubstr_linux\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_bleft")||is_builtin(id,"hb_bright") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_value::cg_value(&args[1],env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov ${}, %ecx\n    call hbc_bslice_linux\n    add $32, %rsp\n",if is_builtin(id,"hb_bright"){1}else{0}));
    } else if is_builtin(id,"hb_blen") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            out.push_str("    mov 8(%rsp), %rax\n    xor %edx, %edx\n    add $32, %rsp\n");
    } else if is_builtin(id,"hb_dirbase") {
            out.push_str("    call hbc_dirbase_linux\n");
    } else if is_builtin(id,"hb_diskspace") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
                let k=fresh_lbl();let si=strs.len();strs.push(".".to_string());
                // Oracle parity: a non-string Dyn path measures the current directory.
                out.push_str(&format!("    cmp $4, %al\n    je .Ldiskpath{k}\n    lea .Lstr{si}(%rip), %rax\n    mov $1, %edx\n    jmp .Ldiskgo{k}\n.Ldiskpath{k}:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n.Ldiskgo{k}:\n"));
            }
            let selector=match &args[1]{Expr::Int(v)=>v,_=>unreachable!("checked disk selector")};
            out.push_str(&format!("    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov ${selector}, %edx\n    call hbc_diskspace_linux\n"));
    } else if is_builtin(id,"hb_osfilemask") {
            let _=args;
            let i=strs.len();strs.push("*".to_string());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov $1, %esi\n    call hbc_strcpy\n",i));
    } else if is_builtin(id,"hb_osdriveseparator") {
            let _=args;
            let i=strs.len();strs.push(String::new());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    xor %esi, %esi\n    call hbc_strcpy\n",i));
    } else if is_builtin(id,"hb_ps") {
            let _=args;
            let i=strs.len();strs.push("/".to_string());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov $1, %esi\n    call hbc_strcpy\n",i));
    } else if is_builtin(id,"hb_libname") {
            out.push_str("    sub $64, %rsp\n");
            for i in 0..2 {
                if let Some(a)=args.get(i).filter(|a|!matches!(a,Expr::Nil)) {
                    cg_value::cg_value(a,env,sigs,strs,out,target);
                    // Snapshot borrowed strings before the next argument can
                    // consume their owner. Fresh owned results transfer here.
                    if expr_ty::expr_ty(a,env,sigs)!=Ty::StrOwn || matches!(a,Expr::Var(_)) {
                        out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                    }
                }
                else { out.push_str("    xor %eax, %eax\n    xor %edx, %edx\n"); }
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            }
            if matches!(args[0],Expr::Nil) { out.push_str("    xor %esi, %esi\n    call hbc_stralloc\n"); }
            else { out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hbc_libname_linux\n"); }
            out.push_str("    mov %rax, 48(%rsp)\n    mov %rdx, 56(%rsp)\n");
            for (i,a) in args.iter().enumerate() {
                if !matches!(a,Expr::Nil) { out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16)); }
            }
            out.push_str("    mov 48(%rsp), %rax\n    mov 56(%rsp), %rdx\n    add $64, %rsp\n");
    } else if is_builtin(id,"os") {
            out.push_str("    call hbc_os_uname_linux\n");
    } else if is_builtin(id,"curdir") {
            out.push_str(if matches!(target,Target::Windows){"    call hbc_fileio_curdir\n"}else{"    call hbc_curdir_linux\n"});
    }
}
