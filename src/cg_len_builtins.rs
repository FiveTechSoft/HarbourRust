// len builtin arm of `cg_expr_inner`, extracted from hbc.rs in
// round 65 (2026-12-08). Forty-first split of src/hbc.rs, same method
// as rounds 14-64: the code moved verbatim, comments included. This is
// the single arm right after the round-64 mod/chr/round run, lines
// 17565-17736 of the old hbc.rs: len -- 1 match arm, 1 builtin name,
// 172 lines. It is a giant on its own: a `return;` for each fast path
// (shared-local literal, shared-local Dyn cell, string, fresh empty
// array) and a nested `match &args[0]` for the rest -- `__enumbase`
// send, variable (all array/hash/ref types plus the Dyn runtime tag
// dispatch), hash index, and one/two/three-level array indexing, each
// with its own bounds and null-child handling.
//
// Separability audit (before touching anything): the arm is a single
// contiguous arm, so one dispatch arm placed where `len` stood preserves
// match order exactly. No builtin name of the run appears in any other
// top-level arm guard of `cg_expr_inner` (checked by program over the
// 149 top-level arms; "len" hits exactly one guard, this one). The ten
// earlier dispatcher `handles` disjunctions do not include "len". Free
// identifiers: `cg_data_value`, `cg_dyn_stack_release`, `cg_expr`,
// `cg_sarr_root`, `cg_value`, `dyn_expr_owned`, `expr_ty`, `fresh_lbl`,
// `is_builtin`, `is_sarr` (all via `super::`), the sibling modules
// `cell_len`, `method_arrays`, `module_static`, `optional_empty`,
// `shared_local`, `vas` (via `super::`, same pattern as `timestamp` in
// round 61), the `CUR_FN`, `DECIMAL_LOCAL_PROFILE`, `ENUM_ARRBASE_USED`,
// `ENUM_VALUE_EMIT`, `MACRO_CONTEXT` thread-locals (via `super::`, same
// pattern as `BLOCK_CAPTURES` in round 61), and the AST/codegen types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// Documented nuance: the six `return;` sites in the span (shared-local
// literal, shared-local Dyn cell, string, fresh empty array, shared
// Dyn indexed cell, DArrRef2 indexed cell) now return from this
// dispatcher instead of from `cg_expr_inner`; equivalent because the
// match is the last statement of `cg_expr_inner` (its closing `}` is
// immediately followed by the function's `}`, lines 20148-20149),
// same argument as the `val` arm in round 61 and the five returns in
// round 62.
//
// Mechanical changes, all forced by the move: the arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` of one if/else chain with a single branch;
// the body stays byte-identical (12-space indent kept). No guard was
// parenthesised, so no `unused_parens` tweak was needed (unlike round
// 55), and every chain line is on its own line with its own trailing
// newline (round-60 lesson).

