// lower_dyn_send_dispatch, extracted
// from hbc.rs in round 298 (2026-12-13).
// Split of src/hbc.rs, same method as
// rounds 14-297: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// lower_dyn_send, one level shallower
// here). No blank lines, no column-0
// lines, no line ending with a backslash
// (so no backslash continuation can be
// touched), no odd-quote lines and no raw
// or multiline string literals. The
// inverse check in move298.py re-indents
// and compares 0 lines different, before
// writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted round-297
// patch; rounds 292-296 already in remote
// as 184447a, tree identical to 1ae914e):
// lower_dyn_send and bare_local_stores_only
// each measure 43 lines (one-line
// signature, 41-line body, closing brace);
// real_main 407, check_stmts 970 and
// emit_asm_inner 3,379 remain pending.
// Chosen: lower_dyn_send -- one production
// call site (in type_expr_blocklit_hashlit,
// which imports the hbc.rs wrapper, so the
// caller is unchanged), its named rejects
// and the .Ldyny/.Ldyne/.Ldynsm candidate
// labels are directly probeable, and its
// nested recursive const_name is used only
// inside the body. bare_local_stores_only
// stays for the next round: three call
// sites and a definite-initialization proof
// whose effect (a typed slot replacing an
// invisible NIL) is far subtler to probe.
// The span lowers `obj:&name(args)` on a
// declared-class receiver: it rejects a
// malformed send, a non-Linux target, an
// impure message name and a non-string
// name; then it collects the class slots
// (own and inherited) that can be
// candidates -- skipping @/_ slots,
// duplicates, wrong arity, out-of-scope
// (hidden/protected) members and the
// constructor -- keeping those whose
// static send type-checks (the first
// type error is kept and re-raised when
// no candidate survives); a compile-time
// constant name (literal or literal
// concatenation, via the recursive nested
// const_name) retains only its method, an
// unknown constant name or empty candidate
// set is the named 1004-style rejection,
// and the result is the @dynchain call
// [name, Str(cand), call, ...] the cg
// dynchain arm emits as a guarded chain.
// DESIGN (whole body as one helper): the
// candidate filter, the constant-name
// retain and the chain construction are
// one lowering in a fixed order; splitting
// by phase would scatter the candidate
// rules. The whole-body inputs are already
// exactly the caller's: recv, name, args,
// ci, env, sigs, n.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same references. The
// seven early returns return from the
// helper exactly as they returned from
// lower_dyn_send (same Result shape, the
// wrapper tail-calls the helper); there
// is no break; the five continues sit
// inside the candidate for loop and move
// with it. The nested recursive const_name
// moves with the body (only the body calls
// it). Closures (the thread-local with
// calls, the duplicate any, the retain)
// capture only body locals. The two
// thread-local declarations
// (DYN_SEND_LINUX, CLASSES) stay in hbc.rs
// (other code reads them); the body reads
// DYN_SEND_LINUX once and CLASSES twice,
// in the original order, via super::.
// Free names via super::: types Expr,
// Local, Sig and Ty, fns class_name,
// dyn_name_pure, scope_check and type_expr
// (the hbc.rs wrapper), and the
// thread-locals CLASSES and DYN_SEND_LINUX.

use super::{
    class_name, dyn_name_pure, scope_check, type_expr, Expr, Local, Sig, Ty, CLASSES,
    DYN_SEND_LINUX,
};

pub(crate) fn lower_dyn_send_dispatch(recv: &Expr, name: &str, args: &[Expr], ci: u32, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Expr, String> {
let (nm, rest) = match args.split_first() { Some(x) => x, None => return Err(format!("line {}: malformed dynamic send", n)) };
let _ = name;
if !DYN_SEND_LINUX.with(|v| v.get()) {
    return Err(format!("line {}: `obj:&name(...)` dynamic send is only supported on the Linux target in this increment (its not-found stop is a Linux runtime stop); Windows, Mach-O and LLVM reject it at compile time", n));
}
if !dyn_name_pure(nm) {
    return Err(format!("line {}: the message name of `obj:&(expr)` must be a variable, a string literal or a concatenation of those in this increment (the name is compared once per candidate method)", n));
}
if type_expr(nm, env, sigs, n)? != Ty::Str && !matches!(type_expr(nm, env, sigs, n)?, Ty::StrOwn) {
    return Err(format!("line {}: the message name of `obj:&name` must be a string (Harbour: runtime error on a non-string name)", n));
}
let slots: Vec<(String, String)> = CLASSES.with(|c| c.borrow()[ci as usize].slots.clone());
let mut cands: Vec<(String, Expr)> = Vec::new();
let mut first_err: Option<String> = None;
for (lname, fname) in slots {
    if lname.starts_with('@') || lname.starts_with('_') || cands.iter().any(|(l, _)| *l == lname) { continue; }
    let np = match sigs.iter().find(|s| s.name == fname) { Some(s) => s.params.len(), None => continue };
    if np != rest.len() + 1 { continue; }
    if scope_check(ci, &lname, false, n).is_err() { continue; }
    if CLASSES.with(|c| c.borrow()[ci as usize].ctor.as_deref() == Some(fname.as_str())) { continue; } // constructor: returns the instance, outside this increment
    let call = Expr::Send(Box::new(recv.clone()), lname.clone(), rest.to_vec());
    // A method whose static parameter types do not accept these arguments is left out of the chain: reaching it
    // at run time is the loud "not resolved" stop (Harbour would run it: declared false stop).
    match type_expr(&call, env, sigs, n) { Ok(_) => cands.push((lname, call)), Err(e) => { if first_err.is_none() { first_err = Some(e); } } }
}
if cands.is_empty() && first_err.is_some() { return Err(first_err.unwrap()); }
if cands.is_empty() {
    return Err(format!("line {}: class `{}` has no method taking {} argument(s) for `obj:&name(...)` (Harbour: runtime error 1004 Message not found; loud rejection here)", n, class_name(ci), rest.len()));
}
// A name known at compile time (string literal or concatenation of literals) selects its method statically
// (one branch: the expression takes that method's type; an unknown name or arity stays a loud stop).
fn const_name(e: &Expr) -> Option<String> {
    match e { Expr::Str(s) => Some(s.to_lowercase()), Expr::Bin('+', a, b) => Some(const_name(a)? + &const_name(b)?), _ => None }
}
if let Some(cn) = const_name(nm) { cands.retain(|(l, _)| *l == cn); }
if cands.is_empty() {
    return Err(format!("line {}: class `{}` has no method `{}` taking {} argument(s) for `obj:&name(...)` (Harbour: runtime error 1004 Message not found; loud rejection here)", n, class_name(ci), const_name(nm).unwrap_or_default(), rest.len()));
}
let mut parts = vec![nm.clone()];
for (lname, call) in cands { parts.push(Expr::Str(lname)); parts.push(call); }
Ok(Expr::Call("@dynchain".to_string(), parts))
}
