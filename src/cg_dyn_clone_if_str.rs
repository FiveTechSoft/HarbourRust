// cg_dyn_clone_if_str, extracted from hbc.rs in round 180
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-179: the code moved verbatim. This is the whole top-level
// function L15734-L15738 (5 lines by brace count) pre-move,
// with NO own comment, confirmed by
// ~/workspace/hr-gate180/audit180.py (AUDIT180 OK, 73 checks).
// The blank L15733 above it is KEPT and the blank L15739 below
// it is removed with the splice, so exactly one blank remains
// between `fn hash_cell_borrow` (src/hash_cell_borrow.rs; round 188) and the
// `cg_concat_snapshot` comment (now src/cg_concat_snapshot.rs, round 181;
// shape). The splice removes exactly fn + trailing blank
// L15734-L15739 (6 lines). One `mod` line is added after
// `mod cg_dyn_stack_release;` (hbc.rs L160):
// `mod cg_dyn_clone_if_str;`.
// NAME SHARING: none. No module named cg_dyn_clone_if_str
// exists; the fn keeps its name inside
// src/cg_dyn_clone_if_str.rs (no `_helper` suffix, rounds
// 159/161/166 precedent).
// Separability audit (before touching anything): straight-line
// emission, ZERO `return` / ZERO `break` / ZERO `continue`, so
// no return-equivalence argument is needed at all (round-164/
// 167 shape). ZERO closures (no `|` bars at all in the
// code-stripped span), ZERO nested fn items. Free names exactly
// {method_results}, so the module needs exactly one
// `use super` statement (see below). method_results is the
// module declared at hbc.rs:18, whose `active()` the body
// calls once. Labels: ZERO fresh_lbl labels; THREE fixed
// numeric local labels (86, 88, 89), one forward jump + one
// definition each (6 occurrences in the raw span) -- numeric
// labels are reusable by design in GAS (86f/88f/89f), so no
// collision question arises (tools/audit_labels.py re-checks
// the whole tree after the move). The fn gains pub(crate): it
// is called from 30 sites (11 in hbc.rs plus 19 in 10
// modules).
// Call sites, qualified with the module path (round-160
// lesson (2)): every calling module already imports
// `cg_dyn_clone_if_str` in its `use super` line, which stays
// textually identical -- the imported name now denotes the
// MODULE -- and only the call sites qualify to the module
// path. No `use super::*;` caller among them (round-166
// lesson (3)).
// LIVE POINTERS (round-165 lesson (2)): src/cg_iif_tagged.rs:47
// pointed at the fn with a stale line number (15800 vs the
// true L15734); it is rewritten here to name
// src/cg_dyn_clone_if_str.rs with no line number. The
// historical prose mentions in hbc.rs:13984,14547,18432 and
// cg_generic_call_builtins.rs:278 carry no line number and
// stay untouched.
// `mod cg_dyn_clone_if_str;` sits at hbc.rs L161, right after
// `mod cg_dyn_stack_release;`.
// Coverage note: probes in ~/workspace/hr-gate180/probes/,
// verified on the before binary (probe180.py, PROBE180 OK,
// 108 probes x 2 modes): p180-print-dyn-str -- the `?` print
// path over a borrowed Dyn local string (float_clone 2;
// stdout 'ab'); p180-print-dyn-int -- same path over a
// borrowed Dyn local int (float_clone 2, strcpy 2; stdout 42);
// p180-iif-dyn-str -- the iif path, both arms Ty::Dyn
// (float_clone 4; stdout 'ab'); p180-data-dyn -- the DATA
// path, a Dyn method param assigned to a class DATA slot
// (float_clone 1, hrobj_retain 3; stdout 'hello');
// p180-foreach-dyn -- FOR EACH over an array of strings
// (float_clone 1; stdout x / y / z / 987);
// p180-method-tag13 -- the tag-13 retain guard (verbatim copy
// of tests/method-arrays-b2/basic.prg, a B2 program;
// float_clone 9, hrobj_retain 13; stdout 4 4 r3 / 5 5 tail).
// Plus the 102 round-179/178/177/176/175/174/173/172/171/
// 170/169 probes as controls. Tried and DISCARDED (measured,
// not pinned): a PRIVATE memvar Dyn (`private s := "hello"`,
// `? s`) is owned, so the print path skips the clone
// (float_clone 0); a StrOwn local in iif (`local s :=
// "a"+"b"`, `? iif(.T., s, 42)`) fails the both-arms-Dyn
// guard (float_clone 0); FOR EACH over a STRING takes the
// string machinery, not cg_foreach_obj (float_clone 0).
// The hashdrop/dynobjdrop counts pinned in the iif (1),
// data-dyn (1) and method-tag13 (5/5) probes are background
// from cg_dyn_stack_release emissions elsewhere in those
// programs, not from this fn. No admissible run probe for
// the tag-13 arm outside a B2 program, nor for the tag-2 vs
// tag-4 distinction as a static marker (both tags take the
// same strcpy branch) -- both covered by gate + manifest.
use super::{method_results};

pub(crate) fn cg_dyn_clone_if_str(out: &mut String) {
    if method_results::active(){out.push_str("    cmp $13, %rax\n    jne 86f\n    mov %rdx, %rdi\n    call hrobj_retain\n86:\n");}
    out.push_str("    call hbc_float_clone\n");
    out.push_str("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je 88f\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne 89f\n88:\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n89:\n");
}
