// The `valtype` `Expr::Call` arm of `cg_expr_inner`, extracted from
// hbc.rs in round 78 (2026-12-08). Split of src/hbc.rs, same method as
// rounds 14-77: the code moved verbatim, comments included. This is the
// single 331-line arm, old hbc.rs lines 16489-16819: `ValType(x)`
// (hk88-hk92), a one-character tag as a 1-byte string (rax=ptr, rdx=1).
// Static types classify at compile time; Dyn casillas at runtime: a
// scalar casilla {tag, payload} reads tag 0/1/2 as "N"/"U"/"C" (hk92),
// a child-array casilla {ptr, len} reads ptr 0/nonzero as "U"/"A"
// (hk90/hk91). Index arguments evaluate once, with their effects,
// before the walk (hk89). Borrows - never moves. The arm also carries
// the method-valtype early exit and the two nested helpers `vt_letter`
// and `vt_classify_scalar`.
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate78/audit78.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (123 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; no
// guardless `Expr::Call` arm precedes it in the match, and no other
// dispatcher `handles` mentions "valtype". No `break`/`continue` in the
// span; brace balance 61/61. The 8 `return`s are equivalent in the
// dispatcher: the match IS the last statement of `cg_expr_inner`
// (closes at old line 17639, function at 17640, nothing after), so
// returning from the dispatcher ends the arm and returns from
// `cg_expr_inner` at the same point (round-74 lesson). The two nested
// `fn` items move verbatim inside the dispatcher body (they take all
// state as parameters); the only other `vt_letter` in the tree (hbc.rs
// L11379) is an unrelated closure in another function. Free identifiers
// all resolve via `super::`: fns `cg_aview_cell`, `cg_concat_drop`,
// `cg_dyn_stack_release`, `cg_expr`, `cg_f64_load`, `cg_hash_key`,
// `cg_sarr_root`, `cg_value`, `dbf_result`, `dyn_live_cg`, `expr_ty`,
// `fresh_lbl`, `is_sarr` (private fns of hbc.rs, visible to its child
// modules); modules `method_results`, `method_valtype`, `module_static`,
// `shared_local`, `timestamp` (whose `family`/`result`/`scalar_empty`
// are `pub(super)`, i.e. visible throughout hbc's subtree -- precedent:
// cg_generic_call_builtins, cg_bit_misc_builtins, cg_pad_val_builtins
// already call them the same way); re-exports `INTERNAL_STOD`,
// `is_builtin`, `is_output_call`; thread-locals `CLASSES`, `CUR_FN`,
// `DECIMAL_LOCAL_PROFILE`, `ENUM_ARRBASE_USED`, `ENUM_VALUE_EMIT`,
// `MACRO_CONTEXT`, `THREADS`; struct `ValtypeScalarCopy` (its private
// `enter()` is visible to hbc's children, same module-privacy rule);
// types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`. Forced deviations
// from the usual dispatcher shape:
// (a) the guard moves into `handles(id: &str)` (round-71 afill shape):
// `is_builtin(id, "valtype")`. The dispatch arm sits exactly where
// the valtype arm stood (after the hb_isnumeric arm, before the
// __defaultnil arm), so the guard order is unchanged.
// (b) the dispatcher takes the bindings with EXACTLY the types the
// match binds (`id: &String`, `args: &Vec<Expr>`), not `&str`/`&[Expr]`:
// the body uses `*id`, `id==INTERNAL_STOD`, `dbf_result(id)` and
// `&args[0]`, which only typecheck through the bound types (round-75
// and round-76 lessons). With the exact bound types the body stays
// 100% verbatim (inverse check: 0 lines different).
// (c) the body uses bare `e` twice (`method_valtype::active(..., e)`
// and `method_valtype::emit(e, ...)`), so the dispatcher takes an extra
// `e: &Expr` parameter passed through from the arm (round-77 lesson);
// the body itself is untouched.
// (d) the body DOES use `id` 23 times, but every use is an inner
// `Expr::Call(id, ...)` binding of the nested `match &args[0]`, which
// shadows the parameter -- so the parameter itself is unused and the
// first build raised warnings 9 -> 10 (`unused variable: id`). Fixed
// idiomatically by renaming the parameter to `_id` (same signature,
// no extra line in the body; round-74 lesson). The dispatch call site
// still passes `id`.
// The `_scalar_copy` guard drops at the end of the dispatcher or at
// any of the 8 early returns, exactly as it dropped at the end of the
// arm or at the returns from `cg_expr_inner` before the move.
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner).
//
use super::{cg_aview_cell, cg_concat_drop, cg_dyn_stack_release, cg_expr, cg_f64_load, cg_hash_key, cg_sarr_root, cg_value, dbf_result, DBF_FIELD_SITE, dyn_live_cg, expr_ty, fresh_lbl, is_builtin, is_output_call, is_sarr, method_results, method_valtype, module_static, shared_local, timestamp, INTERNAL_STOD, CLASSES, CUR_FN, DECIMAL_LOCAL_PROFILE, ENUM_ARRBASE_USED, ENUM_VALUE_EMIT, MACRO_CONTEXT, THREADS, ValtypeScalarCopy, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names the `valtype` builtin. Positional: the
/// dispatcher must stay exactly where the arm stood (after the
/// hb_isnumeric arm, before the __defaultnil arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "valtype")
}

