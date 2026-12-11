// cg_stmt_asize_ains_adel, extracted from hbc.rs in
// round 216 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-215: the code moved verbatim,
// modulo a four-space dedent of the 72 code lines
// (the match sits one level shallower here); the 211
// multiline-string continuations at indentation 0/4
// moved byte-verbatim, since dedenting them would
// corrupt the emitted assembler (round-211 lesson).
// The inverse check in move216.py re-indents the code
// lines and compares 0 lines different, before
// writing hbc.rs.
// Eighth arm extraction from cg_stmts, the statement
// dispatcher: the contiguous guarded Stmt::ASize
// (107 lines, Dyn-held arrays only), Stmt::AIns (88)
// and Stmt::ADel (88) arms, moved together. Two
// replacement arms where ASize stood: the first keeps
// the Dyn guard verbatim (so a non-Dyn ASize still
// falls through to the later unguarded ASize arm),
// the second is an AIns/ADel or-pattern. Match order
// and exhaustiveness are preserved exactly (a handles
// guard would break exhaustiveness: cg_stmts has no
// wildcard arm, round-209 lesson). ASize reallocates
// by copy at exact fit (shared module arrays take the
// sarr path); AIns inserts NIL at the index and ADel
// deletes the cell there, both at fixed length with
// the discarded tag-4 payload freed first, and both
// rewrite the emitted block for a shared local.
// FREE NAMES: types CgFrame, CgLocal, Sig, Stmt,
// Target, Ty; fns cg_expr, cg_sarr_root, fresh_lbl,
// is_sarr; sibling modules expr_ty, module_static,
// shared_local; thread-local CUR_FN. All resolve via
// super::.
// No return/break/continue in code; 6 closures capture
// only arm parameters/locals and the thread-local.
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    cg_expr, cg_sarr_root, expr_ty, fresh_lbl, is_sarr, module_static,
    shared_local, CgFrame, CgLocal, Sig, Stmt, Target, Ty, CUR_FN,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_asize_ains_adel(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::ASize(_, id, e) if env.iter().any(|v| v.name == *id && v.ty == Ty::Dyn) => {
            // ains P2 stage 2 (contract v1, option C: realloc-by-copy
            // exact fit; live == capacity keeps hbc_free/dfree and the
            // registry validators verbatim). n < 0 empties (oracle
            // m3); 8 + n*16 through the same checked arithmetic as
            // hbc_asize (overflow -> OOM noreturn; the old slot stays
            // owner until the new block exists). Discarded shrink
            // cells lose their tag-4 payloads BEFORE the old block is
            // freed; grown cells read NIL {1, 0} (oracle e1). Guard
            // tag 8 BEFORE the count word. .L labels only.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            let k = fresh_lbl();
            if is_sarr(id) {
                // S4 shared module array: the size expression first,
                // then the root's tag-16 guard, then the resize
                // (shrink releases dropped payloads, grow NIL-fills,
                // the object identity never moves - oracle p23).
                cg_expr(e, env, sigs, strs, out, target);
                cg_sarr_root(id, v.off, "%rdi", out);
                out.push_str("    call hbc_sarr_asize\n");
            } else {
            cg_expr(e, env, sigs, strs, out, target);
            let asm = r#"    xor %ecx, %ecx
    test %rax, %rax
    cmovs %rcx, %rax
    sub $48, %rsp
    mov %rax, 16(%rsp)
    mov -@P@(%rbp), %r11
    @HBC_TAG_KIND@cmpq $8, -@T@(%rbp)@HBC_TAG_END@
    jne hbc_type_error
    mov %r11, (%rsp)
    xor %r10, %r10
    test %r11, %r11
    jz .Lasn@K@
    mov -8(%r11), %r10
.Lasn@K@:
    mov %r10, 8(%rsp)
    mov 16(%rsp), %rdi
    imul $16, %rdi
    jo hbc_oom
    add $8, %rdi
    jc hbc_oom
    call hbc_alloc
    mov 16(%rsp), %rcx
    mov %rcx, (%rax)
    add $8, %rax
    mov %rax, 24(%rsp)
    mov (%rsp), %rsi
    mov %rax, %rdi
    mov 8(%rsp), %rcx
    cmp 16(%rsp), %rcx
    jle .Lascp@K@
    mov 16(%rsp), %rcx
.Lascp@K@:
    shl $4, %rcx
    rep movsb
    mov 8(%rsp), %rcx
.Lasg@K@:
    cmp 16(%rsp), %rcx
    jge .Lasd@K@
    mov 24(%rsp), %rdi
    mov %rcx, %r10
    shl $4, %r10
    movq $1, (%rdi,%r10)
    movq $0, 8(%rdi,%r10)
    inc %rcx
    jmp .Lasg@K@
.Lasd@K@:
    mov 8(%rsp), %rcx
.Lass@K@:
    cmp 16(%rsp), %rcx
    jle .Lasf@K@
    dec %rcx
    mov (%rsp), %r11
    mov %rcx, %r10
    shl $4, %r10
    mov %rcx, 32(%rsp)
    mov (%r11,%r10), %rax
    mov 8(%r11,%r10), %rdx
    call hbc_float_release
    mov 32(%rsp), %rcx
    mov (%rsp), %r11
    mov %rcx, %r10
    shl $4, %r10
    @HBC_TAG_KIND@cmpq $4, (%r11,%r10)@HBC_TAG_END@
    jne .Lass@K@
    mov 8(%r11,%r10), %rdi
    test %rdi, %rdi
    jz .Lass@K@
    mov %rcx, 32(%rsp)
    call hbc_freestr
    mov 32(%rsp), %rcx
    jmp .Lass@K@
.Lasf@K@:
    mov (%rsp), %rdi
    test %rdi, %rdi
    jz .Lasx@K@
    mov $16, %esi
    call hbc_free
.Lasx@K@:
    mov 24(%rsp), %rax
    mov %rax, -@P@(%rbp)
    add $48, %rsp
"#.replace("@P@", &(v.off - 8).to_string()).replace("@T@", &v.off.to_string()).replace("@K@", &k.to_string());
            out.push_str(&asm);
            }
        }
        Stmt::AIns(_, id, ie) => {
            // ains P2 stage 2: insert NIL at i (len fixed; the LAST
            // cell is discarded, its tag-4 payload freed first).
            // i = 0 clamps to 1; i < 0 and i > len are no-ops
            // (oracles g5/g6/m2). Backward shift. Guard tag 8 BEFORE
            // the count word. .L labels only.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            let k = fresh_lbl();
            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie, env, sigs, strs, out, target);
            }
            let asm = r#"    mov %rax, %rcx
    mov -@P@(%rbp), %r11
    @HBC_TAG_KIND@cmpq $8, -@T@(%rbp)@HBC_TAG_END@
    jne hbc_type_error
    test %r11, %r11
    jz .Laid@K@
    test %rcx, %rcx
    js .Laid@K@
    jne .Laiz@K@
    mov $1, %rcx
