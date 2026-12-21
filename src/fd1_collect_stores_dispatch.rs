// fd1_collect_stores_dispatch, extracted
// from hbc.rs in round 393 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-392: the whole body moved
// verbatim, modulo a uniform four-space
// dedent. Every body line starts with at
// least four spaces and no line is a
// string-literal continuation, so no
// line is exempt from the dedent; the
// inverse check in move393.py re-adds
// the four spaces and compares 0 lines
// different, before writing hbc.rs
// (round-379 lesson). The names the body
// needs from hbc.rs arrive by use
// super:: (fd1_collect_stores itself for
// the eight recursive calls, which go
// through the wrapper, and the types
// Expr and Stmt), in the same order and
// number of uses; the two production
// call sites, both in compute_int_only
// (funcs, then methods), keep the
// wrapper with name and signature exact,
// so no caller changes. There is no
// comment above the function; the FD1
// comment below it stays in hbc.rs over
// compute_int_only.
//
// SEVENTH round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted rounds
// 387-392 splits. The batch accumulates
// locally until round 396; push
// preparation (transplant onto the then-
// current remote HEAD plus full re-
// verification, then push in chunks)
// comes at batch close. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,246
// lines; census393.log in
// ~/workspace/hr-gate393/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14,
// trace_location alone at 13, above four
// bodies at 12. fd1_collect_stores goes
// next as the smaller blast radius of
// the 12 tie: a pure statement walk with
// no asm, no thread-local or static read
// or written, no mutation beyond pushing
// into the caller's out vector, two
// production callers in one function. Of
// the other 12s, fd1_note_store writes
// three thread-locals (and takes a
// fourth), cg_aview_cell emits asm for
// four callers, and
// bare_local_is_fresh_array reads three
// thread-locals plus shared_local for
// three callers; trace_location (13)
// emits asm, writes TRACE_LINE, reads
// four more thread-locals and has seven
// callers; cg_dyn_string_unary (14)
// emits asm with fresh labels;
// compute_int_only (27) writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// store pointers under unsafe.
//
// What it does: walks a statement list
// and pushes (lowercased name, *const
// Expr) for every SelfSet (::n := e) and
// SendSet (o:n := e), recursing into If
// (both arms), While, For, ForEach,
// ForEachMulti, Switch (case arms and
// otherwise) and Try (body, catch,
// finally); every other statement kind
// is skipped. compute_int_only collects
// from all funcs then all methods, and a
// DATA name stays in INT_ONLY_DATA only
// if every collected store is integer by
// syntax (fd1_int_expr), judged to a
// fixpoint. Measured bounds, kept as
// they are: integer stores at top level,
// via send, and inside if-then, if-else,
// while, for, for-each, for-each-multi,
// switch case, switch otherwise, begin
// sequence, recover (with and without
// variable), try-catch, try-finally, do-
// case and nested loops all run, as do
// arithmetic, negative, NIL-then-int,
// modulo, compound-int and increment
// stores, a self-read dependency, a
// float store to another member, two
// integer stores, an integer store in a
// called function, a float store with
// print-only or modulo consumers, no
// store, no class and NIL INIT with an
// integer store; a float store in any of
// those containers (dead if and never-
// called method included), via send,
// alias, another class's same-named
// member, a subclass method or a never-
// called function rejects, as do
// compound-float, division and string
// stores, a dependency on an open
// member, one bad store of two and a
// case-lowered store name; call and
// parameter stores still run (typed
// integer, the pending entry closes); a
// logical store and NIL with no store
// fail at run time; WITH OBJECT, a
// codeblock store, an array-element
// receiver and a call-result receiver
// reject at parse; integer for-each-
// multi and if stores compile on
// windows, a float switch store rejects
// on windows, an integer try-finally
// store compiles on macho, float recover
// and for-each stores reject on macho.
//
// AUDIT: eight recursive calls, all
// through the super:: wrapper, no
// closure, no return, no break, no
// continue and no unsafe in the body
// (the raw *const Expr is only formed,
// never dereferenced here;
// compute_int_only dereferences under
// unsafe as before); nothing is read
// from or written to any thread-local or
// static. No blank lines and no comment
// lines in the body.
//
// DESIGN (whole body as one helper): the
// container whitelist is one fail-closed
// walk; splitting an arm away would let
// a store hide from compute_int_only and
// leave a name wrongly integer-only. The
// whole-body input is already exactly
// the caller's: the statement list and
// the out vector in, nothing out.
//
// EQUIVALENCE: the same stores are
// collected, in the same order, with the
// same lowercased names and the same raw
// pointers, exactly as before.

use super::{fd1_collect_stores, Expr, Stmt};

pub(crate) fn fd1_collect_stores_dispatch(ss: &[Stmt], out: &mut Vec<(String, *const Expr)>) {
for st in ss {
    match st {
        Stmt::SelfSet(_, n, e) | Stmt::SendSet(_, _, n, e) => out.push((n.to_lowercase(), e as *const Expr)),
        Stmt::If(_, _, a, b) => { fd1_collect_stores(a, out); fd1_collect_stores(b, out); }
        Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => fd1_collect_stores(b, out),
        Stmt::Switch(_, _, arms, other) => { for (_, _, b) in arms { fd1_collect_stores(b, out); } if let Some((_, b)) = other { fd1_collect_stores(b, out); } }
        Stmt::Try(_, a, c, f) => { fd1_collect_stores(a, out); if let Some((_, b)) = c { fd1_collect_stores(b, out); } if let Some(b) = f { fd1_collect_stores(b, out); } }
        _ => {}
    }
}
}
