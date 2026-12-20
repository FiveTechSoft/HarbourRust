// cg_sarr_root_dispatch, extracted
// from hbc.rs in round 379
// (2026-12-19). Split of src/hbc.rs, same
// method as rounds 14-378: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// cg_sarr_root, one level shallower
// here). The inverse check in
// move379.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank lines in the body; six
// lines move byte-identical (exempt,
// counted): two format! closing lines
// at column 0 and four multi-line
// string-content lines whose leading
// four spaces are asm text, so
// dedenting them would change the
// emitted .s;
// no comment lines inside it, and the
// five-line comment above the signature
// stays with the wrapper in hbc.rs.
//
// THIRD round of batch 377-386,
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
// 9,376 lines; census379.log in
// ~/workspace/hr-gate379/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27
// and cg_sarr_root alone at 15, above
// four bodies at 14 (operr_code_for_expr,
// dbf_windows_literal_path, dbf_result,
// cg_dyn_string_unary). cg_sarr_root
// goes next as the largest separable
// body below compute_int_only, which
// writes four thread-locals the checker
// reads program-wide (FD1_OPEN,
// FD1_PENDING, FD2_DEPS, INT_ONLY_DATA)
// and dereferences raw store pointers
// under unsafe. Its 15 call sites in 11
// modules keep the hbc.rs wrapper with
// name and signature exact, so no
// caller changes.
//
// What it does: the S4 shared-array
// root load with the tag-16 guard. A
// module static's canonical casilla is
// its shared .data label -- cmpq $16,
// label(%rip); jne hbc_type_error; mov
// label+8(%rip), reg -- with the owner
// read from CUR_FN, so a callee's
// rebuild is visible in every later
// load. A local alias holds its own
// copy of the reference: mov
// -(off-8)(%rbp), reg; cmpq $16,
// -off(%rbp); jne hbc_type_error
// (Harbour rebind semantics: b := a
// then a := {..} keeps b on the old
// array). Callers pass %r11 (12 sites)
// or %rdi (3: clone, aadd, asize).
// Measured bounds, kept as they are:
// local roots (index, nested, store,
// len/valtype, aadd, afill, ains/adel,
// asize, clone, cell inc, alias share
// and rebind, parameter, two roots,
// string cells, atail) and module
// roots (index/len, store, writer and
// reader across procedures, callee
// rebuild, aadd, asize, alias then
// rebuild, nested, two statics, cell
// inc, empty, mixed) all run; a local
// root rebound to a scalar, NIL or a
// string compiles and the guard
// type-errors at runtime; a module
// static assigned a scalar or NIL,
// afill/ains on it, aclone of it and
// passing it as a call argument are
// named checker rejections, as is
// aclone of a scalar literal; on the
// windows target aclone of a literal
// local is rejected too, so the local
// arm is linux-only as measured while
// the module arm compiles there.
//
// AUDIT: no return, break, continue or
// recursion; the one closure,
// |c| c.borrow().clone() on CUR_FN,
// moves whole with the body. The
// CUR_FN thread-local declaration stays
// in hbc.rs and is read here via
// super::, once, in the module arm
// only, exactly as before; module_static
// is reached via super:: as well. No
// declaration moves. The asm text, its
// @HBC_TAG_KIND@ markers and the
// emission order are byte-exact as
// before, so every caller's .s is
// unchanged.
//
// DESIGN (whole body as one helper):
// the two arms are one root load over
// one binding kind sharing the guard
// and the destination register;
// splitting either arm out would
// publish a root load whose caller
// could no longer tell a canonical
// casilla from an alias copy. The
// whole-body input is already exactly
// the caller's: the id, the slot, the
// register and the output in, the
// guarded root pointer in reg out.
//
// EQUIVALENCE: the same binding emits
// the same guard and the same load in
// the same order, the same rebuild is
// seen through the label, and the same
// alias keeps its copy, exactly as
// before.

use super::{module_static, CUR_FN};

pub(crate) fn cg_sarr_root_dispatch(id: &str, off: usize, reg: &str, out: &mut String) {
if module_static::is_module_binding(id) {
    let owner = CUR_FN.with(|c| c.borrow().clone());
    let label = module_static::storage(&owner, id);
    out.push_str(&format!("    @HBC_TAG_KIND@cmpq $16, {}(%rip)@HBC_TAG_END@
    jne hbc_type_error
    mov {}+8(%rip), {}
", label, label, reg));
} else {
    out.push_str(&format!("    mov -{}(%rbp), {}
    @HBC_TAG_KIND@cmpq $16, -{}(%rbp)@HBC_TAG_END@
    jne hbc_type_error
", off - 8, reg, off));
}
}
