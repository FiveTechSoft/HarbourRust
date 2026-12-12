// The `@dynchain`/`@dynchain_d` `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 135 (2026-12-09). Split of src/hbc.rs,
// same method as rounds 14-134: the code moved verbatim. This is the
// single arm L15611-15629 pre-move (19 lines, 1 arm, 2 names),
// confirmed by ~/workspace/hr-gate135/audit135.py -- the figure
// inherited from the round-134 note was exact.
// Separability audit (before touching anything; audit135.py): the arm
// is a single contiguous run among the top-level `Call` arms, found
// by exact guard text; 0 `return` / 0 `break` / 0 `continue`; exactly
// ONE closure -- `|b|` in `msg.bytes().map(|b| b.to_string())` --
// which captures nothing (only its own parameter), so it moves
// verbatim (round-120 lesson: closures move only when they capture
// solely dispatcher parameters and body locals; this one captures
// nothing at all). Braces 20/20 in the span. The body uses `id` 1,
// `a` 6, `env` 3, `sigs` 3, `strs` 3, `out` 7 and `target` 3 times --
// every parameter is used, so NONE carries the `_` prefix. `args`
// keeps the exact bound type `&Vec<Expr>` (round-76 lesson). The
// body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson).
// Forced deviations from the usual dispatcher shape:
// (a) the dispatcher DOES take `id`: the body uses it once
// (`let disc = id == "@dynchain_d";`), and the guard inspects ONLY
// `id`, so `handles` is the plain one-parameter form
// `handles(id: &str) -> bool` (round-115 precedent). The dispatch
// arm passes `id` to `handles` and to the dispatcher.
// (b) the dispatcher takes all seven values (`id`, `a`, `env`,
// `sigs`, `strs`, `out`, `target`) -- the widest dispatcher
// signature of the round-54-135 runs (the previous widest was the
// 5-parameter `handles` of round 123; no earlier dispatcher took
// seven). `fresh_lbl`, `cg_cond_jump` and `cg_expr` are imported
// by name via the brace list; `cg_send_discard` via its module path; `CgLocal`,
// `CmpOp`, `Expr`, `Sig` and `Target` likewise. `Ty` is NOT needed:
// the body never mentions a type.
// (c) the arm sits EARLY in the match (before every round-54-134
// dispatcher arm), so the single dispatch arm is placed exactly
// where it stood -- after the `SelfGet` arm, before the `&dyn#`
// `Send` arm -- preserving match order. No CODE mention of
// `"@dynchain"` or `"@dynchain_d"` exists in any src/cg_*.rs
// dispatcher (the hits in cg_ctod.rs, cg_dbf_result.rs,
// cg_dirmake.rs, cg_dispbox.rs, cg_fclose.rs, cg_fcreate_fopen.rs
// and cg_file.rs are comments only), so no earlier `handles`
// claims these names.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): the arm is generated ONLY by
// `lower_dyn_send` (hbc.rs L5865): `obj:&name(...)` on a
// receiver of a declared class lowers to `Call("@dynchain",
// [name, Str(cand), call, ...])`, one (name, call) pair per
// candidate method of that name and arity; a variable name keeps
// every same-arity method as a candidate (no `const_name` filter).
// `type_expr` at hbc.rs L5868 admits `@dynchain_d` (statement
// position, branches typed under STMT_SEND, result `Ty::I64`) and
// L5877 admits `@dynchain` (all candidate branches must return the
// SAME type, else the named error "can reach return different
// types ... not in this increment"); `expr_ty` L16512-16513
// mirrors it (`@dynchain_d` -> I64, `@dynchain` -> type of `a[2]`).
// The dynamic send itself is admitted at L5907 (`Send` with a
// `&dyn#` name): receiver must be a declared class, else the named
// error "`obj:&name(...)` needs a receiver of a declared class";
// the whole feature is Linux-only -- L5828 rejects it at compile
// time on Windows/Mach-O/LLVM ("only supported on the Linux target
// ..."). So the arm is exercised by every `obj:&name(...)` on a
// declared-class receiver, in BOTH gate modes, Linux only.
// Semantics: for each candidate (name, call) pair, in order, the arm
// emits a `cg_cond_jump` on `lower(name-expr) == "cand"` to
// `.Ldyny{k}_{i}`; if no candidate matches, it jumps to the
// `.Ldynsm{k}` stop block -- inside BEGIN SEQUENCE a catchable
// "Message not found" (Harbour error 1004 via `hbc_seq_throw_error`),
// outside a sequence a loud stop (write the message to fd 2, exit
// 60/1). Then each `.Ldyny{k}_{i}:` label emits its candidate call
// (`cg_expr`, or `cg_send_discard` when `disc`, i.e. statement
// position) and jumps to `.Ldyne{k}:`. The `fresh_lbl` counter `k`
// makes the whole `.Ldyny`/`.Ldynsm`/`.Ldyne` family unique per site.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate135/cov-before/, covcheck135.py, both modes):
// 4 probes -- dyn_value (`? o:&("Twice")(21)` -> 1 site, 1
// candidate, "\n        42"), dyn_discard (`o:&m(5)` statement ->
// 1 site @dynchain_d, 2 candidates, "\n         5"), dyn_varname
// (`x := o:&m(5)` value position -> 1 site, 3 candidates,
// "\n         5"), dyn_nested (`? o:&m(o:&m(2))` -> 3 sites, 6
// candidates, "\n         8") -- plus the dyndisp fixture family
// (`bash tests/dyndisp/check.sh`: 3 positives byte-exact vs their
// oracles, 11 named compile rejections, 4 loud stops, 4 target
// rejections -- ALL GREEN).
// Marker note (rounds 108/110/114/118/123 lesson): the marker is
// the label DEFINITIONS `.Ldyne{k}:` (one per site) and
// `.Ldyny{k}_{i}:` (one per candidate) -- the jump targets repeat
// the same text, so a flat grep would double-count. `? <number>`
// prints the number right-aligned in a field of 10.
// Coverage corrections against my expectations, not against the
// code: (1) a value-position chain whose candidates return
// different types is a NAMED compile rejection (dyndisp
// rej/mixed_types fixture); the first dyn_varname probe returned
// `::n` (Dyn) from Add and I64 from the others and was rejected --
// all three now return Dyn (parameter / Dyn arithmetic). (2) the
// nested probe has 3 sites / 6 candidates, not 2/4: each outer
// candidate branch re-evaluates the argument expression, so the
// inner chain is emitted once per outer candidate (k=2 in the Twice
// branch, k=3 in the Thr branch).
// Coverage re-verified identical on the after binary (cov-after/
// byte-identical to cov-before/, excluding the linked .exe files:
// the round-129 lesson -- `as` records the input .s path as an
// STT_FILE symbol in the linked binary, so binaries differ by
// directory even when the .s files are byte-identical).
// The next arm after the splice is printed by move135.py.
use super::{cg_cond_jump, cg_expr, fresh_lbl, CgLocal, CmpOp, Expr, Sig, Target};
use super::cg_send_discard::cg_send_discard;

