// obj_fresh, extracted from hbc.rs in round 175
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-174: the code moved verbatim. This is the whole top-level
// function L15728-L15730 (3 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate175/audit175.py (AUDIT175 OK,
// 54 checks, first pass), plus the 3-line "An Obj-typed
// call/send result is a FRESH owned reference at the call"
// comment L15725-L15727, which moves WITH the fn: it sits
// directly above the fn with no blank between and documents
// exactly this fn's contract (a Call/Send/SelfGet result of
// Obj type is a fresh owned reference at the call site;
// borrowed returns are retained, fresh returns transfer;
// hrobj_new starts at 1; vars and everything else are shared
// and need a retain). The 4-line "Layout pass" comment
// L15720-L15723 stays in hbc.rs: it documents the layout pass
// above, not this fn. The splice removes comment + fn +
// trailing blank L15725-L15731 (7 lines) and KEEPS the blank
// L15724, so exactly one blank remains between the Layout
// comment and the iif_mixed comment. One `mod` line is added
// after `mod cg_ext_call;` (hbc.rs L155): `mod obj_fresh;`.
// NAME SHARING: none. No module named obj_fresh exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent); the fn keeps
// its name inside src/obj_fresh.rs.
// Separability audit (before touching anything): ZERO `return`,
// ZERO `break`, ZERO `continue` -- the body is a single
// boolean expression (the tail expression of the fn). ZERO
// closures: the two bars on the body line are the or-pattern
// separators of the Call/Send/SelfGet pattern. Free names
// exactly {CgLocal, Expr, Sig, Ty, expr_ty}, so the module
// needs exactly one `use super` statement (see below).
// expr_ty is the already-moved module (mod at hbc.rs:148);
// Ty is the enum at hbc.rs:323, Expr at hbc.rs:788, Sig at
// hbc.rs:4094, CgLocal at hbc.rs:14913. The fn emits NO fresh
// labels (no fresh_lbl call; the Obj-null label lives at a
// CALL site, hbc.rs:15131, not in this fn), so no
// label-collision question arises. The fn gains pub(crate):
// it is called from 14 sites -- 8 in hbc.rs (cg_data_value
// L15131; cg_stmts L18079, L18261, L18277, L18403, L19531,
// L19776, L19789) and 6 in already-moved modules
// (cg_send.rs:361 and :385, cg_generic_call_builtins.rs:294
// and :310, cg_mutex_builtins.rs:175,
// cg_threadstart_builtins.rs:116).
// Call sites, qualified with the module path (round-160
// lesson (2)): the `use super::{..., obj_fresh, ...}` import
// lines in the four modules stay textually identical -- the
// imported name now denotes the MODULE -- and only the call
// sites qualify to the module path; the hbc.rs call sites
// qualify the same way. Three hbc.rs call-site lines carry
// format strings with the Obj-null label text (L15131,
// L18277, L19531): substitution is code-only with a
// string-skipping scanner (round-168 lesson (1)).
// `mod obj_fresh;` sits at hbc.rs L156, right after
// `mod cg_ext_call;`.
// Coverage note: probes in ~/workspace/hr-gate175/probes/,
// verified on the before binary (probe175.py, PROBE175 OK):
// p175-objfresh-decl -- local decl, fresh vs borrowed;
// p175-objfresh-ret -- RETURN fresh vs borrowed;
// p175-objfresh-send -- send/DATA read on a fresh vs borrowed
// receiver; p175-objfresh-sendstore -- REJECT (assigning to a
// member of a call result is not in this increment, so the
// receiver-store site has no admissible run probe);
// p175-objfresh-assign -- Obj sharing reassign + Dyn-slot
// Obj assign; p175-objfresh-call -- generic call with Obj
// args; p175-objfresh-data -- REJECT (hb_base64decode rejects
// Obj args, so the cg_data_value Obj arm has no admissible
// run probe). Plus the round-174/173/172/171/170/169 probes
// as controls.
use super::{expr_ty, CgLocal, Expr, Sig, Ty};

// An Obj-typed call/send result is a FRESH owned reference at the call
// site (borrowed returns are retained, fresh returns transfer; hrobj_new
// starts at 1). A1 object-array indexed reads retain in hbc_oarr_get.
// Vars and everything else are shared and need a retain.
pub(crate) fn obj_fresh(e: &Expr, env: &[CgLocal], sigs: &[Sig]) -> bool {
    if let Expr::Index(id, _) = e {
        return env.iter().rev().find(|v| v.name == *id).is_some_and(|v| matches!(v.ty, Ty::DArrObj(_)));
    }
    matches!(e, Expr::Call(..) | Expr::Send(..) | Expr::SelfGet(..)) && matches!(expr_ty::expr_ty(e, env, sigs), Ty::Obj(_))
}
