// string_iterator_observer_dispatch,
// extracted from hbc.rs in round 392
// (2026-12-20). Split of src/hbc.rs,
// same method as rounds 14-391: the
// whole body moved verbatim, modulo a
// uniform four-space dedent. Every
// body line starts with at least four
// spaces and no line is a string-
// literal continuation, so no line is
// exempt from the dedent; the inverse
// check in move392.py re-adds the four
// spaces and compares 0 lines
// different, before writing hbc.rs
// (round-379 lesson). The names the
// body needs from hbc.rs arrive by
// use super:: (foreach_string_asc_
// evidence, foreach_string_body_safe
// and the types Expr, Func, Stmt), in
// the same order and number of uses
// (each once); the two production
// call sites (real_main_pass1, which
// fills string_iter_copy, and
// pin_params, which pins StrOwn vs
// Str) keep the wrapper with name and
// signature exact, so no caller
// changes. The four-line comment
// above the function stays in hbc.rs
// over the wrapper, as in recent
// rounds.
//
// SIXTH round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted rounds
// 387-391 splits. The batch
// accumulates locally until round
// 396; push preparation (transplant
// onto the then-current remote HEAD
// plus full re-verification, then
// push in chunks) comes at batch
// close. Nothing is rebased, merged
// or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,254 lines; census392.log in
// ~/workspace/hr-gate392/): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27,
// cg_dyn_string_unary alone at 14,
// trace_location alone at 13, above
// five bodies at 12.
// string_iterator_observer goes next
// as the smaller blast radius of the
// 12 tie: a read-only predicate over
// one Func, no asm, no thread-local
// or static read or written, no
// mutation beyond its own local
// seen flag, two production callers.
// Of the other 12s, fd1_note_store
// writes three thread-locals (and
// takes a fourth), fd1_collect_
// stores recurses building raw
// *const Expr stores for
// compute_int_only, cg_aview_cell
// emits asm for four callers, and
// bare_local_is_fresh_array reads
// three thread-locals plus
// shared_local for three callers;
// trace_location (13) emits asm,
// writes TRACE_LINE, reads four more
// thread-locals and has seven
// callers; cg_dyn_string_unary (14)
// emits asm with fresh labels;
// compute_int_only (27) writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// store pointers under unsafe.
//
// What it does: decides whether a
// function is a pure string iterator
// over its sole parameter p: exactly
// one parameter, and every statement
// a bare LOCAL with NIL init (id !=
// p), a FOR EACH over Var(p) with
// loop variable != p whose body has
// Asc evidence and is observation-
// safe, or a bare/NIL return, with
// at least one such FOR EACH (the
// seen flag; the all() closure sets
// it, and short-circuit order is
// part of the body as moved). True
// pins p to StrOwn in pin_params and
// sets string_iter_copy in
// real_main_pass1, so the caller
// argument is copied, not moved;
// false pins Str. Measured bounds,
// kept as they are: empty, one-char
// and long strings, two FOR EACH
// over p, bare locals before/after,
// explicit NIL local init, bare
// return, nested IF, Asc in the IF
// condition only, EXIT, LOOP and
// bare return inside the body, Asc
// arithmetic/comparison, Chr(Asc),
// case aliases, caller reuse and
// two calls, literal/concat/Dyn/
// STATIC/array-element/helper/
// SubStr/Upper call arguments all
// run; extra print, printing or
// measuring p, a second parameter
// (either position), a value or
// loop-variable return, an
// initialized local, a second FOR
// EACH over another collection, a
// dead IF, a WHILE or an assignment
// after the loop still compile on
// the Str pin; no Asc evidence, an
// assignment or user call or store
// in the body, a concat/Upper
// collection, the loop variable
// being p, a duplicate LOCAL p,
// reassigning p (caller value
// moved), forwarding through a
// helper, a hash-element argument,
// no closing return and int/float/
// array callers reject; NIL and Dyn
// int callers fail at run time; the
// base and extra-print shapes
// compile on windows/macho, int
// caller and assign-body reject on
// windows, no-Asc and reassign-p
// reject on macho.
//
// AUDIT: one closure (the all()
// predicate, capturing seen by
// mutable reference, exactly as
// before), no return, no break, no
// continue, no unsafe and no
// recursion; nothing is read from
// or written to any thread-local or
// static. No blank lines and no
// comment lines in the body.
//
// DESIGN (whole body as one
// helper): the parameter count, the
// statement whitelist and the seen
// requirement are one fail-closed
// predicate; splitting them would
// let a caller pin StrOwn on a
// partial check. The whole-body
// input is already exactly the
// caller's: the Func and the
// parameter name in, a bool out.
//
// EQUIVALENCE: the same statements
// are admitted, the same Asc and
// safety checks run in the same
// short-circuit order, and the same
// seen requirement decides, exactly
// as before.

use super::{foreach_string_asc_evidence, foreach_string_body_safe, Expr, Func, Stmt};

pub(crate) fn string_iterator_observer_dispatch(f: &Func, p: &str) -> bool {
let mut seen = false;
f.params.len() == 1 && f.stmts.iter().all(|s| match s {
    Stmt::Local(_, id, Expr::Nil) => id != p,
    Stmt::ForEach(_, lv, Expr::Var(c), body, _) if c == p && lv != p => {
        seen = true;
        foreach_string_asc_evidence(body, lv) && foreach_string_body_safe(body, lv)
    },
    Stmt::Ret(_, None) | Stmt::Ret(_, Some(Expr::Nil)) => true,
    _ => false,
}) && seen
}
