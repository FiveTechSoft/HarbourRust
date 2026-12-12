// cg_cond_jump, extracted from hbc.rs in round 231
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-230: the code moved verbatim. This is the
// whole top-level fn cg_cond_jump (622 lines), the
// smallest of the giants re-measured after round 230
// (type_expr 3302, parse_stmts 2494, real_main 1420,
// cg_stmts 1282, cg_cond_jump 622; check_stmts 935
// has no clean contiguous run left, its remaining
// arms stay continue-blocked). One-module-per-fn, as
// in rounds 166-200 and 230: pub(crate) fn, free
// names via super::, call sites qualified. The body
// keeps its original indent verbatim (no dedent);
// the only changed line is the signature, which
// gains pub(crate). The span has no blank lines and
// no multiline-string continuations. The inverse
// check in move231.py compares 0 lines different,
// before writing hbc.rs. The fn-specific three-line
// header comment moves with the fn, verbatim, below
// the use block; the CgFrame comment after the fn
// stays in hbc.rs.
// The fn emits a conditional jump to true_label for
// every condition shape the checker accepts: owned
// Dyn comparison operands materialized in frame
// scratch with a TRY landing pad (recursive re-entry
// on the materialized pair), logical literal /
// .not. / .and. / .or. (recursive), NIL against
// string/date and DArr2/DArr3 casilla against NIL
// folds, the CurDir-native contains scan, Dyn
// against string dispatch, Dyn numeric boxing and
// tag-dispatch equality/ordering, string compares
// (inline borrowed, helper with owned temporaries),
// array/hash identity ==, NumLocal int/float split
// (recursive on both typings), F64 ucomisd with NaN
// guards, the integer immediate / scalar-slot /
// generic compare, and the logical-value fallthrough
// (Dyn via hbc_dyn_to_log).
// Audit (audit231.py, before touching anything): 3
// return (owned-Dyn path, immediate-rhs and
// scalar-slot-rhs integer compares), 0 break, 0
// continue; braces 155/155; 8 recursive self-calls,
// which stay unqualified inside the module;
// closures capture only parameters and locals. FREE
// NAMES: types CgLocal, CmpOp, Expr, Sig, Target,
// Ty; fns aview_scratch, cg_expr, cg_f64_load,
// cg_f64_operand, cg_i64_tagged, fresh_lbl,
// num_temps; sibling modules cg_str_cmp_inline,
// cg_str_contains, cg_value, dyn_expr_owned,
// expr_ty, shared_local, timestamp (qualified at
// the use sites); thread-locals CURDIR_LINUX_NATIVE,
// DBF_USED. All resolve via super::; the
// thread-locals stay defined in hbc.rs (shared with
// other fns, not moved with the cluster).
// NAME SHARING: module and fn share the name, so
// the external call sites qualify to the module
// path (round-200 precedent): one in hbc.rs and six
// in the five importing sibling modules cg_dynchain,
// cg_iif, cg_land_lor_cmp, cg_lnot_dyn and
// cg_stmt_if_while, whose super:: imports of
// cg_cond_jump now name this module.

use super::{
    aview_scratch, cg_expr, cg_f64_load, cg_f64_operand,
    cg_i64_tagged, cg_str_cmp_inline, cg_str_contains,
    cg_value, dyn_expr_owned, expr_ty, fresh_lbl, num_temps,
    shared_local, timestamp, CgLocal, CmpOp, Expr, Sig,
    Target, Ty, CURDIR_LINUX_NATIVE, DBF_USED,
};

