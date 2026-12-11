// dyn_live_cg, extracted from hbc.rs in round 172
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-171: the code moved verbatim. This is the whole top-level
// function L15722-L15724 (3 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate172/audit172.py (AUDIT172 OK,
// 87 checks). The fn has NO header comment of its own: the
// 3-line DYNSEND2b comment L15716-L15718 moves WITH its twin
// dyn_live_ck (it sits directly above dyn_live_ck and documents
// the shared predicate -- round-170 note: it "documents
// dyn_live_ck/cg"). This module states the shared semantics in
// one line below instead of duplicating the comment. The splice
// removes comment + both twins + trailing blank L15716-L15725
// (10 lines), so exactly one blank (L15715) remains between
// object_dyn_slots' close (L15714) and the Layout-pass comment
// (round-169 splice shape: comment + fn + trailing blank, here
// with two fns). Two `mod` lines are added after
// `mod collect_byref_variants;` (hbc.rs L151): `mod dyn_live_ck;`
// and `mod dyn_live_cg;`.
// NAME SHARING: none. No module named dyn_live_cg exists and no
// same-named fn exists anywhere else, so no `_helper` suffix
// applies (rounds 159/161/166 precedent); the fn keeps its name
// inside src/dyn_live_cg.rs.
// Separability audit (before touching anything): the fn is a
// single `matches!` tail expression -- ZERO return / break /
// continue, so no return-equivalence argument is needed at all
// (round-164/167 shape). TWO closures, both moving verbatim
// with the body (round-120): `find(|v| v.name == *p)` captures
// `p`, bound by the `Expr::Var(p)` pattern in this same body,
// and `is_some_and(|v| v.ty == Ty::Dyn)` captures nothing.
// Free names exactly {Expr, Ty, CgLocal} (the Expr::*/Ty::*
// variants, the `_` wildcard pattern, the fn's own name, the
// pattern bindings, the method names after `.` and the
// `matches!` macro are not free names, rounds 159/162/163/164
// lessons), so the module needs exactly one `use super`
// statement (see below). `CgLocal` (hbc.rs:14909) has `name` /
// `ty` fields.
// Parameter use: e 1 / env 1 in the body.
// The fn gains pub(crate): it is called from three already-moved
// modules (cg_valtype.rs:156, cg_send.rs:329, expr_ty.rs:183).
// Call sites, qualified with the module path (round-160
// lesson (2)): the three `use super::{..., dyn_live_cg, ...}`
// import lines stay textually identical -- the imported name now
// denotes the MODULE -- and only the call sites qualify to
// `dyn_live_cg::dyn_live_cg(...)`. `mod dyn_live_cg;` sits at
// hbc.rs L153, right after `mod dyn_live_ck;`.
// Coverage note: same probes as src/dyn_live_ck.rs (the
// p172-dynlive run exercises this fn at cg_send.rs:329, the
// p172-dynlive-valtype run at cg_valtype.rs:156, and expr_ty.rs
// :183 lies on the type path of both); see that module.
use super::{CgLocal, Expr, Ty};

// Same predicate as dyn_live_ck, over codegen locals: true when
// the send's receiver is a variable whose INNERMOST binding is a
// Dyn slot (DYNSEND2b semantics, documented in src/dyn_live_ck.rs).
pub(crate) fn dyn_live_cg(e: &Expr, env: &[CgLocal]) -> bool {
    matches!(e, Expr::Send(o, _, _) if matches!(o.as_ref(), Expr::Var(p) if env.iter().rev().find(|v| v.name == *p).is_some_and(|v| v.ty == Ty::Dyn)))
}
