// The `&` (macro eval, MACRO-N1) `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 119 (2026-12-09). Split of src/hbc.rs,
// same method as rounds 14-118: the code moved verbatim.
// This is the single arm L15968-15988 (21 lines), confirmed by
// ~/workspace/hr-gate119/audit119.py -- the figure inherited from the
// round-118 note was exact.
// Separability audit (before touching anything; audit119.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (74 arms), filtered by the exact guard text
// `Expr::Call(id,args) if id=="&"=>{`. The other `id=="&"` mentions in
// hbc.rs (L6735 type_expr exemption, L7379 type_expr admission, L13781
// apply_moves, L16858 expr_ty) are in other functions, not this match;
// src/cg_valtype.rs:156 has `mid=="&"` inside a nested match, not a
// `handles`. No previous dispatcher's `handles` mentions the name
// (checked programmatically over every src/*.rs). One dispatch arm
// placed exactly where it stood preserves match order exactly.
// 0 `return` / 0 `break` / 0 `continue`; brace balance 8/8; no nested
// fns; no `process::exit`; ZERO closures in the body (the `matches!`
// in the `let temp` line is a macro, round-109 lesson, and the `&&`
// there is a logical AND in an expression, not a closure --
// round-105 lesson). The `cg_expr_inner` match DOES close as the last
// statement of the function (match closes L16054, fn L16055, per
// audit119.py) -- moot here anyway, since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-118 -- the
// dispatcher takes NO `id` parameter. The guard inspects ONLY `id`
// (`id=="&"`), so `handles` is the plain one-parameter form:
// `handles(id: &str) -> bool` (round-115 precedent).
// (b) the body uses `args` 5, `env` 4, `sigs` 4, `strs` 2, `out` 10 and
// `target` 2 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) body indent histogram {12: 10, 16: 9}: body lines start with 12
// or 16 spaces, so the dedent strips the usual 8 spaces per line
// (12 -> 4, 16 -> 8). The inverse check below proves 0 lines
// different.
// (e) `cg_data_value`, `cg_dyn_stack_release`, `cg_value`, `expr_ty`
// and `fresh_lbl` are imported by name via `use super::{...}`
// (precedent: `cg_asc_dyn` imports `cg_data_value` and `expr_ty`,
// `cg_mvexist` imports `cg_value` and `expr_ty`, all the same way);
// `CgLocal`, `Expr`, `Sig`, `Target` and `Ty` likewise.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7379 admits `&`
// with exactly one argument of type Str|StrOwn|Dyn, else the named
// error "macro text must be a string", and returns `Ok(Ty::Dyn)`;
// `expr_ty` at L16858 returns `Ty::Dyn`; L6735 exempts `&` calls
// whose checked type is Dyn from type checking. So this arm is
// reached exactly when the argument types Str, StrOwn or Dyn.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate119/cov-before/, covcheck119.py, both modes):
// Dyn (`PRIVATE c := "1+2"`, `&(c)` -> 3, `.Lmxbad`/`.Lmxend` in the
// .s), Dyn-name (`PRIVATE x := 5`, `PRIVATE c := "x"`, `&c` -> 5),
// Dyn-bad-tag (`PRIVATE n := 42`, `&(n)` -> "Argument error" rc 1,
// the `.Lmxbad` branch), temp (`&("v"+i)` -> 11, `call hbc_freestr`
// after `call hbc_macro_eval` INSIDE the arm), non-temp Var
// (`LOCAL c := "1+2"`, `&(c)` -> 3, no freestr in the arm); negative
// control `&(42)` rejected at compile time with the named error;
// plus the 17 tests/macro-n1/ok/ fixtures, all with
// `call hbc_macro_eval` in the .s.
// Corrections against the .s: (1) the Dyn branch DOES contain `call
// hbc_freestr` -- it is emitted by `cg_dyn_stack_release` (the
// `.Lhashdrop` shape), not by the temp logic, so the classifier must
// NOT assert its absence for Dyn probes (first covcheck run flagged
// this on both Dyn probes). (2) The first dynbad probe (untyped
// procedure parameter holding 42) was rejected at COMPILE time
// ("argument 1 of `test` must be a string, got an integer") because
// pin_params pins the parameter from the `&(x)` use; rewritten with
// a PRIVATE memvar holding 42, which is Dyn at runtime and fires
// `.Lmxbad`. (3) `&(literal-text)` is precompiled by
// `macro_m1::precompile` in factor_primary and may never reach this
// arm, so the temp path needs a non-literal StrOwn (here `&("v"+i)`).
// The next inline arm after the splice is printed by move119.py.
use super::{cg_data_value, cg_dyn_stack_release, cg_value, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the macro-eval marker -- exactly the original
/// guard, verbatim: `id=="&"`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_mvexist` dispatcher, before the next dispatcher).
pub(crate) fn handles(id: &str) -> bool {
    id == "&"
}

/// Codegen for `&text` (macro eval, MACRO-N1): the moved arm, verbatim.
/// Dyn branch: the text is read from a Dyn (memvar) value; a string
/// payload is the text and any other tag is an argument error
/// (`.Lmxbad`/`.Lmxend`, `hbc_macro_eval`, `hbc_val_arg_error`).
/// Non-Dyn branch: same temp/StrOwn shape as round 118 -- the text is
/// evaluated with `cg_value`, `hbc_macro_eval` is called, and an owned
/// string temporary is freed with `hbc_freestr` after saving the result.
pub(crate) fn cg_macro_eval_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Text borrowed for the call; an owned temporary is released
    // after the evaluator returns its own Dyn result.
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
        // MACRO-N1: text read from a Dyn (memvar) value. A string
        // payload is the text; any other tag is an argument error.
        let k=fresh_lbl();
        cg_data_value(&args[0],env,sigs,strs,out,target);
        out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $4, %al\n    jne .Lmxbad{k}\n    mov -8(%rdx), %rdx\n    mov 8(%rsp), %rsi\n    mov hbc_trace_top(%rip), %rdi\n    mov 48(%rdi), %rdi\n    call hbc_macro_eval\n"));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,true);
        out.push_str(&format!("    add $32, %rsp\n    jmp .Lmxend{k}\n.Lmxbad{k}:\n"));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
        out.push_str(&format!("    add $32, %rsp\n    call hbc_val_arg_error\n    xor %eax, %eax\n    xor %edx, %edx\n.Lmxend{k}:\n"));
    } else {
    let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, %rdx\n    mov %rax, %rsi\n    mov hbc_trace_top(%rip), %rdi\n    mov 48(%rdi), %rdi\n    call hbc_macro_eval\n");
    if temp { out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n"); }
    out.push_str("    add $32, %rsp\n");
    }
}