.Laiz@K@:
    cmp -8(%r11), %rcx
    jg .Laid@K@
    mov -8(%r11), %r10
    dec %r10
    shl $4, %r10
    add %r11, %r10
    sub $32,%rsp
    mov %rcx,(%rsp)
    mov %r11,8(%rsp)
    mov %r10,16(%rsp)
    mov (%r10),%rax
    mov 8(%r10),%rdx
    call hbc_float_release
    mov (%rsp),%rcx
    mov 8(%rsp),%r11
    mov 16(%rsp),%r10
    add $32,%rsp
    @HBC_TAG_KIND@cmpq $4, (%r10)@HBC_TAG_END@
    jne .Laisf@K@
    mov 8(%r10), %rdi
    test %rdi, %rdi
    jz .Laisf@K@
    sub $32, %rsp
    mov %rcx, (%rsp)
    mov %r11, 8(%rsp)
    call hbc_freestr
    mov (%rsp), %rcx
    mov 8(%rsp), %r11
    add $32, %rsp
.Laisf@K@:
    mov -8(%r11), %r10
    sub %rcx, %r10
    jle .Lain@K@
    mov -8(%r11), %rax
    dec %rax
    shl $4, %rax
    lea (%r11,%rax), %rdi
    lea -16(%rdi), %rsi
.Laish@K@:
    mov (%rsi), %rdx
    mov %rdx, (%rdi)
    mov 8(%rsi), %rdx
    mov %rdx, 8(%rdi)
    sub $16, %rsi
    sub $16, %rdi
    dec %r10
    jnz .Laish@K@
.Lain@K@:
    mov %rcx, %rax
    dec %rax
    shl $4, %rax
    movq $1, (%r11,%rax)
    movq $0, 8(%r11,%rax)