/// True when `id` is `@dynchain` or `@dynchain_d` -- exactly the
/// original guard, verbatim: `id == "@dynchain" || id == "@dynchain_d"`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `SelfGet` arm, before the `&dyn#` `Send` arm).
pub(crate) fn handles(id: &str) -> bool {
    id == "@dynchain" || id == "@dynchain_d"
}

/// Codegen for `obj:&name(...)` dynamic sends (oracle: Harbour 3.2
/// message dispatch by runtime name): the moved arm, verbatim -- a
/// per-candidate conditional-jump chain with a loud stop when no
/// candidate matches.
pub(crate) fn cg_dynchain_builtin(id: &str, a: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let disc = id == "@dynchain_d";
    let k = fresh_lbl();
    for (i, c) in a[1..].chunks(2).enumerate() {
        let Expr::Str(l) = &c[0] else { unreachable!("dynamic send candidate name") };
        let cond = Expr::Cmp(CmpOp::EqEq, Box::new(Expr::Call("lower".to_string(), vec![a[0].clone()])), Box::new(Expr::Str(l.clone())));
        cg_cond_jump::cg_cond_jump(&cond, env, sigs, strs, out, target, &format!(".Ldyny{k}_{i}"));
    }
    // no candidate method matched the name: inside BEGIN SEQUENCE a catchable "Message not found" (Harbour error 1004); outside a sequence a loud stop
    let msg = "Limit: dynamic message not resolved (no method of that name and arity)\n";
    let bytes: Vec<String> = msg.bytes().map(|b| b.to_string()).collect();
    out.push_str(&format!("    jmp .Ldynsm{k}\n.Ldynsmsg{k}:\n    .byte {}\n.Ldynsm{k}:\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldynspr{k}\n    lea .LseqD_msgnf(%rip), %rsi\n    jmp hbc_seq_throw_error\n.Ldynspr{k}:\n    lea .Ldynsmsg{k}(%rip), %rsi\n    mov ${}, %edx\n    mov $2, %edi\n    mov $1, %eax\n    syscall\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n", bytes.join(","), msg.len()));
    for (i, c) in a[1..].chunks(2).enumerate() {
        out.push_str(&format!(".Ldyny{k}_{i}:\n"));
        if disc { cg_send_discard(&c[1], env, sigs, strs, out, target); } else { cg_expr(&c[1], env, sigs, strs, out, target); }
        out.push_str(&format!("    jmp .Ldyne{k}\n"));
    }
    out.push_str(&format!(".Ldyne{k}:\n"));
}
