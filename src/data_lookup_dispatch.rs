// data_lookup_dispatch, extracted from
// hbc.rs in round 383 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-382: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of data_lookup,
// one level shallower here). The inverse
// check in move383.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank lines and no
// comment lines in the body, and no
// string literals at all, so no line is
// exempt from the dedent (the round-379
// lesson checked before moving).
//
// SEVENTH round of batch 377-386,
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
// 9,335 lines; census383.log in
// ~/workspace/hr-gate383/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// ten bodies at 13. data_lookup goes
// next as the smallest blast radius of
// the 13 tie: it only reads the CLASSES
// table, emits no asm, mints no labels
// and mutates nothing; its callers keep
// the wrapper with name and signature
// exact, so no caller changes.
// compute_int_only writes four
// thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe; cg_dyn_string_unary emits asm
// with fresh labels. Of the other 13s:
// trace_location, cg_f64_load_inner and
// cg_dyn_substr emit asm; fd1_final_check
// writes FD1_OPEN; fd1_data_read calls
// type_expr and mutates env/sigs;
// concat_operand_vars and
// collect_concat_operands recurse and
// push into the caller's Vec;
// hrobj_blob_object_slots rewrites the
// object runtime blob text;
// first_nested_counter is indented one
// space, not four, so the uniform
// dedent does not apply verbatim.
//
// What it does: the flat DATA offset of
// a member name in a class or any
// ancestor (the parent chain is walked
// in order, first match wins), or None
// when no ancestor declares it. Callers
// use is_some/is_none as the
// DATA-vs-method/ClassName verdict and
// expect() the offset for slot
// read/write codegen. Measured bounds,
// kept as they are: a child redeclaring
// the same DATA name shadows the
// parent's slot (the child's INIT is
// read); a DATA named classname wins
// over the ClassName() verdict for a
// plain read, while assigning
// o:ClassName with no such DATA is
// rejected; a member declared only in a
// child or a sibling is rejected on the
// parent/sibling; ValType(o:v) and
// Len(o:s) over a DATA read are
// rejected in this increment; reading a
// NIL DATA in arithmetic fails at run
// time with a type error.
//
// AUDIT: one closure (the CLASSES.with
// borrow) and one early `return Some`
// inside it move whole with the body
// (same closure, same function); no
// break, continue, recursion or unsafe.
// The thread-local CLASSES stays
// declared in hbc.rs and is read here
// via super::, once. Nothing is written
// anywhere.
//
// DESIGN (whole body as one helper):
// the ancestor walk and the first-match
// rule are one verdict over one name;
// splitting the walk from the match
// would publish a partial lookup whose
// callers could no longer tell an
// inherited slot from a shadowed one.
// The whole-body input is already
// exactly the callers': the class and
// the name in, the optional offset out.
//
// EQUIVALENCE: the same class and name
// yield the same offset by the same
// walk in the same order, so the same
// checker verdicts and the same slot
// codegen are taken, exactly as before.

use super::CLASSES;

pub(crate) fn data_lookup_dispatch(ci: u32, lname: &str) -> Option<u32> {
CLASSES.with(|c| {
    let t = c.borrow();
    let mut cur = Some(ci);
    while let Some(k) = cur {
        if let Some((_, off)) = t[k as usize].datas.iter().find(|(n, _)| n == lname) {
            return Some(*off);
        }
        cur = t[k as usize].parent;
    }
    None
})
}