.Laid@K@:
"#.replace("@P@", &(v.off - 8).to_string()).replace("@T@", &v.off.to_string()).replace("@K@", &k.to_string());
            if shared_local::active()&&shared_local::current(id)&&v.ty==Ty::Dyn {
                let old=format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n",v.off-8,v.off);
                let slot=if module_static::is_module_binding(id){let owner=CUR_FN.with(|c|c.borrow().clone());format!("{}(%rip)",module_static::storage(&owner,id))}else{format!("-{}(%rbp)",v.off)};
                let mut root=format!("    cmpq $16, {slot}\n    jne .Lmutrootdone{k}\n");cg_sarr_root(id,v.off,"%r11",&mut root);
                root.push_str("    push %r12\n    sub $8, %rsp\n    mov (%r11), %r12\n    mov 24(%r11), %r11\n");
                let shared=asm.replace(&old,&root).replace("-8(%r11)","%r12");out.push_str(&shared);out.push_str(&format!("    add $8, %rsp\n    pop %r12\n.Lmutrootdone{k}:\n"));
            }else{out.push_str(&asm);}
        }
        Stmt::ADel(_, id, ie) => {
            // ains P2 stage 2: delete the cell at i (len fixed; the
            // deleted cell's tag-4 payload is freed first, the tail
            // shifts up, the last cell reads NIL). i = 0 clamps to 1;
            // i < 0 and i > len are no-ops (oracles g5/g6/m2). Guard
            // tag 8 BEFORE the count word. .L labels only.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            let k = fresh_lbl();
            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie, env, sigs, strs, out, target);
            }
            let asm = r#"    mov %rax, %rcx
    mov -@P@(%rbp), %r11
    @HBC_TAG_KIND@cmpq $8, -@T@(%rbp)@HBC_TAG_END@
    jne hbc_type_error
    test %r11, %r11
    jz .Ladd@K@
    test %rcx, %rcx
    js .Ladd@K@
    jne .Ladz@K@
    mov $1, %rcx
.Ladz@K@:
    cmp -8(%r11), %rcx
    jg .Ladd@K@
    mov %rcx, %r10
    dec %r10
    shl $4, %r10
    add %r11, %r10
    sub $32,%rsp
    mov %rcx,(%rsp)
    mov %r11,8(%rsp)
    mov %r10,16(%rsp)
    mov (%r10),%rax
    mov 8(%r10),%rdx
    call hbc_float_release
    mov (%rsp),%rcx
    mov 8(%rsp),%r11
    mov 16(%rsp),%r10
    add $32,%rsp
    @HBC_TAG_KIND@cmpq $4, (%r10)@HBC_TAG_END@
    jne .Ladsf@K@
    mov 8(%r10), %rdi
    test %rdi, %rdi
    jz .Ladsf@K@
    sub $32, %rsp
    mov %rcx, (%rsp)
    mov %r11, 8(%rsp)
    call hbc_freestr
    mov (%rsp), %rcx
    mov 8(%rsp), %r11
    add $32, %rsp
.Ladsf@K@:
    mov -8(%r11), %r10
    sub %rcx, %r10
    jle .Ladn@K@
    mov %rcx, %rax
    dec %rax
    shl $4, %rax
    lea (%r11,%rax), %rdi
    lea 16(%rdi), %rsi
.Ladsh@K@:
    mov (%rsi), %rdx
    mov %rdx, (%rdi)
    mov 8(%rsi), %rdx
    mov %rdx, 8(%rdi)
    add $16, %rsi
    add $16, %rdi
    dec %r10
    jnz .Ladsh@K@
.Ladn@K@:
    mov -8(%r11), %rax
    dec %rax
    shl $4, %rax
    movq $1, (%r11,%rax)
    movq $0, 8(%r11,%rax)
.Ladd@K@:
"#.replace("@P@", &(v.off - 8).to_string()).replace("@T@", &v.off.to_string()).replace("@K@", &k.to_string());
            if shared_local::active()&&shared_local::current(id)&&v.ty==Ty::Dyn {
                let old=format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n",v.off-8,v.off);
                let slot=if module_static::is_module_binding(id){let owner=CUR_FN.with(|c|c.borrow().clone());format!("{}(%rip)",module_static::storage(&owner,id))}else{format!("-{}(%rbp)",v.off)};
                let mut root=format!("    cmpq $16, {slot}\n    jne .Lmutrootdone{k}\n");cg_sarr_root(id,v.off,"%r11",&mut root);
                root.push_str("    push %r12\n    sub $8, %rsp\n    mov (%r11), %r12\n    mov 24(%r11), %r11\n");
                let shared=asm.replace(&old,&root).replace("-8(%r11)","%r12");out.push_str(&shared);out.push_str(&format!("    add $8, %rsp\n    pop %r12\n.Lmutrootdone{k}:\n"));
            }else{out.push_str(&asm);}
        }
        _ => unreachable!("cg_stmt_asize_ains_adel: only guarded ASize/AIns/ADel reach here"),
    }
}
