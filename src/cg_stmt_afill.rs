// cg_stmt_afill, extracted from hbc.rs in round 217
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-216: the code moved verbatim, modulo a
// four-space dedent of the 72 code lines (the match
// sits one level shallower here); the 150 multiline-
// string continuations at indentation 0/4 moved
// byte-verbatim, since dedenting them would corrupt
// the emitted assembler (round-211 lesson). The
// inverse check in move217.py re-indents the code
// lines and compares 0 lines different, before
// writing hbc.rs.
// Ninth arm extraction from cg_stmts, the statement
// dispatcher: the Stmt::AFill arm (222 lines), moved
// alone. A single replacement arm where AFill stood;
// match order and exhaustiveness are preserved
// exactly (a handles guard would break
// exhaustiveness: cg_stmts has no wildcard arm,
// round-209 lesson).
// Scalar fill on a Dyn-held array: a string value is
// cloned per cell, a Dyn RHS dispatches at runtime
// (borrowed string sources cloned once at entry, an
// owned temporary consumed and freed), start/count
// clamp and no-op rules, each overwritten cell's
// tag-4 payload freed first, and the emitted block
// rewritten for a shared local.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig,
// Stmt, Target, Ty; fns cg_expr, cg_i64_tagged,
// cg_sarr_root, fresh_lbl; sibling modules cg_value,
// dyn_expr_owned, expr_ty, shared_local. All resolve
// via super::.
// No return/break/continue in code; 1 closure
// captures only an arm parameter.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    cg_expr, cg_i64_tagged, cg_sarr_root, cg_value, dyn_expr_owned,
    expr_ty, fresh_lbl, shared_local, CgFrame, CgLocal, Expr, Sig,
    Stmt, Target, Ty,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_afill(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::AFill(_, id, e, se, ce) => {
            // ains P2 stage 2 (reviewer M1): scalar fill on a Dyn-held
            // array. A string value is CLONED PER CELL (no shared
            // payload pointers); a Dyn RHS dispatches at runtime (tag
            // 8 -> clean type error; scalar tags store their pair;
            // string tags clone per cell). start = 0 clamps to 1;
            // start < 0 (no range clip-up), start > len and
            // count <= 0 are no-ops; count clamps at len (oracles
            // g7/m2). Each overwritten cell's tag-4 payload is freed
            // first. Guard tag 8 BEFORE the count word. .L labels
            // only. Frame: 0 DATA, 8 count, 16 j, 24 kind, 32 a,
            // 40 b, 48 start, 56 temp-free, 64 raw count, 72 scratch.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            let k = fresh_lbl();
            let rt = expr_ty::expr_ty(e, env, sigs);
            cg_value::cg_value(e, env, sigs, strs, out, target);
            out.push_str("    sub $96, %rsp\n");
            match rt {
                Ty::I64 => {cg_i64_tagged(out);out.push_str("    movq $0, 24(%rsp)\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    movq $0, 56(%rsp)\n");},
                Ty::Bool => out.push_str("    mov %rax, %rdx\n    movq $0, 24(%rsp)\n    movq $3, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    movq $0, 56(%rsp)\n"),
                Ty::Str => out.push_str("    movq $1, 24(%rsp)\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    movq $0, 56(%rsp)\n"),
                Ty::StrOwn => {
                    out.push_str("    movq $1, 24(%rsp)\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n");
                    if matches!(e, Expr::Var(_)) {
                        out.push_str("    movq $0, 56(%rsp)\n");
                    } else {
                        // Owned temporary: cloned per cell, then freed.
                        out.push_str("    mov %rax, 56(%rsp)\n");
                    }
                }
                Ty::Dyn => {
                    // B1 (reviewer, 31Oct): a Dyn RHS can be a BORROWED
                    // pair - a Var view or a cell read (Expr::Index*),
                    // whose payload stays owned by its slot/array.
                    // Freeing a borrowed payload after the fill
                    // double-frees at the owner's dfree; worse, a
                    // source cell INSIDE the target array is freed by
                    // the fill loop itself before later cells clone
                    // from it. Fix: a borrowed STRING source is cloned
                    // ONCE at entry (the clone is ours, freed after the
                    // fill); only a genuinely owned temporary (call
                    // result etc.) is consumed and freed directly.
                    let borrowed = matches!(e, Expr::Var(_) | Expr::Index(..) | Expr::Index2(..) | Expr::Index3(..) | Expr::Index4(..));
                    if !dyn_expr_owned::dyn_expr_owned(e) {out.push_str("    call hbc_float_clone\n");}
                    out.push_str(&format!("    cmpb $5, %al\n    jne .Lfdnonfloat{}\n    movq $2, 24(%rsp)\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    movq $0, 56(%rsp)\n    jmp .Lfdd{}\n.Lfdnonfloat{}:\n",k,k,k));
                    let asm = r#"    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je .Lfds@K@
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    je .Lfds@K@
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    je hbc_type_error
    @HBC_TAG_KIND@cmp $0, %rax@HBC_TAG_END@
    je .Lfdp@K@
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    je .Lfdp@K@
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je .Lfdp@K@
    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@
    je .Lfdp@K@
    jmp hbc_type_error
.Lfdp@K@:
    movq $0, 24(%rsp)
    mov %rax, 32(%rsp)
    mov %rdx, 40(%rsp)
    movq $0, 56(%rsp)
    jmp .Lfdd@K@
.Lfds@K@:
    mov -8(%rdx), %rcx
"#.replace("@K@", &k.to_string());
                    out.push_str(&asm);
                    if borrowed {
                        let asm2 = r#"    mov %rdx, %rdi
    mov %rcx, %rsi
    call hbc_strcpy
    movq $1, 24(%rsp)
    mov %rax, 32(%rsp)
    mov -8(%rax), %rcx
    mov %rcx, 40(%rsp)
    mov %rax, 56(%rsp)
.Lfdd@K@:
"#.replace("@K@", &k.to_string());
                        out.push_str(&asm2);
                    } else {
                        let asm2 = r#"    movq $1, 24(%rsp)
    mov %rdx, 32(%rsp)
    mov %rcx, 40(%rsp)
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Lfdz@K@
    mov %rdx, 56(%rsp)
    jmp .Lfdd@K@
.Lfdz@K@:
    movq $0, 56(%rsp)
.Lfdd@K@:
"#.replace("@K@", &k.to_string());
                        out.push_str(&asm2);
                    }
                }
                _ => unreachable!("checked"),
            }
            match se {
                Some(x) => { cg_expr(x, env, sigs, strs, out, target); out.push_str("    mov %rax, 48(%rsp)\n"); }
                None => out.push_str("    movq $1, 48(%rsp)\n"),
            }
            match ce {
                Some(x) => { cg_expr(x, env, sigs, strs, out, target); out.push_str("    mov %rax, 64(%rsp)\n"); }
                None => out.push_str("    mov $0x7fffffffffffffff, %rax\n    mov %rax, 64(%rsp)\n"),
            }
            let asm = r#"    mov -@P@(%rbp), %r11
    @HBC_TAG_KIND@cmpq $8, -@T@(%rbp)@HBC_TAG_END@
    jne hbc_type_error
    test %r11, %r11
    jz .Lfdn@K@
    mov %r11, (%rsp)
    mov -8(%r11), %r10
    mov 48(%rsp), %rcx
    test %rcx, %rcx
    js .Lfdn@K@
    jne .Lfz@K@
    mov $1, %rcx
.Lfz@K@:
    cmp %r10, %rcx
    jg .Lfdn@K@
    mov %r10, %rax
    sub %rcx, %rax
    inc %rax
    mov 64(%rsp), %rdx
    test %rdx, %rdx
    jle .Lfdn@K@
    cmp %rax, %rdx
    jle .Lfc@K@
    mov %rax, %rdx
.Lfc@K@:
    mov %rdx, 8(%rsp)
    dec %rcx
    mov %rcx, 48(%rsp)
    movq $0, 16(%rsp)
.Lfl@K@:
    mov 16(%rsp), %rcx
    cmp 8(%rsp), %rcx
    jge .Lfe@K@
    mov 48(%rsp), %rax
    add %rcx, %rax
    shl $4, %rax
    add (%rsp), %rax
    mov %rax,72(%rsp)
    mov 8(%rax),%rdx
    mov (%rax),%rax
    call hbc_float_release
    mov 72(%rsp),%rax
    @HBC_TAG_KIND@cmpq $4, (%rax)@HBC_TAG_END@
    jne .Lfnf@K@
    mov 8(%rax), %rdi
    test %rdi, %rdi
    jz .Lfnf@K@
    mov %rax, 72(%rsp)
    call hbc_freestr
    mov 72(%rsp), %rax
.Lfnf@K@:
    cmpq $2,24(%rsp)
    jne .Lfdnotheap@K@
    mov %rax,72(%rsp)
    mov 32(%rsp),%rax
    mov 40(%rsp),%rdx
    call hbc_float_clone
    mov 72(%rsp),%r10
    mov %rax,(%r10)
    mov %rdx,8(%r10)
    jmp .Lfn@K@
.Lfdnotheap@K@:
    cmpq $1, 24(%rsp)
    je .Lfs@K@
    mov 32(%rsp), %r10
    mov %r10, (%rax)
    mov 40(%rsp), %r10
    mov %r10, 8(%rax)
    jmp .Lfn@K@
.Lfs@K@:
    mov %rax, 72(%rsp)
    mov 32(%rsp), %rdi
    mov 40(%rsp), %rsi
    call hbc_strcpy
    mov 72(%rsp), %r10
    movq $4, (%r10)
    mov %rax, 8(%r10)
.Lfn@K@:
    incq 16(%rsp)
    jmp .Lfl@K@
.Lfe@K@:
    cmpq $2,24(%rsp)
    jne 79f
    mov 32(%rsp),%rax
    mov 40(%rsp),%rdx
    call hbc_float_release
79:
    mov 56(%rsp), %rdi
    test %rdi, %rdi
    jz .Lft@K@
    call hbc_freestr
.Lft@K@:
    add $96, %rsp
    jmp .Lfx@K@
.Lfdn@K@:
    cmpq $2,24(%rsp)
    jne 79f
    mov 32(%rsp),%rax
    mov 40(%rsp),%rdx
    call hbc_float_release
79:
    mov 56(%rsp), %rdi
    test %rdi, %rdi
    jz .Lftb@K@
    call hbc_freestr
.Lftb@K@:
    add $96, %rsp
.Lfx@K@:
"#.replace("@P@", &(v.off - 8).to_string()).replace("@T@", &v.off.to_string()).replace("@K@", &k.to_string());
            if shared_local::active()&&shared_local::current(id)&&v.ty==Ty::Dyn {
                let old=format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n    test %r11, %r11\n    jz .Lfdn{k}\n    mov %r11, (%rsp)\n    mov -8(%r11), %r10\n",v.off-8,v.off);
                let mut root=String::new();cg_sarr_root(id,v.off,"%r11",&mut root);
                root.push_str("    mov (%r11), %r10\n    mov 24(%r11), %r11\n    mov %r11, (%rsp)\n");out.push_str(&asm.replace(&old,&root));
            }else{out.push_str(&asm);}
        }
        _ => unreachable!("cg_stmt_afill: only AFill reaches here"),
    }
}
