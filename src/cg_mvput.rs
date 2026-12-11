// The `__mvput` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 117 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-116: the code moved verbatim.
// This is the single arm L15964-15979 (16 lines), confirmed
// by ~/workspace/hr-gate117/audit117.py -- the figure inherited from
// the round-116 note was exact.
// Separability audit (before touching anything; audit117.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (83 arms), filtered by the exact guard text
// `Expr::Call(id,args) if id=="__mvput"=>{`. The other `__mvput`
// mentions in hbc.rs (L3595 the generator, L7365 type_expr, L13919
// apply_moves, L16877 expr_ty) are in other functions, not this match.
// No other dispatcher's `handles` mentions the name (checked
// programmatically over every src/*.rs; the hits in cg_memvar_read.rs
// are comments pointing at this round). One dispatch arm placed
// exactly where it stood preserves match order exactly. 0 `return` /
// 0 `break` / 0 `continue`; brace balance 7/7; no nested fns; no
// `process::exit`; ZERO closures in the body. The `cg_expr_inner`
// match DOES close as the last statement of the function (match closes
// L16072, fn L16073, per audit117.py) -- moot here anyway, since the
// body has 0 returns. The name `cg_mvput` has no double underscore, so
// no round-98 `non_snake_case` hazard.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-116 -- the
// dispatcher takes NO `id` parameter. The guard inspects ONLY `id`
// (`id=="__mvput"`), so `handles` is the plain one-parameter form:
// `handles(id: &str) -> bool` (round-115 precedent).
// (b) the body uses `args` 2, `env` 2, `sigs` 2, `strs` 2, `out` 10 and
// `target` 2 times -- every parameter used, NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) body indent histogram {12: 14}: all 14 body lines start with 12
// spaces, so the dedent strips the usual 8 spaces per line (12 -> 4,
// the function-body level). The inverse check below proves 0 lines
// different.
// (e) `cg_data_value`, `cg_dyn_stack_release`, `cg_memvar_context` and
// `fresh_lbl` are imported by name via `use super::{...}`
// (precedent: `cg_asc_dyn` imports `cg_data_value` and `expr_ty`,
// `cg_fclose` imports `cg_expr` and `expr_ty`, all the same way);
// `CgLocal`, `Expr`, `Sig`, `Target` likewise. `format!` is a std
// macro (used by the body, no import needed).
// Reachability note (verified against the parser before writing this,
// round-102 lesson): the arm is produced only by the macro-lvalue
// parser (hbc.rs ~L3595) for `&("name") := value` and the compound
// forms `&("name") +=/-=/*= value`, `&("name")++/--` (MACRO-N3L):
// the parser emits `Stmt::If(n, Expr::Call("__mvput", [name, val]),`
// `[], [])`. `type_expr` at hbc.rs L7365 returns `Ok(Ty::Bool)` for
// it (name must be Str/StrOwn/Dyn, value a storable scalar);
// `apply_moves` at L13919 and `expr_ty` at L16877 handle it by name.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate117/cov-before/, covcheck117.py): the 7
// tests/macro-n3l/ok/ fixtures all emit `call hrmacro_put` plus the
// `.Lmxpbad`/`.Lmxpfail`/`.Lmxpend` labels; plus 4 new probes in
// ~/workspace/hr-gate117/probes/ -- success (`&("x1") := 42` prints
// 42), Dyn name (`&(d) := 7` with `d := "x1"` prints 7), bad Dyn
// name (untyped param holding 42 -> runtime "Argument error", rc 1,
// the `.Lmxpbad` path), unknown name (`&("nosuchvar123") := 42`
// runs rc 0 printing 0). Coverage re-verified identical on the
// after binary: PASS.
// Nuance, documented honestly: `hrmacro_put` (runtime/hrmacro.c:731)
// returns `void` and aborts fatally via `raise_status` on failure,
// so the `%eax` test and the `.Lmxpfail` branch after the call are
// defensive -- the labels are emitted (present in the `.s`) but the
// branch is unreachable in practice, because a failing put never
// returns. The `.Lmxpbad` branch (name tag != 4) IS reachable and is
// exercised by the badname probe above.
// The next inline arm after the splice is `__mvexist` (L15980-15985,
// 6 lines, verified on the lines spliced by move117.py): temp/StrOwn
// shape over args[0] with `cg_value`; the body seems to use `id` 0
// times (dispatcher without id -- verify, do not assume) and needs
// temp vs non-temp coverage in both modes.
use super::{cg_data_value, cg_dyn_stack_release, cg_memvar_context, fresh_lbl, CgLocal, Expr, Sig, Target};
/// True when `id` is the macro-put marker -- exactly the original
/// guard, verbatim: `id=="__mvput"`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_memvar_read` dispatcher, before the `__mvexist` arm).
pub(crate) fn handles(id: &str) -> bool {
    id == "__mvput"
}

/// Codegen for a macro lvalue put (`&("name") := value`, MACRO-N3L):
/// the moved arm, verbatim. The name and the value are materialized
/// as Dyn cells on the stack, the name tag must be 4 (string) or the
/// `.Lmxpbad` branch raises a clean argument error, and the value is
/// stored with `hrmacro_put` (the `.Lmxpfail` branch after the call
/// is defensive -- see the header note).
pub(crate) fn cg_mvput_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // MACRO-N3L: put the value into the memvar named by a runtime string.
    let k=fresh_lbl();
    cg_data_value(&args[0],env,sigs,strs,out,target);
    out.push_str("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    cg_data_value(&args[1],env,sigs,strs,out,target);
    out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $4, (%rsp)\n    jne .Lmxpbad{k}\n    mov 8(%rsp), %rsi\n    mov -8(%rsi), %rdx\n    mov 16(%rsp), %rcx\n    mov 24(%rsp), %r8\n"));
    cg_memvar_context(out);
    out.push_str(&format!("    call hrmacro_put\n    mov %eax, 48(%rsp)\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    out.push_str(&format!("    mov 48(%rsp), %eax\n    add $64, %rsp\n    test %eax, %eax\n    jne .Lmxpfail{k}\n    mov $1, %eax\n    jmp .Lmxpend{k}\n.Lmxpbad{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    out.push_str(&format!("    add $64, %rsp\n.Lmxpfail{k}:\n    call hbc_val_arg_error\n    xor %eax, %eax\n.Lmxpend{k}:\n"));
}
