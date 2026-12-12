// cg_value, extracted from hbc.rs in round 166
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-165: the code moved verbatim. This is the whole top-level
// function L15630-L15658 (29 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate166/audit166.py (AUDIT166 OK,
// 86 checks). No fn-specific header comment moves with it:
// L15629 is the closing `}` of f64_fmt_helper and L15660 is
// the cg_array_value batch comment, which stays behind.
// NAME SHARING: none. No module named cg_value exists and no
// same-named fn exists anywhere else, so no `_helper` suffix
// applies (rounds 159/161 precedent: the suffix is only for a
// same-named fn elsewhere); the fn keeps its name inside
// src/cg_value.rs.
// Separability audit (before touching anything): the fn
// returns () and dispatches on the expression: two
// shared_local early exits, then the ArrLit dispatch to the
// five darr literal helpers (darr3 / darr2 / all-strings /
// darr1 / darrdyn), then Str literals via the string table,
// else cg_expr. It contains SEVEN returns, all INTERNAL to
// the fn (round-163/165 internal-return shape, NOT the
// dispatcher case of rounds 54-161): 2x early exits of its own
// shared_local guards + 5x dispatch returns to the darr
// helpers; the whole fn moves, so each return still returns
// from this fn; no return-equivalence argument is needed
// beyond that, and the fn falls through to its end otherwise.
// Eight closures (`|x|` x7, `|y|` x1), all inside the moved
// fn, capturing only `es` (a local of this fn) -- they move
// verbatim (round-120 lesson). Parameter use (signature +
// body): e 8 / env 4 / sigs 4 / strs 10 / out 11 / target 4.
// Free names exactly {cg_darr1_literal, cg_darr2_literal,
// cg_darr3_literal, cg_darrdyn_literal, cg_expr,
// cg_value_all_strings, shared_local, CgLocal, Expr, Sig,
// Target} (the fn's own name, the Expr::* variants, the
// callee behind its module path, keywords, the `str`
// primitive and the `_` wildcard patterns are not free
// names, round-159/162/163/164 lessons), so the module needs
// exactly one `use super` statement (see below). The fn gains
// pub(crate): it is called from 40 modules and hbc.rs.
// Call sites, all qualified with the module path (round-160
// lesson (2)): 270 bare calls in 43 files (hbc.rs 104 + 40
// modules 166); the import lines stay textually identical --
// they now bind the MODULE -- and the three `use super::*;`
// callers (bin_concat, method_results, timestamp) need no
// import change at all. `mod cg_value;` sits at hbc.rs L146,
// right before `mod cg_value_all_strings;`.
// Coverage note: probes in ~/workspace/hr-gate166/probes/,
// verified on the before binary (probe166.py, 0 failures):
// one probe per branch (str / all-strings / darr1 / darr2 /
// darr3 / darrdyn / cg_expr fall-through), exact stdout in
// both modes. The fn emits no labels of its own (the only
// label-like text is the string-table reference in the Str
// arm, emitted by the arm itself in unchanged form), so
// coverage is the run + the marker totals.
use super::{cg_darr1_literal, cg_darr2_literal, cg_darr3_literal, cg_darrdyn_literal, cg_expr, cg_value_all_strings, shared_local, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_value(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if shared_local::active() && shared_local::constructor(e).is_some(){shared_local::emit_constructor(e,strs,out);return;}
    if shared_local::active() && shared_local::literal(e) {shared_local::emit_literal(e,strs,out);return;}
    if let Expr::ArrLit(es) = e {
        if es.iter().any(|x| matches!(x, Expr::ArrLit(inner) if inner.iter().any(|y| matches!(y, Expr::ArrLit(_) | Expr::DArrNew)))) {
            return cg_darr3_literal::cg_darr3_literal(es, env, sigs, strs, out, target);
        }
        if es.iter().any(|x| matches!(x, Expr::ArrLit(_) | Expr::DArrNew)) {
            return cg_darr2_literal::cg_darr2_literal(es, env, sigs, strs, out, target);
        }
        if !es.is_empty() && es.iter().all(|x| matches!(x, Expr::Str(_))) {
            return cg_value_all_strings::cg_value_all_strings_literal(es, strs, out);
        }
        if cg_value_all_strings::measured_repetitions(es) {
            return cg_value_all_strings::emit_computed(es, env, sigs, strs, out, target);
        }
        if es.iter().all(|x| matches!(x, Expr::Int(_) | Expr::Log(_))) && es.iter().any(|x| matches!(x, Expr::Log(_))) {
            return cg_darr1_literal::cg_darr1_literal(es, out);
        }
        if !es.is_empty() && es.iter().all(|x| matches!(x, Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_))) && es.iter().any(|x| matches!(x, Expr::Str(_) | Expr::Nil)) {
            return cg_darrdyn_literal::cg_darrdyn_literal(es, strs, out);
        }
    }
    if let Expr::Str(s) = e {
        let idx = strs.len();
        strs.push(s.clone());
        out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n", idx));
        out.push_str(&format!("    mov ${}, %edx\n", s.as_bytes().len()));
    } else {
        cg_expr(e, env, sigs, strs, out, target);
    }
}
