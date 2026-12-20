// cg_aview_whole_dispatch, extracted
// from hbc.rs in round 378
// (2026-12-19). Split of src/hbc.rs, same
// method as rounds 14-377: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// cg_aview_whole, one level shallower
// here). The inverse check in
// move378.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank or exempt lines in the body;
// its two comment lines move with it, and
// no comment sits above the signature.
//
// SECOND round of batch 377-386,
// accumulated uncommitted on c3b9df8e
// (batch 367-376; push confirmed in
// remote main as 6a4e48f over f5b9cdf,
// by ls-remote at the start of this
// round). Rounds accumulate locally in
// this batch; push preparation comes at
// batch close, after round 386:
// transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,387 lines; census378.log in
// ~/workspace/hr-gate378/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27
// and two bodies tie at 15:
// cg_sarr_root and cg_aview_whole.
// cg_aview_whole goes next as the
// smallest blast radius of the tie: it
// emits asm from the root's type alone,
// reads no thread-local or static and
// calls nothing, where cg_sarr_root
// reads CUR_FN and goes through
// module_static, and compute_int_only
// writes four thread-locals the checker
// reads program-wide (FD1_OPEN,
// FD1_PENDING, FD2_DEPS, INT_ONLY_DATA)
// and dereferences raw store pointers
// under unsafe. Its two call sites,
// cg_aview_cell in hbc.rs and
// cg_generic_call_builtins, keep the
// hbc.rs wrapper with name and
// signature exact, so no caller
// changes.
//
// What it does: materialize the
// array-view header for a checked root
// variable into the caller's scratch
// slot and leave its address in rax. A
// Ty::AView root forwards its existing
// header pointer and returns at once,
// storing no kind. Otherwise the kind
// word is 0 for Ty::Arr(n) (lea the
// root, mov $n as the length), 1 for
// DArr/DArrDyn/DArrS/DArrU and for
// Ty::Dyn, 2 for DArr2, 3 for DArr3
// and 4 for DArr4; the ptr/len pair
// comes from the root slot, except
// Dyn, whose tag-8 guard jumps to
// hbc_type_error before the count word
// at -8(DATA) is read. Any other type
// is unreachable!("checked view root").
// Measured bounds, kept as they are:
// mixed/string/fixed-size roots, DArr2
// and DArr3 roots and cells, Arr(n)
// literals, a Dyn root holding an
// array and view forwarding (whole,
// chained and by cell) all run; a Dyn
// root holding a string, NIL or an
// integer and a static root compile
// and type-error at runtime; scalar,
// string, hash, boolean, literal and
// NIL roots and a DArr4 literal are
// named checker rejections, so the
// kind-4 and unreachable arms are not
// reached from checked programs tried;
// a private/memvar root panics the
// compiler elsewhere (pre-existing,
// excluded from the probes).
//
// AUDIT: the one early return, in the
// AView arm, moves whole with the
// body; no break, continue, closure or
// recursion. No thread-local or static
// is read or written and no declaration
// moves; the free names are the Ty and
// CgLocal types via super::. The asm
// text, its @HBC_TAG_KIND@ markers and
// the emission order are byte-exact as
// before, so every caller's .s is
// unchanged.
//
// DESIGN (whole body as one helper):
// the arms are one header layout over
// one root type sharing the slot;
// splitting any arm out would publish
// a partial header whose caller could
// no longer hand the view on. The
// whole-body input is already exactly
// the caller's: the root, the scratch
// slot and the output in, the header
// address in rax out.
//
// EQUIVALENCE: the same root type
// emits the same header stores in the
// same order, the same Dyn guard
// fires, and the same view is handed
// on, exactly as before.

use super::{CgLocal, Ty};

pub(crate) fn cg_aview_whole_dispatch(v: &CgLocal, slot: usize, out: &mut String) {
if v.ty == Ty::AView {
    out.push_str(&format!("    mov -{}(%rbp), %rax\n", v.off));
    return;
}
let kind = match v.ty { Ty::Arr(_) => 0, Ty::DArr|Ty::DArrDyn|Ty::DArrS|Ty::DArrU=>1,Ty::DArr2=>2,Ty::DArr3=>3,Ty::DArr4=>4,Ty::Dyn=>1,_=>unreachable!("checked view root") };
if let Ty::Arr(n) = v.ty {
    out.push_str(&format!("    lea -{}(%rbp), %rax\n    mov ${}, %edx\n",v.off,n));
} else if v.ty == Ty::Dyn {
    // ains P2 stage 1: the ONLY Dyn bridge - tag-8 guard BEFORE the
    // count word at -8(DATA) is read; ptr = DATA, len = count.
    out.push_str(&format!("    mov -{}(%rbp), %rax\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n    mov -8(%rax), %rdx\n",v.off-8,v.off));
} else { out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n",v.off,v.off-8)); }
out.push_str(&format!("    movq ${}, -{}(%rbp)\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n    lea -{}(%rbp), %rax\n",kind,slot,slot-8,slot-16,slot));
}
