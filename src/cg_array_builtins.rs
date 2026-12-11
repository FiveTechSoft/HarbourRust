// Array builtin arms of `cg_expr_inner`, extracted from hbc.rs in
// round 62 (2026-12-08). Thirty-eighth split of src/hbc.rs, same method
// as rounds 14-61: the code moved verbatim, comments included. This is
// the contiguous run of arms right after the round-61 pad/val run,
// lines 17559-17668 of the old hbc.rs: aclone, atail, asort -- 3 match
// arms, 3 builtin names, 110 lines. All three arms carry the
// shared-local handling: a shared-local literal / indexed cell / Dyn
// root is cloned via the sarr helpers, otherwise the flat helpers
// hbc_aclone_i/_s, the atail element load, or hbc_asort_i/_s (plus the
// shared-root and 4-arg block variants) run.
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where `aclone` stood preserves
// match order exactly. No builtin name of the run appears in any other
// top-level arm guard of `cg_expr_inner` (checked by program over the
// 158 top-level arms; the only other hits of "atail"/"asort" inside the
// function are nested checks inside other arm bodies or the nested
// valtype match at lines 16315, 16553, 16579, 17839, not top-level
// guards, so they cannot affect match order). The seven earlier
// dispatcher `handles` disjunctions do not include any of these names.
// `cg_dyn_clone_if_str`, `cg_expr`,
// `cg_sarr_index`, `cg_sarr_root`, `cg_val_discard_arg`,
// `expr_ty`, `fresh_lbl`, `is_builtin` (all via `super::`), the
// `BLOCK_CAPTURES` and `CUR_FN` thread-locals (via `super::`, same
// pattern as SCOPES in round 44 and BLOCK_CAPTURES in round 61), the
// sibling modules `module_static` and `shared_local` (via `super::`,
// same pattern as `timestamp` in round 61) and the AST/codegen types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// The five `return;` sites in the run (aclone literal, aclone indexed
// cell, aclone Dyn root, atail indexed cell, asort non-array guard)
// return from this dispatcher instead of from `cg_expr_inner`; that is
// equivalent because the match is the last statement of `cg_expr_inner`
// (its closing `}` is immediately followed by the function's closing
// `}`), so the arm body ends, the match ends and the function ends
// either way -- same argument as the `val` arm in round 61.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one if/else
// chain; bodies stay byte-identical (12-space indent kept). No guard
// was parenthesised, so no `unused_parens` tweak was needed (unlike
// round 55), and every chain line is on its own line with its own
// trailing newline (round 60 lesson).
use super::{cg_dyn_clone_if_str, cg_expr, cg_sarr_index, cg_sarr_root, cg_val_discard_arg, expr_ty, fresh_lbl, is_builtin, module_static, shared_local, BLOCK_CAPTURES, CUR_FN, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the array builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "aclone") || is_builtin(id, "atail") || is_builtin(id, "asort")
}

