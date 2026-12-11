// The three scalar-load arms of `cg_f64_load_inner`, extracted
// from hbc.rs in round 148 (2026-12-10). Split of src/hbc.rs, same
// method as rounds 14-147: the code moved verbatim. These are the
// arms Float L578-L586 (9 lines), FloatV L587-L598 (12 lines)
// and Var L599-L607 (9 lines) pre-move, confirmed by
// ~/workspace/hr-gate148/audit148.py. The three arms are NOT
// collapsed into one dispatcher (rounds 144/146/147 precedent):
// collapsing would restructure branches into if/else and break
// the purely-verbatim inverse check. Three dispatch arms in one
// module, in the original order, preserve semantics exactly: the
// patterns are unguarded and pairwise disjoint (distinct Expr
// variants), and no later arm matches Float/FloatV/Var.
// Separability audit (before touching anything; audit148.py):
// each arm is a single contiguous run among the arms of
// `cg_f64_load_inner`, found by exact pattern text restricted
// to the cg_f64_load_inner span -- each pattern hits ONCE. A
// blank line separates the Float arm from the Seq arm above;
// the next arm after Var is the Bin arm. Braces 3/3 (Float),
// 5/5 (FloatV), 7/7 (Var), raw `{`/`}` counts INCLUDING format
// `{}` pairs (round-139 lesson). `return` / `break` /
// `continue` by word-boundary regex (round-119 lesson): 0/0/0
// in all three arms; the match closes as the last statement of
// cg_f64_load_inner (re-verified from the function tail).
// Closures (round-120 lesson): Float/FloatV have none (the `||`
// on FloatV L593 is the logical-OR operator, not a closure
// head); Var has `|x|` in `env.iter().rev().find(|x| x.name ==
// *v)` (free {v}, a dispatcher parameter) and `|c|` in
// `CUR_FN.with(|c| c.borrow().clone())` (the line-remainder
// check also sees the `v` argument of the enclosing
// `module_static::storage(...)` call -- a dispatcher parameter
// either way). All move verbatim. Parameter use (script counts,
// comments stripped -- the Float body comments say "high bits"
// / "low 16 bits", the word `bits` there is not a use of the
// FloatV pattern variable): Float body uses txt 2, dec 1, out 1
// (its `let v: f64` is a BODY local, not the Var pattern
// variable); FloatV uses bits 2, dec 1, out 1; Var uses v 3,
// env 1, out 2. Free names beyond the parameters, all imported
// by name via `use super::{...}` (cg_array_builtins.rs:45
// already imports module_static, CUR_FN and the module name
// `shared_local`; f64_const is a plain fn in hbc.rs:351;
// float_lit is a sibling module, `mod float_lit;` hbc.rs:25):
// Float: float_lit, f64_const. FloatV: f64_const. Var:
// module_static, CUR_FN, Ty.
// Forced deviations from the usual dispatcher shape:
// (a) exhaustivity (E0004, round-137 lesson): all three
// patterns are unguarded in the original, so a plain dispatch
// arm keeps exhaustivity -- but the dispatcher shape used in
// rounds 137-147 carries `if cg_x::handles_*()` (always true)
// on the dispatch arm, and guards do not count. NO explicit
// catch-all is added here, because the match already ends in
// an unguarded `_ => unreachable!` arm that covers
// Float/FloatV/Var (round-140 precedent: the LNot dispatcher
// has NO catch-all because the unguarded sibling right after
// it covers the variant).
// (b) the three `handles_*` functions are distinct names in one
// module (handles_float / handles_floatv / handles_f64_var);
// `handles()` alone would collide three times. Precedent:
// cg_blocklit has handles_closure + handles, cg_var has
// handles_memvar + handles, cg_seq_set_self has handles_seq /
// handles_set / handles_selfobj / handles_selfget.
// (c) CONDITIONAL DEDENT (round-136 lesson + NEW): the
// Float/FloatV bodies contain multi-line format strings whose
// continuation lines sit at 4-space indent
// (`    mov ${}, %rdi`) and the Var arm's else-branch
// continuation line sits at column 0
// (`", var.off, var.off - 8));}`). A blanket `l[8:]` dedent
// would CORRUPT those lines (it would eat string content, and
// the emitted .s would change). The move script strips 8
// spaces ONLY from lines starting with >= 8 spaces and keeps
// the rest verbatim; the inverse check compares in the
// DEDENTED domain (dedent(original body) == module body)
// instead of re-indenting, because re-indenting cannot tell
// which lines were stripped.
// (d) `Expr::Var(v) => {` alone also occurs at
// cg_generic_call_builtins.rs:124 in a different match, so the
// cross-module check uses the FULL body as a contiguous chunk,
// not the bare pattern text (round-142 lesson: assert on the
// arm, not on flat mentions).
// Markers: `.Lf64c` occurs 10 times in src/*.rs -- comment
// L345, Float L583, FloatV L595, Bin L667x1/L703x3/L751x2,
// emit_f64_consts L27001 -- NOT arm-specific (round-123
// lesson), so Float/FloatV probes contain NO Bin sites.
// `movsd -{}(%rbp), %xmm0` occurs ONCE in all of src/*.rs --
// the Var arm, L604 -- arm-specific.
// Coverage note: probes in ~/workspace/hr-gate148/probes/, all
// verified mode-stable on the before binary (probe148.py, 0
// failures): float_lit, floatv_add, floatv_ovf, floatv_pow,
// float_var, float_static, float_bin (Bin neighbor, not moved).
// NOT covered: `LOCAL x` / `x := 2.5` / `? x` -- the local
// without initializer is Dyn, so `? x` takes the Dyn print path
// and never reaches the Var arm. `? 10.0 / 4.0` does NOT fold
// (the inexact division fold defers to runtime, num_fold.rs) --
// it runs the Bin arm, so it is not a FloatV probe.
use super::{CUR_FN, f64_const, float_lit, module_static, CgLocal, Ty};

