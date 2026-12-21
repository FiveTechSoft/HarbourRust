// bare_local_is_fresh_array_dispatch,
// extracted from hbc.rs in round 394
// (2026-12-20). Split of src/hbc.rs, same
// method as rounds 14-393: the whole body
// moved verbatim, modulo a uniform
// four-space dedent. Every body line
// starts with at least four spaces and no
// line is a string-literal continuation,
// so no line is exempt from the dedent;
// the inverse check in move394.py re-adds
// the four spaces and compares 0 lines
// different, before writing hbc.rs
// (round-379 lesson). The names the body
// needs from hbc.rs arrive by use
// super:: (the thread-locals
// CURDIR_LINUX_NATIVE,
// DECIMAL_LOCAL_PROFILE and
// MACRO_CONTEXT, the shared_local module,
// the fns constant_afill, expr_mentions
// and counter_prefix_pure, and the type
// Stmt), in the same order and number of
// uses; the three production call sites
// (check_stmts in hbc.rs,
// layout_locals_dispatch and
// cg_stmt_send_local) keep the wrapper
// with name and signature exact, so no
// caller changes. There is no comment
// above the function; the ATokens comment
// below it stays in hbc.rs over
// bare_local_is_tokens.
//
// EIGHTH round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted rounds
// 387-393 splits. The batch accumulates
// locally until round 396; push
// preparation (transplant onto the then-
// current remote HEAD plus full re-
// verification, then push in chunks)
// comes at batch close. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,238
// lines; census394.log in
// ~/workspace/hr-gate394/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14,
// trace_location alone at 13, above three
// bodies at 12.
// bare_local_is_fresh_array goes next as
// the smaller blast radius of the 12 tie:
// a read-only predicate, no asm, no
// mutation, three thread-locals read (and
// shared_local::active), three callers.
// Of the other 12s, fd1_note_store writes
// three thread-locals (and takes a
// fourth) for two callers, and
// cg_aview_cell emits asm for four
// callers; trace_location (13) emits asm,
// writes TRACE_LINE, reads four more
// thread-locals and has seven callers;
// cg_dyn_string_unary (14) emits asm with
// fresh labels; compute_int_only (27)
// writes four thread-locals the checker
// reads program-wide and dereferences raw
// store pointers under unsafe.
//
// What it does: under the guard
// CURDIR_LINUX_NATIVE &&
// DECIMAL_LOCAL_PROFILE && !MACRO_CONTEXT
// && !shared_local::active(), walks the
// statements after a bare LOCAL
// declaration; the first assignment to
// the name decides by constant_afill
// (AFill(Array(<int >= 0>),
// Int|Log|Nil)), an intervening
// Local/Assign to another name must not
// mention the name and must be
// counter_prefix_pure (Int|Str|Log|Nil|
// Var|DArrNew) or constant_afill, and
// anything else (or no assignment) is
// false. The callers then type the bare
// Dyn/Nil slot Ty::DArr, so the initial
// NIL is unobservable. Measured bounds,
// kept as they are: the constant-AFill
// store runs with integer (also negative
// and folded 1 + 2), logical and NIL
// fills, sizes 0, 1, 3 and 10, lowercase
// names, explicit NIL declaration, and
// after pure or constant-AFill prefixes
// (Local or Assign, int/str/log/NIL/var,
// even a folded binary prefix), for two
// fresh locals, in a function, and with
// index/Len/ValType/arith/AScan/foreach/
// call consumers and re-assignment; a
// print, if, while, for, call-statement,
// return, call-valued or name-mentioning
// prefix rejects, as do string, float,
// variable or missing/extra fills,
// variable, negative, float, string,
// missing or two-dimensional sizes, an
// array-literal receiver, a first NIL,
// integer or Array(n) store, a store
// inside if, a macro or thread context, a
// parameter and a by-ref use, and the
// AFill statement consumer on the typed
// slot; no store runs as NIL, an
// array-literal first store runs, index
// past the end and into an empty array
// fail at run time; windows and macho
// reject the AFill expression itself.
//
// AUDIT: three return statements (guard,
// deciding assignment, wildcard arm) plus
// the final false, no break, no continue,
// no closure of its own (the three
// thread-local .with closures move
// verbatim), no recursion and no unsafe;
// nothing is written to any thread-local
// or static. No blank lines and no
// comment lines in the body.
//
// DESIGN (whole body as one helper): the
// guard, the prefix whitelist and the
// deciding store are one fail-closed
// proof that the initial NIL cannot be
// observed; splitting an arm away would
// let a mention or a control-flow prefix
// slip past and type a slot whose NIL is
// reachable. The whole-body input is
// already exactly the callers': the
// statement list, the declaration index
// and the name in, one bool out.
//
// EQUIVALENCE: the same guard is read in
// the same order, the same statements are
// walked, and the same bool is returned,
// exactly as before.

use super::{CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT, shared_local, constant_afill, expr_mentions, counter_prefix_pure, Stmt};

pub(crate) fn bare_local_is_fresh_array_dispatch(stmts:&[Stmt],idx:usize,name:&str)->bool {
if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || shared_local::active(){return false;}
for s in &stmts[idx+1..] {
    match s {
        Stmt::Assign(_,id,e) if id==name=>return constant_afill(e),
        Stmt::Local(_,id,e)|Stmt::Assign(_,id,e) if id!=name && !expr_mentions(e,name)
            && (counter_prefix_pure(e)||constant_afill(e))=>{},
        _=>return false,
    }
}
false
}