/// Codegen for the array builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_array_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id,"aclone") {
            if shared_local::active()&&shared_local::literal(&args[0]){shared_local::emit_literal(&args[0],strs,out);return;}
            if shared_local::active(){let indexed=match &args[0]{Expr::Index(v,i)=>Some((v,vec![i.as_ref()])),Expr::Index2(v,i,j)=>Some((v,vec![i.as_ref(),j.as_ref()])),Expr::Index3(v,i,j,k)=>Some((v,vec![i.as_ref(),j.as_ref(),k.as_ref()])),Expr::Index4(v,i,j,k,l)=>Some((v,vec![i.as_ref(),j.as_ref(),k.as_ref(),l.as_ref()])),_=>None};if let Some((v,ix))=indexed{if shared_local::current(v){let var=env.iter().rev().find(|x|x.name==*v).expect("checked");cg_sarr_index(v,var.off,&ix,env,sigs,strs,out,target);let k=fresh_lbl();out.push_str(&format!("    cmp $16, %rax\n    jne .Lclonecellnil{k}\n    mov %rdx, %rdi\n    call hbc_sarr_clone\n    jmp .Lclonecellend{k}\n.Lclonecellnil{k}:\n    mov $1, %eax\n    xor %edx, %edx\n.Lclonecellend{k}:\n"));return;}}}
            let av = match &args[0] { Expr::Var(v) => v.clone(), _ => unreachable!("checked") };
            let var = env.iter().rev().find(|x| x.name == *av).expect("checked");
            if shared_local::active()&&shared_local::current(&av)&&var.ty==Ty::Dyn{
                let k=fresh_lbl();
                let slot=if module_static::is_module_binding(&av){let owner=CUR_FN.with(|c|c.borrow().clone());format!("{}(%rip)",module_static::storage(&owner,&av))}else{format!("-{}(%rbp)",var.off)};
                out.push_str(&format!("    cmpq $16, {slot}\n    jne .Lclonerootnil{k}\n"));
                cg_sarr_root(&av,var.off,"%rdi",out);out.push_str(&format!("    call hbc_sarr_clone\n    jmp .Lclonerootend{k}\n.Lclonerootnil{k}:\n    mov $1, %eax\n    xor %edx, %edx\n.Lclonerootend{k}:\n"));return;
            }
            let helper = if expr_ty::expr_ty(&args[0],env,sigs) == Ty::DArrS { "hbc_aclone_s" } else { "hbc_aclone_i" };
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    call {}\n", var.off, var.off-8, helper));
    } else if is_builtin(id,"atail") {
            if shared_local::active(){
                let indexed=match &args[0]{Expr::Index(v,i)=>Some((v,vec![i.as_ref()])),Expr::Index2(v,i,j)=>Some((v,vec![i.as_ref(),j.as_ref()])),Expr::Index3(v,i,j,k)=>Some((v,vec![i.as_ref(),j.as_ref(),k.as_ref()])),Expr::Index4(v,i,j,k,l)=>Some((v,vec![i.as_ref(),j.as_ref(),k.as_ref(),l.as_ref()])),_=>None};
                if let Some((v,ix))=indexed{if shared_local::current(v){
                    let var=env.iter().rev().find(|x|x.name==*v).expect("checked");cg_sarr_index(v,var.off,&ix,env,sigs,strs,out,target);let k=fresh_lbl();
                    out.push_str(&format!("    cmp $16, %rax\n    jne .Ltailcellnil{k}\n    mov (%rdx), %rax\n    test %rax, %rax\n    jle .Ltailcellnil{k}\n    dec %rax\n    shl $4, %rax\n    add 24(%rdx), %rax\n    mov 8(%rax), %rdx\n    mov (%rax), %rax\n"));cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                    out.push_str(&format!("    jmp .Ltailcellend{k}\n.Ltailcellnil{k}:\n    mov $1, %eax\n    xor %edx, %edx\n.Ltailcellend{k}:\n"));return;
                }}
            }
            let av = match &args[0] { Expr::Var(v) => v.clone(), _ => unreachable!("checked") };
            let var = env.iter().rev().find(|x| x.name == *av).expect("checked");
            let l = fresh_lbl();
            if shared_local::active()&&shared_local::current(&av)&&expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
                let slot=if module_static::is_module_binding(&av){let owner=CUR_FN.with(|c|c.borrow().clone());format!("{}(%rip)",module_static::storage(&owner,&av))}else{format!("-{}(%rbp)",var.off)};
                out.push_str(&format!("    cmpq $16, {slot}\n    jne .LatSharedEmpty{l}\n"));
                cg_sarr_root(&av,var.off,"%r11",out);
                out.push_str(&format!("    mov (%r11), %rax\n    test %rax, %rax\n    jle .LatSharedEmpty{l}\n    dec %rax\n    shl $4, %rax\n    add 24(%r11), %rax\n    mov 8(%rax), %rdx\n    mov (%rax), %rax\n"));
                cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                out.push_str(&format!("    jmp .LatSharedDone{l}\n.LatSharedEmpty{l}:\n    mov $1, %eax\n    xor %edx, %edx\n.LatSharedDone{l}:\n"));
            } else if expr_ty::expr_ty(&args[0],env,sigs) == Ty::DArrS {
                out.push_str(&format!("    mov -{}(%rbp), %rax\n    test %rax, %rax\n    jle .LatS{}\n    mov -{}(%rbp), %r11\n    dec %rax\n    shl $4, %rax\n    add %rax, %r11\n    mov 8(%r11), %rdi\n    mov -8(%rdi), %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n    jmp .LatSe{}\n.LatS{}:\n    mov $1, %eax\n    xor %edx, %edx\n.LatSe{}:\n", var.off-8, l, var.off, l, l, l));
            } else {
                // The returned pair leaves the cell: floats AND strings
                // (tag 2/4) are cloned so the consumer owns its copy while
                // the cell keeps its own (the flat destructor frees tag 4).
                out.push_str(&format!("    mov -{}(%rbp), %rax\n    test %rax, %rax\n    jle .LatI{}\n    mov -{}(%rbp), %r11\n    dec %rax\n    shl $4, %rax\n    add %rax, %r11\n    mov 8(%r11), %rdx\n    mov (%r11), %rax\n", var.off-8, l, var.off));
                cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                out.push_str(&format!("    jmp .LatIe{}\n.LatI{}:\n    mov $1, %eax\n    xor %edx, %edx\n.LatIe{}:\n", l, l, l));
            }
    } else if is_builtin(id,"asort") {
            if !matches!(expr_ty::expr_ty(&args[0],env,sigs),Ty::Dyn|Ty::DArr|Ty::DArrS|Ty::Arr(_))||matches!(&args[0],Expr::Nil){
                for a in args {cg_val_discard_arg(a,env,sigs,strs,out,target);}
                out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");return;
            }
            let av = match &args[0] { Expr::Var(v) => v.clone(), _ => unreachable!("checked") };
            let var = env.iter().rev().find(|x| x.name == *av).expect("checked");
            if shared_local::active()&&expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
                let k=fresh_lbl();
                out.push_str("    sub $32, %rsp\n");
                for i in 1..=2 {
                    if let Some(e)=args.get(i).filter(|e|!matches!(e,Expr::Nil)){cg_expr(e,env,sigs,strs,out,target);}else{out.push_str(if i==1{"    mov $1, %rax\n"}else{"    mov $-1, %rax\n"});}
                    out.push_str(&format!("    mov %rax, {}(%rsp)\n",(i-1)*8));
                }
                if let Some(e)=args.get(3).filter(|e|!matches!(e,Expr::BlockLit(..))){cg_val_discard_arg(e,env,sigs,strs,out,target);}
                let slot=if module_static::is_module_binding(&av){let owner=CUR_FN.with(|c|c.borrow().clone());format!("{}(%rip)",module_static::storage(&owner,&av))}else{format!("-{}(%rbp)",var.off)};
                out.push_str(&format!("    cmpq $16, {slot}\n    jne .Lsortrootnil{k}\n"));
                cg_sarr_root(&av,var.off,"%r11",out);
                out.push_str("    mov %r11, 16(%rsp)\n    mov 24(%r11), %rdi\n    mov (%r11), %rsi\n    mov (%rsp), %rdx\n    mov 8(%rsp), %rcx\n");
                if let Some(Expr::BlockLit(id,..))=args.get(3){out.push_str(&format!("    lea hbc_blk_{id}(%rip), %r8\n    mov %rbp, %r10\n    call hbc_asort_callback_shared\n"));}
                else{out.push_str("    call hbc_asort_flat_shared\n");}
                out.push_str(&format!("    mov 16(%rsp), %rdx\n    mov $16, %eax\n    jmp .Lsortrootend{k}\n.Lsortrootnil{k}:\n    mov $1, %eax\n    xor %edx, %edx\n.Lsortrootend{k}:\n    add $32, %rsp\n"));
            } else if args.len()==4 {
                // Block sort: the helper gets the cells, the clamped
                // start/count and the block function pointer; blocks with
                // captures receive the owner's %rbp in %r10 before the
                // sort (each block call reloads it from the helper's own
                // slot). The element family travels in %r9.
                let is_str = expr_ty::expr_ty(&args[0],env,sigs) == Ty::DArrS;
                let blk_id = match &args[3] { Expr::BlockLit(bid, _, _) => *bid, _ => unreachable!("checked") };
                let has_caps = !BLOCK_CAPTURES.with(|m| m.borrow().get(&blk_id).map(|v| v.is_empty()).unwrap_or(true));
                out.push_str("    sub $32, %rsp\n");
                // A literal NIL in the start/count slots is the oracle's
                // default (ASort(a, nil, nil, block) sorts everything).
                if matches!(&args[1], Expr::Nil) {
                    out.push_str("    movq $1, (%rsp)\n");
                } else {
                    cg_expr(&args[1],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, (%rsp)\n");
                }
                if matches!(&args[2], Expr::Nil) {
                    out.push_str("    movq $-1, 8(%rsp)\n");
                } else {
                    cg_expr(&args[2],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, 8(%rsp)\n");
                }
                cg_expr(&args[3],env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, %r8\n    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    mov (%rsp), %rdx\n    mov 8(%rsp), %rcx\n", var.off, var.off-8));
                if has_caps {
                    out.push_str("    mov %rbp, %r10\n");
                }
                out.push_str(&format!("    mov ${}, %r9\n    call hbc_asort_b\n    add $32, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n", if is_str {1} else {0}));
            } else {
                let helper = if expr_ty::expr_ty(&args[0],env,sigs) == Ty::DArrS { "hbc_asort_s" } else { "hbc_asort_i" };
                out.push_str("    sub $32, %rsp\n");
                if args.len() >= 2 {
                    cg_expr(&args[1],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, (%rsp)\n");
                } else { out.push_str("    movq $1, (%rsp)\n"); }
                if args.len() == 3 {
                    cg_expr(&args[2],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, 8(%rsp)\n");
                } else { out.push_str("    movq $-1, 8(%rsp)\n"); }
                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    mov (%rsp), %rdx\n    mov 8(%rsp), %rcx\n    call {}\n    add $32, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n", var.off, var.off-8, helper));
            }
    }
}
