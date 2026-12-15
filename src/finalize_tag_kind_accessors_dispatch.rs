// finalize_tag_kind_accessors_dispatch,
// extracted from hbc.rs in round
// 323 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-322: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// finalize_tag_kind_accessors, one
// level shallower here). The
// inverse check in move323.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree with
// rounds 317-322 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, scope_check and
// finalize_tag_kind_accessors
// tie at 29 lines as the largest
// remaining whole bodies, then
// operr_helper, mark_settime_argv,
// foreach_lv_int_ok and
// borrow_expr_ok at 28.
// finalize_tag_kind_accessors is
// taken first as the smaller
// blast radius of the tie: a
// pure string transform with no
// free names at all, against
// scope_check's thread-local
// class tables (CLASSES, SCOPES,
// CUR_METHOD_CLASS) and its
// class_name callee.
// What it does: scalar kind reads
// are annotated at their codegen
// source sites with
// @HBC_TAG_KIND@...@HBC_TAG_END@
// markers around a cmp/cmpq/test
// on a tagged value. This pass
// strips every marker pair. With
// dbf false the annotated
// instruction is copied through
// unchanged, keeping non-DBF
// assembly byte-identical. With
// dbf true (a DBF work-area call
// set DBF_USED, so field tags
// 11/12 can appear in the low
// byte) the instruction is
// narrowed to its low byte:
// cmpq/cmp become cmpb, test
// becomes testb, and standalone
// register operands are renamed
// to their byte forms (%rax to
// %al, %rcx to %cl, %rdx to %dl,
// %rsi to %sil, %rdi to %dil,
// %r8-%r11 to %r8b-%r11b),
// while registers inside (...)
// addressing stay 64-bit. An
// unclosed marker or an
// unrecognized annotated
// instruction panics, and a
// final assert proves no marker
// survives.
// AUDIT: the return type is
// String and the body ends in
// the tail expression `result`;
// the wrapper is a tail call
// returning the dispatch result
// unchanged. No explicit return,
// no break or continue (the
// while-let scan and the rename
// for loop move whole), no
// closures, no nested fns and no
// recursion. No direct
// thread-local or static access
// and no callees outside std:
// the pass reads only the String
// and bool passed in, so no
// shared state is touched and no
// declaration moves. There are
// no free names, so the module
// needs no super:: import. The
// call sites (the Windows and
// Linux finalize tails of
// emit_asm_inner, plus the
// dbf_tag_accessor_tests unit
// test) keep calling the hbc.rs
// wrapper with name and
// signature exact.
// DESIGN (whole body as one
// helper): the marker scan, the
// DBF narrowing and the closing
// assert are one pass over one
// string; splitting the rename
// table out would publish a
// partial pass for no gain. The
// whole-body input is already
// exactly the caller's: the
// assembly text and the DBF flag
// in, the finalized text out.
// EQUIVALENCE: the same input
// text and flag yield the same
// output text, panic for panic,
// and no shared state is
// touched, as before.

pub(crate) fn finalize_tag_kind_accessors_dispatch(out: String, dbf: bool) -> String {
let mut result = String::with_capacity(out.len());
let mut rest = out.as_str();
while let Some(at) = rest.find("@HBC_TAG_KIND@") {
    result.push_str(&rest[..at]);
    rest = &rest[at + "@HBC_TAG_KIND@".len()..];
    let end = rest.find("@HBC_TAG_END@").expect("closed kind accessor");
    let op = &rest[..end];
    if !dbf { result.push_str(op); }
    else {
        let mut low = op.to_string();
        for (old,new) in [("%rax","%al"),("%rcx","%cl"),("%rdx","%dl"),("%rsi","%sil"),("%rdi","%dil"),("%r8","%r8b"),("%r9","%r9b"),("%r10","%r10b"),("%r11","%r11b")] {
            // Memory address registers stay64-bit. Only standalone operands
            // are renamed, never registers within (...) addressing.
            let parts:Vec<&str> = low.split(", ").collect();
            low = parts.iter().map(|p| if *p==old {new.to_string()} else if p.ends_with(old) && !p.contains('(') {p.replace(old,new)} else {p.to_string()}).collect::<Vec<_>>().join(", ");
        }
        if low.starts_with("cmpq ") {low.replace_range(..5,"cmpb ");}
        else if low.starts_with("cmp ") {low.replace_range(..4,"cmpb ");}
        else if low.starts_with("test ") {low.replace_range(..5,"testb ");}
        else {panic!("unrecognized scalar kind accessor");}
        result.push_str(&low);
    }
    rest = &rest[end + "@HBC_TAG_END@".len()..];
}
result.push_str(rest);
assert!(!result.contains("@HBC_TAG_"));
result
}
