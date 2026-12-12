// The `substr` `Expr::Call` cluster of `cg_expr_inner`, extracted
// from hbc.rs in round 84 (2026-12-08). Split of src/hbc.rs, same method
// as rounds 14-83: the code moved verbatim, comments included. This is
// the Dyn one-liner L15826 plus the single 70-line guarded arm
// L15827-15896 (the round-83 note said "70 lines + one-liner", confirmed
// by ~/workspace/hr-gate84/audit84.py; the cluster is 71 lines total):
// `SubStr(x, n [, m])` returns an OWNED string: the source is snapshotted
// before later arguments can mutate/reassign its owner (PERF-1 skips the
// snapshot copy when no later argument can run code or assign), numeric
// arguments run once in source order, Dyn position/length goes through
// the tag dispatch with Harbour's catchable argument-error route, and
// literal-only numeric operands take the fast path without a snapshot.
// The Dyn first-argument case goes through `cg_dyn_substr`.
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate84/audit84.py): the cluster appears exactly once as
// top-level arms of the `cg_expr_inner` match (124 arms), so one dispatch
// arm placed exactly where the Dyn one-liner stood preserves match order
// exactly; the only earlier `Expr::Call` arms are `@dynchain`/
// `@dynchain_d` (disjoint ids), the dbf-result dispatcher (dbf names),
// `iif`, the round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the
// `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs` (Dyn),
// `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64)
// and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher and the
// `str`/`hb_ntos` arm -- all disjoint from `substr`, and no other
// dispatcher `handles` mentions this name (the `substr` mentions in
// data_tables.rs, pin_params.rs and elsewhere are other functions, not
// this match). 1 `return` (L15869, inside the Dyn-args branch), 0
// `break`/`continue`; brace balance 30/30; no nested fns; no closure
// lets. The match IS the last statement of the function (it closes
// L16561, the fn L16562), so the `return;` inside the moved body returns
// from the dispatcher instead of from `cg_expr_inner` with identical
// effect (round-54 lesson). The 15 lines the scanner blanks are all `//`
// comments, not multiline string-literal continuations, so no round-79
// dedent hazard: every body line starts with >= 12 spaces.
// Free identifiers all resolve via `super::`: fns `cg_dyn_substr`,
// `cg_dyn_count_or_zero`, `cg_expr`, `cg_value`, `expr_has_call`,
// `expr_ty`, `fresh_lbl` (private fns of hbc.rs, visible to its child
// modules); re-exports `is_builtin` (hbc.rs L91
// `pub(crate) use builtin_names::{...}`) and `visit_expr_ref` (hbc.rs
// L82 `pub(crate) use visit::{...}`); types `CgLocal`, `Expr`, `Sig`,
// `Target`, `Ty` (enum variants resolve through them); `format!`/
// `matches!` are std macros.
// Forced deviations from the usual dispatcher shape:
// (a) the cluster is two arms: the Dyn one-liner must precede the main
// arm, so the dispatcher keeps that order internally -- `handles(id)`
// is just `is_builtin(id, "substr")` (the guard, unparenthesised,
// round-54/78 lesson) and the body opens with the Dyn branch
// (`cg_dyn_substr` + `return`), then the main arm verbatim. No final
// `unreachable!` arm is needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the Dyn one-liner stood (after the `str`/`hb_ntos`
// arm, before `padr`), so guard order is unchanged.
// (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
// parameter at all (round-74 lesson in its strongest form, as in rounds
// 82-83: an unused parameter would raise warnings 9 -> 10; omitting it
// keeps the build at 9 warnings with no rename). `args` keeps the exact
// bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` only as the `|e|` closure parameter (and
// its one use) on L15874, which shadows any outer `e` (round-80 lesson),
// so the dispatcher needs NO extra `e` parameter.
// (d) every body line starts with >= 12 spaces, so the dedent strips 8
// spaces from each line; there are no string-continuation lines to
// protect (round-79/81 lesson). The inverse check below proves 0 lines
// different for the main body; the Dyn branch line is checked literally.
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner).
//
use super::{cg_dyn_count_or_zero, cg_dyn_substr, cg_expr, cg_f64_load, cg_value, expr_has_call, expr_ty, fresh_lbl, is_builtin, visit_expr_ref, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `substr`. Positional: the dispatcher must
/// stay exactly where the Dyn one-liner stood (after the `str`/`hb_ntos`
/// arm, before `padr`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "substr")
}

fn emit_typed_bound(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if expr_ty::expr_ty(e, env, sigs) == Ty::F64 {
        cg_f64_load(e, env, sigs, strs, out, target);
        // Match the measured Linux x86-64 conversion: truncate towards
        // zero, with the signed minimum for unordered or out-of-range.
        out.push_str("    cvttsd2si %xmm0, %rax\n");
    } else {
        cg_expr(e, env, sigs, strs, out, target);
    }
}