/// True always -- the original Float pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the Float
/// arm stood (after the Seq arm, before the FloatV dispatch arm).
pub(crate) fn handles_float() -> bool {
    true
}

/// Codegen for a float literal: load the rodata constant and its
/// packed metadata (literal integer width in the high bits,
/// decimal count in the low 16 bits). The moved arm, verbatim.
pub(crate) fn cg_float_builtin(txt: &String, dec: &u8, out: &mut String) {
    let v: f64 = float_lit::harbour_parse_f64(txt).expect("frontier-checked at parse");
    let k = f64_const(v.to_bits());
    // Packed metadata: literal integer width in the high bits,
    // decimal count in the low 16 bits.
    out.push_str(&format!("    movsd .Lf64c{}(%rip), %xmm0
    mov ${}, %rdi
", k, (float_lit::float_literal_width(txt,v) << 16) | (*dec as u32)));
}

/// True always -- the original FloatV pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the
/// FloatV arm stood (after the Float dispatch arm, before the
/// Var dispatch arm).
pub(crate) fn handles_floatv() -> bool {
    true
}

/// Codegen for a compiler-folded float constant: load the rodata
/// constant and its packed metadata, with the length resolved
/// from the VALUE by the asymmetric width rule. The moved arm,
/// verbatim.
pub(crate) fn cg_floatv_builtin(bits: &u64, dec: &u8, out: &mut String) {
    // The folded literal resolves its length from the VALUE with the
    // asymmetric width rule - 20 when d > 9999999999.0 or
    // d < -999999999.0, else 10 (oracle hk298's
    // 9223372036854775807/3 pads to width 23, not 13).
    let v = f64::from_bits(*bits);
    let len: u32 = if v > 9999999999.0 || v < -999999999.0 { 20 } else { 10 };
    let k = f64_const(*bits);
    out.push_str(&format!("    movsd .Lf64c{}(%rip), %xmm0
    mov ${}, %rdi
", k, (len << 16) | (*dec as u32)));
}

/// True always -- the original Var pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the Var
/// arm stood (after the FloatV dispatch arm, before the Bin arm).
pub(crate) fn handles_f64_var() -> bool {
    true
}

/// Codegen for a float-typed local: load the slot (module-static
/// storage when the variable is a module STATIC, else the frame
/// slot) as value + packed metadata. The moved arm, verbatim.
pub(crate) fn cg_f64_var_builtin(v: &String, env: &[CgLocal], out: &mut String) {
    let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
    if module_static::current(v)==Some(Ty::F64) {
        let label=module_static::storage(&CUR_FN.with(|c|c.borrow().clone()),v);
        out.push_str(&format!("    movsd {}(%rip), %xmm0\n    mov {}+8(%rip), %rdi\n",label,label));
    } else {out.push_str(&format!("    movsd -{}(%rbp), %xmm0
    mov -{}(%rbp), %rdi
", var.off, var.off - 8));}
}
