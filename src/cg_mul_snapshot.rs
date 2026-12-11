// cg_mul_snapshot, extracted from hbc.rs in round 186
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-185: the code moved verbatim. This is the whole top-level
// function L15772-L15791 (20 lines by brace count) pre-move,
// WITH its own 3-line comment above it (L15769-L15771),
// confirmed by ~/workspace/hr-gate186/audit186.py (AUDIT186
// OK, 77 checks). The blank above the comment (L15768) is
// KEPT and the trailing blank L15792 is SPLICED with
// comment+fn (24 lines total), so exactly one blank remains
// between cg_concat_snapshot_ex (src/cg_concat_snapshot_ex.rs) and the
// comment "// Module STATIC array cells..." (src/const_array_init.rs; round 189). One `mod` line is inserted after
// `mod cg_string_dyn_concat;` (hbc.rs L166):
// `mod cg_mul_snapshot;`.
// NAME SHARING: the module is named the same as the fn, so
// the call sites qualify to the module path (round-160 lesson
// (2)): the qualified calls, and hbc.rs imports nothing new --
// the name now denotes the MODULE. The fn keeps its name
// inside the new module (no `_helper` suffix, rounds 159/161/
// 166 precedent).
// Separability audit (before touching anything): the fn
// carries TWO `return;` statements, one at the end of each
// static arm (I64 arm, F64 arm). Both are inside the fn BODY
// PROPER -- each is the last statement of its own `if`
// block, which closes on the very next line -- NOT inside a
// dispatcher match (there is no `match` and no `=>` in the
// span at all), so a verbatim whole-fn move conserves them
// exactly (round-185 warning; the return-equivalence argument
// is this paragraph). ZERO `break` / ZERO `continue`, ZERO
// closures (0 pipes in the raw span), ZERO nested fn items.
// Free names exactly {expr_ty, cg_value, dyn_expr_owned,
// cg_expr, cg_data_value, fresh_lbl, Ty, Expr, CgLocal, Sig,
// Target}, so the module needs exactly one `use super`
// statement (see below). cg_value and dyn_expr_owned are
// already modules (their calls in the body are
// module-qualified) and expr_ty is a module too; cg_expr,
// cg_data_value and fresh_lbl are still plain fns in hbc.rs,
// imported through `use super` exactly like cg_mul_snapshot
// was in round 184. Labels: exactly two fresh-label
// definitions in the raw span (msdone / msnf, one per Dyn-arm
// outcome), counted as DEFINITIONS, not jumps (lesson 135);
// msdone has 3 jumps + 1 def, msnf 1 jump + 1 def. The
// lesson-160 exact marker needs a single-letter suffix and
// catches none of them here (verified 0 in audit186.py), so
// the per-label exact regexes are the tool for this fn.
// Unlike its siblings cg_dyn_dyn_plus and cg_dyn_dyn_mul,
// this fn has NO bigmul guard and NO overflow label: the
// static arms return before the Dyn tail, and the Dyn tail
// emits only the two snapshot labels. The int/float
// distinction is by STATIC type (expr_ty), not by tag at
// runtime: the I64 arm emits cg_expr + mov/xor (an integer
// cell, tag 0, nothing to own); the F64 arm emits
// cg_data_value (an owned heap float pair). The Dyn tail
// calls cg_value, then checks tag 0 / 9 (pass through,
// already owned/integer), tag 5 (borrowed float ->
// hbc_float_clone unless dyn_expr_owned), else (borrowed
// non-number -> NIL tag 1, payload 0, unless owned).
// The fn gains pub(crate): it is called from 4 sites --
// cg_dyn_dyn_mul.rs:92,94 (the two Dyn+Dyn operand
// snapshots) and hbc.rs:27547 (cg_dyn_abs) / 27566
// (cg_minmax_snapshot, the non-I64 arm).
// Call sites, qualified with the module path: the module with
// an explicit `use super::{..., cg_mul_snapshot, ...}` line
// (cg_dyn_dyn_mul.rs:87) keeps it TEXTUALLY UNCHANGED (it
// now binds the module instead of the fn, round-160 lesson
// (2)); the two hbc.rs sites qualify in place.
// LIVE POINTERS (round-165 lesson (2)): ONE, in
// src/cg_string_dyn_concat.rs:10-11, naming
// cg_mul_snapshot's closing brace line ("(closing brace
// L15790)"); rewritten here WITHOUT a line number
// (round-181 precedent) to name src/cg_mul_snapshot.rs.
// The other mentions of the name in module headers
// (cg_dyn_dyn_plus.rs:6,12, cg_dyn_dyn_mul.rs:6,9,11,
// cg_string_dyn_concat.rs:6) are round-183/184/185
// historical geometry prose, not live pointers, and stay
// untouched, as do the historical notes under docs/.
// `mod cg_mul_snapshot;` sits at hbc.rs L167, right after
// `mod cg_string_dyn_concat;`.
// Coverage note: probes in ~/workspace/hr-gate186/probes/,
// verified on the before binary (probe186.py, PROBE186 OK,
// 144 probes x 2 modes): p186-mul-f64 -- Dyn int * F64
// literal via mul_mixed_tys, F64 arm (float_new 2) + Dyn arm
// (msdone/msnf 1; stdout '6.0'); p186-mul-i64-left -- I64
// literal * Dyn, I64 arm (float_new 1) + Dyn arm (stdout
// '6'); p186-min-f64 / p186-max-f64 -- min/max(Dyn, F64
// literal), F64 arm via cg_minmax_snapshot + Dyn arm, all 15
// Lmm defs 1 (stdout '2.5' / '3'); p186-abs-dynint /
// p186-abs-dynfloat -- abs(Dyn), Dyn arm, all 5 Lab defs 1
// (stdout '7' / '2.5'); p186-abs-dynstr -- abs(Dyn "ab"),
// Dyn arm non-number -> NIL -> abs error arm (run rc 1,
// BASE/1089); p186-seq -- Dyn * F64 inside BEGIN SEQUENCE
// (seq_pop 2, seq_unwind 4, dfree 11; stdout '6.0' /
// 'after'). Plus the 136 round-185 probes as controls. The
// Dyn+Dyn `+` case does NOT reach cg_mul_snapshot through
// cg_dyn_dyn_plus (the plus arm fires first in
// cg_bin_expr.rs); the Dyn+Dyn `*`/`-` case reaches it
// through cg_dyn_dyn_mul, covered by the p184 controls.
use super::{cg_data_value, cg_expr, cg_value, dyn_expr_owned, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

// Dyn*Dyn (marked: only under the Dyn consumers dyn-dyn-plus already uses). Both integer payloads keep the
// integer product; a float on either side multiplies as doubles (dec = sum of the operands' dec, like Harbour) into an owned heap float. Any other kind is a type error after BOTH operands evaluated.
// Operand snapshots are exclusively owned: borrowed floats are cloned, borrowed non-numbers become NIL.
pub(crate) fn cg_mul_snapshot(e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    if expr_ty::expr_ty(e,env,sigs)==Ty::I64 {
        // static integer operand: an integer cell (tag 0), nothing to own
        cg_expr(e,env,sigs,strs,out,target);
        out.push_str("    mov %rax, %rdx\n    xor %eax, %eax\n");
        return;
    }
    if expr_ty::expr_ty(e,env,sigs)==Ty::F64 {
        // static float operand: an owned heap float pair (dec and width from the static metadata)
        cg_data_value(e,env,sigs,strs,out,target);
        return;
    }
    cg_value::cg_value(e,env,sigs,strs,out,target);
    let k=fresh_lbl();
    out.push_str(&format!("    @HBC_TAG_KIND@cmp $0, %rax@HBC_TAG_END@\n    je .Lmsdone{k}\n    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@\n    je .Lmsdone{k}\n    cmp $5, %al\n    jne .Lmsnf{k}\n"));
    if !dyn_expr_owned::dyn_expr_owned(e) { out.push_str("    call hbc_float_clone\n"); }
    out.push_str(&format!("    jmp .Lmsdone{k}\n.Lmsnf{k}:\n"));
    if !dyn_expr_owned::dyn_expr_owned(e) { out.push_str("    mov $1, %eax\n    xor %edx, %edx\n"); }
    out.push_str(&format!(".Lmsdone{k}:\n"));
}
