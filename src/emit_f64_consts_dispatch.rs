// emit_f64_consts_dispatch, extracted
// from hbc.rs in round 396
// (2026-12-21). Split of src/hbc.rs, same
// method as rounds 14-395: the whole body
// moved verbatim, modulo a uniform
// four-space dedent (the span was the
// whole body of emit_f64_consts, one
// level shallower here). The inverse
// check in move396.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank lines and no
// string-content lines are exempt from
// the dedent: the two string literals
// carry their asm indentation inside the
// quotes, untouched by the dedent of the
// code around them (the round-379 lesson
// checked before moving). The one name
// the body needs from hbc.rs arrives by
// use super:: (F64_CONSTS), in the same
// order and number of uses (the
// thread-local once). The two production
// call sites (the windows .rdata tail
// and the linux/macho .rodata tail of
// emit_asm_inner, both just after
// emit_strings) keep the wrapper with
// name and signature exact, so no caller
// changes. The F64_CONSTS declaration,
// f64_const and the per-unit clear stay
// in hbc.rs with the wrapper; nothing is
// declared here.
//
// TENTH and LAST round of batch
// 387-396, accumulated uncommitted on
// ff8a6203 (batch 377-386; push
// confirmed in remote main as dc08a72
// over 6a4e48f, by ls-remote at the
// start of this round) plus the
// uncommitted rounds 387-395 splits.
// The batch accumulates locally until
// this round closes it; push
// preparation (transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in chunks)
// comes at batch close, and no round
// 397 is started here. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,222
// lines; census396.log in
// ~/workspace/hr-gate396/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14,
// trace_location alone at 13 and
// cg_aview_cell alone at 12, above six
// bodies at 11. emit_f64_consts goes
// next as the smallest blast radius of
// the 11 tie: it reads one thread-local
// once, mints no fresh labels, takes no
// expression, environment or target,
// and its only effect is appending the
// constant table to the output string
// for its two callers. The other 11s:
// trace_link emits asm, writes
// TRACE_OFFSET and reads PROC_NAME and
// MACRO_CONTEXT; data_obj_key and
// class_is_a walk CLASSES for two and
// twelve callers in checker paths;
// cg_dyn_abs emits asm with fresh labels
// and calls three helpers;
// aview_mentions recurses over the
// expression tree for nineteen callers.
// Above them, cg_aview_cell (12) emits
// asm for four callers, trace_location
// (13) emits asm, writes TRACE_LINE,
// reads four more thread-locals and has
// seven callers, cg_dyn_string_unary
// (14) emits asm with fresh labels, and
// compute_int_only (27) writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// store pointers under unsafe.
//
// What it does: appends the f64 literal
// constant table for the current
// compilation unit. f64_const pushed
// each constant's bit pattern onto
// F64_CONSTS during codegen (cleared
// per unit where strs is created, never
// deduplicated, in registration order);
// this body borrows the vector and, iff
// it is non-empty, appends one indented
// .balign 8 and then, per entry in
// order, the .Lf64cN label and its
// .quad bit pattern the movsd
// references already named. An empty
// table appends nothing at all.
// Measured bounds, kept as they are: a
// program with no float (integer,
// float text in a string, VAL of a
// string, integer arithmetic) emits no
// table, and a local STATIC float emits
// none on linux while rejecting on
// windows and macho; one literal, the
// same literal repeated (duplicated,
// one entry per registration), distinct
// literals in either order, eight at
// once, 0.0 and -0.0 (sign bit kept),
// negatives, tiny and tenth, huge
// precision and whole floats each
// register exactly their bit patterns;
// internal constants register too:
// mixed arithmetic and division guards,
// modulo, pow (1.0, +Inf and NaN among
// them), ABS of a Dyn or float (the
// narrow-width constant on linux only,
// absent on windows and macho), ROUND,
// MIN/MAX, INT, SQRT, LOG/EXP and STR
// width; Dyn arithmetic, a parameter
// and return, two functions, a
// never-called function and a dead
// branch, class DATA INIT, IIF,
// comparison, for and while loops, DO
// CASE, compound assignment and
// reassigning an integer local to a
// float all run with their tables;
// exponent literals, a double dot,
// string or logical mixed with float
// arithmetic, float compared with a
// string, and float array element,
// array index, hash value and codeblock
// body reject with their exact errors
// and no table; division by a float
// zero and a Dyn float plus a string
// fail at run time with the table
// present; windows and macho emit the
// same table at their own tails,
// including the empty and ABS cases.
//
// AUDIT: no return, break or continue
// statement, no unsafe and no
// recursion; one closure (the
// thread-local .with call) moves
// verbatim with its capture of out, and
// the enumerate loop is a plain for.
// No comment lines and no blank lines
// in the body. F64_CONSTS is read once;
// no other thread-local or static is
// touched, and out is only appended to.
//
// DESIGN (whole body as one helper):
// the empty check, the alignment and
// the per-entry label/quad pairs are
// one table emission over the same
// borrowed vector; splitting them would
// let the alignment be emitted for an
// empty table or entries be written
// without it. The whole-body input is
// already exactly the callers': the
// output string in, the table appended.
//
// EQUIVALENCE: the same vector is
// borrowed, the same emptiness decides,
// and the same alignment, labels and
// quads are appended in the same order,
// exactly as before.

use super::F64_CONSTS;

pub(crate) fn emit_f64_consts_dispatch(out: &mut String) {
F64_CONSTS.with(|c| {
    let v = c.borrow();
    if !v.is_empty() {
        out.push_str("    .balign 8\n");
        for (i, b) in v.iter().enumerate() {
            out.push_str(&format!(".Lf64c{}:\n    .quad {}\n", i, b));
        }
    }
});
}
