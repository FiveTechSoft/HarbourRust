// cg_dbf_scalar_container, extracted from hbc.rs in round 192
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-191: the code moved verbatim. This is the whole top-level
// function L15986-L15990 (5 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate192/audit192.py (AUDIT192
// OK, 54 checks). The trailing blank L15991 is SPLICED with
// the fn (6 lines removed total: fn 5 + blank 1). One mod line
// is added after mod cg_str_contains (hbc.rs L167):
// mod cg_dbf_scalar_container. hbc.rs: 27774 -> 27769 lines
// (-5 net).
// COMMENT RELOCATION (lesson 190; corrects the round-191
// note, which said the 3-line comment above the fn moves
// with it): the comment names true_label, a cg_cond_jump
// parameter, and an rcx/rax comparison with a 16-byte
// Windows slot -- it documents cg_cond_jump, not this fn
// (this fn emits cmpb on al and jumps to the runtime
// unsupported symbol). The comment is RELOCATED to
// directly above fn cg_cond_jump in hbc.rs in the same
// splice, not moved into this module.
// NAME SHARING: the module is named the same as the fn, so
// the twelve call sites qualify to the module path
// (round-160 lesson (2)):
// cg_dbf_scalar_container::cg_dbf_scalar_container(...),
// and no file imports anything new -- the name now denotes
// the MODULE. The fn keeps its name inside
// src/cg_dbf_scalar_container.rs (no _helper suffix, rounds
// 159/161/166 precedent).
// Separability audit (before touching anything): ZERO
// return / ZERO break / ZERO continue (word-boundary regex,
// lesson 119), so no return-equivalence argument is needed
// at all (round-164/167 shape). The fn is a single if with
// one push_str: ZERO match expressions, ZERO matches macro,
// ZERO nested fn items. One closure, written as pipe-v-pipe
// v dot get, captures NOTHING (v is its own parameter),
// moves verbatim (lesson 120/135). Free names: DBF_USED
// (thread-local), expr_ty (module), Ty, plus the signature
// types Expr, CgLocal, Sig -- so the module needs the one
// import line below (DBF_USED import precedent:
// cg_bin_expr.rs). Labels: the fn EMITS no labels -- the
// emitted text jumps to the runtime unsupported symbol,
// twice per emission (one jump after the cmpb 2 test, one
// after the cmpb 4 test). No counters, no fresh label
// calls, no dot-label patterns in the span.
// Call sites, all qualified with the module path:
// hbc.rs:17911 (Stmt::Local hash-literal value),
// hbc.rs:19504 (Stmt::Assign hash-literal value),
// hbc.rs:19827 (Stmt::AAdd scalar element),
// hbc.rs:20432 (Stmt::AAddSub scalar element),
// hbc.rs:20485 (Stmt::AAddSub2 scalar element),
// hbc.rs:20542 (Stmt::AAddSub3 scalar element),
// hbc.rs:20701 (Stmt::HFill value),
// hbc.rs:20866 (Stmt::ArrSet Hash branch, h[k] := v),
// hbc.rs:20898 (Stmt::ArrSet DArr branch, a[i] := v),
// hbc.rs:21002 (Stmt::ArrSet2), hbc.rs:21052
// (Stmt::ArrSet3), hbc.rs:21096 (Stmt::ArrSet4).
// No comment mentions of the name in hbc.rs.
// LIVE POINTERS (round-165 lesson (2)): none -- no other
// src file uses the fn; the only docs mention is the
// round-191 note's Next candidate paragraph, historical.
// Coverage note: probes in ~/workspace/hr-gate192/probes/,
// verified on the before binary (probe192.py, PROBE192 OK,
// 208 probes x 2 modes -- 20 new + 188 round-191
// controls). The guard fires only with DBF_USED active and
// a Dyn operand; its two arms are the borrowed-string tag
// (cmpb 2) and the owned-string tag (cmpb 4). The tag-2 arm
// is covered by p192-aadd-fieldstr (a DBF character field
// read via FieldGet returns a borrowed string); the tag-4
// arm by the six Dyn-string probes. A Dyn float boxes to
// tag 5 and passes through (p192-aadd-float, run rc 0),
// as does a Dyn int (tag 0) and a DBF numeric field read.
// Six of the twelve sites can never emit the guard: the
// checker rejects a Dyn value at AAddSub / AAddSub2 /
// AAddSub3 and ArrSet2 / ArrSet3 / ArrSet4 (nested array
// elements must be integers in this increment), so those
// sites are covered by six compile-reject probes plus two
// I64 run controls with DBF open and zero guard markers.

use super::{expr_ty, DBF_USED, CgLocal, Expr, Sig, Ty};
pub(crate) fn cg_dbf_scalar_container(e:&Expr,env:&[CgLocal],sigs:&[Sig],out:&mut String){
    if DBF_USED.with(|v|v.get()) && expr_ty::expr_ty(e,env,sigs)==Ty::Dyn {
        out.push_str("    cmpb $2, %al\n    je hbc_dbf_unsupported\n    cmpb $4, %al\n    je hbc_dbf_unsupported\n");
    }
}