/// Codegen for `ValType(x)`: the moved arm, verbatim.
pub(crate) fn cg_valtype_builtin(_id: &String, args: &Vec<Expr>, e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            // TYPES-6: ValType(fieldref) reports the declared field type
            // (oracle: a memo field reads "M", not "C"). Bare-name fields
            // only; the alias-> form keeps the cell classification
            // (declared gap). Same fieldpos failure as dbffieldref.
            if let Some(Expr::Call(fid, fargs)) = args.first() {
                if fid=="dbffieldref" && fargs.len()==1 && matches!(fargs.first(), Some(Expr::Str(_))) {
                    let name=match &fargs[0] {Expr::Str(f)=>f.clone(),_=>unreachable!("checked")};
                    let field_msg=format!("Error BASE/1003  Variable does not exist: {}\n",name.to_ascii_uppercase());
                    let (ifd,iname)=(strs.len(),strs.len()+1);
                    strs.push(field_msg.clone());strs.push(name.clone());
                    let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
                    out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_fieldpos\n    test %rax, %rax\n    jg .Lvtfield_ok{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Lvtfield_ok{}:\n    mov %rax, %rdi\n    call hrdbf_app_valtype_pos\n",iname,name.len(),k,ifd,field_msg.len(),k));
                    return; // bare-name fieldref ValType served
                } // dbffieldref dispatch
            }
            let _scalar_copy=ValtypeScalarCopy::enter();
            if !method_results::active() && method_valtype::active(&CUR_FN.with(|c|c.borrow().clone()),e) {method_valtype::emit(e,env,sigs,strs,out,target);return;}
            // ValType(x) (hk88-hk92): a one-character tag as a 1-byte
            // string (rax=ptr, rdx=1). Static types classify at compile
            // time; Dyn casillas at runtime: a scalar casilla {tag,
            // payload} reads tag 0/1/2 as "N"/"U"/"C" (hk92), a child-array
            // casilla {ptr, len} reads ptr 0/nonzero as "U"/"A"
            // (hk90/hk91). Index arguments evaluate once, with their
            // effects, before the walk (hk89). Borrows - never moves.
            fn vt_letter(strs: &mut Vec<String>, out: &mut String, ch: &str) {
                let idx = strs.len();
                strs.push(ch.to_string());
                out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n    mov $1, %edx\n", idx));
            }
            // %r10 = scalar Dyn tag: 0 i64 -> "N", 1 NIL -> "U", 2 str -> "C"
            fn vt_classify_scalar(strs: &mut Vec<String>, out: &mut String) {
                out.push_str("    @HBC_TAG_KIND@cmp $6, %r10@HBC_TAG_END@\n    je 99f\n    @HBC_TAG_KIND@cmp $8, %r10@HBC_TAG_END@\n    je 99f\n    @HBC_TAG_KIND@cmp $16, %r10@HBC_TAG_END@\n    je 99f\n");
                if ENUM_ARRBASE_USED.with(|v|v.get()) { out.push_str("    @HBC_TAG_KIND@cmp $18, %r10@HBC_TAG_END@\n    je 99f\n    @HBC_TAG_KIND@cmp $19, %r10@HBC_TAG_END@\n    je 99f\n"); }
                out.push_str("    @HBC_TAG_KIND@cmp $1, %r10@HBC_TAG_END@\n    je 95f\n    @HBC_TAG_KIND@cmp $2, %r10@HBC_TAG_END@\n    je 96f\n    @HBC_TAG_KIND@cmp $4, %r10@HBC_TAG_END@\n    je 96f\n    @HBC_TAG_KIND@cmp $3, %r10@HBC_TAG_END@\n    je 98f\n");
                if !CLASSES.with(|c| c.borrow().is_empty()) {
                    let lo = fresh_lbl();
                    out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %r10@HBC_TAG_END@\n    jne .Lvto{}\n", lo));
                    vt_letter(strs, out, "O");
                    out.push_str(&format!("    jmp 97f\n.Lvto{}:\n", lo));
                }
                if THREADS.with(|c| c.get()) {
                    let lp = fresh_lbl();
                    out.push_str(&format!("    @HBC_TAG_KIND@cmp $14, %r10@HBC_TAG_END@\n    jne .Lvtp{}\n", lp));
                    vt_letter(strs, out, "P");
                    out.push_str(&format!("    jmp 97f\n.Lvtp{}:\n", lp));
                }
                let not_ts=fresh_lbl();
                out.push_str(&format!("    cmp $17, %r10\n    jne .Lnot_ts{not_ts}\n"));
                vt_letter(strs,out,"T");out.push_str(&format!("    jmp 97f\n.Lnot_ts{not_ts}:\n"));
                // Date is a scalar Dyn kind, not a DBF-only value.
                let no_date=fresh_lbl();let done=fresh_lbl();
                out.push_str(&format!("    cmpb $11, %r10b\n    jne .Ldbfnotdate{}\n",no_date));
                vt_letter(strs,out,"D");out.push_str(&format!("    jmp .Ldbfvt{}\n.Ldbfnotdate{}:\n",done,no_date));
                vt_letter(strs,out,"N");out.push_str(&format!(".Ldbfvt{}:\n",done));

                out.push_str("    jmp 97f\n95:\n");
                vt_letter(strs, out, "U");
                out.push_str("    jmp 97f\n96:\n");
                vt_letter(strs, out, "C");
                out.push_str("    jmp 97f\n98:\n");
                vt_letter(strs, out, "L");
                out.push_str("    jmp 97f\n99:\n");
                vt_letter(strs,out,"A");
                out.push_str("97:\n");
            }
            if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&shared_local::literal(&args[0]){vt_letter(strs,out,"A");return;}
            if shared_local::active()&&matches!(&args[0],Expr::Index2(v,..)|Expr::Index3(v,..)|Expr::Index4(v,..)if shared_local::current(v)&&env.iter().any(|x|x.name==*v&&x.ty==Ty::Dyn)){
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);out.push_str("    mov %rax, %r10\n");vt_classify_scalar(strs,out);return;
            }
            if matches!(&args[0],Expr::Cmp(..)) && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Bool {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                vt_letter(strs,out,"L");return;
            }
            if matches!(&args[0],Expr::Bin(..)) && expr_ty::expr_ty(&args[0],env,sigs)==Ty::I64 {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                vt_letter(strs,out,"N");return;
            }
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::F64 {
                cg_f64_load(&args[0],env,sigs,strs,out,target);
                vt_letter(strs,out,"N");return;
            }
            match &args[0] {
                Expr::Send(o,m,aa) if m.eq_ignore_ascii_case("__enumbase") && aa.is_empty() && matches!(o.as_ref(),Expr::Var(v) if ENUM_VALUE_EMIT.with(|v2|v2.borrow().iter().any(|(n,_,_,_)|n==v))) => {
                    // S13: the borrowed base pair classifies by its tag
                    // (18/19 -> "A", hk_ebase). Borrowed: nothing released.
                    cg_expr(&args[0],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, %r10\n");
                    vt_classify_scalar(strs,out);
                }
                Expr::Send(..)|Expr::Call(..) if (matches!(&args[0],Expr::Send(..)) && ((method_results::send(&args[0]) && dyn_live_cg::dyn_live_cg(&args[0], env)) || (timestamp::scalar_empty()&&expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn))) || matches!(&args[0],Expr::Call(mid,_) if mid=="&")=>{
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %r10\n");
                    vt_classify_scalar(strs,out);out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");cg_concat_drop::cg_concat_drop(out,0);out.push_str("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $32, %rsp\n");
                }
                Expr::Call(id,aa) if shared_local::active()&&is_builtin(id,"atail")&&matches!(aa.as_slice(),[Expr::Var(v)]if shared_local::current(v))=>{
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %r10\n");
                    vt_classify_scalar(strs,out);cg_dyn_stack_release::cg_dyn_stack_release(out,0,true);
                    out.push_str("    add $16, %rsp\n");
                }
                Expr::Call(id,_) if sigs.iter().any(|s|s.name==*id) && matches!(expr_ty::expr_ty(&args[0],env,sigs),Ty::Str|Ty::StrOwn) => {
                    let ty=expr_ty::expr_ty(&args[0],env,sigs);
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    if ty==Ty::StrOwn {out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n");}
                    vt_letter(strs,out,"C");
                }
                Expr::Call(id,_) if sigs.iter().any(|s|s.name==*id) && matches!(expr_ty::expr_ty(&args[0],env,sigs),Ty::I64|Ty::Bool) => {
                    let ty=expr_ty::expr_ty(&args[0],env,sigs);
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    vt_letter(strs,out,if ty==Ty::Bool {"L"}else{"N"});
                }
                Expr::Call(id,_) if id==INTERNAL_STOD => vt_letter(strs,out,"D"),
                Expr::Int(_) => vt_letter(strs, out, "N"),
                Expr::Str(_) => vt_letter(strs, out, "C"),
                Expr::Nil => vt_letter(strs, out, "U"),
                Expr::Log(_) => vt_letter(strs,out,"L"),
                Expr::Call(id, _) if is_output_call(id) => {
                    cg_expr(&args[0], env, sigs, strs, out, target);
                    vt_letter(strs, out, "U");
                }
                Expr::Call(id,_) if is_builtin(id,"asort") => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, %r10\n");vt_classify_scalar(strs,out);
                }
                Expr::Call(id,_) if timestamp::family(id) => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    match timestamp::result(id).unwrap(){
                        Ty::Dyn=>{out.push_str("    mov %rax, %r10\n");vt_classify_scalar(strs,out);},
                        Ty::Date=>vt_letter(strs,out,"D"),
                        Ty::Bool=>vt_letter(strs,out,"L"),
                        Ty::StrOwn=>{out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n");vt_letter(strs,out,"C");},
                        _=>unreachable!(),
                    }
                }
                Expr::Call(id,_) if matches!(dbf_result(id),Some(Ty::DArr2)|Some(Ty::DArrS)) => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    let helper=if dbf_result(id)==Some(Ty::DArr2){"hbc_free2"}else{"hbc_sfree"};
                    out.push_str(&format!("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call {}\n",helper));
                    vt_letter(strs,out,"A");
                }
                Expr::Call(id,_) if dbf_result(id)==Some(Ty::StrOwn) => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n");
                    vt_letter(strs,out,"C");
                }
                Expr::Call(id,_) if matches!(dbf_result(id),Some(Ty::Bool)|Some(Ty::I64)) => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    vt_letter(strs,out,if dbf_result(id)==Some(Ty::Bool){"L"}else{"N"});
                }
                Expr::Call(id,_) if dbf_result(id)==Some(Ty::Dyn) => {
                    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %r10\n");
                    vt_classify_scalar(strs,out);
                    cg_dyn_stack_release::cg_dyn_stack_release(out,0,true);
                    out.push_str("    add $16, %rsp\n");
                }
                Expr::Call(id,_) if is_builtin(id,"date") || is_builtin(id,"ctod") => {
                    cg_expr(&args[0],env,sigs,strs,out,target);vt_letter(strs,out,"D");
                }
                Expr::Var(v) => {
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    match var.ty {
                        Ty::RefI64 if module_static::current(v)==Some(Ty::Bool) => vt_letter(strs,out,"L"),
                        Ty::I64 | Ty::RefI64 | Ty::F64 => vt_letter(strs, out, "N"),
                        Ty::Date => vt_letter(strs,out,"D"),
                        Ty::Bool => vt_letter(strs, out, "L"), // hk197
                        Ty::Hash => vt_letter(strs, out, "H"),
                        Ty::Block(..) => vt_letter(strs, out, "B"),
                        Ty::Str | Ty::StrOwn | Ty::RefStrOwn => vt_letter(strs, out, "C"),
                        Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::DArrRef | Ty::DArrRef2 | Ty::AView | Ty::Arr(_) => vt_letter(strs, out, "A"),
                        Ty::Obj(_) => {
                            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                            let k=fresh_lbl();out.push_str(&format!("    test %rax, %rax\n    je .Lvtobjnil{k}\n"));
                            vt_letter(strs,out,"O");out.push_str(&format!("    jmp .Lvtobjend{k}\n.Lvtobjnil{k}:\n"));vt_letter(strs,out,"U");out.push_str(&format!(".Lvtobjend{k}:\n"));
                        },
                        Ty::Dyn => {
                            // tag word of the stack pair (tag at -(off))
                            out.push_str(&format!("    mov -{}(%rbp), %r10\n", var.off));
                            vt_classify_scalar(strs, out);
                        }
                        Ty::RefDyn => {
                            out.push_str(&format!("    mov -{}(%rbp), %r10\n    mov (%r10), %r10\n", var.off));
                            vt_classify_scalar(strs, out);
                        }
                        _ => unreachable!("checked"),
                    }
                }
                Expr::Index(v, ie) => {
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    if var.ty == Ty::Hash {
                        // ValType(h[k]): the key evaluates once (hk89);
                        // hbc_hget borrows and returns the cell pointer or
                        // 0 on a miss. A miss is Harbour's BASE/1132-family
                        // error condition (hk209: the dialog hangs headless)
                        // - the registered clean bound-error exit, NOT a
                        // silent "U" read.
                        cg_hash_key(ie, env, sigs, strs, out, target);
                        out.push_str(&format!("    mov %rax, %rsi\n    lea -{}(%rbp), %rdi\n    call hbc_hget\n", var.off));
                        out.push_str("    test %rax, %rax\n    je 85f\n    mov (%rax), %r10\n    jmp 86f\n85:\n    call hbc_bound_error\n86:\n");
                        vt_classify_scalar(strs, out);
                    } else {
                    if var.ty==Ty::RefDyn {
                        cg_expr(&args[0],env,sigs,strs,out,target);
                        out.push_str("    mov %rax, %r10\n");
                        vt_classify_scalar(strs,out);return;
                    }
                    if var.ty==Ty::AView {
                        cg_aview_cell(var,ie,env,sigs,strs,out,target);
                        out.push_str("    mov %rax, %r10\n");
                        vt_classify_scalar(strs,out);
                        return;
                    }
                    cg_expr(ie, env, sigs, strs, out, target);
                    match var.ty {
                        Ty::DArr | Ty::DArrS | Ty::DArrDyn => {
                            out.push_str(&format!("    cmp $1, %rax\n    jl 87f\n    cmp -{}(%rbp), %rax\n    jg 87f\n", var.off - 8));
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                            out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                            vt_classify_scalar(strs, out);
                        }
                        Ty::DArrRef => {
                            // Borrowed middle array: bounds and base load
                            // through the owner's cell address (hk86).
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rax\n    jl 87f\n    cmp 8(%r11), %rax\n    jg 87f\n", var.off));
                            out.push_str("    mov (%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                            vt_classify_scalar(strs, out);
                        }
                        Ty::DArrRef2 => {
                            // Borrowed middle of a THREE-level array: the
                            // cell content is a child-array {ptr, len} -
                            // null ptr is "U", non-null "A" (hk90/hk91
                            // through the borrow, hk97).
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rax\n    jl 87f\n    cmp 8(%r11), %rax\n    jg 87f\n", var.off));
                            out.push_str("    mov (%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    test %r10, %r10\n    jz 85f\n    jmp 86f\n87:\n    call hbc_bound_error\n85:\n");
                            vt_letter(strs, out, "U");
                            out.push_str("    jmp 88f\n86:\n");
                            vt_letter(strs, out, "A");
                            out.push_str("88:\n");
                        }
                        Ty::DArr2 | Ty::DArr4 => {
                            // Child-array casilla {ptr, len}: null ptr is
                            // "U", non-null "A" (hk90/hk91 on DArr2;
                            // hk114 on DArr4, byte-measured).
                            out.push_str(&format!("    cmp $1, %rax\n    jl 87f\n    cmp -{}(%rbp), %rax\n    jg 87f\n", var.off - 8));
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                            out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    test %r10, %r10\n    jz 85f\n    jmp 86f\n87:\n    call hbc_bound_error\n85:\n");
                            vt_letter(strs, out, "U");
                            out.push_str("    jmp 88f\n86:\n");
                            vt_letter(strs, out, "A");
                            out.push_str("88:\n");
                        }
                        Ty::Dyn => {
                            // ains P2 stage 1: cell tag of a Dyn-held
                            // array (tag-8 guard before the count deref).
                            // S4: a tag-16 shared module array (or alias)
                            // takes its length at O+0, cells at O+24.
                            if is_sarr(v) {
                                // S4 review 1: canonical casilla, never
                                // the stale frame copy (probe pR1b).
                                cg_sarr_root(v, var.off, "%r11", out);
                                out.push_str("    cmp $1, %rax\n    jl 87f\n    cmp (%r11), %rax\n    jg 87f\n    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                            } else {
                            let ab = if ENUM_ARRBASE_USED.with(|v2|v2.get()) { format!("    @HBC_TAG_KIND@cmpq $18, -{}(%rbp)@HBC_TAG_END@\n    je 85f\n    @HBC_TAG_KIND@cmpq $19, -{}(%rbp)@HBC_TAG_END@\n    je 84f\n", var.off, var.off) } else { String::new() };
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    je 84f\n{ab}    @HBC_TAG_KIND@cmpq $16, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n    cmp $1, %rax\n    jl 87f\n    cmp (%r11), %rax\n    jg 87f\n    mov 24(%r11), %r11\n    jmp 83f\n{ab2}84:\n    cmp $1, %rax\n    jl 87f\n    cmp -8(%r11), %rax\n    jg 87f\n83:\n", var.off - 8, var.off, var.off, ab2 = if ENUM_ARRBASE_USED.with(|v2|v2.get()) { "85:\n    cmp $1, %rax\n    jl 87f\n    cmp 8(%r11), %rax\n    jg 87f\n    mov (%r11), %r11\n    jmp 83f\n".to_string() } else { String::new() }));
                            out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                            }
                            vt_classify_scalar(strs, out);
                        }
                        _ => unreachable!("checked"),
                    }
                    }
                }
                Expr::Index2(v, ie, ie2) => {
                    // DArr2 two-level read (hk88): middle casilla {ptr,
                    // len}, innermost {payload, tag}. A NIL middle cannot
                    // be walked: Harbour's dialog hangs headless - the
                    // registered clean bound-error failure mode, not a
                    // compat success.
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    cg_expr(ie2, env, sigs, strs, out, target);
                    out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n");
                    if var.ty == Ty::DArrRef2 {
                        // Through the borrowed middle of a three-level
                        // array (hk97): root bounds and base load through
                        // the owner's cell address.
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%r11), %rcx\n    jg 87f\n", var.off));
                        out.push_str("    mov (%r11), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    } else {
                        out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", var.off - 8));
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                        out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    }
                    out.push_str("    mov (%r10), %r11\n    test %r11, %r11\n    jz 87f\n");
                    out.push_str("    cmp $1, %rax\n    jl 87f\n    cmp 8(%r10), %rax\n    jg 87f\n");
                    if var.ty == Ty::DArr4 {
                        // Final casilla is a child-array {ptr, len}:
                        // null ptr is "U", non-null "A" (hk114).
                        out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    test %r10, %r10\n    jz 85f\n    jmp 86f\n87:\n    call hbc_bound_error\n85:\n");
                        vt_letter(strs, out, "U");
                        out.push_str("    jmp 88f\n86:\n");
                        vt_letter(strs, out, "A");
                        out.push_str("88:\n");
                    } else {
                        out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
                        vt_classify_scalar(strs, out);
                    }
                }
                Expr::Index3(v, ie, ie2, ie3) => {
                    // ValType(a[i][j][k]) on a four-level root: the level-3
                    // child casilla {ptr, len} - null ptr is "U", non-null
                    // is "A" (hk103). Indices evaluate once, in order.
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    cg_expr(ie2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, 8(%rsp)\n");
                    cg_expr(ie3, env, sigs, strs, out, target);
                    out.push_str(&format!("    mov (%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", var.off - 8));
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                    out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    mov 8(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%r10), %rcx\n    jg 87f\n");
                    out.push_str("    mov (%r10), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    cmp $1, %rax\n    jl 87f\n    cmp 8(%r10), %rax\n    jg 87f\n");
                    out.push_str("    mov (%r10), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    add $16, %rsp\n    jmp 88f\n87:\n    add $16, %rsp\n    call hbc_bound_error\n88:\n");
                    out.push_str("    test %r10, %r10\n    jz 85f\n");
                    vt_letter(strs, out, "A");
                    out.push_str("    jmp 86f\n85:\n");
                    vt_letter(strs, out, "U");
                    out.push_str("86:\n");
                }
                Expr::Index4(v, ie, ie2, ie3, ie4) => {
                    // ValType(a[i][j][k][l]): the scalar Dyn casilla (hk103).
                    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n");
                    cg_expr(ie2, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, 8(%rsp)\n");
                    cg_expr(ie3, env, sigs, strs, out, target);
                    out.push_str("    mov %rax, 16(%rsp)\n");
                    cg_expr(ie4, env, sigs, strs, out, target);
                    out.push_str(&format!("    mov (%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", var.off - 8));
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                    out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    mov 8(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%r10), %rcx\n    jg 87f\n");
                    out.push_str("    mov (%r10), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    mov 16(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%r10), %rcx\n    jg 87f\n");
                    out.push_str("    mov (%r10), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                    out.push_str("    cmp $1, %rax\n    jl 87f\n    cmp 8(%r10), %rax\n    jg 87f\n");
                    out.push_str("    mov (%r10), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    add $32, %rsp\n    jmp 88f\n87:\n    add $32, %rsp\n    call hbc_bound_error\n88:\n");
                    vt_classify_scalar(strs, out);
                }
                _ => unreachable!("checked"),
            }
}