/// Codegen for `SubStr`: the moved cluster, verbatim.
pub(crate) fn cg_substr_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn { cg_dyn_substr(args,env,sigs,strs,out,target); return; }
    // Snapshot the source before later arguments can mutate/reassign
    // its owner, matching Harbour's retained argument value. Numeric
    // arguments run once in source order. The result owns its copy.
    let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
    // PERF-1: when no later argument can run code or assign (no call,
    // no Set/Inc), nothing can change the source under the borrow, so
    // the whole-source snapshot copy is skipped; only the extracted
    // piece is copied (a 200 KB source was copied per call before).
    let mut no_snap = !temp;
    for x in &args[1..] { if expr_has_call(x) { no_snap = false; } visit_expr_ref(x, &mut |y| if matches!(y, Expr::Set(..) | Expr::Inc(..)) { no_snap = false; }); }
    let float_bound = args[1..].iter().any(|a| expr_ty::expr_ty(a, env, sigs) == Ty::F64);
    let unowned_float_source = float_bound && !temp;
    // A literal has static lifetime even when a bound calls user code.
    // For other typed float calls the checker admits only numeric leaves,
    // so a borrowed local cannot be changed by evaluating those bounds.
    if unowned_float_source { no_snap = true; }
    if args[1..].iter().any(|a|expr_ty::expr_ty(a,env,sigs)==Ty::Dyn) {
        // Dyn position/length: integers exact, floats truncate toward
        // zero (Harbour parity), a non-numeric is Harbour's catchable
        // argument error (the type-error route is sequence-aware).
        let k=fresh_lbl();
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        if no_snap { out.push_str("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n"); } else { out.push_str("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n"); }
        if temp { out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n"); }
        // Each numeric argument is extracted by its own type: a Dyn
        // needs the tag dispatch, a typed integer is the value itself.
        if expr_ty::expr_ty(&args[1],env,sigs)==Ty::Dyn {
            cg_dyn_count_or_zero(&args[1],env,sigs,strs,out,target);
        } else {
            cg_expr(&args[1],env,sigs,strs,out,target);
            out.push_str("    xor %ecx, %ecx\n");
        }
        out.push_str("    mov %rax, 24(%rsp)\n    mov %rcx, 40(%rsp)\n");
        if args.len()==3 {
            if expr_ty::expr_ty(&args[2],env,sigs)==Ty::Dyn {
                cg_dyn_count_or_zero(&args[2],env,sigs,strs,out,target);
            } else {
                cg_expr(&args[2],env,sigs,strs,out,target);
                out.push_str("    xor %ecx, %ecx\n");
            }
            out.push_str("    mov %rax, 32(%rsp)\n    mov %rcx, 48(%rsp)\n");
        } else {
            out.push_str("    movabs $9223372036854775807, %rax\n    mov %rax, 32(%rsp)\n    movq $0, 48(%rsp)\n");
        }
        let fz = if no_snap {""} else {"    mov 8(%rsp), %rdi\n    call hbc_freestr\n"};
        out.push_str(&format!("    mov 40(%rsp), %rax\n    or 48(%rsp), %rax\n    je .Lsubok{k}\n{fz}    add $64, %rsp\n    jmp hbc_type_error\n.Lsubok{k}:\n"));
        out.push_str(if no_snap {"    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    mov 32(%rsp), %rcx\n    call hbc_substr\n    add $64, %rsp\n"} else {"    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    mov 32(%rsp), %rcx\n    call hbc_substr\n    mov %rax, 48(%rsp)\n    mov %rdx, 56(%rsp)\n    mov 8(%rsp), %rdi\n    call hbc_freestr\n    mov 48(%rsp), %rax\n    mov 56(%rsp), %rdx\n    add $64, %rsp\n"});
        return;
    }
    // Literal-only proof: later numeric operands cannot execute code or
    // mutate the source. Unknown/effectful expressions keep the exact
    // snapshot fallback below. Fresh owned sources still need release.
    if args[1..].iter().all(|e|matches!(e,Expr::Int(_))) {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $48, %rsp\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        cg_expr(&args[1],env,sigs,strs,out,target);
        out.push_str("    mov %rax, 24(%rsp)\n");
        if args.len()==3 { cg_expr(&args[2],env,sigs,strs,out,target); out.push_str("    mov %rax, %rcx\n"); }
        else { out.push_str("    movabs $9223372036854775807, %rcx\n"); }
        out.push_str("    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    call hbc_substr\n");
        if temp {
            out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov 8(%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n");
        }
        out.push_str("    add $48, %rsp\n");
    } else {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        if no_snap { out.push_str("    sub $48, %rsp\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n"); } else { out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n"); }
        if temp { out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n"); }
        emit_typed_bound(&args[1],env,sigs,strs,out,target);
        out.push_str("    mov %rax, 24(%rsp)\n");
        if args.len()==3 { emit_typed_bound(&args[2],env,sigs,strs,out,target); out.push_str("    mov %rax, %rcx\n"); }
        else { out.push_str("    movabs $9223372036854775807, %rcx\n"); }
        out.push_str(if no_snap {"    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    call hbc_substr\n    add $48, %rsp\n"} else {"    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    call hbc_substr\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov 8(%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $48, %rsp\n"});
    }
}