// Emits the comparison and jumps to true_label when it holds.
// rcx = lhs, rax = rhs; cmp computes lhs - rhs. On Windows the lhs is kept
// in a 16-byte slot so a call inside either operand keeps ABI alignment.
pub(crate) fn cg_cond_jump(cond: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, true_label: &str) {
    // Owned Dyn call operands need one owner until comparison
    // ends on EITHER branch. Materialize in reserved frame scratch, borrow
    // through the established lowering, then release temporaries exactly once.
    if let Expr::Cmp(op,a,b)=cond {
        let owned=|e:&Expr|expr_ty::expr_ty(e,env,sigs)==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(e);
        if owned(a)||owned(b) {
            let id=fresh_lbl();let mut ee=env.to_vec();let mut vv=Vec::new();
            // Landing pad under an active user TRY: the first operand's owned cell is released when the second
            // operand (or the comparison itself) raises. The slots are zeroed first so an unevaluated one is a no-op.
            let guard=aview_scratch();
            let offs=[aview_scratch(),aview_scratch()];
            out.push_str(&format!("    movq $0, -{}(%rbp)\n", guard));
            for (i,e) in [a.as_ref(),b.as_ref()].iter().enumerate() {
                if owned(e) { out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", offs[i], offs[i]-8)); }
            }
            out.push_str(&format!("    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lcpg{id}\n    lea .Lcpc{id}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, -{guard}(%rbp)\n.Lcpg{id}:\n"));
            for (i,e) in [a.as_ref(),b.as_ref()].iter().enumerate(){
                let ty=expr_ty::expr_ty(e,env,sigs);let off=offs[i];
                if ty==Ty::F64 {cg_f64_load(e,env,sigs,strs,out,target);out.push_str(&format!("    movsd %xmm0, -{}(%rbp)\n    mov %rdi, -{}(%rbp)\n",off,off-8));}
                else {cg_value::cg_value(e,env,sigs,strs,out,target);out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));}
                let v=CgLocal{name:format!("__dbfcmp_{}_{}",id,i),ty,off};ee.push(v.clone());vv.push(v);
            }
            let c=Expr::Cmp(*op,Box::new(Expr::Var(vv[0].name.clone())),Box::new(Expr::Var(vv[1].name.clone())));
            cg_cond_jump(&c,&ee,sigs,strs,out,target,&format!(".Ldbfcmpt{}",id));
            out.push_str(&format!("    xor %eax, %eax\n    jmp .Ldbfcmpd{}\n.Ldbfcmpt{}:\n    mov $1, %eax\n.Ldbfcmpd{}:\n    sub $16, %rsp\n    mov %rax, (%rsp)\n",id,id,id));
            out.push_str(&format!("    cmpq $0, -{guard}(%rbp)\n    je .Lcpd{id}\n    call hbc_seq_pop\n.Lcpd{id}:\n"));
            for (e,v) in [a.as_ref(),b.as_ref()].iter().zip(vv.iter()) {
                if owned(e){out.push_str(&format!("    mov -{}(%rbp),%rax\n    mov -{}(%rbp),%rdx\n    call hbc_float_release\n",v.off,v.off-8));let skip=fresh_lbl();out.push_str(&format!("    cmpb $4, -{}(%rbp)\n    jne .Ldbfcmps{}\n    mov -{}(%rbp), %rdi\n    call hbc_freestr\n.Ldbfcmps{}:\n",v.off,skip,v.off-8,skip));}
                else if v.ty==Ty::StrOwn && !matches!(e,Expr::Var(_)){out.push_str(&format!("    mov -{}(%rbp), %rdi\n    call hbc_freestr\n",v.off));}
            }
            out.push_str(&format!("    mov (%rsp), %rax\n    add $16, %rsp\n    test %rax, %rax\n    jnz {}\n",true_label));
            // out-of-line pad: release the owned operand cells, then continue the unwind
            let after=fresh_lbl();
            out.push_str(&format!("    jmp .Lcpe{after}\n.Lcpc{id}:\n"));
            for (e,v) in [a.as_ref(),b.as_ref()].iter().zip(vv.iter()) {
                if owned(e){let skip=fresh_lbl();out.push_str(&format!("    mov -{}(%rbp),%rax\n    mov -{}(%rbp),%rdx\n    call hbc_float_release\n    cmpb $4, -{}(%rbp)\n    jne .Ldbfcmps{}\n    mov -{}(%rbp), %rdi\n    call hbc_freestr\n.Ldbfcmps{}:\n",v.off,v.off-8,v.off,skip,v.off-8,skip));}
            }
            out.push_str(&format!("    jmp hbc_seq_unwind\n.Lcpe{after}:\n"));
            return;
        }
    }
    match cond {
        Expr::Log(b) => {
            out.push_str(&format!("    mov ${}, %eax\n    test %rax, %rax\n    jnz {}\n", if *b { 1 } else { 0 }, true_label));
        }
        Expr::LNot(a) => {
            // True when the operand is FALSE.
            let k = fresh_lbl();
            cg_cond_jump(a, env, sigs, strs, out, target, &format!(".Lnot{}", k));
            out.push_str(&format!("    jmp {}\n.Lnot{}:\n", true_label, k));
        }
        Expr::LAnd(a, b) => {
            let k = fresh_lbl();
            cg_cond_jump(a, env, sigs, strs, out, target, &format!(".Land{}", k));
            out.push_str(&format!("    jmp .Lande{}\n.Land{}:\n", k, k));
            cg_cond_jump(b, env, sigs, strs, out, target, true_label);
            out.push_str(&format!(".Lande{}:\n", k));
        }
        Expr::LOr(a, b) => {
            cg_cond_jump(a, env, sigs, strs, out, target, true_label);
            cg_cond_jump(b, env, sigs, strs, out, target, true_label);
        }
        // NIL against a string is always .F. under `=` (probe n1); only
        // `=` / `#` reach codegen (analysis rejects ordering NIL).
        Expr::Cmp(op, a, b) if (matches!(**a, Expr::Nil) && matches!(expr_ty::expr_ty(b, env, sigs), Ty::Str | Ty::StrOwn))
            || (matches!(**b, Expr::Nil) && matches!(expr_ty::expr_ty(a, env, sigs), Ty::Str | Ty::StrOwn)) => {
            // The result is a constant, but BOTH operands still evaluate
            // left to right (a call may print; an index may raise a bound
            // error) - only the comparison itself is folded (probe n1).
            // An owned temporary (e.g. keys[i]) is freed after evaluation.
            let a_tmp = expr_ty::expr_ty(a, env, sigs) == Ty::StrOwn && !matches!(&**a, Expr::Var(_));
            let b_tmp = expr_ty::expr_ty(b, env, sigs) == Ty::StrOwn && !matches!(&**b, Expr::Var(_));
            cg_value::cg_value(a, env, sigs, strs, out, target);
            if a_tmp { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"); }
            cg_value::cg_value(b, env, sigs, strs, out, target);
            if b_tmp { out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n"); }
            if a_tmp { out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n    add $16, %rsp\n"); }
            if matches!(op, CmpOp::Ne) {
                out.push_str(&format!("    jmp {}\n", true_label));
            }
            // Eq: the condition is never true - fall through.
        }
        Expr::Cmp(op, a, b) if matches!(op, CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq)
            && ((matches!(**a, Expr::Nil) && expr_ty::expr_ty(b, env, sigs) == Ty::Date)
                || (matches!(**b, Expr::Nil) && expr_ty::expr_ty(a, env, sigs) == Ty::Date)) => {
            // A typed date slot always holds a day number: NIL never
            // reaches it (omitted-argument calls and `x := NIL` stay
            // rejected), so against NIL `=`/`==` is constantly false and
            // `!=`/`#` constantly true (Harbour: a date never equals
            // NIL). Both operands still evaluate left to right - only
            // the comparison folds, same contract as the string arm.
            cg_value::cg_value(a, env, sigs, strs, out, target);
            cg_value::cg_value(b, env, sigs, strs, out, target);
            if matches!(op, CmpOp::Ne) {
                out.push_str(&format!("    jmp {}\n", true_label));
            }
            // Eq/EqEq: the condition is never true - fall through.
        }
        Expr::Cmp(op, a, b) if {
            let cas = |e: &Expr| matches!(e, Expr::Index(v, _) if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::DArr2 | Ty::DArr3)));
            matches!(op, CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq) && ((cas(a) && matches!(**b, Expr::Nil)) || (cas(b) && matches!(**a, Expr::Nil)))
        } => {
            // Casilla = NIL (oracle n4): the index evaluates ONCE
            // (bounds-checked); the child pointer 0 is the NIL casilla.
            // The NIL literal emits nothing.
            let (v, ie) = if let Expr::Index(v, ie) = &**a { (v, ie) } else if let Expr::Index(v, ie) = &**b { (v, ie) } else { unreachable!("guarded") };
            let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
            cg_expr(ie, env, sigs, strs, out, target);
            out.push_str(&format!("    cmp $1, %rax\n    jl 97f\n    cmp -{}(%rbp), %rax\n    jg 97f\n", var.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
            out.push_str("    dec %rax\n    shl $4, %rax\n    mov 0(%r11,%rax), %rax\n");
            out.push_str("    test %rax, %rax\n    jmp 98f\n97:\n    call hbc_bound_error\n98:\n");
            let j = match op { CmpOp::Eq | CmpOp::EqEq => "jz", _ => "jnz" };
            out.push_str(&format!("    {} {}\n", j, true_label));
        }
        Expr::Cmp(CmpOp::Contains,a,b) if matches!(a.as_ref(),Expr::Str(_)) && matches!(b.as_ref(),Expr::Var(_)) && expr_ty::expr_ty(b,env,sigs)==Ty::Dyn && CURDIR_LINUX_NATIVE.with(|v|v.get()) => {
            // Both inputs are leaves: no effects can replace the borrowed
            // source between loading its counted bytes and the inline scan.
            let k=fresh_lbl();cg_value::cg_value(b,env,sigs,strs,out,target);
            out.push_str(&format!("    cmp $2, %rax\n    je .Ldcstring{k}\n    cmp $4, %rax\n    jne hbc_type_error\n.Ldcstring{k}:\n    mov %rdx, %rcx\n    mov -8(%rcx), %r8\n"));
            cg_value::cg_value(a,env,sigs,strs,out,target);cg_str_contains::cg_str_contains(out,fresh_lbl());
            out.push_str(&format!("    test %rax, %rax\n    jnz {}\n",true_label));
        }
        Expr::Cmp(op, a, b) if expr_ty::expr_ty(a, env, sigs) == Ty::Dyn || expr_ty::expr_ty(b, env, sigs) == Ty::Dyn => {
            let ta = expr_ty::expr_ty(a, env, sigs);
            let tb = expr_ty::expr_ty(b, env, sigs);
            if ta == Ty::Str || tb == Ty::Str || ta == Ty::StrOwn || tb == Ty::StrOwn {
                // Dyn against a string: runtime dispatch on the Dyn
                // tag. tag 2 (string element, e.g. the FOR EACH
                // variable over hb_HKeys): a REAL Harbour comparison -
                // `=`/`#` via hbc_str_eq and ordering via hbc_str_cmp,
                // both over the right operand's length with the left
                // NUL-padded (xBase prefix rule; oracles hk33/hk37 and
                // hk36/hk39/hk40/hk43/hk51, same helpers as b23/b22).
                // tag 1 (NIL): `=` .F., `#` .T. (hk35, n1); ordering
                // raises Harbour's error condition. tag 0 (a number):
                // Harbour raises BASE/1071 `=`, BASE/1072 `#`,
                // BASE/1073 `<`, 1075 `>`, 1074 `<=`, 1076 `>=`
                // (hk34/hk38/hk42/hk44-hk46; hk41/hk47/hk49/hk50 for
                // NIL; error dialogs that hang headless) - clean named
                // exit 1 here (registered failure modes, not exact
                // equivalence). Both operands evaluate left to right;
                // an owned string temporary is freed after the
                // comparison.
                let a_tmp = ta == Ty::StrOwn && !matches!(&**a, Expr::Var(_));
                let b_tmp = tb == Ty::StrOwn && !matches!(&**b, Expr::Var(_));
                let tmp = a_tmp || b_tmp;
                cg_value::cg_value(a, env, sigs, strs, out, target);
                match target {
                    Target::Linux => out.push_str("    push %rax\n    push %rdx\n"),
                    Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"),
                }
                cg_value::cg_value(b, env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rcx\n    mov %rdx, %r8\n");
                match target {
                    Target::Linux => out.push_str("    pop %rdx\n    pop %rax\n"),
                    Target::Windows => out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"),
                }
                // Normalize: rax,rdx = string (ptr,len); r10 = dyn tag,
                // r11 = dyn payload. The string side is the only one
                // that can be an owned temporary.
                if ta == Ty::Dyn {
                    out.push_str("    mov %rax, %r10\n    mov %rdx, %r11\n    mov %rcx, %rax\n    mov %r8, %rdx\n");
                } else {
                    out.push_str("    mov %rcx, %r10\n    mov %r8, %r11\n");
                }
                if shared_local::active() && !matches!(op,CmpOp::Contains) {
                    let skip=fresh_lbl();
                    out.push_str(&format!("    cmp $16, %r10\n    jne .Lsaeqstr{skip}\n"));
                    if tmp {out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n");}
                    let (sel,helper)=match op {CmpOp::Lt=>(1,"hbc_sarr_order_error"),CmpOp::Gt=>(2,"hbc_sarr_order_error"),CmpOp::Le=>(3,"hbc_sarr_order_error"),CmpOp::Ge=>(4,"hbc_sarr_order_error"),CmpOp::Ne=>(1,"hbc_sarr_cmp_error"),CmpOp::EqEq=>(2,"hbc_sarr_cmp_error"),_=>(0,"hbc_sarr_cmp_error")};
                    out.push_str(&format!("    mov ${sel}, %r9d\n    jmp {helper}\n.Lsaeqstr{skip}:\n"));
                }
                if DBF_USED.with(|v|v.get()) {out.push_str("    cmpb $11, %r10b\n    je hbc_dbf_unsupported\n    cmpb $12, %r10b\n    je hbc_dbf_unsupported\n");}
                let lid = fresh_lbl();
                out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %r10@HBC_TAG_END@\n    je .Ldys{}\n    @HBC_TAG_KIND@cmp $4, %r10@HBC_TAG_END@\n    je .Ldys{}\n", lid, lid));
                match op {
                    CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq => {
                        out.push_str(&format!("    @HBC_TAG_KIND@cmp $0, %r10@HBC_TAG_END@\n    je .Ldyn{}\n    @HBC_TAG_KIND@cmp $9, %r10@HBC_TAG_END@\n    je .Ldyn{}\n", lid,lid));
                        // tag 1 (NIL) or any other tag: the previous
                        // fold - `=` is .F., `#` is .T. (hk35, n1);
                        // `==` against a string answers .F. for a NIL
                        // casilla too (hk140).
                        if tmp { out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n"); }
                        if matches!(op, CmpOp::Ne) {
                            out.push_str(&format!("    jmp {}\n", true_label));
                        }
                        out.push_str(&format!("    jmp .Ldye{}\n", lid));
                    }
                    _ => {
                        // Ordering: NIL (tag 1) and numeric (tag 0)
                        // casillas raise Harbour's error condition
                        // (BASE/1073-1076, hk41-hk50) - clean named
                        // exit 1, registered failure mode.
                        match op {
                            CmpOp::Lt => out.push_str("    call hbc_dyncmp_lt_error\n"),
                            CmpOp::Gt => out.push_str("    call hbc_dyncmp_gt_error\n"),
                            CmpOp::Le => out.push_str("    call hbc_dyncmp_le_error\n"),
                            CmpOp::Ge => out.push_str("    call hbc_dyncmp_ge_error\n"),
                            _ => unreachable!("Eq/Ne handled above"),
                        }
                    }
                }
                out.push_str(&format!(".Ldys{}:\n", lid));
                // tag 2: byte comparison. hbc_str_eq (=/#) and
                // hbc_str_cmp (ordering) both compare over the RIGHT
                // operand's length, so operand order matters.
                out.push_str("    sub $16, %rsp\n");
                if tmp { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"); }
                if ta == Ty::Dyn {
                    // Dyn is the LEFT operand: lhs = dyn string.
                    out.push_str("    mov %rax, %rcx\n    mov %rdx, %r8\n    mov %r11, %rax\n    mov -8(%rax), %rdx\n");
                } else {
                    // Dyn is the RIGHT operand: rhs = dyn string.
                    out.push_str("    mov %r11, %rcx\n    mov -8(%r11), %r8\n");
                }
                match op {
                    CmpOp::Eq | CmpOp::Ne => out.push_str("    call hbc_str_eq\n"),
                    // `==` is the EXACT byte compare (hk132/hk133).
                    CmpOp::EqEq => out.push_str("    call hbc_str_xeq\n"),
                    _ => out.push_str("    call hbc_str_cmp\n"),
                }
                if tmp {
                    out.push_str("    mov %rax, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    add $16, %rsp\n");
                } else {
                    out.push_str("    mov %rax, (%rsp)\n");
                }
                out.push_str("    mov (%rsp), %rax\n    add $16, %rsp\n");
                match op {
                    CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq => {
                        out.push_str("    test %rax, %rax\n");
                        let j = match op { CmpOp::Eq | CmpOp::EqEq => "jnz", _ => "jz" };
                        out.push_str(&format!("    {} {}\n", j, true_label));
                        out.push_str(&format!("    jmp .Ldye{}\n.Ldyn{}:\n", lid, lid));
                        // tag 0: number against a string - Harbour's
                        // BASE/1071 for `=` (hk34), BASE/1072 for `#`
                        // (hk38) and BASE/1070 for `==` (hk139b/hk139c);
                        // clean named exit 1.
                        match op {
                            CmpOp::Eq => out.push_str("    call hbc_dyncmp_eq_error\n"),
                            CmpOp::EqEq => out.push_str("    call hbc_dynxeq_error\n"),
                            _ => out.push_str("    call hbc_dyncmp_ne_error\n"),
                        }
                    }
                    CmpOp::Lt => out.push_str(&format!("    test %rax, %rax\n    js {}\n", true_label)),
                    CmpOp::Gt => out.push_str(&format!("    test %rax, %rax\n    jg {}\n", true_label)),
                    CmpOp::Le => out.push_str(&format!("    test %rax, %rax\n    jle {}\n", true_label)),
                    CmpOp::Ge => out.push_str(&format!("    test %rax, %rax\n    jns {}\n", true_label)),
                    _ => unreachable!("CmpOp variants"),
                }
                out.push_str(&format!(".Ldye{}:\n", lid));
            } else {
                // D4 DBF decimal comparisons: with DBF active, a Dyn
                // operand over numeric mixes (I64/F64/Dyn, checked in
                // analysis) boxes BOTH operands as Dyn cells and
                // dispatches through the hooked helpers (hbc_dyn_eq /
                // hbc_dynxeq_dd / hbc_dynxcmp): field tags 11/12 and
                // float tag 5 route to hrdbf_app_equal/compare, which
                // widen numerics and compare BY VALUE (test6 oracle).
                // Boxing mirrors the D3 arithmetic path: Dyn as-is;
                // I64 -> tag 0; F64 -> legacy inline float cell (tag
                // 5|(dec<<8), payload the IEEE-754 bits). Runtime NIL
                // and string casillas fall through the hooks to the
                // helpers' original logic, identical to the paths below.
                let ord_op = !matches!(op, CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq);
                if (DBF_USED.with(|v| v.get()) || ta == Ty::F64 || tb == Ty::F64 || (ord_op && (ta == Ty::Dyn) != (tb == Ty::Dyn))
                    || ((ta == Ty::Date) != (tb == Ty::Date) && (ta == Ty::Dyn || tb == Ty::Dyn)))
                    && matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn | Ty::Date)
                    && matches!(tb, Ty::I64 | Ty::F64 | Ty::Dyn | Ty::Date)
                    && !(ta == Ty::Date && tb == Ty::Date)
                {
                    if ta == Ty::F64 {
                        cg_f64_load(a, env, sigs, strs, out, target);
                        out.push_str("    movq %xmm0, %rdx\n    mov %rdi, %rax\n    and $65535, %eax\n    shl $8, %rax\n    or $5, %al\n");
                    } else {
                        cg_expr(a, env, sigs, strs, out, target);
                        // TYPES-6: a static Date boxes as a tag-11 cell so the
                        // comparison helpers can mix it with a timestamp Dyn.
                        if ta == Ty::Date { out.push_str("    mov %rax, %rdx\n    mov $11, %eax\n"); }
                        else if ta != Ty::Dyn { out.push_str("    mov %rax, %rdx\n    xor %eax, %eax\n"); }
                    }
                    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    if tb == Ty::F64 {
                        cg_f64_load(b, env, sigs, strs, out, target);
                        out.push_str("    movq %xmm0, %r8\n    mov %rdi, %rcx\n    and $65535, %ecx\n    shl $8, %rcx\n    or $5, %cl\n");
                    } else {
                        cg_expr(b, env, sigs, strs, out, target);
                        if tb == Ty::Dyn { out.push_str("    mov %rax, %rcx\n    mov %rdx, %r8\n"); }
                        else if tb == Ty::Date { out.push_str("    mov %rax, %r8\n    mov $11, %ecx\n"); }
                        else { out.push_str("    mov %rax, %r8\n    xor %ecx, %ecx\n"); }
                    }
                    out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $32, %rsp\n");
                    match op {
                        CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq => {
                            match op {
                                CmpOp::EqEq if shared_local::active() => out.push_str("    call hbc_sarr_exact_guard\n"),
                            CmpOp::EqEq => out.push_str("    call hbc_dynxeq_dd\n"),
                                CmpOp::Eq if shared_local::active() => out.push_str("    call hbc_sarr_equal_guard\n"),
                                CmpOp::Ne if shared_local::active() => out.push_str("    call hbc_sarr_unequal_guard\n"),
                                _ => out.push_str("    call hbc_dyn_eq\n"),
                            }
                            out.push_str("    test %rax, %rax\n");
                            let j = match op { CmpOp::Eq | CmpOp::EqEq => "jnz", _ => "jz" };
                            out.push_str(&format!("    {} {}\n", j, true_label));
                        }
                        _ => {
                            let sel = match op { CmpOp::Lt => 1, CmpOp::Gt => 2, CmpOp::Le => 3, CmpOp::Ge => 4, _ => unreachable!("CmpOp variants") };
                            // TYPES-6: timestamp-active programs get the patched ordering helper too (tag-17 mixes).
                            let cmph = if DBF_USED.with(|v| v.get()) || timestamp::active() { "hbc_dynxcmp" } else { "hbc_dynxcmp_n" };
                            if shared_local::active(){out.push_str(&format!("    mov ${sel}, %r9d\n    cmp $16, %rax\n    je hbc_sarr_order_error\n    cmp $16, %rcx\n    je hbc_sarr_order_error\n"));}
                            out.push_str(&format!("    mov ${}, %r9d\n    call {}\n    test %rax, %rax\n", sel, cmph));
                            let j = match op { CmpOp::Lt => "js", CmpOp::Le => "jle", CmpOp::Gt => "jg", CmpOp::Ge => "jns", _ => unreachable!() };
                            out.push_str(&format!("    {} {}\n", j, true_label));
                        }
                    }
                } else {
                match op {
                    CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq => {
                        // Tag-dispatch equality: NIL = NIL is .T., NIL
                        // against a payload is .F., payloads compare
                        // by hbc_dyn_eq: strings by content with the
                        // prefix rule (hk145), string x integer a clean
                        // named exit 1 (hk146), NIL x any payload .F.
                        // (n1-n3/hk147). For `==` against NIL
                        // the answers coincide with `=` (hk128/hk129);
                        // between two non-NIL casillas `==` dispatches
                        // deeper (hbc_dynxeq_dd: strings by exact
                        // content - hk132/hk133, numbers by value -
                        // hk138, mixed number x string is the BASE/1070
                        // registered failure mode - hk139/hk139b/
                        // hk139c).
                        cg_expr(a, env, sigs, strs, out, target);
                        if ta == Ty::I64 { cg_i64_tagged(out); }
                        if ta == Ty::Bool { out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n"); }
                        match target {
                            Target::Linux => out.push_str("    push %rax\n    push %rdx\n"),
                            Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"),
                        }
                        cg_expr(b, env, sigs, strs, out, target);
                        if tb == Ty::I64 { cg_i64_tagged(out); }
                        if tb == Ty::Bool { out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n"); }
                        out.push_str("    mov %rax, %rcx\n    mov %rdx, %r8\n");
                        match target {
                            Target::Linux => out.push_str("    pop %rdx\n    pop %rax\n"),
                            Target::Windows => out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"),
                        }
                        match op {
                            CmpOp::EqEq if shared_local::active() => out.push_str("    call hbc_sarr_exact_guard\n"),
                            CmpOp::EqEq => out.push_str("    call hbc_dynxeq_dd\n"),
                            CmpOp::Eq if shared_local::active() => out.push_str("    call hbc_sarr_equal_guard\n"),
                            CmpOp::Ne if shared_local::active() => out.push_str("    call hbc_sarr_unequal_guard\n"),
                            _ => out.push_str("    call hbc_dyn_eq\n"),
                        }
                        out.push_str("    test %rax, %rax\n");
                        let j = match op { CmpOp::Eq | CmpOp::EqEq => "jnz", _ => "jz" };
                        out.push_str(&format!("    {} {}\n", j, true_label));
                    }
                    _ if ta == Ty::Dyn && tb == Ty::Dyn => {
                        // Ordering between two Dyn casillas: tag dispatch
                        // in hbc_dynxcmp (hk148: int x int numeric, string
                        // x string byte-wise over the right operand's
                        // length; hk149-hk152: string x integer is the
                        // per-operator BASE/1073-1076 clean named exit 1;
                        // NIL is the registered type error).
                        cg_expr(a, env, sigs, strs, out, target);
                        match target {
                            Target::Linux => out.push_str("    push %rax\n    push %rdx\n"),
                            Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"),
                        }
                        cg_expr(b, env, sigs, strs, out, target);
                        out.push_str("    mov %rax, %rcx\n    mov %rdx, %r8\n");
                        match target {
                            Target::Linux => out.push_str("    pop %rdx\n    pop %rax\n"),
                            Target::Windows => out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"),
                        }
                        let sel = match op { CmpOp::Lt => 1, CmpOp::Gt => 2, CmpOp::Le => 3, CmpOp::Ge => 4, _ => unreachable!("CmpOp variants") };
                        if shared_local::active(){out.push_str(&format!("    mov ${sel}, %r9d\n    cmp $16, %rax\n    je hbc_sarr_order_error\n    cmp $16, %rcx\n    je hbc_sarr_order_error\n"));}
                        out.push_str(&format!("    mov ${}, %r9d\n    call hbc_dynxcmp\n    test %rax, %rax\n", sel));
                        let j = match op { CmpOp::Lt => "js", CmpOp::Le => "jle", CmpOp::Gt => "jg", CmpOp::Ge => "jns", _ => unreachable!() };
                        out.push_str(&format!("    {} {}\n", j, true_label));
                    }
                    _ => {
                        // Ordering: NIL in an ordering comparison is a
                        // Harbour type error; extraction raises it (clean
                        // exit 1, registered failure mode).
                        cg_expr(a, env, sigs, strs, out, target);
                        if ta == Ty::Dyn {
                            if shared_local::active(){let sel=match op{CmpOp::Lt=>1,CmpOp::Gt=>2,CmpOp::Le=>3,CmpOp::Ge=>4,_=>unreachable!()};out.push_str(&format!("    mov ${sel}, %r9d\n    cmp $16, %rax\n    je hbc_sarr_order_error\n"));}
                            out.push_str("    call hbc_dyn_to_i64\n");
                        }
                        match target {
                            Target::Linux => out.push_str("    push %rax\n"),
                            Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"),
                        }
                        cg_expr(b, env, sigs, strs, out, target);
                        if tb == Ty::Dyn {
                            if shared_local::active(){let sel=match op{CmpOp::Lt=>1,CmpOp::Gt=>2,CmpOp::Le=>3,CmpOp::Ge=>4,_=>unreachable!()};out.push_str(&format!("    mov ${sel}, %r9d\n    cmp $16, %rax\n    je hbc_sarr_order_error\n"));}
                            out.push_str("    call hbc_dyn_to_i64\n");
                        }
                        match target {
                            Target::Linux => out.push_str("    pop %rcx\n"),
                            Target::Windows => out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n"),
                        }
                        out.push_str("    cmp %rax, %rcx\n");
                        let j = match op {
                            CmpOp::Lt => "jl", CmpOp::Le => "jle", CmpOp::Gt => "jg",
                            CmpOp::Ge => "jge", _ => unreachable!(),
                        };
                        out.push_str(&format!("    {} {}\n", j, true_label));
                    }
                }
                }
            }
        }
        Expr::Cmp(op, a, b) if matches!(expr_ty::expr_ty(a, env, sigs), Ty::Str | Ty::StrOwn)
            && matches!(expr_ty::expr_ty(b, env, sigs), Ty::Str | Ty::StrOwn) => {
            // String equality/inequality: byte-compare via hbc_str_eq.
            // The lhs (ptr,len) pair is saved while the rhs is evaluated;
            // the comparison borrows both operands (no move). Owned
            // temporaries (reads like keys[i]) are freed AFTER the call,
            // with the result preserved across the frees.
            let a_tmp = expr_ty::expr_ty(a, env, sigs) == Ty::StrOwn && !matches!(&**a, Expr::Var(_));
            let b_tmp = expr_ty::expr_ty(b, env, sigs) == Ty::StrOwn && !matches!(&**b, Expr::Var(_));
            cg_value::cg_value(a, env, sigs, strs, out, target);
            match target {
                Target::Linux => out.push_str("    push %rax\n    push %rdx\n"),
                Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"),
            }
            cg_value::cg_value(b, env, sigs, strs, out, target);
            out.push_str("    mov %rax, %rcx\n    mov %rdx, %r8\n");
            match target {
                Target::Linux => out.push_str("    pop %rdx\n    pop %rax\n"),
                Target::Windows => out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"),
            }
            if a_tmp || b_tmp {
                // Stack above the compare (top first): result slot, then
                // the b-temp pointer, then the a-temp pointer.
                let nt = a_tmp as usize + b_tmp as usize;
                out.push_str("    sub $16, %rsp\n");
                if b_tmp { out.push_str("    sub $16, %rsp\n    mov %rcx, (%rsp)\n"); }
                if a_tmp { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"); }
                match op {
                    CmpOp::Eq | CmpOp::Ne => { out.push_str("    call hbc_str_eq\n"); }
                    CmpOp::EqEq => { out.push_str("    call hbc_str_xeq\n"); }
                    CmpOp::Contains => { cg_str_contains::cg_str_contains(out, fresh_lbl()); }
                    _ => { out.push_str("    call hbc_str_cmp\n"); }
                }
                out.push_str(&format!("    mov %rax, {}(%rsp)\n", 16 * nt));
                if a_tmp { out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n", 16 * (b_tmp as usize))); }
                if b_tmp { out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n"); }
                out.push_str(&format!("    mov {}(%rsp), %rax\n    add ${}, %rsp\n", 16 * nt, 16 * (nt + 1)));
            }
            if !a_tmp && !b_tmp && !matches!(op, CmpOp::Contains) {
                // Borrowed operands: word-wise inline compare, same
                // semantics as the helpers, no call (cg_str_cmp_inline
                // emits the jump to true_label itself).
                cg_str_cmp_inline::cg_str_cmp_inline(out, fresh_lbl(), op, true_label);
            } else {
            let j = match op {
                CmpOp::Eq | CmpOp::Ne | CmpOp::EqEq => {
                    if !a_tmp && !b_tmp {
                        match op {
                            CmpOp::EqEq => out.push_str("    call hbc_str_xeq\n"),
                            _ => out.push_str("    call hbc_str_eq\n"),
                        }
                    }
                    out.push_str("    test %rax, %rax\n");
                    match op { CmpOp::Eq | CmpOp::EqEq => "jnz", _ => "jz" }
                }
                CmpOp::Contains => {
                    if !a_tmp && !b_tmp {
                        cg_str_contains::cg_str_contains(out, fresh_lbl());
                    }
                    // Temporary cleanup changes flags. Branch on the saved
                    // boolean result, not ADD-rsp flags left by cleanup.
                    out.push_str("    test %rax, %rax\n");
                    "jnz"
                }
                _ => {
                    // hbc_str_cmp returns -1, 0 or 1 (byte-wise, like memcmp)
                    if !a_tmp && !b_tmp { out.push_str("    call hbc_str_cmp\n"); }
                    out.push_str("    cmp $0, %rax\n");
                    match op {
                        CmpOp::Lt => "jl", CmpOp::Le => "jle",
                        CmpOp::Gt => "jg", CmpOp::Ge => "jge",
                        _ => unreachable!(),
                    }
                }
            };
            out.push_str(&format!("    {} {}\n", j, true_label));
            }
        }
        Expr::Cmp(op, a, b) if matches!(op, CmpOp::EqEq)
            && matches!(expr_ty::expr_ty(a, env, sigs), Ty::DArr | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::Hash)
            && expr_ty::expr_ty(a, env, sigs) == expr_ty::expr_ty(b, env, sigs) => {
            // hk126/hk130/hk135: dynamic array identity at every
            // implemented depth; hk134: hash identity. The frame slot holds the heap pointer
            // and that pointer IS the identity: a==a .T., a==b .F. even
            // with equal contents. The checker restricts both operands
            // to variables, so the loads borrow - no move, no free.
            // Target-independent instructions (first qword of the slot).
            if let (Expr::Var(x), Expr::Var(y)) = (&**a, &**b) {
                let vx = env.iter().rev().find(|v| v.name == *x).expect("checked");
                let vy = env.iter().rev().find(|v| v.name == *y).expect("checked");
                out.push_str(&format!("    mov -{}(%rbp), %rax\n", vx.off));
                out.push_str(&format!("    cmp -{}(%rbp), %rax\n", vy.off));
                out.push_str(&format!("    je {}\n", true_label));
            } else {
                unreachable!("checker restricts `==` on arrays to variables");
            }
        }
        Expr::Cmp(op,a,b) if expr_ty::expr_ty(a,env,sigs)==Ty::NumLocal || expr_ty::expr_ty(b,env,sigs)==Ty::NumLocal => {
            let (aa,bb,ee)=num_temps(a,b,env,sigs,strs,out,target);let l=fresh_lbl();let d=fresh_lbl();
            let ex=Expr::Cmp(*op,Box::new(Expr::Var(aa.name.clone())),Box::new(Expr::Var(bb.name.clone())));
            out.push_str(&format!("    mov -{}(%rbp), %rdx\n    or -{}(%rbp), %rdx\n    cmp $1, %rdx\n    ja .Lncmpfloat{}\n",aa.off-8,bb.off-8,l));
            let mut ii=ee.clone();for v in ii.iter_mut().rev().take(2){v.ty=Ty::I64;}
            cg_cond_jump(&ex,&ii,sigs,strs,out,target,true_label);out.push_str(&format!("    jmp .Lncmpdone{}\n.Lncmpfloat{}:\n",d,l));
            for v in [&aa,&bb] {let skip=fresh_lbl();out.push_str(&format!("    cmpq $1, -{}(%rbp)\n    ja .Lncmpskip{}\n    mov -{}(%rbp), %rax\n    cvtsi2sd %rax, %xmm0\n    movsd %xmm0, -{}(%rbp)\n    movq $655360, -{}(%rbp)\n.Lncmpskip{}:\n",v.off-8,skip,v.off,v.off,v.off-8,skip));}
            let mut ff=ee;for v in ff.iter_mut().rev().take(2){v.ty=Ty::F64;}
            cg_cond_jump(&ex,&ff,sigs,strs,out,target,true_label);out.push_str(&format!(".Lncmpdone{}:\n",d));
        }
        Expr::Cmp(op, a, b) if expr_ty::expr_ty(a, env, sigs) == Ty::F64 || expr_ty::expr_ty(b, env, sigs) == Ty::F64 => {
            // Float comparison (oracles hk280/hk296/hk300): IEEE value
            // compare, integer operands converted with cvtsi2sd (2^53+1
            // rounds and compares .T. against 9007199254740992.0).
            // ucomisd treats NaN (reachable via inf-inf, hk299) as
            // unordered: CF=ZF=PF=1. Harbour's C operators answer .F.
            // for =,<,<=,>,>= and .T. for # on an unordered pair; the
            // setnp/setp guards below reproduce exactly that (> and >=
            // need no guard: the unordered CF=1 already answers .F.).
            // A scalar-slot rhs (an F64 or I64 local: slot loads and
            // cvtsi2sd only, no call and no %xmm1 clobber - the same
            // verified set as the float +,-,* shuffle) lets the lhs stay
            // in %xmm1 and skips the 16-byte stack round-trip. The
            // ucomisd operand order is unchanged (lhs in %xmm1).
            let scalar_slot_rhs = matches!(&**b, Expr::Var(_))
                && matches!(expr_ty::expr_ty(b, env, sigs), Ty::F64 | Ty::I64);
            cg_f64_operand(a, env, sigs, strs, out, target);
            if scalar_slot_rhs {
                out.push_str("    movsd %xmm0, %xmm1\n");
                cg_f64_operand(b, env, sigs, strs, out, target);
                out.push_str("    ucomisd %xmm0, %xmm1\n");
            } else {
                out.push_str("    sub $16, %rsp\n    movsd %xmm0, (%rsp)\n");
                cg_f64_operand(b, env, sigs, strs, out, target);
                out.push_str("    movsd (%rsp), %xmm1\n    add $16, %rsp\n    ucomisd %xmm0, %xmm1\n");
            }
            match op {
                CmpOp::Eq | CmpOp::EqEq => out.push_str(&format!("    sete %al\n    setnp %cl\n    and %cl, %al\n    test %al, %al\n    jnz {}\n", true_label)),
                CmpOp::Ne => out.push_str(&format!("    setne %al\n    setp %cl\n    or %cl, %al\n    test %al, %al\n    jnz {}\n", true_label)),
                CmpOp::Lt => out.push_str(&format!("    setb %al\n    setnp %cl\n    and %cl, %al\n    test %al, %al\n    jnz {}\n", true_label)),
                CmpOp::Le => out.push_str(&format!("    setbe %al\n    setnp %cl\n    and %cl, %al\n    test %al, %al\n    jnz {}\n", true_label)),
                CmpOp::Gt => out.push_str(&format!("    seta %al\n    test %al, %al\n    jnz {}\n", true_label)),
                CmpOp::Ge => out.push_str(&format!("    setae %al\n    test %al, %al\n    jnz {}\n", true_label)),
                CmpOp::Contains => unreachable!("the checker gates `$` to strings; the string arm handles it"),
            }
        }
        Expr::Cmp(op, a, b) => {
            let j = match op {
                CmpOp::Lt => "jl", CmpOp::Le => "jle", CmpOp::Gt => "jg",
                CmpOp::Ge => "jge", CmpOp::Eq => "je", CmpOp::Ne => "jne",
                // Integer `==` compares like `=` (hk124).
                CmpOp::EqEq => "je",
                CmpOp::Contains => unreachable!("the checker gates `$` to strings; the string arm handles it"),
            };
            // Immediate rhs: a literal in imm32 range compares in place.
            // `cmp $imm, %rax` computes lhs-rhs exactly like the generic
            // `cmp %rax, %rcx` with rcx=lhs below, so the same jump table
            // applies; a literal has no side effects to preserve. Only
            // scalar operands reach this arm (Str/Dyn/F64/NumLocal/array
            // arms above). A scalar-slot local rhs (one bare slot load,
            // no call and no %rcx clobber) moves the lhs to %rcx and
            // skips the push/pop stack round-trip.
            let imm_rhs = if let Expr::Int(v) = &**b {
                v.parse::<i64>().ok().filter(|x| *x >= i32::MIN as i64 && *x <= i32::MAX as i64)
            } else {
                None
            };
            let scalar_slot_rhs = matches!(&**b, Expr::Var(_))
                && matches!(expr_ty::expr_ty(b, env, sigs), Ty::I64 | Ty::Bool | Ty::Date);
            if let Some(imm) = imm_rhs {
                cg_expr(a, env, sigs, strs, out, target);
                out.push_str(&format!("    cmp ${}, %rax\n    {} {}\n", imm, j, true_label));
                return;
            }
            if scalar_slot_rhs {
                cg_expr(a, env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rcx\n");
                cg_expr(b, env, sigs, strs, out, target);
                out.push_str(&format!("    cmp %rax, %rcx\n    {} {}\n", j, true_label));
                return;
            }
            cg_expr(a, env, sigs, strs, out, target);
            match target {
                Target::Linux => out.push_str("    push %rax\n"),
                Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"),
            }
            cg_expr(b, env, sigs, strs, out, target);
            match target {
                Target::Linux => out.push_str("    pop %rcx\n"),
                Target::Windows => out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n"),
            }
            out.push_str("    cmp %rax, %rcx\n");
            out.push_str(&format!("    {} {}\n", j, true_label));
        }
        _ => {
            // A logical VALUE as the condition (literal, variable or call
            // returning one - hk197/hk204): 0/1 in %rax. Comparisons
            // never reach here (the arms above cover every shape the
            // checker accepts). A Dyn condition materializes first: only
            // a logical cell is valid - NIL (hk266), an integer (hk267)
            // or a string is Harbour's type error (registered clean
            // exit 1; the dialog cannot be probed headless).
            cg_expr(cond, env, sigs, strs, out, target);
            if expr_ty::expr_ty(cond, env, sigs) == Ty::Dyn {
                out.push_str("    call hbc_dyn_to_log\n");
            }
            out.push_str(&format!("    test %rax, %rax\n    jnz {}\n", true_label));
        }
    }
}
