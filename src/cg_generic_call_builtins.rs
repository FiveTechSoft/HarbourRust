// Generic `Call` arm of `cg_expr_inner`, extracted from hbc.rs in
// round 75 (2026-12-08). Split of src/hbc.rs, same method as rounds
// 14-74: the code moved verbatim, comments included. This is the
// catch-all arm for ordinary calls, old hbc.rs lines 17621-18005:
// 385 lines, the last `Expr::Call` arm of the match (after it only
// `ArrLit` (unreachable), `IdxCompound`, `Index`/`Index2`/`Index3`/
// `Index4` and `Bin` remain), right after the round-74
// INTERNAL_CELL_INC arm.
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate75/audit75.py, analyze75.py): the run is a single
// contiguous arm, so one dispatch arm placed exactly where it stood
// preserves match order exactly. `handles` returns true: the arm is
// the catch-all, reached only after every other `Call` arm failed to
// match, so the predicate is unconditionally true *in this position*
// -- it is positional, not a property of the id; the dispatcher must
// stay exactly where the arm stood. Two forced deviations from the
// usual dispatcher shape, both found by the first build (the move
// itself was reverted and re-run with them):
// (a) the moved arm was the match's ONLY guardless `Call` arm, so
// guarding it made the match non-exhaustive (E0004: guards do not
// count towards exhaustivity). A trailing guardless arm
// `Expr::Call(_, _) => unreachable!(...)` right after the dispatcher
// restores exhaustivity; it can only fire if `handles` ever returned
// false, which it cannot (literal `true`).
// (b) the dispatcher takes `id: &String`, not `&str`: in the match
// `id` binds as `&String`, and the body clones it into owned
// `String`s (the `DEFAULT_DYN` key and the `call_lbl` else branch),
// so `&str` would have forced two `to_string()` edits inside the
// moved body. With `&String` the body stays 100% verbatim (inverse
// check: 0 lines different). No `return`/`break` in the span;
// the `continue`s are all inside the argument-evaluation `for` loop,
// which moves whole with the loop. No use of bare `e`: everything
// flows through the dispatcher parameters (`id`, `args`, `env`,
// `sigs`, `strs`, `out`, `target`). Free identifiers all resolve via
// `super::`: fns `aview_scratch`, `cg_aview_cell`, `cg_aview_whole`,
// `cg_dyn_clone_if_str`, `cg_dyn_stack_release`, `cg_expr`,
// `cg_ext_call`, `cg_f64_load`, `cg_i64_f64_format`, `cg_i64_tagged`,
// `cg_value`, `class_find`, `dyn_expr_owned`, `expr_ty`, `fresh_lbl`,
// `nullable_objs`, `obj_fresh`, `param_mutated`,
// `valtype_scalar_copy`; thread-locals `CLASSES`, `DEFAULT_DYN`,
// `DISPATCH_SLOT`, `PCOUNT_FUNCTIONS`, `TRACE_LINE`; modules
// `cell_len`, `method_arrays`, `method_results`, `module_static`,
// `optional_empty`, `timestamp`, `vas`; types `CgLocal`, `Expr`,
// `Sig`, `Target`, `Ty`. One exception: `process::exit` needs its own
// `use std::process;` -- hbc.rs imports it privately (line 115), so
// it is not reachable via `super::`. Belt and braces: the match IS
// the last statement of `cg_expr_inner` (closes at old line 18604,
// function at 18605), so even an early return would be equivalent in
// the dispatcher. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified
// ignoring braces inside comments and string literals (round-68
// lesson, stateful scanner).
//
// Why whole-arm, not split by callee type: the three sub-paths
// inside (EXTERNAL bridge via `cg_ext_call`, class instantiation via
// `class_find`, ordinary call: argument-evaluation loop + emission)
// share locals (`dslot`, `psig`/`pborrowed`/`pcopied`,
// `moved_nulls`, `dd_checks`, `b2guards`, `total`) that cannot cross
// the fixed dispatcher signature, and the loop feeds the emission;
// `cg_ext_call` decides AND emits, so no pure id predicate
// re-expresses its branch without duplicating logic. The whole arm
// is the clean separable unit; the class branch alone (12 lines)
// was not worth a second coordinated edit.
//
use std::process;
use super::{aview_scratch, cell_len, cg_aview_cell, cg_aview_whole, cg_dyn_clone_if_str, cg_dyn_stack_release, cg_expr, cg_ext_call, cg_f64_load, cg_i64_f64_format, cg_i64_tagged, cg_value, class_find, dyn_expr_owned, expr_ty, fresh_lbl, gui_method_string_value, method_arrays, method_results, module_static, nullable_objs, obj_fresh, optional_empty, param_mutated, timestamp, valtype_scalar_copy, vas, CLASSES, DEFAULT_DYN, DISPATCH_SLOT, PCOUNT_FUNCTIONS, TRACE_LINE, CgLocal, Expr, Sig, Target, Ty};

