// hrobj_blob_object_slots_dispatch, extracted
// from hbc.rs in round 385 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-384: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// hrobj_blob_object_slots, one level
// shallower here). The inverse check in
// move385.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank lines and no string-content
// lines are exempt from the dedent: the
// string literals are single-line with
// escaped tabs/newlines, so no literal
// spans lines (the round-379 lesson
// checked before moving); five comment
// lines move with the body.
//
// NINTH round of batch 377-386, accumulated
// uncommitted on c3b9df8e (batch 367-376;
// push confirmed in remote main as 6a4e48f
// over f5b9cdf, by ls-remote at the start
// of this round). Rounds accumulate locally
// in this batch; push preparation comes at
// batch close, after round 386: transplant
// onto the then-current remote HEAD plus
// full re-verification, then push in
// chunks. Nothing is rebased, merged or
// reverted here.
//
// Re-measured on that tree (hbc.rs 9,317
// lines; census385.log in
// ~/workspace/hr-gate385/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// eight bodies at 13. hrobj_blob_object_slots
// goes next as the smallest blast radius
// of the 13 tie: a pure &str -> String
// transform with no super:: items at all,
// no thread-local, no labels minted and no
// asm emitted by itself; its one production
// caller (emit_class_runtime) and the blob
// unit tests keep the wrapper with name and
// signature exact, so no caller changes.
// compute_int_only writes four thread-locals
// the checker reads program-wide (FD1_OPEN,
// FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe; cg_dyn_string_unary emits asm
// with fresh labels. Of the other 13s:
// trace_location and cg_dyn_substr emit asm
// (trace_location also writes TRACE_LINE
// and reads three more thread-locals);
// fd1_final_check writes FD1_OPEN and reads
// FD2_DEPS/FD1_PENDING; fd1_data_read calls
// type_expr, which mutates env/sigs;
// concat_operand_vars and
// collect_concat_operands recurse and push
// into the caller's Vec; first_nested_counter
// is indented one space, not four, so the
// uniform dedent does not apply verbatim.
//
// What it does: patch the object runtime
// blob so hrobj_release also frees tag-13
// (object) DATA slots by recursive release,
// applied only when some DATA slot holds a
// provable object (DATA_OBJ non-empty, via
// ::name := X():New() stores); every other
// program keeps the original blob byte for
// byte. It CRLF-normalises the include_str!
// blob first (a Windows checkout may turn
// LF into CRLF), asserts its two anchors
// occur exactly once, then inserts the
// .Lhrobj_objfree path. Measured bounds,
// kept as they are: object DATA is stored
// only through ::name := X():New() inside a
// method (subclass stores accepted, NIL
// allowed); assigning through a send from
// outside, a scalar or Dyn parameter into
// the slot, objects of unrelated classes,
// and object DATA INIT are rejected; a
// direct a:o:v read composes once the slot
// class is known, while comparing the slot
// with NIL, ValType over it, an array of
// such objects and a conditionally-created
// holder read as Dyn are rejected.
//
// AUDIT: no closures, no return, break,
// continue, recursion or unsafe in the
// body; nothing is read from or written to
// any thread-local or static, and no
// super:: item is needed at all. The two
// replacen calls and the anchor assert move
// whole, in the same order.
//
// DESIGN (whole body as one helper): the
// CRLF normalisation, the anchor assert and
// the two insertions are one patch verdict
// over one blob; splitting them would
// publish a half-patched blob whose caller
// could no longer tell which anchors were
// checked. The whole-body input is already
// exactly the caller's: blob text in,
// patched text out.
//
// EQUIVALENCE: the same blob is normalised,
// asserted and patched by the same anchors
// in the same order, so the same runtime
// text is emitted, exactly as before.

pub(crate) fn hrobj_blob_object_slots_dispatch(blob: &str) -> String {
// The blobs are include_str! files: a Windows checkout with core.autocrlf turns their LF into CRLF
// (src/*.s had no eol attribute), and the anchors below end in `\n`. Normalise first so the patch
// does not depend on the checkout's line endings (R5; root cause of the red Windows CI of e8078658).
let blob: &str = &blob.replace("\r\n", "\n");
// Author's reading (not a measured guarantee): hrobj_release starts with `testq %rdi,%rdi; je`,
// so a null payload is tolerated; the codegen also never retains or releases payload 0.
let a = "\tje\t.Lhrobj_payload_free\n";
let b = "\n.Lhrobj_44:\n";
assert!(blob.matches(a).count() == 1 && blob.matches(b).count() == 1, "object runtime blob anchors changed");
let blob = blob.replacen(a, &format!("{}\tcmpq\t$13, 16(%rax)\n\tje\t.Lhrobj_objfree\n", a), 1);
blob.replacen(b, "\n.Lhrobj_objfree:\n\tmovq\t24(%rax), %rdi\n\taddl\t$1, %ebx\n\tcall\throbj_release\n\tmovq\t0(%rbp), %rdx\n\tcmpl\t%ebx, 20(%rdx)\n\tja\t.Lhrobj_41\n\tjmp\t.Lhrobj_39\n.Lhrobj_44:\n", 1)
}
