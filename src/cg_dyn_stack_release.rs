// cg_dyn_stack_release, extracted from hbc.rs in round 179
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-178: the code moved verbatim. This is the whole top-level
// function L15731-L15751 (21 lines by brace count) pre-move,
// plus its 2-line comment L15729-L15730, confirmed by
// ~/workspace/hr-gate179/audit179.py (AUDIT179 OK, 92 checks).
// The comment moves WITH the fn: it sits directly above it
// with no blank between and documents exactly this fn's
// contract (release a tag-4 snapshot at an rsp offset,
// optionally preserving the result pair). The 4-line "Layout
// pass" comment L15724-L15727 stays in hbc.rs: it documents
// the layout pass above (the collect fn closes L15722), not
// this fn (round-175/176/177 precedent). The splice removes
// exactly comment + fn L15729-L15751 (23 lines). There is NO
// trailing blank -- `fn hash_cell_borrow` (src/hash_cell_borrow.rs; round 188)
// starts directly after it -- and the blank L15728 is KEPT, so exactly one blank
// remains between the Layout comment and hash_cell_borrow.
// One `mod` line is added after `mod dyn_expr_owned;`
// (hbc.rs L159): `mod cg_dyn_stack_release;`.
// NAME SHARING: none. No module named cg_dyn_stack_release
// exists; the fn keeps its name inside
// src/cg_dyn_stack_release.rs (no `_helper` suffix, rounds
// 159/161/166 precedent).
// Separability audit (before touching anything): straight-line
// emission, ZERO `return` / ZERO `break` / ZERO `continue`, so
// no return-equivalence argument is needed at all (round-164/
// 167 shape). ZERO closures (no `|` bars at all in the
// code-stripped span), ZERO nested fn items. Free names exactly
// {fresh_lbl, method_results}, so the module needs exactly one
// `use super` statement (see below). fresh_lbl is the top-level
// fn at hbc.rs:788; method_results is the module declared at
// hbc.rs:18, whose `active()` the body calls. Labels: FOUR
// occurrences in the raw span, all fresh_lbl-fed: the hashdrop
// label (jump L15737 + definition L15741) and the dynobjdrop
// label (jump L15744 + definition L15748) -- ONE definition
// each (round-135 lesson: count DEFINITIONS, not jumps). Both
// labels are per-call fresh, so no collision question arises
// (tools/audit_labels.py re-checks the whole tree after the
// move). The fn gains pub(crate): it is called from 72 sites
// (29 in hbc.rs over 27 lines -- L27737 and L27739 carry two
// calls each -- plus 43 in 21 modules).
// Call sites, qualified with the module path (round-160
// lesson (2)): every calling module already imports
// `cg_dyn_stack_release` in its `use super` line, which stays
// textually identical -- the imported name now denotes the
// MODULE -- and only the call sites qualify to the module
// path. The two `use super::*;` callers (method_arrays.rs:2,
// method_results.rs:2) need no import change at all (round-166
// lesson (3)).
// LIVE POINTERS (round-165 lesson (2)): src/cg_ext_call.rs:37
// pointed at the fn with a stale line number (15882 vs the
// true L15731); it is rewritten here to name
// src/cg_dyn_stack_release.rs with no line number. The two
// prose mentions in src/dyn_expr_owned.rs:13,16 describe the
// ROUND-178 splice itself and stay untouched.
// `mod cg_dyn_stack_release;` sits at hbc.rs L160, right after
// `mod dyn_expr_owned;`.
// Coverage note: probes in ~/workspace/hr-gate179/probes/,
// verified on the before binary (probe179.py, PROBE179 OK,
// 102 probes x 2 modes): p179-asc-dyn -- preserve=false off=0
// tag-4 arm (`asc` over a Dyn local string; cg_asc_dyn calls
// the fn twice, hashdrop defs 2); p179-asc-int -- non-Dyn
// control (all markers 0); p179-hgetdef-owned --
// preserve=false off=32 (`hb_HGetDef` with an owned Dyn
// default); p179-hsetdef-owned -- preserve=true off=16
// (`hb_HSetDef` with an owned Dyn default; whole-file markers
// identical to hgetdef-owned, the gate byte-compare
// discriminates); p179-method-tag13 -- the tag-13 arm
// (verbatim copy of tests/method-arrays-b2/basic.prg; B2
// program, hashdrop defs 5, dynobjdrop defs 5);
// p179-ntos-dyn -- owned=TRUE (`hb_ntos` over a PRIVATE
// memvar Dyn int; 3 releases in the helper, hashdrop defs 4);
// p179-ntos-borrowed -- owned=FALSE control (LOCAL Dyn int;
// no release emitted, hashdrop defs 0). Plus the round-178/
// 177/176/175/174/173/172/171/170/169 probes as controls.
// Note the inline format capture in the dynobjdrop definition
// line (the label with NO `,k` argument -- the `{k}` captures
// the local directly, unlike the hashdrop line's positional
// `{}` + `,k`); the line moves verbatim, and the audit pins it
// byte-for-byte.
use super::{fresh_lbl, method_results};

// Release a tag-4 snapshot at offset from rsp; optionally preserve the
// result pair. Borrowed source slots never reach this helper.
pub(crate) fn cg_dyn_stack_release(out: &mut String, off: usize, preserve: bool) {
    if preserve { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"); }
    let base=off+if preserve{16}else{0};
    out.push_str(&format!("    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n    call hbc_float_release\n",base,base+8));
    if preserve { out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"); }
    let k=fresh_lbl();
    out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, {}(%rsp)@HBC_TAG_END@\n    jne .Lhashdrop{}\n",off,k));
    if preserve { out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"); }
    out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",off+8+if preserve{16}else{0}));
    if preserve { out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"); }
    out.push_str(&format!(".Lhashdrop{}:\n",k));
    if method_results::active(){
        let k=fresh_lbl();
        out.push_str(&format!("    cmpq $13, {}(%rsp)\n    jne .Ldynobjdrop{k}\n",off));
        if preserve{out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");}
        out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hrobj_release\n",off+8+if preserve{16}else{0}));
        if preserve{out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");}
        out.push_str(&format!(".Ldynobjdrop{k}:\n"));
    }

}
