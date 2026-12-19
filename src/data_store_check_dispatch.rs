// data_store_check_dispatch, extracted
// from hbc.rs in round 375
// (2026-12-19). Split of src/hbc.rs, same
// method as rounds 14-374: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// data_store_check, one level shallower
// here). The inverse check in
// move375.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank or exempt lines in the body;
// no comment line moves with it, and the
// object-DATA comment, the DATA_OBJ
// declaration and data_obj_key /
// data_obj_get / nullable_objs above the
// signature stay in hbc.rs with the
// wrapper.
//
// NINTH round of batch 367-376,
// accumulated uncommitted on ac29ab17
// plus the rounds 367-374 patch (batch
// 357-366; push confirmed in remote main
// as e825730 over 09467ea; the remote had
// moved to f5b9cdf by ls-remote during
// round 372 and stood there at the start
// of this round). Rounds accumulate
// locally in this batch; push preparation
// comes at batch close: transplant onto
// the then-current remote HEAD plus full
// re-verification, then push in chunks.
// Nothing is rebased, merged or reverted
// here.
//
// Re-measured on that tree (hbc.rs 9,430
// lines; census375.log in
// ~/workspace/hr-gate375/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands at 27 and
// data_store_check at 25, the two
// largest remaining bodies in this
// sweep. data_store_check goes next as
// the smaller blast radius: it touches
// one thread-local, DATA_OBJ, twice
// (a borrow_mut insert/widen in the
// object branch, a borrow contains_key
// in the non-object branch; only one of
// the two runs per call), while
// compute_int_only writes four
// thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe. Its one call site, the
// Stmt::SelfSet arm of check_stmts
// (`::name := e` inside a method),
// keeps calling the hbc.rs wrapper with
// name and signature exact through
// super::, so no caller changes. The
// o:name := send-set path does not come
// here: it rejects object slots itself
// and runs check_data_value plus
// fd1_note_store on its own.
//
// What it does: the check on a store
// into DATA `name` of class `ci`, given
// the stored value's type and
// expression. The slot key is the
// declaring class and flat offset from
// data_obj_key (name lowercased first).
// An object-typed store is rejected
// outright under the method-results /
// object-lifetime runtime profile;
// otherwise it fixes the slot's static
// class in DATA_OBJ: the first store
// inserts, a subclass of the slot class
// is accepted without narrowing it, a
// base class widens the slot to that
// base, and unrelated classes are a
// named rejection naming both. A
// non-object store into a slot that
// holds objects anywhere in the program
// is a named rejection unless the
// expression is literal NIL. Any other
// store falls through to
// check_data_value (scalars only) and
// then fd1_note_store, in that order.
// Measured bounds, kept as they are:
// first/same/subclass/grandchild object
// stores, widening to a base (after
// which a sibling subclass is accepted,
// the slot having stayed at the base),
// case-variant DATA names, literal NIL
// before and after an object store, two
// slots holding different classes, a
// direct `::item := P():New()`, a Self
// store, an inherited slot keyed by its
// declaring class, the same DATA name
// in two declaring classes holding
// different classes, a dead-branch
// object store (the slot is still fixed
// statically, the value still NIL at
// run time), and scalar int / float /
// string / bool / date / NIL / negative
// int / arithmetic / dyn-parameter
// stores into a non-object slot all
// compile and run as they are; unrelated
// classes in either order, a sibling
// after a subclass store, an unrelated
// store through an inherited slot, a
// dead-branch unrelated store, any
// scalar, container, date, dyn or
// NIL-variable store into an object
// slot, a scalar store textually before
// the object store (the slot holds
// objects program-wide, order does not
// save it), a dead-branch scalar into
// an object slot, an array / hash /
// codeblock into a non-object slot, and
// an object store in a program where
// HB_DateTime switches the
// object-lifetime profile on are all
// named rejections.
//
// AUDIT: the return type is
// Result<(), String> and every early
// return moves whole: the profile
// rejection, the DATA_OBJ.with result
// of the object branch, the literal-NIL
// Ok, the holds-objects rejection, the
// `?` on check_data_value and the final
// Ok. No break or continue, and no
// recursion. The two closures (the
// borrow_mut match that inserts or
// widens, and the borrow contains_key)
// move whole with their captures. The
// DATA_OBJ declaration stays in hbc.rs;
// the body accesses it via super::
// exactly twice, in the same order,
// borrowing mutably for the same span
// in the first and immutably in the
// second, so the slot fixing and the
// holds-objects test are unchanged. No
// other thread-local or static is
// accessed directly and no declaration
// moves; fd1_note_store still runs only
// on the fall-through scalar path,
// after check_data_value, exactly as
// before, and the caller's
// FD2_CUR_DEPS cleanup after the call
// still covers every early return. Free
// names via super::: check_data_value,
// class_is_a, class_name, data_obj_key,
// fd1_note_store, method_results,
// timestamp, DATA_OBJ, Expr and Ty.
//
// DESIGN (whole body as one helper):
// the object branch, the holds-objects
// test and the scalar fall-through are
// one decision over one slot; splitting
// them would publish a half-checked
// store whose DATA_OBJ state no longer
// bounds the whole program. The
// whole-body input is already exactly
// the caller's: line, class, name, type
// and expression in, the verdict and
// the fixed slot class out.
//
// EQUIVALENCE: the same key is computed
// the same way, the same profile gate,
// insert, widen, rejection and scalar
// fall-through run in the same order,
// and DATA_OBJ ends in the same state,
// exactly as before.

use super::{check_data_value, class_is_a, class_name, data_obj_key, fd1_note_store, method_results, timestamp, DATA_OBJ, Expr, Ty};

pub(crate) fn data_store_check_dispatch(n: usize, ci: u32, name: &str, t: Ty, e: &Expr) -> Result<(), String> {
let lname = name.to_lowercase();
let key = data_obj_key(ci, &lname);
if let (Ty::Obj(cj), Some(k)) = (t, key) {
    if method_results::active() || timestamp::object_lifetimes() { return Err(format!("line {}: object DATA `{}` is not supported in the method-results / object-lifetime runtime profile", n, name)); }
    return DATA_OBJ.with(|m| {
        let mut m = m.borrow_mut();
        match m.get(&k).copied() {
            None => { m.insert(k, cj); Ok(()) }
            Some(cur) if class_is_a(cj, cur) => Ok(()),
            Some(cur) if class_is_a(cur, cj) => { m.insert(k, cj); Ok(()) }
            Some(cur) => Err(format!("line {}: DATA `{}` is assigned objects of unrelated classes `{}` and `{}`; an object DATA holds one static class (or its subclasses) in this increment", n, name, class_name(cur), class_name(cj))),
        }
    });
}
if let Some(k) = key {
    if DATA_OBJ.with(|m| m.borrow().contains_key(&k)) {
        if matches!(e, Expr::Nil) { return Ok(()); }
        return Err(format!("line {}: DATA `{}` holds objects elsewhere in the program; storing a value that is not provably an object of that class (or NIL) is not in this increment", n, name));
    }
}
check_data_value(n, name, t)?;
fd1_note_store(&lname, t, e);
Ok(())
}
