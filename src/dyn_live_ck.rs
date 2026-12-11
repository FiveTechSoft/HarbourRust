// dyn_live_ck, extracted from hbc.rs in round 172
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-171: the code moved verbatim. This is the whole top-level
// function L15719-L15721 (3 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate172/audit172.py (AUDIT172 OK,
// 87 checks), plus the 3-line DYNSEND2b comment L15716-L15718,
// which moves WITH the fn: it sits directly above dyn_live_ck
// with no blank between and documents the shared predicate
// (it "documents dyn_live_ck/cg" -- round-170 note). The splice
// removes comment + both twins + trailing blank L15716-L15725
// (10 lines), so exactly one blank (L15715) remains between
// object_dyn_slots' close (L15714) and the Layout-pass comment
// (round-169 splice shape: comment + fn + trailing blank, here
// with two fns). Two `mod` lines are added after
// `mod collect_byref_variants;` (hbc.rs L151): `mod dyn_live_ck;`
// and `mod dyn_live_cg;`.
// NAME SHARING: none. No module named dyn_live_ck exists and no
// same-named fn exists anywhere else, so no `_helper` suffix
// applies (rounds 159/161/166 precedent); the fn keeps its name
// inside src/dyn_live_ck.rs.
// Separability audit (before touching anything): the fn is a
// single `matches!` tail expression -- ZERO return / break /
// continue, so no return-equivalence argument is needed at all
// (round-164/167 shape). TWO closures, both moving verbatim
// with the body (round-120): `find(|v| v.name == *p)` captures
// `p`, bound by the `Expr::Var(p)` pattern in this same body,
// and `is_some_and(|v| v.ty == Ty::Dyn)` captures nothing.
// Free names exactly {Expr, Ty, Local} (the Expr::*/Ty::*
// variants, the `_` wildcard pattern, the fn's own name, the
// pattern bindings, the method names after `.` and the
// `matches!` macro are not free names, rounds 159/162/163/164
// lessons), so the module needs exactly one `use super`
// statement (see below). `Local` (hbc.rs:4391) has `name` /
// `ty` fields.
// Parameter use: e 1 / env 1 in the body.
// The fn gains pub(crate): it is called from hbc.rs itself.
// Call sites, qualified with the module path (round-160
// lesson (2)): TWO bare calls, both in hbc.rs itself --
// L6600 (type_expr Call-arg arm) and L9924 (checker Send arm).
// No import line exists anywhere (the call sites live in
// hbc.rs itself); `mod dyn_live_ck;` sits at hbc.rs L152,
// right after `mod collect_byref_variants;`.
// Coverage note: probes in ~/workspace/hr-gate172/probes/,
// verified on the before binary (probe172.py, 0 failures):
// p172-dynlive -- Dyn-param send with two unrelated classes
// defining Ping (ambiguity forces the dynamic path): dynamic
// emit in the hbc_fn_callit segment (1 `jne hbc_type_error`,
// 2 `lea hrobj_desc_N(%rip), %rcx`, 1 `call hbc_type_error`),
// stdout 7 then 9; p172-dynlive-valtype -- `ValType(o:Ping())`
// exercises the L6600 checker arm and the cg_valtype
// dyn_live_cg arm, stdout "N" then "N"; p172-static -- the
// false branch: same classes, receiver a static Obj local, so
// the send takes the static vtable path (0 dynamic markers in
// the hbc_fn_main segment), stdout 7 then 9. No admissible
// shadow probe: the checker rejects a same-named inner binding
// (duplicate local; `for` var reuse) -- the DYNSEND2b
// innermost-wins clause is covered by the static control
// instead (precedent 169/151: document branches without an
// admissible probe rather than forcing one). Plus the round-171
// probes as controls.
use super::{Expr, Local, Ty};

// DYNSEND2b: a name registered for dynamic dispatch hijacks a send only
// when the INNERMOST binding of that name is the tagged slot; a same-named
// binding of a sibling or inner scope keeps its static dispatch.
pub(crate) fn dyn_live_ck(e: &Expr, env: &[Local]) -> bool {
    matches!(e, Expr::Send(o, _, _) if matches!(o.as_ref(), Expr::Var(p) if env.iter().rev().find(|v| v.name == *p).is_some_and(|v| v.ty == Ty::Dyn)))
}
