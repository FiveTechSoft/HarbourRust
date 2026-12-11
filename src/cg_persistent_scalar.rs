// cg_persistent_scalar, extracted from hbc.rs in round 195
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-194: the code moved verbatim. This is the whole top-level
// function L17103-L17113 (11 lines by brace count) pre-move.
// NO comment moves with it: the comment block L17088-L17099
// documents the CgFrame enum at L17100 (lesson 190), and the
// two blanks L17101-L17102 sit above the fn; the splice
// removes the fn plus ONE blank (L17102), leaving exactly one
// blank between the enum and fn cg_persistent_store (which
// follows immediately at L17114 with no blank of its own).
// One mod line is added after mod cg_send_discard (hbc.rs
// L169): mod cg_persistent_scalar. hbc.rs: 27730 -> 27719
// lines (-11 net).
// NAME SHARING: the module is named the same as the fn, so
// the three hbc.rs call sites qualify to the module path
// (round-160 lesson (2)):
// cg_persistent_scalar::cg_persistent_scalar(...), and the
// fn keeps its name inside src/cg_persistent_scalar.rs (no
// _helper suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): ZERO
// return in the span (word-boundary regex, lesson 119);
// the tail is the match expression itself, whose arms are
// all expressions. The match keyword IS present (the fn's
// own match on expr_ty, 4 arrows, all inside the moved
// span) -- a whole-fn verbatim move, so it moves with the
// fn. ZERO break, ZERO continue, ZERO closures, ZERO
// nested fn items. Free names: cg_value (module), expr_ty
// (module), cg_i64_tagged (fn in hbc.rs L15222), fresh_lbl
// (fn in hbc.rs L804), Ty, plus the signature types Expr,
// CgLocal, Sig, Target -- so the module needs the one
// import line below (cg_afill_array_builtins.rs precedent
// for cg_i64_tagged, expr_ty and fresh_lbl by name;
// bin_concat.rs precedent for cg_value).
// Labels: the Dyn arm emits ONE dot-label definition per
// call, Lpscalar with a fresh number, with 3 je jumps to
// it (tags 0, 9, 1; tag 3 falls through) and one jne to
// hbc_persistent_scalar_limit; the I64 arm (cg_i64_tagged)
// and the Bool arm emit no labels. No numeric labels.
// Call sites: hbc.rs:17121 (ArrLit loop inside
// cg_persistent_store), 17133 (else branch inside
// cg_persistent_store), 20786 (RefDyn branch of the Dyn
// array-cell store); post-move they land at 17110, 17122
// and 20775 (-11). No other src file uses the fn.
// Coverage note: probes in ~/workspace/hr-gate195/probes/,
// verified on the before binary (probe195.py, PROBE195 OK,
// 235 probes x 2 modes -- 11 new + 224 round-194/193/192/
// 191/190/189/188/187/186/185/184/183/182/181/180/179/178/
// 177/176/175/174/173/172/171/170/169 controls). The only
// call site reachable from a compiling program is the
// else branch of cg_persistent_store (scalar store into a
// STATIC NIL var): I64 (p195-i64, prints 42), Bool
// (p195-bool, prints .T.), Dyn holding an int (p195-dyn,
// 1 Lpscalar def, 3 je, prints 7), Dyn holding NIL
// (p195-dyn-nul, prints NIL), Dyn holding a string
// (p195-limit, runtime limit fires, rc 1), Dyn holding an
// array (p195-refdyn-only, same limit, rc 1), I64 via a
// function call (p195-funcdyn, prints 33). The checker
// mirror of the unreachable arm pins the Str rejection
// (p195-str-reject). The other two call sites are
// unreachable in a compiling program, documented not
// forced (lesson 184/192): the ArrLit loop (L17121) -- a
// NIL STATIC cannot store an array (p195-arrlit4, checker
// rejection) and an array-initialised STATIC rebuilds via
// the S4 path (hbc_sarr_build, p195-arrlit7 ran 3 4 with
// 0 Lpscalar); the RefDyn cell site (L20786) -- an index
// store into a RefDyn STATIC is rejected by the checker
// (p195-refdyn-cell2). Control p195-cell pins that the
// shared-module-array cell store does not call this fn
// (0 Lpscalar, prints 10 99 30).

use super::{cg_i64_tagged, cg_value, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};
pub(crate) fn cg_persistent_scalar(e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    cg_value::cg_value(e,env,sigs,strs,out,target);
    match expr_ty::expr_ty(e,env,sigs) {
        Ty::I64 => cg_i64_tagged(out),
        Ty::Bool=>out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n"),
        Ty::Dyn=>{
            let k=fresh_lbl();
            out.push_str(&format!("    @HBC_TAG_KIND@cmp $0, %rax@HBC_TAG_END@\n    je .Lpscalar{}\n    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@\n    je .Lpscalar{}\n    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@\n    je .Lpscalar{}\n    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@\n    jne hbc_persistent_scalar_limit\n.Lpscalar{}:\n",k,k,k,k));
        }, _=>unreachable!("checked persistent scalar"),
    }
}
