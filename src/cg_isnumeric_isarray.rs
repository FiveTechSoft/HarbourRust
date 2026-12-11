// The hb_isnumeric/hb_isarray `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 81 (2026-12-08). Split of src/hbc.rs,
// same method as rounds 14-80: the code moved verbatim, comments
// included. This is the single 167-line guarded arm, old hbc.rs lines
// 15780-15946: `HB_ISNUMERIC(x)` = (tag == 0) on scalar Dyn casillas,
// .F. on child-array casillas; `HB_ISARRAY(x)` = (tag == 6) on scalar
// casillas, (ptr != 0) on child-array casillas. Static types classify
// at compile time; Dyn variables dispatch on the runtime tag word
// (numeric also admits heap-float kind 5). Index arguments evaluate
// once with their effects, bounds-checked exactly like ValType
// (`hbc_bound_error` on a miss). The arm carries the
// DECIMAL_LOCAL_PROFILE early exit, the shared-local atail/Index2-4
// fast paths, and the two closures `konst` and `classify_tag`.
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate81/audit81.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (124 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arms are `@dynchain`/`@dynchain_d`
// (disjoint ids), the dbf-result dispatcher (dbf names), `iif`, and
// `hb_isstring` -- all disjoint from `hb_isnumeric`/`hb_isarray`, and
// no other dispatcher `handles` mentions these names. The 6 `return`s
// are equivalent in the dispatcher: the match IS the last statement of
// `cg_expr_inner` (closes at old line 16767, function at 16768, nothing
// after), so returning from the dispatcher ends the arm and returns
// from `cg_expr_inner` at the same point (round-74 lesson). No
// `break`/`continue`; brace balance 35/35; no nested fns; two closures
// (`konst`, `classify_tag`) move verbatim inside the dispatcher --
// `konst`'s parameter `out` shadows the dispatcher parameter of the
// same name, which is fine. Free identifiers all resolve via `super::`:
// fns `cg_aview_cell`, `cg_expr`, `cg_sarr_root`, `cg_value`, `is_sarr`
// (private fns of hbc.rs, visible to its child modules); re-export
// `is_builtin`; module `shared_local`; const `INTERNAL_VALTYPE`;
// thread-locals `DBF_USED`, `DECIMAL_LOCAL_PROFILE`,
// `ENUM_ARRBASE_USED`, `MACRO_CONTEXT`; types `CgLocal`, `Expr`, `Sig`,
// `Target`, `Ty`. Forced deviations from the usual dispatcher shape:
// (a) the arm is guarded, so the guard moves into `handles(id: &str)`
// (round-78 lesson): `is_builtin(id, "hb_isnumeric") ||
// is_builtin(id, "hb_isarray")`, unparenthesised (round-54 lesson).
// No final `unreachable!` arm is needed -- the match keeps its
// round-75 final `Expr::Call(_, _) => unreachable!(...)` arm. The
// dispatch arm sits exactly where the arm stood (after `hb_isstring`,
// before `valtype`), so guard order is unchanged.
// (b) the dispatcher takes `id: &str` (not `&String`): the body uses
// `id` exactly once, unshadowed, as `is_builtin(id, "hb_isnumeric")`,
// and `is_builtin` takes `&str`; the body never clones `id` into a
// `String`, so the round-75 `&String` lesson does not apply. `args`
// keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
// (c) `id` IS used in the body, so the parameter keeps its name -- no
// `_id` rename (round-74 lesson does not apply).
// (d) the body uses bare `e` zero times, so the dispatcher needs NO
// extra `e` parameter (round-77 lesson checked and not applicable).
// (e) multiline string literals: 57 string-continuation lines, all at
// indent 0 or 4 (asm text and `");` closers, e.g. the `konst` /
// `classify_tag` bodies and the `format!` bounds checks). The dedent
// strips 8 spaces ONLY from lines starting with 12 spaces; the
// continuation lines stay verbatim (round-79 lesson), and the move
// script asserts no blank-in-clean line at indent >= 12 is anything
// but a comment. The inverse check below proves 0 lines different.
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner).
//
use super::{cg_aview_cell, cg_expr, cg_sarr_root, cg_value, is_builtin, is_sarr, shared_local, DBF_USED, DECIMAL_LOCAL_PROFILE, ENUM_ARRBASE_USED, INTERNAL_VALTYPE, MACRO_CONTEXT, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `hb_isnumeric` or `hb_isarray`. Positional: the
/// dispatcher must stay exactly where the arm stood (after `hb_isstring`,
/// before `valtype`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray")
}

