// The `Expr::Send` arm of `cg_expr_inner`, extracted from hbc.rs in
// round 79 (2026-12-08). Split of src/hbc.rs, same method as rounds
// 14-78: the code moved verbatim, comments included. This is the single
// 312-line guardless arm, old hbc.rs lines 15583-15894: method sends
// `obj:msg(args)` -- the whole object-message codegen. It covers the
// `(@x):msg` runtime raise, the `__enumisfirst`/`__enumislast`/
// `__enumkey` iterator paths, enum value/index/key/object reads, the
// DATA casilla read (compile-time offset, borrowed Dyn pair, with the
// fresh-receiver release and the `fin` closure), the method dispatch
// (virtual/super/class lookup, `DISPATCH_SLOT`, method-results
// `send`/`emit` early exit for Dyn receivers), and the dbf-result
// lowering that rebuilds an `Expr::Call(fname, cargs)` and re-enters
// `cg_expr_inner` on it. The guarded `&dyn#` send arm stays in hbc.rs
// directly above the dispatch arm, so dynamic sends still match first.
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate79/audit79.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (123 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only other `Expr::Send` arm is the guarded `&dyn#` one above it, and
// no other dispatcher `handles` mentions sends. No `break`/`continue`
// in the span; brace balance 82/82; no nested fns; one closure let
// (`fin`, capturing `fresh_recv`, moves verbatim). The 20 `return`s are
// equivalent in the dispatcher: the match IS the last statement of
// `cg_expr_inner` (closes at old line 17310, function at 17311,
// nothing after), so returning from the dispatcher ends the arm and
// returns from `cg_expr_inner` at the same point (round-74 lesson);
// none of the returns sits inside a closure (the only closures are
// the `CLASSES.with` block, which closes before its arm's `return;`,
// and `fin`, which has no return). Free identifiers all resolve via
// `super::`: fns `cg_data_value`,
// `cg_dyn_clone_if_str`, `cg_dyn_free_old`, `cg_expr`, `cg_expr_inner`,
// `cg_f64_load`, `cg_obj_slot_read`, `cg_value`, `data_lookup`,
// `dyn_expr_owned`, `dyn_live_cg`, `expr_ty`, `fresh_lbl`,
// `method_lookup`, `nullable_objs`, `obj_fresh`, `refeval_root`,
// `virtual_lookup` (private fns of hbc.rs, visible to its child
// modules); modules `cg_darrdyn_literal` (whose `cg_darrdyn_literal`
// is `pub(crate)`) and `method_results` (whose `send`/`emit` are
// `pub(crate)`); thread-locals `CLASSES`, `DISPATCH_SLOT`,
// `ENUM_END_EMIT`, `ENUM_INDEX_EMIT`, `ENUM_KEY_EMIT`, `ENUM_OBJ_EMIT`,
// `ENUM_SYNTH_SEND`, `ENUM_VALUE_EMIT`, `FEDATAWB_USED`; types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`. Forced deviations from
// the usual dispatcher shape:
// (a) the arm was guardless, so `handles()` takes no arguments and
// returns literal `true` (round-75 generic-call shape, and the
// `cg_index_builtins::handles()` precedent). The dispatch arm sits
// exactly where the arm stood (after the `&dyn#` arm, before
// `Expr::ByRef`), so guard order is unchanged.
// (b) the dispatcher takes the bindings with EXACTLY the types the
// match binds (`recv: &Box<Expr>`, `name: &String`,
// `args: &Vec<Expr>`): the body uses `(**recv).clone()` twice, which
// only types through `&Box<Expr>` (round-76 lesson). With the exact
// bound types the body stays 100% verbatim (inverse check: 0 lines
// different).
// (c) the body uses bare `e` four times
// (`method_results::send(e)`, `dyn_live_cg(e, env)`,
// `method_results::emit(e, ...)`, `expr_ty(e, ...)`), so the
// dispatcher takes an extra `e: &Expr` parameter passed through from
// the arm (round-77 lesson); the body itself is untouched.
// (d) the moved arm was the ONLY guardless `Expr::Send` arm of the
// match, so guarding it would make the match non-exhaustive (E0004,
// round-75 lesson): a final `Expr::Send(_, _, _) => unreachable!(...)`
// arm follows the dispatcher (it can only fire if `handles`
// returned false, impossible: literal `true`).
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner).
//
use super::{cg_darrdyn_literal, cg_data_value, cg_dyn_clone_if_str, cg_dyn_free_old, cg_expr, cg_expr_inner, cg_f64_load, cg_obj_slot_read, cg_value, data_lookup, dyn_expr_owned, dyn_live_cg, expr_ty, fresh_lbl, method_lookup, method_results, nullable_objs, obj_fresh, refeval_root, virtual_lookup, CLASSES, DISPATCH_SLOT, ENUM_END_EMIT, ENUM_INDEX_EMIT, ENUM_KEY_EMIT, ENUM_OBJ_EMIT, ENUM_SYNTH_SEND, ENUM_VALUE_EMIT, FEDATAWB_USED, CgLocal, Expr, Sig, Target, Ty};

