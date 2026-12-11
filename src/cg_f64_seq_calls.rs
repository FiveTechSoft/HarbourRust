// The two remaining small arms of `cg_f64_load_inner`, extracted
// from hbc.rs in round 149 (2026-12-10). Split of src/hbc.rs, same
// method as rounds 14-148: the code moved verbatim. These are the
// arms Seq L574-L577 (4 lines) and Call|Send L727-L733 (7 lines)
// pre-move, confirmed by ~/workspace/hr-gate149/audit149.py. The
// two arms are NOT collapsed into one dispatcher (rounds
// 144/146/147 precedent): collapsing would restructure branches
// into if/else and break the purely-verbatim inverse check, and
// the Bin arm sits between them, so collapsing would also
// reorder. Two dispatch arms in one module, each at its original
// position, preserve semantics exactly: the patterns are
// unguarded and pairwise disjoint (distinct Expr variants), and
// no later arm matches Seq/Call/Send.
// Separability audit (before touching anything; audit149.py):
// each arm is a single contiguous run among the arms of
// `cg_f64_load_inner`, found by exact pattern text restricted
// to the cg_f64_load_inner span -- each pattern hits ONCE.
// Seq is the 2nd arm (after the Set one-liner); a blank line
// and the Float dispatch arm follow it. The Bin arm L582-L726
// sits between the scalar dispatchers and Call|Send; the
// catch-all `_ => unreachable!` arm follows Call|Send. Braces
// 2/2 (Seq), 1/1 (Call|Send), raw `{`/`}` counts (round-139
// lesson; neither body has a format string). `return` / `break`
// / `continue` by word-boundary regex on CODE lines (round-119
// lesson, extended: the Call|Send comment itself contains the
// bare word "return" -- "the declared F64 return convention"
// -- so the check strips `//` comments first): 0/0/0 in both
// arms; the match closes as the last statement of
// cg_f64_load_inner (re-verified from the function tail).
// Closures (round-120 lesson): neither arm has any `|...|`
// head. All move verbatim. Parameter use (script counts,
// comments stripped): Seq body uses es 3, env 2, sigs 2,
// strs 2, out 2, target 2 (its `for e in ...` loop variable is
// a BODY local, not the function parameter `e` -- the
// dispatcher takes `es`, not `e`); Call|Send uses e 1, env 1,
// sigs 1, strs 1, out 1, target 1. Free names beyond the
// parameters, all imported by name via `use super::{...}`
// (cg_seq_set_self.rs:94 already imports cg_f64_load and
// cg_expr, and Expr, Sig, Target): Seq: cg_seq_discard,
// cg_f64_load. Call|Send: cg_expr.
// Forced deviations from the usual dispatcher shape:
// (a) exhaustivity (E0004, round-137 lesson): both patterns
// are unguarded in the original, so a plain dispatch arm keeps
// exhaustivity -- but the dispatcher shape used in rounds
// 137-148 carries `if cg_x::handles_*()` (always true) on the
// dispatch arm, and guards do not count. NO explicit catch-all
// is added here, because the match already ends in an
// unguarded `_ => unreachable!` arm that covers Seq/Call/Send
// (round-140 precedent).
// (b) the two `handles_*` functions are distinct names in one
// module (handles_f64_seq / handles_f64_call_send);
// `handles()` alone would collide, and `handles_seq` is TAKEN
// (cg_seq_set_self.rs). Precedent: cg_blocklit has
// handles_closure + handles, cg_var has handles_memvar +
// handles, cg_seq_set_self has handles_seq / handles_set /
// handles_selfobj / handles_selfget.
// (c) CONDITIONAL DEDENT (round-148 lesson): both bodies are
// plain 12-space-indented code and comment lines -- no
// multi-line format strings, so no string-continuation lines
// at 4-space indent or column 0. The move script still strips
// 8 spaces ONLY from lines starting with >= 8 spaces and
// compares the inverse check in the DEDENTED domain.
// (d) `Expr::Seq(es) => {` and
// `Expr::Call(..) | Expr::Send(..) => {` occur nowhere else in
// the cg_f64_load_inner span (round-142 lesson: assert on the
// arm, not on flat mentions).
// Markers: the float-constant rodata template occurs 11 times
// in src/*.rs (round-148 post-move count: hbc.rs comment 1,
// Bin 6, emit_f64_consts 1, cg_f64_scalars code 2, cg_f64_scalars
// header comment 1) -- NOT arm-specific (round-123 lesson),
// so Seq probes contain NO Bin sites. `call hbc_fn_f` in
// call_chr's main segment pins the Call arm (Chr(F()) with F
// returning 65.0 reaches cg_f64_load ONLY through the Call
// arm).
// Coverage note: probes in ~/workspace/hr-gate149/probes/, all
// verified mode-stable on the before binary (probe149.py, 0
// failures): seq_float, seq_var, call_f64, call_chr,
// call_round. NOT covered: the Send variant of the Call|Send
// arm (a method call returning F64 in a float context needs a
// class with a float-returning method; no small probe). The
// dispatcher body is identical for Call and Send (same
// `cg_expr(e, ...)` call -- the only difference is the
// pattern), and the full-manifest gate covers any
// Send-through-f64-load site in its 1993 programs.
use super::{cg_expr, cg_f64_load, cg_seq_discard, CgLocal, Expr, Sig, Target};

/// True always -- the original Seq pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the Seq
/// arm stood (after the Set one-liner, before the Float dispatch arm).
pub(crate) fn handles_f64_seq() -> bool {
    true
}

/// Codegen for a float-typed sequence: discard all but the last
/// element, then load the last. The moved arm, verbatim.
pub(crate) fn cg_f64_seq_builtin(es: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    for e in &es[..es.len()-1] { cg_seq_discard(e, env, sigs, strs, out, target); }
    cg_f64_load(es.last().expect("nonempty"), env, sigs, strs, out, target);
}

/// True always -- the original Call|Send pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the
/// Call|Send arm stood (after the Bin arm, before the catch-all).
pub(crate) fn handles_f64_call_send() -> bool {
    true
}

/// Codegen for a float-returning call: the declared F64 return
/// convention IS the cg_f64_load pair, so the ordinary call
/// emission leaves the result exactly where this loader promises
/// it. The moved arm, verbatim.
pub(crate) fn cg_f64_call_send_builtin(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // A float-returning call (63zd): the declared F64 return
    // convention IS the cg_f64_load pair - xmm0 = value bits,
    // rdi = packed metadata - so the ordinary call emission
    // leaves the result exactly where this loader promises it.
    cg_expr(e, env, sigs, strs, out, target);
}