/// Codegen for `HB_ISNUMERIC` / `HB_ISARRAY`: the moved arm, verbatim.
pub(crate) fn cg_isnumeric_isarray_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // ains piece 1b: HB_ISNUMERIC = (tag == 0) on scalar Dyn
    // casillas, .F. on child-array casillas; HB_ISARRAY =
    // (tag == 6) on scalar casillas, (ptr != 0) on child-array
    // casillas. Static types classify at compile time. Index
    // arguments evaluate once with their effects, bounds-checked
    // exactly like ValType (hbc_bound_error on a miss). Borrows.
    let want_num = is_builtin(id, "hb_isnumeric");
    if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&shared_local::literal(&args[0]){out.push_str(if want_num{"    xor %eax, %eax\n"}else{"    mov $1, %eax\n"});return;}
    if shared_local::active()&&matches!(&args[0],Expr::Call(c,aa)if is_builtin(c,"atail")&&matches!(aa.as_slice(),[Expr::Var(v)]if shared_local::current(v))){
        let vt=Expr::Call(INTERNAL_VALTYPE.to_string(),args.clone());cg_expr(&vt,env,sigs,strs,out,target);
        out.push_str(if want_num{"    cmpb $78, (%rax)\n    sete %al\n    movzbq %al, %rax\n"}else{"    cmpb $65, (%rax)\n    sete %al\n    movzbq %al, %rax\n"});return;
    }
    let konst = |out: &mut String, b: bool| out.push_str(if b { "    mov $1, %rax
" } else { "    xor %eax, %eax
" });
    let classify_tag = |out: &mut String, want_num: bool| {
        // %r10 = tag word; result in %rax as Bool (1/0)
        if want_num {
            out.push_str("    xor %eax, %eax
    @HBC_TAG_KIND@test %r10, %r10@HBC_TAG_END@
    sete %al
    @HBC_TAG_KIND@cmp $9, %r10@HBC_TAG_END@
    sete %ah
    or %ah, %al
    movzbq %al, %rax
");
            if DBF_USED.with(|v|v.get()){out.push_str("    cmpb $12, %r10b\n    sete %dl\n    or %dl, %al\n    movzbq %al, %rax\n");}
        } else {
            out.push_str("    xor %eax, %eax
    @HBC_TAG_KIND@cmp $6, %r10@HBC_TAG_END@
    sete %al
    @HBC_TAG_KIND@cmp $8, %r10@HBC_TAG_END@
    sete %ah
    or %ah, %al
    @HBC_TAG_KIND@cmp $16, %r10@HBC_TAG_END@
    sete %cl
    or %cl, %al
");
            if ENUM_ARRBASE_USED.with(|v|v.get()) { out.push_str("    @HBC_TAG_KIND@cmp $18, %r10@HBC_TAG_END@\n    sete %cl\n    or %cl, %al\n    @HBC_TAG_KIND@cmp $19, %r10@HBC_TAG_END@\n    sete %cl\n    or %cl, %al\n"); }
            out.push_str("    movzbq %al, %rax
");
        }
    };
    if shared_local::active()&&matches!(&args[0],Expr::Index2(v,..)|Expr::Index3(v,..)|Expr::Index4(v,..)if shared_local::current(v)&&env.iter().any(|x|x.name==*v&&x.ty==Ty::Dyn)){
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);out.push_str("    mov %rax, %r10\n");classify_tag(out,want_num);
        if want_num{out.push_str("    cmpb $5, %r10b\n    sete %dl\n    or %dl, %al\n    movzbq %al, %rax\n");}return;
    }
    match &args[0] {
        Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) => konst(out, want_num),
        Expr::Str(_) | Expr::Nil | Expr::Log(_) => konst(out, false),
        Expr::Var(v) => {
            let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
            match var.ty {
                Ty::I64 | Ty::F64 | Ty::RefI64 => konst(out, want_num),
                // A typed date is neither numeric nor an array
                // (oracle: HB_ISNUMERIC/HB_ISARRAY of a date are
                // both .F.).
                Ty::Bool | Ty::Str | Ty::StrOwn | Ty::Date => konst(out, false),
                Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::DArrRef | Ty::DArrRef2 | Ty::DArrDyn | Ty::AView | Ty::Arr(_) => konst(out, !want_num),
                // ains P2 stage 1: a Dyn variable dispatches on
                // its runtime tag word. Numeric also includes heap float
                // kind5; this extension is local to a Dyn variable,
                // leaving the existing indexed-cell route unchanged.
                Ty::Dyn => {
                    out.push_str(&format!("    mov -{}(%rbp), %r10\n", var.off));
                    classify_tag(out, want_num);
                    if want_num {
                        out.push_str("    cmpb $5, %r10b\n    sete %dl\n    or %dl, %al\n    movzbq %al, %rax\n");
                    }
                }
                Ty::RefDyn => {
                    out.push_str(&format!("    mov -{}(%rbp), %r10\n    mov (%r10), %r10\n", var.off));
                    classify_tag(out, want_num);
                }
                _ => unreachable!("checked"),
            }
        }
        Expr::Index(v, ie) => {
            let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
            if shared_local::active()&&shared_local::current(v)&&var.ty==Ty::Dyn {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);out.push_str("    mov %rax, %r10\n");classify_tag(out,want_num);
                if want_num{out.push_str("    cmpb $5, %r10b\n    sete %dl\n    or %dl, %al\n    movzbq %al, %rax\n");}return;
            }
            if var.ty == Ty::RefDyn {
                cg_expr(&args[0], env, sigs, strs, out, target);
                out.push_str("    mov %rax, %r10\n");
                classify_tag(out, want_num);
                return;
            }
            if var.ty==Ty::AView {
                cg_aview_cell(var,ie,env,sigs,strs,out,target);
                out.push_str("    mov %rax, %r10\n");
                classify_tag(out,want_num);
                return;
            }
            cg_expr(ie, env, sigs, strs, out, target);
            match var.ty {
                Ty::DArr | Ty::DArrS | Ty::DArrDyn => {
                    out.push_str(&format!("    cmp $1, %rax
    jl 70f
    cmp -{}(%rbp), %rax
    jg 70f
", var.off - 8));
                    out.push_str(&format!("    mov -{}(%rbp), %r11
", var.off));
                    out.push_str("    dec %rax
    shl $4, %rax
    add %r11, %rax
    mov (%rax), %r10
    jmp 71f
70:
    call hbc_bound_error
71:
");
                    classify_tag(out, want_num);
                }
                Ty::DArr2 | Ty::DArr4 => {
                    out.push_str(&format!("    cmp $1, %rax
    jl 70f
    cmp -{}(%rbp), %rax
    jg 70f
", var.off - 8));
                    out.push_str(&format!("    mov -{}(%rbp), %r11
", var.off));
                    out.push_str("    dec %rax
    shl $4, %rax
    add %r11, %rax
    mov (%rax), %r10
    jmp 71f
70:
    call hbc_bound_error
71:
");
                    if want_num {
                        out.push_str("    xor %eax, %eax
");
                    } else {
                        out.push_str("    xor %eax, %eax
    test %r10, %r10
    setne %al
");
                    }
                }
                Ty::Dyn => {
                    // S4: cell of a Dyn-held array; dispatch on
                    // the root tag (8 = DArrDyn layout, 16 =
                    // shared module array layout), then classify
                    // the cell tag like any other Dyn value.
                    if is_sarr(v) {
                        // S4 review 1: canonical casilla, never
                        // the stale frame copy - a callee rebuild
                        // must be visible here (probe pR1b).
                        cg_sarr_root(v, var.off, "%r11", out);
                        out.push_str("    cmp $1, %rax\n    jl 70f\n    cmp (%r11), %rax\n    jg 70f\n    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    jmp 71f\n70:\n    call hbc_bound_error\n71:\n");
                    } else {
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    je 73f\n    @HBC_TAG_KIND@cmpq $16, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n    cmp $1, %rax\n    jl 70f\n    cmp (%r11), %rax\n    jg 70f\n    mov 24(%r11), %r11\n    jmp 74f\n73:\n    cmp $1, %rax\n    jl 70f\n    cmp -8(%r11), %rax\n    jg 70f\n74:\n", var.off - 8, var.off, var.off));
                    out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r10\n    jmp 71f\n70:\n    call hbc_bound_error\n71:\n");
                    }
                    classify_tag(out, want_num);
                }
                _ => unreachable!("checked"),
            }
        }
        _ => unreachable!("checked"),
    }
}
