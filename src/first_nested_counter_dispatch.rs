// first_nested_counter_dispatch, extracted
// from hbc.rs in round 390 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-389: the code moved verbatim,
// modulo a uniform ONE-space dedent. This
// body is the long-deferred one-space
// case: every body line starts with at
// least one space (the match arms with
// two), so removing exactly one space
// from every line is uniform, exactly as
// removing four is for the usual bodies;
// no line is re-indented relative to any
// other. The inverse check in move390.py
// re-adds the one space and compares 0
// lines different, before writing hbc.rs.
// No blank lines and no string-content
// lines are exempt from the dedent (the
// body has no literals at all; the
// round-379 lesson checked before
// moving). The four names the body needs
// from hbc.rs arrive by use super::
// (Stmt, expr_mentions, stmt_mentions,
// counter_prefix_pure), in the same order
// and number of uses (expr_mentions three
// times, the others once); the one
// production call site (in
// bare_local_is_for_counter_dispatch)
// keeps the wrapper with name and
// signature exact, so no caller changes.
//
// FOURTH round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted rounds
// 387-389 splits. The batch accumulates
// locally until round 396; push
// preparation (transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in chunks)
// comes at batch close. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,272
// lines; census390.log in
// ~/workspace/hr-gate390/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// three bodies at 13. first_nested_counter
// goes next as the smallest blast radius
// of the 13 tie: a pure predicate over
// the statement slice, no asm emitted, no
// labels minted, no thread-locals or
// statics read or written, one production
// caller. compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw store
// pointers under unsafe;
// cg_dyn_string_unary, trace_location and
// cg_dyn_substr emit asm with fresh labels
// (trace_location also writes TRACE_LINE,
// reads three more thread-locals and has
// seven production callers). The
// one-space indent, deferred in earlier
// rounds because the uniform four-space
// dedent does not apply, is handled by
// the uniform one-space dedent above,
// inverse-exact with 0 exempt lines.
//
// What it does: answers whether a bare
// LOCAL is the counter of a FOR nested
// as the first relevant statement of an
// outer literal-bounds FOR body, under
// the shared-local profile (the only
// caller, bare_local_is_for_counter,
// gates on shared_local::active(), the
// outer bounds being nonempty integer
// literals and the body mentioning the
// name). It scans the outer body: a FOR
// with the name as loop variable answers
// whether start, end and step all fail
// to mention the name; before it, only
// LOCAL/assignment statements that do not
// mention the name and whose right side
// is a leaf (Int/Str/Log/Nil/Var or the
// empty-array constructor, via
// counter_prefix_pure) are admitted; any
// other statement, or no such FOR, is
// false. True types the bare local's
// slot I64 from declaration; false
// leaves it Dyn/NIL. Measured bounds,
// kept as they are: leaf prefixes of
// every admitted kind run (int, string,
// logical, NIL, bare, variable and
// empty-array LOCALs, int/string/
// variable assignments, two
// and three in a row); nested step,
// downward, empty, variable/expression/
// call bounds and a variable step run,
// as does accumulation over the nested
// counter; refused prefixes still run
// with the slot Dyn (print, binary/call/
// array-literal/float right sides,
// prefixes mentioning the name, an
// assignment to the name itself, IF, an
// intervening FOR or WHILE, an AAdd);
// assigning the empty-array constructor
// to an existing variable rejects on
// type mismatch before the gate matters;
// a nested start or step mentioning the
// name rejects (bounds must be integers
// / dynamic STEP must be a typed
// integer), as does a string start,
// while an end mentioning the name
// compiles and runs; no nested FOR, or
// a nested FOR over another variable,
// leaves the name NIL; downward, step-2,
// empty and variable-bound outer loops
// and the no-shared nested shape run;
// on windows/macho the shared profile
// does not activate, so the shared
// nested shape rejects there (loop
// variable reuses a non-integer slot)
// while a direct counter compiles.
//
// AUDIT: no closures, three returns (the
// nested-FOR verdict, the refused-prefix
// false and the trailing false), no
// break, no continue, no unsafe and no
// recursion; nothing is read from or
// written to any thread-local or static
// by the body itself.
//
// DESIGN (whole body as one helper): the
// prefix admission and the nested-FOR
// verdict are one decision over the same
// scan; splitting them would publish a
// prefix gate whose caller could no
// longer tell an admitted prefix from a
// refused one. The whole-body input is
// already exactly the caller's: the
// statements and the name in, the answer
// out.
//
// EQUIVALENCE: the same prefixes are
// admitted, the same nested FOR answers
// the same verdict, and the same slots
// type I64 or stay Dyn, exactly as
// before.

use super::{counter_prefix_pure, expr_mentions, stmt_mentions, Stmt};

pub(crate) fn first_nested_counter_dispatch(ss:&[Stmt],name:&str)->bool{
for s in ss {if let Stmt::For(_,v,a,b,c,_)=s{if v==name{return !expr_mentions(a,name)&&!expr_mentions(b,name)&&!expr_mentions(c,name);}}
// Before the nested FOR, admit only initialized LOCAL/assignment
// statements with leaf expressions or a fresh empty-array constructor.
// The constructor cannot transfer control or invoke user code.
// Any control-flow or transfer statement keeps the local tagged/NIL.
match s {
 Stmt::Local(_,_,e)|Stmt::Assign(_,_,e) if !stmt_mentions(s,name)&&counter_prefix_pure(e)=>{},
 _=>return false,
}
}
false
}
