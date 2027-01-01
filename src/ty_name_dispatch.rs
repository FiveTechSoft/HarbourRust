// ty_name_dispatch, extracted
// from hbc.rs in round 322
// (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-321: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of ty_name, one
// level shallower here). The
// inverse check in move322.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree with
// rounds 317-321 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379
// and check_stmts 970 (real_main
// is a 447-line span to its
// column-0 close), ty_name,
// scope_check and
// finalize_tag_kind_accessors
// tie at 29 lines as the largest
// remaining whole bodies, then
// operr_helper, mark_settime_argv,
// foreach_lv_int_ok and
// borrow_expr_ok at 28. ty_name
// is taken first as the smallest
// blast radius of the tie: a
// pure match with one free name,
// against scope_check's
// thread-local class tables and
// finalize_tag_kind_accessors'
// assembly rewriting.
// What it does: it names a
// checked type for diagnostics,
// returning a static English
// noun phrase ("an integer",
// "a float", "a dynamic array",
// "an object", ...) for each of
// the 25 Ty variants. Callers
// embed the phrase in named
// rejection messages: member
// access on a non-object, Int /
// Abs / Descend / Transform /
// hb_jsonEncode argument kinds,
// object comparisons, discarding
// a return, DATA holding a
// non-scalar, codeblock
// captures, parameter pinning
// and the Extend boundary.
// AUDIT: the return type is
// &'static str and the body is a
// single tail match; the wrapper
// is a tail call returning the
// dispatch result unchanged, so
// every arm's value is exact.
// No explicit return, no break
// or continue, no closures, no
// nested fns and no recursion.
// No direct thread-local or
// static access and no callees
// at all: the match reads only
// the Ty value passed in, so no
// shared state is touched and no
// declaration moves. The one
// free name is the type Ty, via
// super::. The 26 call sites
// (in hbc.rs and eleven sibling
// modules, several via super::)
// keep calling the hbc.rs
// wrapper with name and
// signature exact.
// DESIGN (whole body as one
// helper): the 25 arms are one
// naming table over one type;
// splitting an arm group out
// would publish a partial table
// for no gain. The whole-body
// input is already exactly the
// caller's: the type in, its
// diagnostic name out.
// EQUIVALENCE: the same type
// yields the same static phrase,
// and no shared state is
// touched, as before.

use super::Ty;

pub(crate) fn ty_name_dispatch(t: Ty) -> &'static str {
match t {
    Ty::NumLocal => "a runtime I64/F64 LOCAL",
    Ty::F64 => "a float",
    Ty::I64 => "an integer",
    Ty::RefI64 => "a by-reference integer",
    Ty::RefDyn => "a persistent tagged slot",
    Ty::AView => "an array view",
    Ty::RefStrOwn => "a by-reference string",
    Ty::Str => "a string",
    Ty::Bool => "a boolean",
    Ty::Date => "a date",
    Ty::DArr3 => "an array of arrays of arrays",
    Ty::DArr4 => "an array of arrays of arrays of arrays",
    Ty::DArrS => "an array of strings",
    Ty::StrOwn => "a string",
    Ty::DArrU => "a dynamic array",
    Ty::DArr2 => "an array of arrays",
    Ty::Arr(_) => "an array",
    Ty::Block(..) => "a codeblock",
    Ty::DArr => "a dynamic array",
    Ty::DArrDyn => "a dynamic array",
    Ty::DArrRef => "a borrowed array",
    Ty::DArrRef2 => "a borrowed array",
    Ty::Dyn => "a dynamic value",
    Ty::Hash => "a hash",
    Ty::Obj(_) => "an object",
    Ty::DArrObj(_) => "a local array of objects",
}
}
