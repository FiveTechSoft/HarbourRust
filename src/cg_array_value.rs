// cg_array_value, extracted from hbc.rs in round 167
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-166: the code moved verbatim. This is the whole top-level
// function L15637-L15655 (19 lines by brace count) pre-move
// plus its 5-line fn-specific header comment L15632-L15636,
// confirmed by ~/workspace/hr-gate167/audit167.py (AUDIT167 OK,
// 59 checks). The comment moves WITH the fn (it documents this
// fn, not the batch); the next fn, expr_ty, keeps its place
// directly after, separated by one blank line.
// NAME SHARING: none. No module named cg_array_value exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent: the suffix is
// only for a same-named fn elsewhere); the fn keeps its name
// inside src/cg_array_value.rs.
// Separability audit (before touching anything): the fn
// returns () and matches on the expression: ArrLit elements
// via cg_expr into frame slots, Var whole-array COPY element
// by element from the source slots, `_ => unreachable!`
// (checker guarantees only literals and variables produce
// array values here). It contains ZERO return / break /
// continue -- the fn falls through to its end, so no
// return-equivalence argument is needed at all (round-164
// shape). ONE closure (`|v|`), capturing only `id` (a
// match-pattern binding, local to this fn) -- it moves
// verbatim (round-120 lesson). Parameter use (signature +
// body): e 2 / off 4 / env 3 / sigs 2 / strs 2 / out 5 /
// target 2. Free names exactly {cg_expr, CgLocal, Expr, Sig,
// Target, Ty} (the fn's own name, the Expr::*/Ty::* variants,
// keywords, the `str` primitive and the `_` wildcard pattern
// are not free names, round-159/162/163/164 lessons), so the
// module needs exactly one `use super` statement (see below).
// The fn gains pub(crate): it is called from hbc.rs itself.
// Call sites, both qualified with the module path (round-160
// lesson (2)): TWO bare calls, both in hbc.rs, both
// `Ty::Arr(_)` arms inside cg_stmts -- L18834 (LOCAL
// declaration init) and L20448 (reassignment). No import line
// exists for it anywhere (the call sites live in hbc.rs
// itself); `mod cg_array_value;` sits at hbc.rs L147, right
// after `mod cg_value;`.
// Coverage note: probes in ~/workspace/hr-gate167/probes/,
// verified on the before binary (probe167.py, 0 failures):
// one probe per branch x call site (lit / var / reassign-lit
// / reassign-var), exact stdout in both modes. The Var COPY
// probes are read-only after the copy: the checker REJECTS
// copy-then-write (the Copy-vs-share MODEL difference is
// guarded). The fn emits no labels of its own, so coverage
// is the run + the marker totals.
use super::{cg_expr, CgLocal, Expr, Sig, Target, Ty};

// Emit an array-producing expression into a frame slot: a literal stores
// each element left to right; a whole-array variable COPIES (Rust [i64; N]
// is Copy - verified against rustc: mutating the copy leaves the source
// intact; Harbour shares a reference instead, a registered MODEL
// difference). Element k sits 8*k bytes below the first slot.
pub(crate) fn cg_array_value(e: &Expr, off: usize, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    match e {
        Expr::ArrLit(es) => {
            for (k, item) in es.iter().enumerate() {
                cg_expr(item, env, sigs, strs, out, target);
                out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off - 8 * k));
            }
        }
        Expr::Var(id) => {
            let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
            let n = match v.ty { Ty::Arr(n) => n, _ => unreachable!("checked") };
            for k in 0..n {
                out.push_str(&format!("    mov -{}(%rbp), %rax\n", v.off - 8 * k));
                out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off - 8 * k));
            }
        }
        _ => unreachable!("only literals and variables produce array values in this increment"),
    }
}
