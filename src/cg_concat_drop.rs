// cg_concat_drop, extracted from hbc.rs in round 182
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-181: the code moved verbatim. This is the whole top-level
// function L15767-L15775 (9 lines by brace count) pre-move,
// with its 2-line own comment L15765-L15766, confirmed by
// ~/workspace/hr-gate182/audit182.py (AUDIT182 OK, 58 checks).
// The blank L15764 above the comment is KEPT and the trailing
// blank L15776 is removed with the splice (round-174 splice
// shape), so exactly one blank remains between
// `fn cg_concat_snapshot_ex` (now src/cg_concat_snapshot_ex.rs) and
// `fn cg_dyn_dyn_plus` (now directly after the kept blank).
// The splice removes exactly comment + fn + trailing blank
// L15765-L15776 (12 lines). One `mod` line is added after
// `mod cg_concat_snapshot;` (hbc.rs L162):
// `mod cg_concat_drop;`.
// NAME SHARING: the module is named the same as the fn, so
// the call sites qualify to the module path (round-160 lesson
// (2)): `cg_concat_drop::cg_concat_drop(...)`, and hbc.rs
// imports nothing new -- the name now denotes the MODULE.
// The fn keeps its name inside src/cg_concat_drop.rs (no
// `_helper` suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything):
// straight-line emission, ZERO `return` / ZERO `break` /
// ZERO `continue`, so no return-equivalence argument is
// needed at all (round-164/167 shape). ONE closure `|c|`
// (the CLASSES.with predicate), capturing nothing: `c` is
// its own parameter, verified by exact-line match (round-176
// lesson (2)). ZERO nested fn items. Free names exactly
// {cg_dyn_stack_release, fresh_lbl, method_results, CLASSES},
// so the module needs exactly one `use super` statement
// (see below). The release call is already module-qualified
// in the body; the module is imported in `use super` the way
// the sibling modules do it (e.g. cg_dirmake.rs). Labels:
// exactly two fresh-label definitions in the raw span (one
// for the tag-8 object branch, one for the shared drop end),
// counted as DEFINITIONS, not jumps (lesson 135); the
// lesson-160 exact marker needs a single-letter suffix and
// catches neither label here (verified 0 in audit182.py),
// so the per-label exact regexes are the tool for this fn.
// The fn gains pub(crate): it is called from 36 sites --
// 30 in hbc.rs itself (18 lines) and 6 in 4 modules
// (timestamp.rs x3, cg_bit_misc_builtins.rs, cg_valtype.rs,
// cg_dirmake.rs x1 each).
// Call sites, qualified with the module path: the three
// modules with an explicit `use super::{cg_concat_drop,
// ...}` line keep it TEXTUALLY UNCHANGED (it now binds the
// module); timestamp.rs uses `use super::*;`, so the module
// name is in scope there with no change (round-157 lesson
// (1) checked: no other file in src/ calls it).
// LIVE POINTERS (round-165 lesson (2)): none -- no line
// pointer anywhere names this fn's lines; the two prose
// mentions of the name in module comments stay untouched,
// as do the historical notes under docs/.
// `mod cg_concat_drop;` sits at hbc.rs L163, right after
// `mod cg_concat_snapshot;`.
// Coverage note: probes in ~/workspace/hr-gate182/probes/,
// verified on the before binary (probe182.py, PROBE182 OK,
// 120 probes x 2 modes): p182-dyndyn-str -- Dyn+Dyn string
// concat, 8 drops (obj/drop label-def pairs 8/8, dfree 15
// with 7 background, stdout 'abcd'); p182-dyndyn-int --
// Dyn+Dyn int concat, same drop markers (stdout 7);
// p182-abs-dyn -- abs(Dyn int), 2 drops (stdout 5);
// p182-minmax-dyn -- min/max(Dyn int), 12 drops (stdout 3/7);
// p182-class-drop -- Dyn+Dyn concat with a class defined,
// tag-13 arm live (je to the drop-end label 16, live jmp 8,
// cmp13 12, hrobj_release 14; stdout 'abcd');
// p182-print-dyn -- PRIVATE memvar Dyn + Str literal, Dyn+Dyn
// path with the int path pruned as statically unreachable,
// 6 drops (stdout 'abcd'). Plus the 114 round-181/180/179/
// 178/177/176/175/174/173/172/171/170/169 probes as controls.
// Peephole note (pre-existing): the jump to the drop-end
// label emitted after the dfree call is removed by the
// default peephole pass when the tag-13 block is absent
// (fall-through lands on the drop-end label); with a class
// defined the jump stays live. The print-site drop and the
// data-value drop have no isolated fixture -- covered by
// gate + manifest.
use super::{CLASSES, cg_dyn_stack_release, fresh_lbl, method_results};

// Full-kind drop for an OWNED snapshot, including invalid nonstring call
// returns. Mirrors Dyn slot cleanup, not the borrowed source's lifetime.
pub(crate) fn cg_concat_drop(out:&mut String,off:usize) {
    cg_dyn_stack_release::cg_dyn_stack_release(out,off,false);
    let k=fresh_lbl();
    out.push_str(&format!("    @HBC_TAG_KIND@cmpq $8, {off}(%rsp)@HBC_TAG_END@\n    jne .Lcsobj{k}\n    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lcsdrop{k}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n    jmp .Lcsdrop{k}\n.Lcsobj{k}:\n",off+8));
    if !method_results::active() && CLASSES.with(|c|!c.borrow().is_empty()) {
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $13, {off}(%rsp)@HBC_TAG_END@\n    jne .Lcsdrop{k}\n    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lcsdrop{k}\n    call hrobj_release\n",off+8));
    }
    out.push_str(&format!(".Lcsdrop{k}:\n"));
}
