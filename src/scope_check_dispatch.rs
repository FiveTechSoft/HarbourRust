// scope_check_dispatch, extracted
// from hbc.rs in round 324
// (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-323: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of scope_check,
// one level shallower here). The
// inverse check in move324.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree with
// rounds 317-323 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, scope_check at 29 lines
// is the largest remaining whole
// body, then operr_helper,
// mark_settime_argv,
// foreach_lv_int_ok and
// borrow_expr_ok at 28.
// scope_check was deferred in
// rounds 322 and 323 for its
// thread-local class tables; it
// is taken now as the largest
// remaining whole body, with the
// shared declarations staying in
// hbc.rs (below).
// What it does: compile-time
// model of Harbour's runtime
// scope checks (oracle:
// tests/scopes). A legal access
// compiles unchanged; an access
// Harbour would reject at run
// time (error BASE/41) is a named
// compile error, never a silent
// success. A "@super/" member
// dispatches from the lexical
// owner's parent (CUR_METHOD_CLASS;
// no current method or no parent
// is Ok here, other checks own
// those shapes), a "@cls/"
// member strips its class prefix.
// The owner search walks the
// receiver's ancestry in CLASSES
// consulting SCOPES ((class,
// member) -> 0 exported, 1
// protected, 2 hidden, +4
// READONLY); no entry anywhere
// is Ok. HIDDEN (2) allows only
// the owning class itself,
// PROTECTED (1) the owner and
// its descendants (the is_desc
// closure walks CLASSES parents
// from the current method class),
// and a write to a READONLY
// member (+4) likewise requires
// owner-or-descendant. Violations
// return the named BASE/41
// message with line, member and
// class_name(owner).
// AUDIT: the return type is
// Result<(), String>; the five
// explicit returns (Ok for
// super with no current method,
// Ok for super with no parent,
// Ok when no scope entry is
// found, Err for HIDDEN or
// PROTECTED, Err for READONLY
// assignment) and the tail Ok(())
// all return from the dispatch
// unchanged, and the wrapper is
// a tail call returning that
// Result exact. One break, in
// the owner-search while-let,
// moves whole with its loop; no
// continue. One closure, is_desc,
// captures owner by reference
// and moves with the body; no
// nested fns and no recursion.
// Shared state: the thread-local
// declarations CLASSES, SCOPES
// and CUR_METHOD_CLASS stay in
// hbc.rs (other code reads and
// writes them); the body reads
// CUR_METHOD_CLASS twice (super
// branch, then the current method
// class), CLASSES in the super
// parent read, once per ancestor
// in the owner search and once
// per is_desc step, and SCOPES
// once per ancestor, all in the
// original order and count, via
// super::. No declaration moves.
// Free names via super::: the
// thread-locals CLASSES, SCOPES
// and CUR_METHOD_CLASS, and the
// fn class_name. The call sites
// (two write checks in
// check_stmts, two read checks
// in type_expr_blocklit_hashlit,
// one read check in
// lower_dyn_send_dispatch) keep
// calling the hbc.rs wrapper
// with name and signature exact.
// DESIGN (whole body as one
// helper): prefix stripping,
// owner search and the three
// scope verdicts are one check
// over one member access;
// splitting the owner search out
// would publish a partial check
// for no gain. The whole-body
// input is already exactly the
// caller's: receiver class,
// member, write flag and line
// in, Ok or the named error out.
// EQUIVALENCE: the same access
// in the same class-table state
// yields the same Ok or the same
// named error, reading the same
// thread-locals in the same
// order, as before.

use super::{class_name, CLASSES, CUR_METHOD_CLASS, SCOPES};

pub(crate) fn scope_check_dispatch(recv: u32, member: &str, write: bool, n: usize) -> Result<(), String> {
// `::Super:name()` dispatches from the lexical owner's parent (oracle: a HIDDEN parent method is BASE/41 there too)
let (recv, member) = if let Some(rest) = member.strip_prefix("@super/") {
    let m = CUR_METHOD_CLASS.with(|c| c.get());
    if m < 0 { return Ok(()); }
    match CLASSES.with(|v| v.borrow()[m as usize].parent) { Some(p) => (p, rest), None => return Ok(()) }
} else if let Some(rest) = member.strip_prefix("@cls/") { (recv, rest.split_once('/').map(|x| x.1).unwrap_or(rest)) } else { (recv, member) };
let (owner, code) = {
    let mut c = Some(recv);
    let mut found = None;
    while let Some(ci) = c {
        let (nm, par) = CLASSES.with(|v| { let v = v.borrow(); (v[ci as usize].name.to_lowercase(), v[ci as usize].parent) });
        if let Some(code) = SCOPES.with(|m| m.borrow().get(&(nm, member.to_string())).copied()) { found = Some((ci, code)); break; }
        c = par;
    }
    match found { Some(x) => x, None => return Ok(()) }
};
let m = CUR_METHOD_CLASS.with(|c| c.get());
let is_desc = |mut c: i64| -> bool { while c >= 0 { if c as u32 == owner { return true; } c = CLASSES.with(|v| v.borrow()[c as usize].parent.map(|p| p as i64).unwrap_or(-1)); } false };
let scope = code & 3;
let bad = if scope == 2 { m != owner as i64 } else if scope == 1 { !is_desc(m) } else { false };
if bad {
    return Err(format!("line {}: access to {} member `{}` of class `{}` from here raises a Harbour scope violation at run time (BASE/41, oracle tests/scopes); not compiled", n, if scope == 2 { "HIDDEN" } else { "PROTECTED" }, member, class_name(owner)));
}
if write && code & 4 != 0 && !is_desc(m) {
    return Err(format!("line {}: assignment to READONLY member `{}` of class `{}` from here raises a Harbour scope violation at run time (BASE/41, oracle tests/scopes); not compiled", n, member, class_name(owner)));
}
Ok(())
}