use super::{cg_data_value, cg_dyn_stack_release, cg_expr, cg_sarr_root, cg_value, dyn_expr_owned, expr_ty, fresh_lbl, is_builtin, is_sarr, cell_len, method_arrays, module_static, optional_empty, shared_local, vas, CUR_FN, DECIMAL_LOCAL_PROFILE, ENUM_ARRBASE_USED, ENUM_VALUE_EMIT, MACRO_CONTEXT, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` names the len builtin handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "len")
}

/// Codegen for the len builtin in `handles`: the moved arm, verbatim.
pub(crate) fn cg_len_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "len") {
            if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&shared_local::literal(&args[0]){
                let len=if let Expr::ArrLit(es)=&args[0]{es.len()}else{0};out.push_str(&format!("    mov ${len}, %rax\n"));return;
            }
            // DBF field reads return an owned Dyn scalar. Consume the
            // temporary once, checking its tag before reading the string header.
            if matches!(&args[0], Expr::Call(id, _) if matches!(id.as_str(), "fieldget" | "dbffieldref")) && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                let k=fresh_lbl();
                out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Ldbflenstr{k}\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne .Ldbflenbad{k}\n.Ldbflenstr{k}:\n    test %rdx, %rdx\n    jz .Ldbflenbad{k}\n    mov -8(%rdx), %rax\n    mov %rax, 16(%rsp)\n"));
                cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
                out.push_str(&format!("    mov 16(%rsp), %rax\n    add $32, %rsp\n    jmp .Ldbflenend{k}\n.Ldbflenbad{k}:\n"));
                cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
                out.push_str(&format!("    add $32, %rsp\n    jmp hbc_len_error\n.Ldbflenend{k}:\n"));
                return;
            }
            if (shared_local::active()&&matches!(&args[0],Expr::Index2(id,..)|Expr::Index3(id,..)|Expr::Index4(id,..)if is_sarr(id)))||(method_arrays::active()||(shared_local::active()&&matches!(&args[0],Expr::Call(id,aa)if is_builtin(id,"asort")||(is_builtin(id,"atail")&&matches!(aa.as_slice(),[Expr::Var(v)]if shared_local::current(v)))))) && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn && !matches!(&args[0],Expr::Var(_)|Expr::Index(..)|Expr::Index2(..)|Expr::Index3(..)){
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                let k=fresh_lbl();out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $16, %rax\n    jne .Lb2lenstr{k}\n    mov (%rdx), %rax\n    jmp .Lb2lendone{k}\n.Lb2lenstr{k}:\n    cmp $2, %rax\n    je .Lb2lenok{k}\n    cmp $4, %rax\n    jne .Lb2lenbad{k}\n.Lb2lenok{k}:\n    mov -8(%rdx), %rax\n.Lb2lendone{k}:\n    mov %rax, 16(%rsp)\n"));
                if dyn_expr_owned::dyn_expr_owned(&args[0]){cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
                out.push_str(&format!("    mov 16(%rsp), %rax\n    add $32, %rsp\n    jmp .Lb2lenend{k}\n.Lb2lenbad{k}:\n"));
                if dyn_expr_owned::dyn_expr_owned(&args[0]){cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
                out.push_str(&format!("    add $32, %rsp\n    jmp hbc_type_error\n.Lb2lenend{k}:\n"));return;
            }

            // len(s) for a string (hk217): the value pair's len half.
            if matches!(expr_ty::expr_ty(&args[0], env, sigs), Ty::Str | Ty::StrOwn) {
                cg_value::cg_value(&args[0], env, sigs, strs, out, target);
                if expr_ty::expr_ty(&args[0], env, sigs) == Ty::StrOwn && !matches!(&args[0], Expr::Var(_)) {
                    out.push_str("    sub $16, %rsp\n    mov %rdx, (%rsp)\n    mov %rax, %rdi\n    call hbc_freestr\n    mov (%rsp), %rax\n    add $16, %rsp\n");
                } else {
                    out.push_str("    mov %rdx, %rax\n");
                }
                return;
            }
            if matches!(&args[0],Expr::Call(id,_) if (matches!(id.as_str(),"dbstruct"|"directory")&&super::dbf_result(id)==Some(Ty::DArr2))||(id=="rddlist"&&super::dbf_result(id)==Some(Ty::DArrS))) {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                let helper=if expr_ty::expr_ty(&args[0],env,sigs)==Ty::DArr2{"hbc_free2"}else{"hbc_sfree"};
                out.push_str(&format!("    sub $16, %rsp\n    mov %rdx, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call {}\n    mov (%rsp), %rax\n    add $16, %rsp\n",helper));
                return;
            }
            // DBRLockList is a fresh integer-only array. Release its owned
            // storage immediately when consumed by Len; no payload owns memory.
            if matches!(&args[0],Expr::Call(id,_) if id=="dbrlocklist") {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    sub $16, %rsp\n    mov %rdx, (%rsp)\n    mov %rax, %rdi\n    mov $16, %esi\n    call hbc_free\n    mov (%rsp), %rax\n    add $16, %rsp\n");
                return;
            }
            // A fresh unpinned empty-array result still owns its header-only
            // allocation. Read the count and release it here, before a later
            // argument/item can throw. Variables keep their existing borrow.
            if expr_ty::expr_ty(&args[0], env, sigs) == Ty::DArrU && !matches!(&args[0], Expr::Var(_)) {
                cg_value::cg_value(&args[0], env, sigs, strs, out, target);
                // U has no cells. Match its allocator family: VAS when
                // admitted, ordinary header-only storage otherwise.
                vas::emit_flat(out, "    sub $16, %rsp\n    mov %rdx, (%rsp)\n    mov %rax, %rdi\n    mov $16, %esi\n    call hbc_free\n    mov (%rsp), %rax\n    add $16, %rsp\n");
                return;
            }
            // len(a) for a dynamic array: the length word of the slot.
            match &args[0] {
                Expr::Send(o,m,aa) if m.eq_ignore_ascii_case("__enumbase") && aa.is_empty() && matches!(o.as_ref(),Expr::Var(v) if ENUM_VALUE_EMIT.with(|v2|v2.borrow().iter().any(|(n,_,_,_)|n==v))) => {
                    // S13: element count through the borrowed base pair
                    // (tags 18/19 keep the count at payload-8, hk_ebase).
                    cg_expr(&args[0],env,sigs,strs,out,target);
                    let k9 = fresh_lbl();
                    out.push_str(&format!("    mov %rax, %r10\n    @HBC_TAG_KIND@cmp $18, %r10@HBC_TAG_END@\n    je .Leb18d{}\n    @HBC_TAG_KIND@cmp $19, %r10@HBC_TAG_END@\n    je .Leblend{}\n    jmp hbc_len_error\n.Leb18d{}:\n    mov 8(%rdx), %rax\n    jmp .Lebdone{}\n.Leblend{}:\n    test %rdx, %rdx\n    jz hbc_len_error\n    mov -8(%rdx), %rax\n.Lebdone{}:\n",k9,k9,k9,k9,k9,k9));
                }
                Expr::Var(v) => {
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    match var.ty {
                        Ty::DArrDyn | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash | Ty::DArrObj(_) => out.push_str(&format!("    mov -{}(%rbp), %rax\n", var.off - 8)),
                        Ty::AView => {
                            out.push_str(&format!("    mov -{}(%rbp), %rax\n", var.off));
                            if cell_len::current(v) {out.push_str("    cmpq $7, (%rax)\n    je hbc_len_error\n");}
                            if optional_empty::mutable_current(){let k=fresh_lbl();out.push_str(&format!("    cmpq $8, (%rax)\n    jne .Lmutlen{k}\n    mov 8(%rax), %rax\n    mov 8(%rax), %rax\n    jmp .Lmutlendone{k}\n.Lmutlen{k}:\n    mov 16(%rax), %rax\n.Lmutlendone{k}:\n"));}else{out.push_str("    mov 16(%rax), %rax\n");}
                        },
                        Ty::DArrRef | Ty::DArrRef2 => out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov 8(%rax), %rax\n", var.off)),
                        Ty::RefDyn if module_static::current_string_slot(v) => {
                            // Persistent scalar slot: tag 8 is an owned
                            // scalar array (count at payload-8); tags 2/4
                            // are strings (length at payload-8), reachable
                            // since the statics pair increment admitted
                            // string stores. Anything else is a LEN error.
                            let kl = fresh_lbl();
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@\n    je .Llena{}\n    @HBC_TAG_KIND@cmpq $2, (%r11)@HBC_TAG_END@\n    je .Llens{}\n    @HBC_TAG_KIND@cmpq $4, (%r11)@HBC_TAG_END@\n    jne hbc_len_error\n.Llens{}:\n    mov 8(%r11), %rax\n    test %rax, %rax\n    jz hbc_len_error\n    mov -8(%rax), %rax\n    jmp .Llendn{}\n.Llena{}:\n    mov 8(%r11), %rax\n    mov -8(%rax), %rax\n.Llendn{}:\n", var.off, kl, kl, kl, kl, kl, kl));
        },
                        Ty::RefDyn => out.push_str(&format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@\n    jne hbc_len_error\n    mov 8(%r11), %rax\n    mov -8(%rax), %rax\n",var.off)),
                        Ty::Arr(k) => out.push_str(&format!("    mov ${}, %rax\n", k)),
                        Ty::Dyn => {
                            // ains P2 stage 1: runtime dispatch. Strings
                            // (tags 2/4) keep the length at payload-8; a
                            // tag-8 array keeps the count at payload-8
                            // (same 8-byte header convention). A null
                            // payload or any other tag: registered error.
                            let k9 = fresh_lbl();
                            let ab = if ENUM_ARRBASE_USED.with(|v|v.get()) { format!("    @HBC_TAG_KIND@cmp $18, %r10@HBC_TAG_END@\n    je .Llen18{}\n    @HBC_TAG_KIND@cmp $19, %r10@HBC_TAG_END@\n    je .Llend{}\n", k9, k9) } else { String::new() };
                            if is_sarr(v) && module_static::is_module_binding(v) {
                                // Module static: the canonical casilla is
                                // the shared .data label (probe p17).
                                let owner = CUR_FN.with(|c| c.borrow().clone());
                                let label = module_static::storage(&owner, v);
                                out.push_str(&format!("    mov {}(%rip), %r10\n    mov {}+8(%rip), %rdx\n", label, label));
                            } else {
                                out.push_str(&format!("    mov -{}(%rbp), %r10\n    mov -{}(%rbp), %rdx\n", var.off, var.off - 8));
                            }
                            out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %r10@HBC_TAG_END@\n    je .Llend{}\n    @HBC_TAG_KIND@cmp $4, %r10@HBC_TAG_END@\n    je .Llend{}\n    @HBC_TAG_KIND@cmp $8, %r10@HBC_TAG_END@\n    je .Llend{}\n{ab}    @HBC_TAG_KIND@cmp $16, %r10@HBC_TAG_END@\n    je .Llen16{}\n    jmp hbc_len_error\n.Llend{}:\n    test %rdx, %rdx\n    jz hbc_len_error\n    mov -8(%rdx), %rax\n    jmp .Llendone{}\n.Llen16{}:\n    mov (%rdx), %rax\n{ab2}.Llendone{}:\n", k9, k9, k9, k9, k9, k9, k9, k9, ab2 = if ENUM_ARRBASE_USED.with(|v|v.get()) { format!("    jmp .Llendone{}\n.Llen18{}:\n    mov 8(%rdx), %rax\n", k9, k9) } else { String::new() }));
                        }
                        _ => unreachable!("checked"),
                    }
                }
                Expr::Index(v, _) if env.iter().rev().any(|x| x.name == *v && x.ty == Ty::Hash) => {
                    // len(h["k"]): the hash read borrows the stored cell;
                    // dispatch on its tag like len of a Dyn variable -
                    // string cells (2/4) keep the length at payload-8,
                    // anything else is the registered clean "Argument
                    // error: LEN" (Harbour's dialog hangs headless).
                    cg_data_value(&args[0], env, sigs, strs, out, target);
                    let k9 = fresh_lbl();
                    out.push_str(&format!("    mov %rax, %r10\n    @HBC_TAG_KIND@cmp $2, %r10@HBC_TAG_END@\n    je .Lhklen{}\n    @HBC_TAG_KIND@cmp $4, %r10@HBC_TAG_END@\n    je .Lhklen{}\n    jmp hbc_len_error\n.Lhklen{}:\n    test %rdx, %rdx\n    jz hbc_len_error\n    mov -8(%rdx), %rax\n", k9, k9, k9));
                }
                Expr::Index(v, ie) => {
                    // len(a[i]): borrow the child slot (probe m6). A
                    // null child (fresh ASize growth) is Harbour's NIL
                    // casilla: len() of it is Harbour's BASE/1111
                    // (hangs headless, oracle n2) - here a clean
                    // "Argument error: LEN", exit 1 (registered failure
                    // mode). An EMPTY child ({}) owns a header block and
                    // still reads 0 (oracle e4).
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    if var.ty == Ty::Dyn && is_sarr(v) {
                        // S4: read the cell, then dispatch on its tag:
                        // 16 -> object length (O+0); 2/4 -> string length
                        // (payload-8); any other tag is Harbour's LEN
                        // argument error (probes p18/p19, registered
                        // failure mode).
                        if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                            cg_expr(ie, env, sigs, strs, out, target);
                            out.push_str("    call hbc_dyn_to_i64\n");
                        } else {
                            cg_expr(ie, env, sigs, strs, out, target);
                        }
                        let k9 = fresh_lbl();
                        // A: the cell read must see a callee rebind - load
                        // the canonical casilla, never a stale frame copy.
                        cg_sarr_root(v, var.off, "%r11", out);
                        out.push_str(&format!("    cmp $1, %rax\n    jl 87f\n    cmp (%r11), %rax\n    jg 87f\n    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    @HBC_TAG_KIND@cmpq $16, (%rax)@HBC_TAG_END@\n    je .Llenc16{}\n    @HBC_TAG_KIND@cmpq $2, (%rax)@HBC_TAG_END@\n    je .Llencs{}\n    @HBC_TAG_KIND@cmpq $4, (%rax)@HBC_TAG_END@\n    je .Llencs{}\n    jmp hbc_len_error\n.Llenc16{}:\n    mov 8(%rax), %r11\n    mov (%r11), %rax\n    jmp .Llencd{}\n.Llencs{}:\n    mov 8(%rax), %r11\n    mov -8(%r11), %rax\n.Llencd{}:\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n", k9, k9, k9, k9, k9, k9, k9));
                        return;
                    }
                    if var.ty == Ty::DArrRef2 {
                        // len(p[i]) through the borrowed middle of a
                        // three-level array (hk93): bounds and base load
                        // through the owner's cell address; the cell holds
                        // a child {ptr, len} and a null child is the same
                        // registered "Argument error: LEN" failure mode.
                        cg_expr(ie, env, sigs, strs, out, target);
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rax\n    jl 87f\n    cmp 8(%r11), %rax\n    jg 87f\n", var.off));
                        out.push_str("    mov (%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    test %r10, %r10\n    jz hbc_len_error\n    mov 8(%rax), %rax\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                        return;
                    }
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str(&format!("    cmp $1, %rax\n    jl 87f\n    cmp -{}(%rbp), %rax\n    jg 87f\n", var.off - 8));
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                    out.push_str("    dec %rax\n    shl $4, %rax\n    mov 0(%r11,%rax), %r10\n    test %r10, %r10\n    jz hbc_len_error\n    mov 8(%r11,%rax), %rax\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                }
                Expr::Index2(v, ie, ie2) => {
                    // len(a[i][j]): borrow two levels (oracle pr4). A null
                    // child at either level is the NIL casilla: Harbour's
                    // BASE/1111 dialog hangs headless, so this is the same
                    // registered clean "Argument error: LEN" failure mode.
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    cg_expr(ie2, env, sigs, strs, out, target);
                    out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n");
                    out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", var.off - 8));
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                    out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    mov (%r10), %r11\n    test %r11, %r11\n    jz hbc_len_error\n");
                    out.push_str("    cmp $1, %rax\n    jl 87f\n    cmp 8(%r10), %rax\n    jg 87f\n");
                    out.push_str("    dec %rax\n    shl $4, %rax\n    mov 0(%r11,%rax), %r10\n    test %r10, %r10\n    jz hbc_len_error\n    mov 8(%r11,%rax), %rax\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                }
                Expr::Index3(v, ie, ie2, ie3) => {
                    // len(a[i][j][k]) on a four-level array: borrow three
                    // levels (hk103). A null child at any level is the NIL
                    // casilla: Harbour's BASE/1111 dialog hangs headless,
                    // so this is the same registered clean "Argument
                    // error: LEN" failure mode.
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    cg_expr(ie2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, 8(%rsp)\n");
                    cg_expr(ie3, env, sigs, strs, out, target);
                    out.push_str(&format!("    mov (%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", var.off - 8));
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                    out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    mov (%r10), %r11\n    test %r11, %r11\n    jz hbc_len_error\n");
                    out.push_str("    mov 8(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%r10), %rcx\n    jg 87f\n");
                    out.push_str("    mov (%r10), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    mov (%r10), %r11\n    test %r11, %r11\n    jz hbc_len_error\n");
                    out.push_str("    cmp $1, %rax\n    jl 87f\n    cmp 8(%r10), %rax\n    jg 87f\n");
                    out.push_str("    dec %rax\n    shl $4, %rax\n    mov 0(%r11,%rax), %r10\n    test %r10, %r10\n    jz hbc_len_error\n    mov 8(%r11,%rax), %rax\n    add $16, %rsp\n    jmp 88f\n87:\n    add $16, %rsp\n    call hbc_bound_error\n88:\n");
                }
                _ => unreachable!("len() of a non-variable in this increment"),
            }
    }
}