/// True for every send: the moved arm was guardless. Positional: the
/// dispatcher must stay exactly where the arm stood (after the `&dyn#`
/// arm, before `Expr::ByRef`), and the trailing unreachable arm below
/// it keeps the match exhaustive.
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for `obj:msg(args)`: the moved arm, verbatim.
pub(crate) fn cg_send_builtin(recv: &Box<Expr>, name: &String, args: &Vec<Expr>, e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if refeval_root(recv).is_some() {
        // checked: `(@x):msg` (and chains, which fail at the first
        // send) raise at runtime for every message (oracle re3/a7/
        // f5 vs control a13); hbc_type_error does not return.
        out.push_str("    call hbc_type_error\n");
        return;
    }
    if (name.eq_ignore_ascii_case("__enumisfirst")||name.eq_ignore_ascii_case("__enumislast")) && matches!(recv.as_ref(),Expr::Var(id) if ENUM_END_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn|Ty::Str) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked iterator")};
        let (index,fixed,bound)=ENUM_END_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map(|(_,i,f,b)|(*i,*f,*b))).expect("checked scalar iterator");
        out.push_str(&format!("    mov -{}(%rbp), %rax\n",index));
        if name.eq_ignore_ascii_case("__enumisfirst") {out.push_str("    cmp $1, %rax\n");}else if fixed {out.push_str(&format!("    cmp ${}, %rax\n",bound));}else{out.push_str(&format!("    cmp -{}(%rbp), %rax\n",bound));}
        out.push_str("    sete %al\n    movzbq %al, %rax\n    xor %edx, %edx\n");return;
    }
    if name.eq_ignore_ascii_case("__enumkey") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_KEY_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map_or(false,|(_,_,_,hash)|*hash))) && expr_ty::expr_ty(recv,env,sigs)==Ty::Dyn {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked iterator")};
        let (coll,index)=ENUM_KEY_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map(|(_,c,i,_)|(*c,*i))).expect("checked hash iterator");
        out.push_str(&format!("    mov -{}(%rbp), %rax\n    dec %rax\n    shl $5, %rax\n    add -{}(%rbp), %rax\n    mov (%rax), %rdi\n    mov 8(%rax), %rsi\n    call hbc_strcpy\n    mov -8(%rax), %rdx\n",index,coll));return;
    }
    if name.eq_ignore_ascii_case("__enumindex") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_INDEX_EMIT.with(|v|v.borrow().iter().any(|(n,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn|Ty::Str) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked iterator")};
        let off=ENUM_INDEX_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_)|n==id).map(|(_,o)|*o)).expect("checked active iterator");
        out.push_str(&format!("    mov -{}(%rbp), %rax\n    xor %edx, %edx\n",off));return;
    }
    if (name.eq_ignore_ascii_case("__enumvalue") || name == "@fe_assign") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_VALUE_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked iterator")};
        let (coll,index,ekind)=ENUM_VALUE_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map(|(_,c,i,h)|(*c,*i,*h))).expect("checked active iterator");
        let lv_off = env.iter().rev().find(|v| v.name == *id).map(|v| v.off).expect("checked iterator local");
        if args.is_empty() {
            // Read: the container element pair, as the loop head
            // loads it (hk_ev: the value survives loop-var reuse).
            if ekind == 1 {
                // Hash entry: [key 16][value 16] (own probe h_write).
                out.push_str(&format!("    mov -{}(%rbp), %rax\n    dec %rax\n    shl $5, %rax\n    add -{}(%rbp), %rax\n    mov 16(%rax), %rcx\n    mov 24(%rax), %rdx\n    mov %rcx, %rax\n",index,coll));return;
            }
            out.push_str(&format!("    mov -{}(%rbp), %rax\n    dec %rax\n    shl $4, %rax\n    add -{}(%rbp), %rax\n    mov (%rax), %rcx\n    mov 8(%rax), %rdx\n    mov %rcx, %rax\n",index,coll));return;
        }
        // Write-back (hk_evset): scalar pair into the container
        // element; the expression evaluates once. The OLD
        // element's tag-4 payload is freed once, before the
        // store - the same protocol as `a[i] := v` (ains P2).
        if ekind == 2 {
            // String write-back (s_lit/s_rw), the indexed
            // a[i] := v protocol (DArrS ArrSet): a borrowed or
            // rodata value - and any Var, whose slot keeps its
            // value - is hbc_strcpy-copied; an OWNED TEMPORARY
            // (upper(x), x + "z") MOVES in, tag 2 with the moved
            // buffer (cloning it would leak the temporary;
            // hb_memcheck probe: 100000 iterations, allocation
            // balance flat). The value exists BEFORE the old
            // cell payload is freed, so x := upper(x) can read
            // the very cell it overwrites, and the {tag 2,
            // owned} cell is the convention the overwrite frees
            // on the next store.
            cg_value::cg_value(&args[0], env, sigs, strs, out, target);
            if expr_ty::expr_ty(&args[0], env, sigs) == Ty::Str || matches!(&args[0], Expr::Var(_)) {
                out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
            }
            out.push_str("    mov %rax, %r11\n    mov $2, %r10\n");
        } else {
            cg_data_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %r10\n    mov %rdx, %r11\n");
        }
        if ekind == 1 {
            // Hash write-back: an entry can hold a TAG-4 OWNED
            // string (a hash literal with a Str value stores
            // hbc_strcpy's copy as tag 4). Free it once before
            // the store; tag 2 is a BORROWED view here (never
            // freed) and scalar tags own nothing.
            out.push_str("    sub $16, %rsp\n    mov %r10, (%rsp)\n    mov %r11, 8(%rsp)\n");
            out.push_str(&format!("    mov -{}(%rbp), %rax\n    dec %rax\n    shl $5, %rax\n    add -{}(%rbp), %rax\n",index,coll));
            let k = fresh_lbl();
            out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, 16(%rax)@HBC_TAG_END@\n    jne .Lhvwn{}\n    mov 24(%rax), %rdi\n    test %rdi, %rdi\n    jz .Lhvwn{}\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    call hbc_freestr\n    mov (%rsp), %rax\n    add $16, %rsp\n.Lhvwn{}:\n    mov (%rsp), %r10\n    mov 8(%rsp), %r11\n    add $16, %rsp\n    mov %r10, 16(%rax)\n    mov %r11, 24(%rax)\n",k,k,k));
            out.push_str(&format!("    mov %r10, -{}(%rbp)\n    mov %r11, -{}(%rbp)\n    mov %r10, %rax\n    mov %r11, %rdx\n", lv_off, lv_off - 8));return;
        }
        out.push_str(&format!("    mov -{}(%rbp), %rax\n    dec %rax\n    shl $4, %rax\n    add -{}(%rbp), %rax\n",index,coll));
        let k = fresh_lbl();
        out.push_str(&format!("    sub $16, %rsp\n    mov %r10, (%rsp)\n    mov %r11, 8(%rsp)\n    cmpq $2, (%rax)\n    je .Levwf{}\n    cmpq $4, (%rax)\n    jne .Levwn{}\n.Levwf{}:\n    mov 8(%rax), %rdi\n    test %rdi, %rdi\n    jz .Levwn{}\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    call hbc_freestr\n    mov (%rsp), %rax\n    add $16, %rsp\n.Levwn{}:\n    mov (%rsp), %r10\n    mov 8(%rsp), %r11\n    add $16, %rsp\n    mov %r10, (%rax)\n    mov %r11, 8(%rax)\n",k,k,k,k,k));
        out.push_str(&format!("    mov %r10, -{}(%rbp)\n    mov %r11, -{}(%rbp)\n    mov %r10, %rax\n    mov %r11, %rdx\n", lv_off, lv_off - 8));return;
    }

    // Object FOR EACH (S12a; own probe fe5): __enumindex reads
    // the hidden 0-based counter; __enumvalue() reads the loop
    // variable (the current value the protocol set).
    if name.eq_ignore_ascii_case("__enumindex") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked object iterator")};
        let off=ENUM_OBJ_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_,_,_,_)|n==id).map(|(_,o,_,_,_,_,_)|*o)).expect("checked object iterator");
        out.push_str(&format!("    mov -{}(%rbp), %rax
    xor %edx, %edx
",off));return;
    }
    // S12d (own probes e1-e4/e10/g1-g5): first/last observers.
    // DEFAULT enumerator (incl. custom start alone): positional,
    // isfirst = idx==1, islast = idx==nData, direction-
    // independent. Custom protocol: hidden 0-based counter,
    // isfirst = idx<=iif(descend,0,1), islast = idx>=1.
    if (name.eq_ignore_ascii_case("__enumisfirst")||name.eq_ignore_ascii_case("__enumislast")) && args.is_empty() && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked object iterator")};
        let (off,default_mode,ndatas,desc)=ENUM_OBJ_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_,_,_,_)|n==id).map(|(_,io,_,dm,_,nd,ds)|(*io,*dm,*nd,*ds))).expect("checked object iterator");
        out.push_str(&format!("    mov -{}(%rbp), %rax
",off));
        if name.eq_ignore_ascii_case("__enumisfirst") {
            if default_mode { out.push_str("    cmp $1, %rax
    sete %al
"); } else { out.push_str(&format!("    cmp ${}, %rax
    setle %al
", if desc { 0 } else { 1 })); }
        } else if default_mode { out.push_str(&format!("    cmp ${}, %rax
    sete %al
", ndatas)); } else { out.push_str("    cmp $1, %rax
    setge %al
"); }
        out.push_str("    movzbq %al, %rax
    xor %edx, %edx
");return;
    }
    // S12d: __enumbase yields the enumerated object as a borrowed
    // tag-16 Dyn pair (registry-owned payload, never freed;
    // prints blank like the oracle, probe g5).
    if name.eq_ignore_ascii_case("__enumbase") && args.is_empty() && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked object iterator")};
        let cn=ENUM_OBJ_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_,_,_,_)|n==id).map(|(_,_,_,_,c,_,_)|c.clone())).expect("checked object iterator");
        let coll_off=env.iter().rev().find(|v| v.name == cn).map(|v| v.off).expect("checked object iterator collection");
        out.push_str(&format!("    mov $16, %eax
    mov -{}(%rbp), %rdx
",coll_off));return;
    }
    // S13 (own probes b2/b6/b7/b8/b9/b10 + hk_ebase vs the pinned
    // oracle): __enumbase on an ARRAY enumerator yields the
    // collection as a borrowed Dyn pair - tag 18 for a
    // scalar/Dyn-cell array (ekind 0), tag 19 for a string array
    // (ekind 2) - over the SAME data pointer the loop indexes
    // (count at payload-8, 16-byte cells). The reference is a
    // writable alias of the container, never owned: the release
    // paths allowlist tags 4/8/13 (+floats) and the boundary
    // clones touch only tags 2/4 (+floats), so both tags pass
    // through every ownership boundary untouched, like tag 16.
    if name.eq_ignore_ascii_case("__enumbase") && args.is_empty() && matches!(recv.as_ref(),Expr::Var(id) if ENUM_VALUE_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked array iterator")};
        let (coll,ekind)=ENUM_VALUE_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map(|(_,c,_,k)|(*c,*k))).expect("checked array iterator");
        if ekind == 1 { out.push_str("    call hbc_type_error
"); return; } // checked: the hash base is a named rejection
        // ekind 0: an aadd-grown DArr keeps CAPACITY at
        // payload-8 and the count in the slot's second word
        // (hbc_aadd), so the borrowed pair points at the loop's
        // {ptr,count} stash: consumers read (%rdx) for the base
        // and 8(%rdx) for the count (hk_ebase printed capacity
        // before this). ekind 2 (DArrS) keeps the count at
        // payload-8, so the pair points at the data directly.
        if ekind == 2 {
            out.push_str(&format!("    mov $19, %eax
    mov -{}(%rbp), %rdx
", coll));
        } else {
            out.push_str(&format!("    mov $18, %eax
    lea -{}(%rbp), %rdx
", coll));
        }return;
    }
    if name.eq_ignore_ascii_case("__enumvalue") && args.is_empty() && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked object iterator")};
        let lv_off = env.iter().rev().find(|v| v.name == *id).map(|v| v.off).expect("checked object iterator local");
        out.push_str(&format!("    mov -{}(%rbp), %rax
    mov -{}(%rbp), %rdx
", lv_off, lv_off - 8));return;
    }
    // S12b (own probe p5b vs the pinned oracle): on an object
    // enumerator, `x:__enumvalue(v)` (and the parser-lowered
    // `x := v`) is a plain assignment to the loop variable; the
    // collection is untouched. Store shapes mirror the by-ref
    // protocol store (FE_FRAME_REFDYN), target a slot.
    // S12c (own probe d17b): on the DEFAULT enumerator (no custom
    // __enumSkip) the same write-back ALSO lands in the object's
    // DATA[counter] member; the cell and the loop variable each
    // own their payload (the cell gets a clone, like the
    // iteration load).
    if (name.eq_ignore_ascii_case("__enumvalue") || name == "@fe_assign") && args.len() == 1 && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && matches!(expr_ty::expr_ty(recv,env,sigs),Ty::Dyn) {
        let id=if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked object iterator")};
        let (idx_off, default_mode, wcoll) = ENUM_OBJ_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_,_,_,_)|n==id).map(|(_,io,_,dm,cn,_,_)|(*io,*dm,cn.clone()))).expect("checked object iterator");
        let off = env.iter().rev().find(|v| v.name == *id).map(|v| v.off).expect("checked object iterator local");
        let e2 = &args[0];
        if matches!(e2, Expr::ArrLit(es) if !es.is_empty() && es.iter().all(|x| matches!(x, Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_)))) {
            cg_darrdyn_literal::cg_darrdyn_literal(match e2 { Expr::ArrLit(es) => es, _ => unreachable!() }, strs, out);
            out.push_str("    mov %rax, %rdx\n    mov $8, %eax\n");
        } else {
            match expr_ty::expr_ty(e2, env, sigs) {
                Ty::Dyn => {
                    cg_expr(e2, env, sigs, strs, out, target);
                    if !dyn_expr_owned::dyn_expr_owned(e2) {
                        cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                        let ksh = fresh_lbl();
                        out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je .Lfwbarr{}\n    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je hbc_type_error\n.Lfwbarr{}:\n", ksh, ksh));
                    }
                }
                Ty::Str => {
                    cg_value::cg_value(e2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n");
                }
                Ty::StrOwn if matches!(e2, Expr::Var(_)) => {
                    cg_value::cg_value(e2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n");
                }
                Ty::StrOwn => {
                    cg_value::cg_value(e2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
                }
                Ty::I64 => {
                    cg_expr(e2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, %rdx\n    xor %eax, %eax\n");
                }
                Ty::Bool => {
                    cg_expr(e2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                }
                Ty::F64 => {
                    cg_f64_load(e2, env, sigs, strs, out, target);
                    out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n");
                }
                _ => unreachable!("checker: object write-back value shape"),
            }
        }
        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        if default_mode {
            // DATA[counter] gets its OWN clone of the value
            // (same clone shapes as the iteration load), then
            // the old cell payload is released and the clone
            // stored; the loop variable keeps the original
            // pair below.
            // Amendment 2 (C2): DATA cells hold scalars only in
            // this increment - a container Dyn (tag 8/13/16) must
            // never reach the cell, however it was produced (the
            // owned-Dyn path skips the per-shape tag screen).
            FEDATAWB_USED.with(|v| v.set(true));
            out.push_str("    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je hbc_fedatawb_error\n    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    je hbc_fedatawb_error\n    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je hbc_fedatawb_error\n");
            let wcoll_off = env.iter().rev().find(|v| v.name == wcoll).map(|v| v.off).expect("checked object iterator collection");
            out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n");
            cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
            let kw = fresh_lbl();
            out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je .Lfwbdarr{}\n    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    jne .Lfwbdarr{}\n    mov %rdx, %rdi\n    call hbc_darrclone\n    mov %rax, %rdx\n    mov $8, %eax\n.Lfwbdarr{}:\n", kw, kw, kw));
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov -{}(%rbp), %rax\n    dec %rax\n    shl $4, %rax\n    lea 16(%r11,%rax), %r11\n", wcoll_off, idx_off));
            let kf = fresh_lbl();
            out.push_str(&format!("    sub $16, %rsp\n    mov %r11, (%rsp)\n    mov (%r11), %rax\n    mov 8(%r11), %rdx\n    call hbc_float_release\n    mov (%rsp), %r11\n    @HBC_TAG_KIND@cmpq $4, (%r11)@HBC_TAG_END@\n    jne .Lfwbcfa{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    je .Lfwbcfz{}\n    call hbc_freestr\n    jmp .Lfwbcfz{}\n.Lfwbcfa{}:\n    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@\n    jne .Lfwbcfz{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    je .Lfwbcfz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Lfwbcfz{}:\n    mov (%rsp), %r11\n    mov 16(%rsp), %rax\n    mov %rax, (%r11)\n    mov 24(%rsp), %rax\n    mov %rax, 8(%r11)\n    add $32, %rsp\n", kf, kf, kf, kf, kf, kf, kf));
        }
        cg_dyn_free_old::cg_dyn_free_old(out, off);
        out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
        return;
    }
    if method_results::send(e) && dyn_live_cg::dyn_live_cg(e, env){method_results::emit(e,env,sigs,strs,out,target);return;}
    let ci = match expr_ty::expr_ty(recv, env, sigs) { Ty::Obj(ci) => ci, _ => unreachable!("checked") };
    let lname = name.to_lowercase();
    if let Some((slot, fname)) = method_lookup(ci, &lname) {
        // Virtual dispatch: emit the ordinary leading-Self call
        // (marshal, NIL padding, arity exactly as checked) but
        // resolve the target through the receiver's mtable.
        let mut cargs = Vec::with_capacity(args.len() + 1);
        cargs.push((**recv).clone());
        cargs.extend(args.iter().cloned());
        // A send carrying a `@` argument (the object FOR EACH
        // protocol's synthetic sends; S12a) calls the `__br`
        // variant DIRECTLY: the mtable entry is the base body.
        DISPATCH_SLOT.with(|c| c.set(if lname.starts_with("@super/") || lname.starts_with("@cls/") || (ENUM_SYNTH_SEND.with(|c| c.replace(false)) && args.iter().any(|a| matches!(a, Expr::ByRef(_)))) { -1 } else { slot as i64 }));
        cg_expr_inner(&Expr::Call(fname, cargs), env, sigs, strs, out, target);
        DISPATCH_SLOT.with(|c| c.set(-1));
        return;
    }
    if let Some((Some(g), _)) = virtual_lookup(ci, &lname) {
        // SETGET: route the read to the getter message (oracle sg_*).
        let (slot, fname) = method_lookup(ci, &g).expect("validated at class build");
        let cargs = vec![(**recv).clone()];
        DISPATCH_SLOT.with(|c| c.set(slot as i64));
        cg_expr_inner(&Expr::Call(fname, cargs), env, sigs, strs, out, target);
        DISPATCH_SLOT.with(|c| c.set(-1));
        return;
    }
    if lname == "classname" && data_lookup(ci, &lname).is_none() {
        // Read the runtime descriptor, not the receiver's inferred
        // class: an inherited method still names the child instance.
        cg_value::cg_value(recv, env, sigs, strs, out, target);
        if nullable_objs() { out.push_str("    test %rax, %rax\n    je hbc_objnil_error\n"); }
        let fresh_receiver = obj_fresh::obj_fresh(recv, env, sigs);
        if fresh_receiver { out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n"); }
        out.push_str("    mov (%rax), %rax\n");
        let done = fresh_lbl();
        CLASSES.with(|c| {
            for (i, cl) in c.borrow().iter().enumerate() {
                let next = fresh_lbl();
                out.push_str(&format!("    lea hrobj_desc_{}(%rip), %rcx\n    cmp %rcx, %rax\n    jne .Lclsnext{}\n    lea .Lclsupper{}(%rip), %rdi\n    mov ${}, %rsi\n    jmp .Lclsfound{}\n.Lclsnext{}:\n", i,next,i,cl.name.to_ascii_uppercase().len(),done,next));
            }
        });
        out.push_str(&format!("    call hbc_type_error\n.Lclsfound{}:\n    call hbc_strcpy\n", done));
        if fresh_receiver {
            out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hrobj_release\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
        }
        return;
    }
    if !args.is_empty() { unreachable!("checked") }
    // DATA casilla read: compile-time offset, borrowed Dyn pair.
    let off = data_lookup(ci, &lname).expect("checked");
    cg_value::cg_value(recv, env, sigs, strs, out, target);
    if nullable_objs(){out.push_str("    test %rax, %rax\n    je hbc_objnil_error\n");}
    // A FRESH receiver (an object DATA read or a call result) is an owned
    // reference: the value is read out of it and the receiver is then
    // released, so `b:peer:n` does not leak one reference per evaluation.
    let fresh_recv = obj_fresh::obj_fresh(recv, env, sigs);
    if fresh_recv { out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n"); }
    let fin = |out: &mut String| { if fresh_recv { out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hrobj_release\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n"); } };
    if matches!(expr_ty::expr_ty(e, env, sigs), Ty::Obj(_)) { cg_obj_slot_read(out, off); fin(out); return; }
    out.push_str(&format!("    mov {}(%rax), %rdx\n    mov {}(%rax), %rax\n    call hbc_float_clone\n\n    cmp $4, %rax\n    jne 83f\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n83:\n", 16 + off * 16 + 8, 16 + off * 16));
    fin(out);
}
