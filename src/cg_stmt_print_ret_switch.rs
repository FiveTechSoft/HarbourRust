// cg_stmt_print_ret_switch, extracted from hbc.rs in
// round 232 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-231: the code moved verbatim,
// modulo a four-space dedent of the 261 arm lines (the
// match sits one level shallower here) and the single
// continue-to-return rewrite below. The span has no
// blank lines and no multiline-string continuations.
// The inverse check in move232.py re-indents, maps the
// return back to continue and compares 0 lines
// different, before writing hbc.rs.
// Thirteenth arm extraction from cg_stmts, the
// statement dispatcher (1282 lines after round 231,
// the smallest giant left; type_expr 3302, parse_stmts
// 2494, real_main 1420; check_stmts 935 has no clean
// run left). The contiguous Print, Ret(Some),
// Ret(None), Switch run (261 lines, 4 arms, no guards)
// moved together, preferred over the whole fn (1282)
// and over SendStmt..Local (356 lines, 7 continues and
// a non-standard stmts/si lookahead parameter pair).
// A single or-pattern replacement arm where Print
// stood; match order and exhaustiveness are preserved
// exactly (a handles guard would break exhaustiveness:
// cg_stmts has no wildcard arm, round-209 lesson).
// CONTINUE EQUIVALENCE, demonstrated: the only code
// continue in the span is the empty-SWITCH no-op
// (selector not evaluated, oracle sw-empty/sw-empty-fx).
// In cg_stmts the match is the last statement of the
// for-loop body (nothing follows it in the iteration;
// the overflow entry is closed at the top of the next
// iteration via the open flag, which the arm does not
// touch), so continue there is exactly "arm finished",
// which is return from this dispatcher. No other
// return/break in code except the return None inside
// the byref-mask closure (internal to the closure).
// Print delegates to cg_print_items (round 230); Ret
// evaluates before arena rewind, materializes static
// arrays, hands float/Dyn/StrOwn/Obj returns over with
// the caller-owns rules and nulls moved dynamic-array
// slots; Ret(None) returns the NIL pair; Switch
// evaluates the selector once into a borrowed or owned
// temp, cascades compares (cross-family non-match,
// Dyn numeric/string casillas), frees the temp exactly
// once per entry path and recurses into case/otherwise
// bodies with a Switch flow frame.
// FREE NAMES: types CaseLit, CgFrame, CgLocal, CmpOp,
// Expr, Sig, Stmt, Target, Ty; fns cg_f64_load,
// cg_i64_tagged, cg_stmts, fresh_lbl, size_of,
// switch_cross_family; sibling modules
// arena_return_rewind, cg_cond_jump,
// cg_dyn_clone_if_str, cg_print_items, cg_value,
// dyn_expr_owned, expr_ty, method_results, obj_fresh,
// vas; thread-locals CLASSES, DBF_USED. All resolve
// via super::; the thread-locals stay defined in
// hbc.rs (shared, not moved). cg_stmts is mutually
// recursive with this fn, which is fine across modules.
// Closures capture only arm parameters and locals
// (byref-mask lookup, emit_free over hoff/free_class).
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_return_rewind, cg_cond_jump, cg_dyn_clone_if_str,
    cg_f64_load, cg_i64_tagged, cg_print_items, cg_stmts,
    cg_value, dyn_expr_owned, expr_ty, fresh_lbl,
    method_results, obj_fresh, size_of, switch_cross_family,
    vas, CaseLit, CgFrame, CgLocal, CmpOp, Expr, Sig, Stmt,
    Target, Ty, CLASSES, DBF_USED,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_print_ret_switch(s: &Stmt, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::Print(_, es, inline) => {
            cg_print_items::cg_print_items(es, *inline, false, false, env, sigs, strs, out, target);
        }
        Stmt::Ret(_, Some(e)) => {
            // Specialized byref labels share the base signature ABI.
            // Exact-name first protects legitimate names containing __br.
            let return_sig=sigs.iter().find(|sg|sg.name==fname).or_else(|| {
                let (base,mask)=fname.rsplit_once("__br")?;
                if mask.is_empty() || !mask.bytes().all(|b|b==b'0'||b==b'1') {return None;}
                sigs.iter().find(|sg|sg.name==base)
            });
            // Evaluate the return value before rewinding loop arenas:
            // its expression may still read a routed loop-local string.
            let pending_marks = flow.iter().filter(|f| matches!(f, CgFrame::Loop(_, _, Some(_)))).count();
            if let Ty::Arr(k) = expr_ty::expr_ty(e, env, sigs) {
                // Static array return: materialize the boundary COPY
                // as a dynamic array (same shape as the argument
                // copy, 33l); the caller owns and frees it (33m).
                if let Expr::Var(src) = e {
                    let sv = env.iter().rev().find(|x| x.name == *src).expect("checked").clone();
                    out.push_str("    sub $16, %rsp\n");
                    vas::emit_flat(out, &format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + k * 16));
                    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", k));
                    for p in 0..k {
                        out.push_str(&format!("    mov -{}(%rbp), %r10\n", sv.off - 8 * p));
                        out.push_str(&format!("    mov (%rsp), %r11\n    movq $0, {}(%r11)\n    mov %r10, {}(%r11)\n", p * 16, p * 16 + 8));
                    }
                    out.push_str(&format!("    mov (%rsp), %rax\n    mov ${}, %edx\n    add $16, %rsp\n", k));
                    arena_return_rewind::arena_return_rewind(pending_marks, false, out);
                    out.push_str(&format!("    jmp .Lret_{}\n", fname));
                }
            } else if expr_ty::expr_ty(e, env, sigs) == Ty::F64 {
            // Float return (63zd): the declared convention hands the
            // caller xmm0 = value bits and rdi = packed metadata -
            // exactly the cg_f64_load pair, so nested calls and
            // float temporaries need no shuffling. The shared
            // epilogue preserves the pair across the slot frees.
            cg_f64_load(e, env, sigs, strs, out, target);
            let dynret=return_sig.map_or(false,|sg|sg.ret==Some(Ty::Dyn));
            if dynret {out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n");}
            arena_return_rewind::arena_return_rewind(pending_marks, !dynret, out);
            out.push_str(&format!("    jmp .Lret_{}\n", fname));
            } else {
            cg_value::cg_value(e, env, sigs, strs, out, target);
            if matches!(expr_ty::expr_ty(e, env, sigs), Ty::Obj(_)) && !obj_fresh::obj_fresh(e, env, sigs) {
                // Borrowed locals/Self need a caller reference before the
                // epilogue releases slots. Call/send results already own
                // that reference and transfer it without an extra retain.
                out.push_str("    mov %rax, %r10\n    mov %rax, %rdi\n    call hrobj_retain\n    mov %r10, %rax\n");
            }
            // Mixed int/NIL returns unify to Dyn (probe n2): an i64
            // return expression is tagged into the {0, payload} pair.
            if expr_ty::expr_ty(e, env, sigs) == Ty::I64
                && return_sig.map_or(false,|sg|sg.ret==Some(Ty::Dyn)) {
                cg_i64_tagged(out);
            }
            // A rodata string returned under an owned-string signature
            // (Str/StrOwn unification): the caller owns the result, so
            // the return point hands over a fresh copy.
            if expr_ty::expr_ty(e, env, sigs) == Ty::Str
                && return_sig.map_or(false,|sg|sg.ret==Some(Ty::StrOwn)) {
                out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
            }
            // Returning a by-reference string parameter copies the
            // pointee for the caller (hk237); the owner's slot keeps
            // its buffer, so nothing is nulled or freed here.
            if let Expr::Var(src) = e {
                if env.iter().rev().any(|x| x.name == *src && x.ty == Ty::RefStrOwn) {
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                }
            }
            // Mixed typed string/logical -> Dyn uses the existing
            // caller-owned tagged ABI. StrOwn transfer and byref copy
            // above keep their old ownership rules; rodata needs a copy.
            if return_sig.map_or(false,|sg|sg.ret==Some(Ty::Dyn)) {
                match expr_ty::expr_ty(e,env,sigs) {
                    Ty::Str => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n"),
                    Ty::StrOwn => out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n"),
                    Ty::Bool => out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n"),
                    Ty::Date => out.push_str("    mov %rax, %rdx\n    mov $11, %eax\n"),
                    Ty::Obj(_) => out.push_str("    mov %rax, %rdx\n    mov $13, %eax\n"),
                    _ => {}
                }
            }
            // A Dyn return hands the caller its own clone of any
            // string payload (tag 4 owned temp): the callee's slot
            // keeps its copy and the shared epilogue frees it.
            if expr_ty::expr_ty(e, env, sigs) == Ty::Dyn {
                if !dyn_expr_owned::dyn_expr_owned(e) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
                // A Dyn-held OBJECT likewise crosses with its own
                // reference for the caller (class-free programs keep
                // byte-identical asm).
                if CLASSES.with(|c| !c.borrow().is_empty()) && !method_results::active() {
                    out.push_str("    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    jne 80f\n    mov %rax, %r10\n    mov %rdx, %r11\n    mov %rdx, %rdi\n    call hrobj_retain\n    mov %r10, %rax\n    mov %r11, %rdx\n80:\n");
                }
                // ains P2 stage 1 closure (independent-review
                // blocker): a Dyn-held ARRAY (tag 8) may not escape
                // through a return - the caller would alias the owner
                // and the callee epilogue would free it under him.
                // Registered clean error (alias-differential
                // pattern); Dyn array params/returns stay out of
                // scope. Scalar Dyn returns pass the guard unchanged.
                let ksh = fresh_lbl();
                out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je .Lsarrsh{}\n    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je hbc_type_error\n.Lsarrsh{}:\n", ksh, ksh));
            }
            // Returning a dynamic array MOVES it to the caller: the
            // source slot is nulled BEFORE the shared epilogue runs, so
            // the epilogue never frees the returned allocation (parent
            // rule: move the return to the output before cleanup).
            if let Expr::Var(src) = e {
                if let Some(sv) = env.iter().rev().find(|x| x.name == *src && matches!(x.ty, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::StrOwn | Ty::Hash | Ty::DArrDyn)) {
                    out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", sv.off, sv.off - 8));
                }
            }
            arena_return_rewind::arena_return_rewind(pending_marks, false, out);
            out.push_str(&format!("    jmp .Lret_{}\n", fname));
            }
        }
        Stmt::Ret(_, None) => {
            let pending_marks = flow.iter().filter(|f| matches!(f, CgFrame::Loop(_, _, Some(_)))).count();
            // `return` / `return nil` return NIL (probes n1c/n2): the
            // Dyn tag/payload pair travels like any 16-byte value.
            out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");
            arena_return_rewind::arena_return_rewind(pending_marks, false, out);
            out.push_str(&format!("    jmp .Lret_{}\n", fname));
        }
        Stmt::Switch(_, sel, arms, otherwise) => {
            // Oracle sw-empty/sw-empty-fx: an entirely empty SWITCH is
            // a legal no-op - the selector is not even evaluated.
            if arms.is_empty() && otherwise.is_none() {
                return;
            }
            let id = *label;
            *label += 1;
            let end = format!(".Lendsw_{}_{}", fname, id);
            let onolab = format!(".Lswoth_{}_{}", fname, id);
            let mark = env.len();
            let st = expr_ty::expr_ty(sel, env, sigs);
            // Selector evaluated ONCE (oracle sw-once). A variable
            // selector is borrowed in place - no temp, no free; the
            // cascade completes before any body runs, so a body
            // mutating the variable cannot invalidate the compares.
            let (hname, hoff, owned) = if let Expr::Var(vn) = sel {
                let off = env.iter().rev().find(|v| v.name == *vn).expect("analysis checked the local exists").off;
                (vn.clone(), off, false)
            } else {
                let hname = format!("$sw{}", id);
                cg_value::cg_value(sel, env, sigs, strs, out, target);
                match st {
                    Ty::I64 => {
                        *frame += size_of(Ty::I64);
                        let off = *frame;
                        out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off,off-8));
                        env.push(CgLocal { name: hname.clone(), ty: Ty::I64, off });
                        (hname, off, false)
                    }
                    Ty::Str | Ty::StrOwn | Ty::Dyn => {
                        // Dyn temp ownership (sw-t10): a Dyn value
                        // produced by a call arrives OWNED (the
                        // return boundary clones it for the caller);
                        // every other Dyn expression (array cell
                        // read, assignment expression, ...) BORROWS
                        // the cell/slot payload, so clone-if-str at
                        // the temp boundary like any owned hand-off
                        // (cg_dyn_clone_if_str discipline). After
                        // this the temp owns any string payload and
                        // the dispatch stubs free it exactly once.
                        if st == Ty::Dyn && !dyn_expr_owned::dyn_expr_owned(sel) {
                            cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                        }
                        *frame += 16;
                        let off = *frame;
                        out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        env.push(CgLocal { name: hname.clone(), ty: st, off });
                        (hname, off, st != Ty::Str)
                    }
                    _ => unreachable!("analysis rejected other selector types"),
                }
            };
            let free_class = if !owned { 0u8 } else { match st { Ty::StrOwn => 1, Ty::Dyn => 2, _ => 0 } };
            // Dyn selector holding NIL fails the whole SWITCH at
            // entry, before any comparison (oracle sw-nil-oth:
            // BASE/3104 "Argument error: SWITCH"; clean named exit 1
            // here, registered failure mode).
            // Oracle sw-nil-empty: a NIL selector errors only when
            // the switch has any arm or an otherwise; an entirely
            // empty SWITCH is a legal no-op.
            if st == Ty::Dyn && (!arms.is_empty() || otherwise.is_some()) {
                if DBF_USED.with(|v|v.get()){out.push_str(&format!("    cmpb $11, -{}(%rbp)\n    je hbc_dbf_unsupported\n    cmpb $12, -{}(%rbp)\n    je hbc_dbf_unsupported\n",hoff,hoff));}
                out.push_str(&format!("    @HBC_TAG_KIND@cmpq $1, -{}(%rbp)@HBC_TAG_END@\n    je hbc_swxeq_nil_error\n", hoff));
            }
            let emit_free = |out: &mut String, tag: &str| {
                match free_class {
                    1 => out.push_str(&format!("    mov -{}(%rbp), %rdi\n    call hbc_freestr\n", hoff)),
                    2 => {out.push_str(&format!("    mov -{}(%rbp),%rax\n    mov -{}(%rbp),%rdx\n    call hbc_float_release\n",hoff,hoff-8));out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, -{}(%rbp)@HBC_TAG_END@\n    jne .Lswf{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Lswf{}\n    call hbc_freestr\n.Lswf{}:\n", hoff, tag, hoff - 8, tag, tag));},
                    _ => {}
                }
            };
            // Cascade: every compare runs against the LIVE temp; the
            // entry label is decided before any stub frees it.
            for (k, (_, lit, _)) in arms.iter().enumerate() {
                let stub = format!(".Lswd_{}_{}", id, k);
                let skip = format!(".Lswx_{}_{}", id, k);
                match (st, lit) {
                    (ty, label) if switch_cross_family(ty, label) => {}
                    (Ty::Dyn, CaseLit::Int(v)) => {
                        // Number casilla x Int literal: payload
                        // equality; every other tag is a non-match
                        // (cross-family is .F. in SWITCH, oracle
                        // sw-dyn-xsn - never an error here).
                        let numeric=fresh_lbl();
                        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $0, -{}(%rbp)@HBC_TAG_END@\n    je .Lswfmt{}\n    @HBC_TAG_KIND@cmpq $9, -{}(%rbp)@HBC_TAG_END@\n    jne {}\n.Lswfmt{}:\n", hoff,numeric,hoff,skip,numeric));
                        out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov ${}, %r11\n    cmp %r11, %rax\n    je {}\n", hoff - 8, v, stub));
                        out.push_str(&format!("{}:\n", skip));
                    }
                    (Ty::Dyn, CaseLit::Str(sv)) => {
                        // String casilla x Str literal: exact compare
                        // over the payload (length header at payload-8,
                        // like hbc_dynxeq_dd); other tags: non-match.
                        let ix = strs.len();
                        strs.push(sv.clone());
                        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $2, -{}(%rbp)@HBC_TAG_END@\n    je 91f\n    @HBC_TAG_KIND@cmpq $4, -{}(%rbp)@HBC_TAG_END@\n    jne {}\n91:\n", hoff, hoff, skip));
                        out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -8(%rax), %rdx\n    lea .Lstr{}(%rip), %rcx\n    mov ${}, %r8\n    call hbc_str_xeq\n    test %rax, %rax\n    jnz {}\n", hoff - 8, ix, sv.as_bytes().len(), stub));
                        out.push_str(&format!("{}:\n", skip));
                    }
                    _ => {
                        let lex = match lit { CaseLit::Int(v) => Expr::Int(v.clone()), CaseLit::Str(sv) => Expr::Str(sv.clone()) };
                        let cmp = Expr::Cmp(CmpOp::EqEq, Box::new(Expr::Var(hname.clone())), Box::new(lex));
                        cg_cond_jump::cg_cond_jump(&cmp, env, sigs, strs, out, target, &stub);
                    }
                }
            }
            out.push_str(&format!("    jmp .Lswnom_{}\n", id));
            // Dispatch stubs: exactly one free per entry path (matched
            // case, otherwise, no-match), placed before the body.
            for (k, _) in arms.iter().enumerate() {
                out.push_str(&format!(".Lswd_{}_{}:\n", id, k));
                emit_free(out, &format!("{}_{}", id, k));
                out.push_str(&format!("    jmp .Lcase_{}_{}\n", id, k));
            }
            out.push_str(&format!(".Lswnom_{}:\n", id));
            emit_free(out, &format!("{}_nom", id));
            if otherwise.is_some() {
                out.push_str(&format!("    jmp {}\n", onolab));
            } else {
                out.push_str(&format!("    jmp {}\n", end));
            }
            env.truncate(mark);
            let mut inner = flow.to_vec();
            inner.push(CgFrame::Switch(end.clone()));
            let default_at = otherwise.as_ref().map(|(line, _)| super::switch_default_index(arms, *line));
            let mut emit = |name: &str, body: &[Stmt]| {
                out.push_str(&format!("{}:\n", name));
                cg_stmts(body, env, frame, sigs, strs, out, target, fname, label, &inner, slots, dyn_names, byref_names);
            };
            for (k, (_, _, body)) in arms.iter().enumerate() {
                if default_at == Some(k) { emit(&onolab, &otherwise.as_ref().unwrap().1); }
                emit(&format!(".Lcase_{}_{}", id, k), body);
            }
            if default_at == Some(arms.len()) { emit(&onolab, &otherwise.as_ref().unwrap().1); }
            out.push_str(&format!("{}:\n", end));
            env.truncate(mark);
        }
        _ => unreachable!("cg_stmt_print_ret_switch: only Print/Ret/Switch reach here"),
    }
}
