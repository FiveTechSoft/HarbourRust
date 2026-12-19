// method_lookup_dispatch, extracted
// from hbc.rs in round 367
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-366: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// method_lookup, one level shallower
// here). The inverse check in
// move367.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. No blank or exempt lines
// in the body; its three comment
// lines move with it.
//
// FIRST round of batch 367-376,
// accumulated uncommitted on
// ac29ab17 (batch 357-366; push
// confirmed in remote main as
// e825730 over 09467ea). Rounds
// accumulate locally in this batch;
// push preparation comes at batch
// close: transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in
// chunks.
//
// Re-measured on that tree (hbc.rs
// 9,578 lines; census367.log in
// ~/workspace/hr-gate367/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_
// check and alias_prepare tie at 25,
// finalize_threads and finalize_
// threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, and method_lookup, main,
// cg_num and cg_f64_operand tie at
// 21, the smallest remaining span
// in this sweep.
//
// method_lookup goes first of the
// 21 tie as the smallest radius: it
// only reads the CLASSES table and
// returns a slot and a name, while
// main is the process entry point
// with its borrow-retry child
// process and cg_num/cg_f64_operand
// emit assembly over many operand
// shapes. The larger spans above
// write program-wide thread-locals
// (compute_int_only with four of
// them plus unsafe raw pointers,
// data_store_check, alias_prepare),
// rewrite the whole emitted
// assembly (finalize_threads pair,
// whose Windows leg is only reached
// on the Windows target), or read
// CLASSES with a wider judgement
// (receiver_pin_class). Every call
// site keeps calling the hbc.rs
// wrapper with name and signature
// exact, so no caller changes.
//
// What it does: resolve a member
// name in a class to its dispatch
// slot and mangled function name.
// A plain name searches the class's
// own slot table (inherited and
// overridden entries already
// flattened there). The parser-only
// "@super/<m>" prefix starts at the
// lexical owner's parent, not the
// instance class, and a root class
// has no parent, so it resolves to
// None. The "@cls/<Base>/<m>"
// prefix (a `::Base:Method()` call)
// starts at the named ancestor:
// the class name is matched
// case-insensitively, the parent
// chain is walked to prove Base is
// a strict ancestor, and a
// non-ancestor, the class itself,
// an unknown class or a missing
// member all resolve to None,
// which callers turn into their
// measured rejections. Measured
// bounds, kept as they are: a DATA
// name called with parens and a
// method name read without parens
// both run through the accessor
// routes, an array of objects is
// rejected by the checker, and
// ValType over a method result is
// not measured in this PoC.
//
// AUDIT: the return type is
// Option<(u32, String)>; the body
// is one CLASSES.with closure and
// moves whole, so the `?` early
// exits and the one `return None`
// inside it keep returning from
// that same closure, and the while
// loop over the parent chain with
// its break moves whole too. No
// break or continue outside that
// loop, no recursion. The CLASSES
// thread-local declaration stays in
// hbc.rs, shared; it is read once
// here, borrowed once, never
// written, in the same order and
// number of times. Free names via
// super:: CLASSES only.
//
// DESIGN (whole body as one
// helper): the plain, super and
// named-ancestor routes are one
// judgement over one member name;
// splitting them would publish a
// partial lookup for no gain. The
// whole-body input is already
// exactly the callers': the class
// index and the lowercase member
// name in, the slot and function
// name out.
//
// EQUIVALENCE: the same table is
// read under the same borrow, the
// same owner is chosen on the same
// prefix, the same slot search
// returns the same pair or None,
// exactly as before.

use super::CLASSES;

pub(crate) fn method_lookup_dispatch(ci: u32, lname: &str) -> Option<(u32, String)> {
CLASSES.with(|c| {
    let table = c.borrow();
    // The parser-only prefix cannot be spelled as a source member name.
    // Super starts at the lexical owner's parent, not the instance class.
    let (owner, name) = if let Some(name) = lname.strip_prefix("@super/") {
        (table[ci as usize].parent?, name)
    } else if let Some(rest) = lname.strip_prefix("@cls/") {
        // `::Base:Method()`: start the lookup at the named ancestor.
        let (cn, name) = rest.split_once('/')?;
        let key = cn.to_lowercase();
        let o = table.iter().position(|x| x.name.to_lowercase() == key)? as u32;
        let mut cur = table[ci as usize].parent;
        let mut ok = false;
        while let Some(k) = cur { if k == o { ok = true; break; } cur = table[k as usize].parent; }
        if !ok { return None; }
        (o, name)
    } else { (ci, lname) };
    table[owner as usize].slots.iter().enumerate().find(|(_, (n, _))| n == name).map(|(i, (_, f))| (i as u32, f.clone()))
})
}