/// True for every id: this is the catch-all `Call` arm, reached only
/// after every other `Call` arm failed to match. Positional: the
/// dispatcher must stay exactly where the arm stood.
pub(crate) fn handles(_id: &str) -> bool {
    true
}

/// Codegen for an ordinary call in `handles`: the moved arm, verbatim.
pub(crate) fn cg_generic_call_builtin(id: &String, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            // A Send hands its dispatch slot to this call only. Nested
            // argument calls must not inherit or erase the outer slot.
            let dslot = DISPATCH_SLOT.with(|c| c.replace(-1));
            // Extend-System C boundary first (docs/EXTEND-BRIDGE.md): an
            // EXTERNAL name has no signature entry and marshals through
            // the bridge instead of the internal calling convention.
            if cg_ext_call::cg_ext_call(id, args, env, sigs, strs, out, target) {
            } else {
            if let Some(ci) = class_find(id) {
                // Class instantiation: lazy child-first INIT template copy +
                // owned-string clones (oracles p10/p10b/p16/p16b). Fresh
                // reference, refc 1: stores MOVE it in (no retain).
                out.push_str(&format!("    lea hrobj_desc_{}(%rip), %rdi\n    call hrobj_new\n    xor %edx, %edx\n", ci));
            } else {
            let _ = sigs;
            // Arguments are evaluated and pushed LEFT TO RIGHT (Harbour
            // order; it matters if an argument expression fails, e.g. an
            // integer division by zero), each in a 16-byte slot (keeps rsp
            // 16-aligned on both targets); arg k then sits at
            // 16*(n-k)(%rbp) in the callee after its prologue.
            let psig = sigs.iter().find(|v| v.name == *id).map(|v| v.params.clone());
            let pborrowed = sigs.iter().find(|v| v.name == *id).map(|v| v.borrowed.clone());
            let pcopied = sigs.iter().find(|v| v.name == *id).map(|v| v.string_iter_copy.clone());
            // Moved-argument source slots to null: deferred until every
            // argument has been evaluated. Nulling right after the push
            // broke later arguments that read the same variable (for
            // example `f(a, len(a))` read the already-nulled slot and
            // computed 0), while the checker validates every argument
            // against the pre-move environment, so `len(a)` there is a
            // legal read of the still-live value.
            let mut moved_nulls: Vec<(usize, usize)> = Vec::new();
            // Dyn arguments into a defaulted-Dyn parameter that must be screened for a tag-13 object at runtime: (argument index, owned temporary?).
            let mut dd_checks: Vec<(usize, bool)> = Vec::new();
            let mut b2guards=0usize;
            for (ai, a) in args.iter().enumerate() {
                if (method_arrays::active()||timestamp::object_lifetimes()) && ai>0 {
                    match psig.as_ref().and_then(|p|p.get(ai-1)) {
                        Some(Ty::Dyn)=>{out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_aux_push\n");b2guards+=1;},
                        Some(Ty::Obj(_))=>{out.push_str("    mov $13, %edi\n    mov (%rsp), %rsi\n    call hbc_aux_push\n");b2guards+=1;},
                        Some(Ty::StrOwn)=>{out.push_str("    mov $4, %edi\n    mov (%rsp), %rsi\n    call hbc_aux_push\n");b2guards+=1;},_=>{}
                    }
                }

                if psig.as_ref().and_then(|p|p.get(ai)) == Some(&Ty::AView) {
                    if optional_empty::parameter(id,ai)&&matches!(a,Expr::Nil){optional_empty::emit_nil(out);continue;}
                    match a {
                        Expr::Var(v) => {
                            let root=env.iter().rev().find(|x|x.name==*v).expect("checked");
                            let slot=aview_scratch();
                            if optional_empty::mutable_parameter(id,ai){optional_empty::emit_mut_argument(root,out);}else{cg_aview_whole(root,slot,out);}
                        }
                        Expr::Index(v,ie) => {
                            let root=env.iter().rev().find(|x|x.name==*v).expect("checked");
                            cg_aview_cell(root,ie,env,sigs,strs,out,target);
                            if cell_len::parameter(id,ai) {cell_len::emit_cell(out);} else {
                            let ok=fresh_lbl();
                            out.push_str(&format!("    @HBC_TAG_KIND@cmp $6, %rax@HBC_TAG_END@\n    je .Lavarg{}\n    call hbc_param_error\n.Lavarg{}:\n    mov %rdx, %rax\n",ok,ok));
                            }
                        }
                        _=>unreachable!("view boundary checked"),
                    }
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    movq $0, 8(%rsp)\n");
                    continue;
                }
                // Borrowed argument: `a[i]` on an array of arrays. The
                // index evaluates FIRST (Harbour order), then the bounds
                // walk yields the child cell's ADDRESS; the callee borrows
                // it for the call (oracles hk73/hk78/hk86/hk87). A NIL
                // casilla is Harbour's BASE/1123-family condition (his
                // dialog hangs headless - no oracle): clean exit 1 with
                // "Argument error: PARAM" (registered failure mode).
                if let Expr::ByRef(vn) = a {
                    // `@x` (hk216): the callee variant receives the ADDRESS
                    // of the owner's slot. Pass-on (`f(@p)` where p is
                    // itself @-received, hk220): the slot already holds the
                    // owner's address - forward it, never its own address.
                    let v = env.iter().rev().find(|x| x.name == *vn).expect("checked");
                    if matches!(v.ty, Ty::RefI64 | Ty::RefStrOwn | Ty::RefDyn) {
                        out.push_str(&format!("    mov -{}(%rbp), %rax\n", v.off));
                    } else {
                        out.push_str(&format!("    lea -{}(%rbp), %rax\n", v.off));
                    }
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    movq $0, 8(%rsp)\n");
                    continue;
                }
                if pborrowed.as_ref().and_then(|b| b.get(ai)).copied() == Some(true) {
                    if let Expr::Index(rid, rie) = a {
                        let rv = env.iter().rev().find(|x| x.name == *rid).expect("checked").clone();
                        if expr_ty::expr_ty(rie, env, sigs) == Ty::Dyn {
                            cg_expr(rie, env, sigs, strs, out, target);
                            out.push_str("    call hbc_dyn_to_i64\n");
                        } else {
                            cg_expr(rie, env, sigs, strs, out, target);
                        }
                        out.push_str(&format!("    cmp $1, %rax\n    jl 81f\n    cmp -{}(%rbp), %rax\n    jg 81f\n", rv.off - 8));
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n", rv.off));
                        out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    test %r11, %r11\n    jz hbc_param_error\n    jmp 82f\n81:\n    call hbc_bound_error\n82:\n");
                        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    movq $0, 8(%rsp)\n");
                        continue;
                    }
                }
                let ta = expr_ty::expr_ty(a, env, sigs);
                let pty = psig.as_ref().and_then(|p| p.get(ai).copied());
                if pty == Some(Ty::Dyn) && ta == Ty::F64 {
                    cg_f64_load(a,env,sigs,strs,out,target);
                    out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    continue;
                }
                if pty == Some(Ty::F64) && ta == Ty::F64 {
                    // Float argument (63zd): the declared convention is
                    // the established F64 pair - value bits in xmm0,
                    // packed metadata in rdi (same as cg_f64_load and
                    // the F64 return convention) - stored into the
                    // argument's 16-byte stack slot like any other
                    // two-word argument. The dec is a COPY: the callee's
                    // own slot, its own arithmetic metadata.
                    cg_f64_load(a, env, sigs, strs, out, target);
                    out.push_str("    sub $16, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rdi, 8(%rsp)\n");
                    continue;
                }
                if pty == Some(Ty::F64) && ta == Ty::I64 {
                    // Integer argument to a float parameter (63zd;
                    // oracles hk302/hk303/hk307): the callee holds a
                    // DOUBLE item, so the boundary converts with
                    // cvtsi2sd like the VM's (double)n reads (hk300).
                    // dec 0. The item LENGTH follows Harbour's
                    // provenance rule: a literal argument keeps the
                    // literal-text width (ten or more
                    // written integer digits -> digits+1; hk307's
                    // 12345678901 prints width 12), a computed integer
                    // keeps the wide length (20 beyond 9999999999 /
                    // -999999999, else 10).
                    cg_expr(a, env, sigs, strs, out, target);
                    cg_i64_f64_format(out);
                    out.push_str("    sub $16, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rdi, 8(%rsp)\n");
                    continue;
                }
                if let (Ty::Arr(_), Expr::Var(src)) = (ta, a) {
                    if param_mutated(id, ai) {
                        let line = TRACE_LINE.with(|v| v.get());
                        let at = if line > 0 { format!("line {}: ", line) } else { String::new() };
                        eprintln!("error: {}array `{}` is passed to `{}`, which can change its elements; Harbour passes arrays by reference, and this increment passes a fixed-size local array as a copy, so the change would be lost (arrays passed by reference are not in this increment)", at, src, id);
                        process::exit(1);
                    }
                }
                if let Ty::Arr(k) = ta {
                    // Static array argument: materialize the boundary
                    // COPY as a dynamic array (header + tagged cells,
                    // same shape as cg_darr2_literal's inner block); the
                    // callee owns and frees it (33l).
                    if let Expr::Var(src) = a {
                        let sv = env.iter().rev().find(|x| x.name == *src).expect("checked").clone();
                        out.push_str("    sub $16, %rsp\n");
                        vas::emit_flat(out, &format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + k * 16));
                        out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", k));
                        for p in 0..k {
                            out.push_str(&format!("    mov -{}(%rbp), %r10\n", sv.off - 8 * p));
                            out.push_str(&format!("    mov (%rsp), %r11\n    movq $0, {}(%r11)\n    mov %r10, {}(%r11)\n", p * 16, p * 16 + 8));
                        }
                        out.push_str(&format!("    mov (%rsp), %rax\n    mov ${}, %edx\n    add $16, %rsp\n", k));
                        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                        continue;
                    }
                }
                cg_value::cg_value(a, env, sigs, strs, out, target);
                if ta == Ty::Dyn && matches!(pty, Some(Ty::Str | Ty::StrOwn)) {
                    // DYNARG-1: tags 2/4 are strings (payload = data pointer, length at -8); any other tag is the plain
                    // type error. A Str parameter borrows the caller's variable for the call; a StrOwn parameter gets an owned copy.
                    let k = fresh_lbl();
                    out.push_str(&format!("    cmp $4, %al\n    je .Ldas{k}\n    cmp $2, %al\n    jne hbc_type_error\n.Ldas{k}:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n"));
                    if pty == Some(Ty::StrOwn) { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n"); }
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    continue;
                }
                if ta == Ty::Dyn && pty == Some(Ty::I64) {
                    // Dyn argument to an i64 parameter: extract with the
                    // runtime tag check (NIL -> clean type error).
                    out.push_str("    call hbc_dyn_to_i64\n");
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    continue;
                }
                if ta == Ty::I64 && pty == Some(Ty::Dyn) {
                    // i64 argument to a Dyn parameter: tag it in.
                    cg_i64_tagged(out);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    continue;
                }
                if (method_results::active()||timestamp::scalar_empty()) && ta==Ty::Date && pty==Some(Ty::Dyn){out.push_str("    sub $16, %rsp\n    movq $11, (%rsp)\n    mov %rax, 8(%rsp)\n");continue;}
                if ta == Ty::Bool && pty == Some(Ty::Dyn) {
                    // Logical argument to a Dyn parameter: tag 3, payload
                    // 0/1 (hk264). Scalar: no ownership transfer, the
                    // epilogue's tag-4-only free leaves it alone.
                    out.push_str("    sub $16, %rsp\n    movq $3, (%rsp)\n    mov %rax, 8(%rsp)\n");
                    continue;
                }
                if (ta == Ty::Str || ta == Ty::StrOwn) && pty == Some(Ty::Dyn) {
                    // String argument to a Dyn parameter: the callee owns
                    // its Dyn slot (freed at its epilogue), so the boundary
                    // hands over a fresh owned copy tagged 4 - caller and
                    // callee never share an allocation (hk259; same
                    // contract as Dyn->Dyn, cg_dyn_clone_if_str).
                    let temp = ta == Ty::StrOwn && !matches!(a, Expr::Var(_));
                    if temp { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"); }
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                    if temp {
                        // The callee gets its own copy; discard the input
                        // temporary only after copying (existing Dyn model).
                        out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    add $16, %rsp\n");
                    }
                    out.push_str("    sub $16, %rsp\n    movq $4, (%rsp)\n    mov %rax, 8(%rsp)\n");
                    continue;
                }
                if matches!(ta, Ty::Obj(_)) && pty == Some(Ty::Dyn) {
                    // Object to a Dyn parameter: tag 13; the callee owns
                    // its slot, so the boundary retains for it (a fresh
                    // call result MOVES instead).
                    if !obj_fresh::obj_fresh(a, env, sigs) {
                        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n    mov (%rsp), %rax\n    add $16, %rsp\n");
                    }
                    if module_static::has_objects() {
                        // A fixed-class slot may currently hold NIL. Preserve
                        // that value at a Dyn boundary, not a fake tag13/null.
                        out.push_str("    test %rax, %rax\n    mov $1, %r11d\n    mov $13, %r10d\n    cmovne %r10, %r11\n    sub $16, %rsp\n    mov %r11, (%rsp)\n    mov %rax, 8(%rsp)\n");
                    } else {
                        out.push_str("    sub $16, %rsp\n    movq $13, (%rsp)\n    mov %rax, 8(%rsp)\n");
                    }
                    continue;
                }
                if matches!(ta, Ty::Obj(_)) && matches!(pty, Some(Ty::Obj(_))) {
                    // Object to an object parameter (Self included): the
                    // callee's slot owns a reference - retain for it (a
                    // fresh call result MOVES instead).
                    if !obj_fresh::obj_fresh(a, env, sigs) {
                        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n    mov (%rsp), %rax\n    add $16, %rsp\n");
                    }
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    movq $0, 8(%rsp)\n");
                    continue;
                }
                if ta == Ty::Dyn {
                    if pty == Some(Ty::Dyn) && CLASSES.with(|c| !c.borrow().is_empty()) && !method_results::position(id,ai) && DEFAULT_DYN.with(|m| m.borrow().contains(&(id.clone(), ai))) {
                        // Defaulted-Dyn parameter (no body evidence): an object held by a
                        // Dyn value is never transferred to it. The check runs after ALL
                        // arguments are materialized (the screen below), before the call.
                        dd_checks.push((ai, dyn_expr_owned::dyn_expr_owned(a)));
                    }
                    // The callee OWNS its Dyn parameter (freed at its epilogue like any owned param): a string payload is
                    // cloned at the boundary so caller and callee never
                    // share an allocation.
                    if !dyn_expr_owned::dyn_expr_owned(a) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
                    // DBF-active call temporaries transfer string ownership.
                    // ains P2 stage 1 closure (independent-review
                    // blocker): a Dyn-held ARRAY (tag 8) may not cross a
                    // normal parameter boundary - the callee epilogue
                    // would free the caller's owner. Registered clean
                    // error, caller keeps the value (the AView bridge is
                    // the only array crossing and guards separately).
                    let ksh = fresh_lbl();
                    out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je .Lsarrsh{}\n    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je hbc_type_error\n.Lsarrsh{}:\n", ksh, ksh));
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    continue;
                }
                // Named string -> owned method parameter: allocate an independent
                // string using the existing caller-copy path. Do NOT add the
                // source to moved_nulls. Owned temporaries still transfer as
                // before; read-only Str -> Str uses the immutable pair below.
                let method_copy = ta == Ty::StrOwn && pty == Some(Ty::StrOwn)
                    && gui_method_string_value(id, ai, pty, a);
                if method_copy || (matches!(ta,Ty::Str|Ty::StrOwn) && matches!(pty,Some(Ty::Str|Ty::StrOwn)) && valtype_scalar_copy(id,a,sigs)) || (module_static::string_value(a) && pty != Some(Ty::Dyn)) || (ta == Ty::Str && pty == Some(Ty::StrOwn)) || pcopied.as_ref().and_then(|p| p.get(ai)).copied() == Some(true) {
                    // Copy into the owned observer parameter; a named input
                    // keeps its owner. A computed input is freed AFTER copy.
                    let temp = ta == Ty::StrOwn && !matches!(a, Expr::Var(_));
                    if temp { out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n"); }
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                    if temp { out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n"); }
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                } else if ta == Ty::Str || ta == Ty::DArr || ta == Ty::DArr2 || ta == Ty::DArr3 || ta == Ty::DArr4 || ta == Ty::DArrS || ta == Ty::StrOwn || ta == Ty::Hash {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    // An owned (moved) argument: the source slot is nulled
                    // after ALL arguments are pushed (deferred in
                    // moved_nulls), so the callee is the only owner and
                    // the caller's later frees see null.
                    if let Expr::Var(src) = a {
                        if matches!(ta, Ty::DArr | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::StrOwn | Ty::Hash) {
                            if let Some(sv) = env.iter().rev().find(|x| x.name == *src && matches!(x.ty, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::StrOwn | Ty::Hash | Ty::DArrDyn)) {
                                moved_nulls.push((sv.off, sv.off - 8));
                            }
                        }
                    }
                } else {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    if ta==Ty::I64 {out.push_str("    mov %rdx, 8(%rsp)\n");}
                }
            }
            for _ in 0..b2guards{out.push_str("    call hbc_aux_pop\n");}
            for (o0, o1) in &moved_nulls {
                out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", o0, o1));
            }
            // Omitted trailing parameters (multiarg): pad the boundary
            // with NIL casillas (tag 1, payload 0); the checker pinned
            // those parameters Dyn. The byref mask keeps the PROVIDED
            // arguments only - the padded positions are never `@`, and the
            // variant label must match collect_byref_variants exactly.
            let total = psig.as_ref().map(|p| p.len()).unwrap_or(args.len());
            for i in args.len()..total {
                if optional_empty::parameter(id,i){optional_empty::emit_nil(out);}else{out.push_str("    sub $16, %rsp\n    movq $1, (%rsp)\n    movq $0, 8(%rsp)\n");}
            }
            if !dd_checks.is_empty() {
                if method_arrays::active() && psig.as_ref().map_or(false,|p|p.iter().any(|t|matches!(t,Ty::Obj(_)))){eprintln!("error: B2 cannot combine a defaulted Dyn object screen with typed object arguments");process::exit(1);}
                // Runtime screen of defaulted-Dyn parameters. A tag-13 casilla is NOT handed over: after every
                // argument has been evaluated and pushed (same order as the existing NIL-object protocol), the
                // owned casillas are released (a borrowed object is never released; an owned temporary object is),
                // then the named error is raised. The callee never starts.
                if let Some(params) = &psig {
                    if params.iter().any(|t| matches!(t, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash)) {
                        let line = TRACE_LINE.with(|v| v.get());
                        let at = if line > 0 { format!("line {}: ", line) } else { String::new() };
                        eprintln!("error: {}an owned array or hash argument cannot be combined with a Dyn argument to an untyped parameter of `{}` in the same call in this increment (the boundary screen could not release it)", at, id);
                        process::exit(1);
                    }
                }
                let k = fresh_lbl();
                let ok_l = format!(".Lddok{k}");
                let bad_l = format!(".Lddbad{k}");
                for (ai, _) in &dd_checks {
                    let off = 16 * (total - 1 - ai);
                    out.push_str(&format!("    @HBC_TAG_KIND@cmpq $13, {off}(%rsp)@HBC_TAG_END@\n    je {bad_l}\n"));
                }
                out.push_str(&format!("    jmp {ok_l}\n{bad_l}:\n"));
                if let Some(params) = &psig {
                    for (i, t) in params.iter().enumerate().take(args.len()) {
                        let off = 16 * (total - 1 - i);
                        // defensive: a `@` casilla is a slot ADDRESS and an object casilla holds a reference; both are rejected at compile time in such a call
                        if timestamp::object_lifetimes() && matches!(t,Ty::Obj(_)){
                            out.push_str(&format!("    mov {off}(%rsp), %rdi\n    call hrobj_release\n"));continue;
                        }
                        if matches!(args[i], Expr::ByRef(_)) || matches!(t, Ty::Obj(_)) { continue; }
                        match t {
                            Ty::StrOwn => out.push_str(&format!("    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je 81f\n    call hbc_freestr\n81:\n", off)),
                            Ty::Dyn => {
                                cg_dyn_stack_release::cg_dyn_stack_release(out, off, false);
                                // tag 13: only an owned temporary releases its object
                                if !method_results::active() && dyn_expr_owned::dyn_expr_owned(&args[i]) {
                                    let kk = fresh_lbl();
                                    out.push_str(&format!("    @HBC_TAG_KIND@cmpq $13, {off}(%rsp)@HBC_TAG_END@\n    jne .Lddn{kk}\n    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lddn{kk}\n    call hrobj_release\n.Lddn{kk}:\n", off + 8));
                                }
                            }
                            _ => {}
                        }
                    }
                }
                out.push_str(&format!("    call hbc_objdyn_error\n{ok_l}:\n"));
            }
            let brmask: Vec<bool> = args.iter().map(|a| matches!(a, Expr::ByRef(_))).collect();
            let call_lbl = if brmask.iter().any(|b| *b) {
                format!("{}__br{}", id, brmask.iter().map(|b| if *b { "1" } else { "0" }).collect::<String>())
            } else { id.clone() };
            if dslot >= 0 {
                // Virtual send: Self is the FIRST (deepest) casilla, its
                // pointer at casilla+0. Two loads + indirect call.
                out.push_str(&format!("    mov {}(%rsp), %rax\n",16*(total-1)));
                if nullable_objs(){
                    let k = fresh_lbl();
                    out.push_str(&format!("    test %rax, %rax\n    jne .Lobjcallok{k}\n"));
                    // The callee never starts on NIL. Release exactly its
                    // owned boundary casillas, after all arguments evaluated
                    // and moved sources were nulled, then throw. Borrowed
                    // Str parameters keep their caller-owned allocation.
                    if let Some(params) = &psig {
                        for (i,t) in params.iter().enumerate().skip(1) {
                            let off = 16 * (total - 1 - i);
                            match t {
                                Ty::StrOwn => out.push_str(&format!("    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je 81f\n    call hbc_freestr\n81:\n",off)),
                                Ty::Dyn => cg_dyn_stack_release::cg_dyn_stack_release(out,off,false),
                                _ => {}, // typed scalar or borrowed string
                            }
                        }
                    }
                    out.push_str(&format!("    call hbc_objnil_error\n.Lobjcallok{k}:\n"));
                }
                out.push_str(&format!("    mov (%rax), %rax\n    mov 32(%rax), %rax\n    call *{}(%rax)\n",dslot*8));
            } else {
                if PCOUNT_FUNCTIONS.with(|v|v.borrow().contains(id)) {out.push_str(&format!("    mov ${}, %r11\n",args.len()));}
                out.push_str(&format!("    call hbc_fn_{}\n", call_lbl));
            }
            if total > 0 {
                out.push_str(&format!("    add ${}, %rsp\n", 16 * total));
            }
            }
            }
}
