// The `Expr::DArrNew` arm of `cg_expr_inner`, extracted from
// hbc.rs in round 145 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-144: the code moved verbatim. This is the
// single arm L15720-L15727 pre-move (8 lines: 5 comment lines
// + 1 `vas::emit_flat` call), confirmed by
// ~/workspace/hr-gate145/audit145.py.
// Separability audit (before touching anything; audit145.py):
// the arm is a single contiguous run among the tail arms of
// `cg_expr_inner`, found by exact pattern text restricted to
// the cg_expr_inner span -- the pattern hits ONCE (L15720),
// immediately after the Call / cg_bit_misc_builtins dispatch
// arm, and the next arm is the HashLit unreachable. 0
// `return` / 0 `break` / 0 `continue`; 0 closures. Braces
// 4/4 in the span: 1 arm open + THREE comment `{}` pairs
// (L15721 `// {} :`, L15723 `Harbour types {}`, L15725
// `len({})`) (round-139 lesson: comment braces count -- the
// first pass of the audit asserted 2/2 and was corrected to
// 4/4 by the script, which is the authority). The body uses
// `out` 1, `vas` 1; no `env` / `sigs` / `strs` / `target` /
// `args` / `id`. Free name beyond the parameters: `vas` --
// imported by name via `use super::{vas}`
// (cg_afill_array_builtins.rs:37, cg_len_builtins.rs:46,
// cg_generic_call_builtins.rs:67; round-126 lesson shape).
// Forced deviations from the usual dispatcher shape:
// (a) exhaustivity (E0004, round-137 lesson): the dispatch
// arm carries a guard (always-true handles()), guards do not
// count, and after moving the arm NO later arm in
// cg_expr_inner matches DArrNew, so a catch-all
// `Expr::DArrNew => unreachable!("darrnew handled by cg_darrnew"),`
// follows the dispatch arm. It is really unreachable
// (`handles()` always true) and emits nothing.
// (b) the pattern `Expr::DArrNew => {` hits exactly once in
// the cg_expr_inner span. The two other hits in hbc.rs are in
// DIFFERENT functions -- cg_darr3_literal (L15792) and
// cg_darr2_literal (L15813), nested-literal emitters that emit
// the 4-line prefix WITHOUT the trailing `xor %edx, %edx` --
// and L15481 `shared_local::emit_literal(&Expr::DArrNew,...)`
// is a body line of the shared-optional arm, not an arm
// (round-142 lesson).
// (c) no other cg_* module holds the cg_expr_inner DArrNew
// arm (audit145.py): `movq $0, (%rax)` occurs in no cg_*.rs
// file. `hbc_alloc` alone is NOT distinctive:
// cg_generic_call_builtins.rs:231 and
// cg_threadstart_builtins.rs:79,82 call it for other
// allocations.
// (d) `handles()` takes no arguments and is always true (the
// original pattern is unguarded -- cg_index_builtins /
// cg_lnot / cg_inc / cg_var precedent). The dispatcher takes
// `out: &mut String` only.
// Coverage note: the arm emits, via `vas::emit_flat`, the
// 5-line sequence `mov $8, %rdi` / `call hbc_alloc` /
// `movq $0, (%rax)` / `add $8, %rax` / `xor %edx, %edx` --
// the header-only block (cap 0) that distinguishes `{}` from
// a NIL slot left by ASize growth (null, 0). `vas::emit_flat`
// rewrites `call hbc_alloc` to `call hbc_valloc` when VAS is
// active (vas.rs:61-67), so the covcheck classifier counts
// the sequence with either spelling. Probes in
// ~/workspace/hr-gate145/probes/, all verified mode-stable
// on the before binary (covcheck145.py, FAILURES: 0):
// darrnew_local (LOCAL a := {}, 1 sequence, "\n         0\n"),
// darrnew_two_locals (2 sequences, "\n         0\n         0"),
// darrnew_return (RETURN {} in F, 1 sequence, "\n         0"),
// darrnew_valtype (1 sequence, "\nA"), darrnew_len_arg
// (0 sequences, "\n         0": len folds/intercepts before
// the arm), darrnew_nested3 (0 sequences, "\n         2":
// nested literal via cg_darr3_literal), plus 3 compile
// rejections with the named error (`? {}` cannot print a
// temporary array; `a := {}` type mismatch; `F({})` element
// type unknown until first AAdd), plus the
// round-144/143/142/141/140/139/138/137/136 neighbor probes
// and the dyndisp check.sh. The next arm after the splice is
// printed by move145.py.
use super::{vas};

/// True always -- the original pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the
/// DArrNew arm stood (after the bit-misc dispatch arm, before
/// the HashLit unreachable).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for the empty dynamic array literal `{}`: allocate
/// a header-only block (cap 0) so it is distinguishable from a
/// NIL slot left by ASize growth (null, 0). The moved arm,
/// verbatim.
pub(crate) fn cg_darrnew_builtin(out: &mut String) {
    // {} : the empty dynamic array owns a header-only block
    // (cap 0), so it is distinguishable from a NIL slot left by
    // ASize growth (null, 0) - Harbour types {} as ARRAY and the
    // grown casillas as NIL (oracles e4, n1, n2). len({}) == 0
    // either way.
    vas::emit_flat(out, "    mov $8, %rdi\n    call hbc_alloc\n    movq $0, (%rax)\n    add $8, %rax\n    xor %edx, %edx\n");
}
