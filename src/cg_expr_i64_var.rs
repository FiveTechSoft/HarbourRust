// The I64-metadata `Var` arm of `cg_expr`, extracted from hbc.rs in
// round 151 (2026-12-10). Split of src/hbc.rs, same method as
// rounds 14-150: the code moved verbatim. This is the arm
// L14971-L14980 (10 lines) pre-move, confirmed by
// ~/workspace/hr-gate151/audit151.py. It is the FIRST arm of the
// I64-metadata match of `cg_expr` (after the min/max head block,
// the cg_expr_inner call, the operr match and the I64 gate); after
// this round the match holds only this dispatch arm, the
// Inc|Set|Seq arm, the two guarded Call arms and the catch-all.
// Separability audit (before touching anything; audit151.py):
// the arm is a single contiguous run among the arms of the
// I64-metadata match, found by exact pattern text restricted to
// the cg_expr span -- the pattern hits ONCE. The `match e {`
// line stands above it, the Inc|Set|Seq arm right below it
// (after its comment). Braces 6/6, raw counts INCLUDING format
// pairs (round-139 lesson); the two format strings hold one
// balanced pair each, and the arm holds no comments at all.
// `return` / `break` / `continue` by word-boundary regex on
// CODE lines (round-119 lesson): 0/0/0; the match closes as the
// last statement of cg_expr (re-verified from the function
// tail). The min/max head block's mid-function return is
// upstream of the match and untouched -- return-equivalence was
// re-verified from scratch for cg_expr, not assumed from
// cg_expr_inner. Closures (round-120 lesson): exactly ONE
// closure head, with a one-letter parameter, on the find line
// -- the parameter is the closure's own, it captures only `id`,
// a dispatcher parameter, so it moves verbatim. There is no
// other vertical bar in the arm. Parameter use (script counts):
// id 1, env 1, out 3; sigs/strs/target/e 0. The one-letter
// body local is used 7 times (the let binding, the closure
// parameter, and its uses). Free names beyond the parameters,
// all imported by name via `use super::{...}`: i64_meta_ref
// (plain fn), Ty (enum), CgLocal (struct). Precedent:
// cg_var.rs already imports CgLocal and Ty by name. The
// dispatcher takes the exact binding type the match on a
// reference gives the arm (a reference to the variable name).
// Forced deviations from the usual dispatcher shape:
// (a) exhaustivity (E0004, round-137 lesson): the pattern is
// unguarded in the original, so a plain dispatch arm keeps
// exhaustivity -- but the dispatcher shape used in rounds
// 137-150 carries an always-true `handles_*` guard on the
// dispatch arm, and guards do not count. NO explicit catch-all
// is added here, because the match already ends in an unguarded
// catch-all arm that covers Var (round-140 precedent).
// (b) CONDITIONAL DEDENT (round-148 lesson): every body line is
// blank or 12-space indented (0 odd lines). The move script
// strips 8 spaces ONLY from lines starting with >= 8 spaces and
// compares the inverse check in the DEDENTED domain.
// (c) this header mentions NO assembly-label literal: header
// comments count toward the marker totals (round-120 lesson),
// and the label audit counts label templates anywhere in src
// (round-148 lesson), so naming one here would move a count
// without moving any code. The arm itself emits no fresh
// labels and no label templates, so the audit totals cannot
// move either way.
// Coverage note: probes in ~/workspace/hr-gate151/probes/, all
// verified mode-stable on the before binary (probe151.py, 0
// failures): var_i64 (plain I64 slot branch), var_refmeta
// (byref metadata branch twice, in the byref variant),
// var_refplain (byref metadata branch once, module STATIC).
// All three print 20. The else branch (zeroed metadata word)
// has no checker-admitted probe -- every by-reference integer
// source is in the metadata-refs set -- so it moves verbatim
// and is covered by the byte-identical gate plus the full
// manifest.
use super::{i64_meta_ref, CgLocal, Ty};

/// True always -- the original Var pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the Var
/// arm stood (first arm of the I64-metadata match, before the
/// Inc|Set|Seq arm).
pub(crate) fn handles_i64_var() -> bool {
    true
}

/// Codegen for the metadata word of an integer-typed variable
/// read: a plain integer slot re-emits its stored metadata word,
/// a by-reference integer with a metadata reference loads the
/// word through the pointer, and any other shape zeroes it. The
/// moved arm, verbatim.
pub(crate) fn cg_expr_i64_var_builtin(id: &String, env: &[CgLocal], out: &mut String) {
    let v = env.iter().rev().find(|v| v.name == *id).expect("checked variable");
    if v.ty == Ty::I64 {
        out.push_str(&format!("    mov -{}(%rbp), %rdx\n", v.off - 8));
    } else if i64_meta_ref(v) {
        out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov 8(%r11), %rdx\n", v.off));
    } else {
        out.push_str("    xor %edx, %edx\n");
    }
}
