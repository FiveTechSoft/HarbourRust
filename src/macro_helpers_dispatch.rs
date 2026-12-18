// macro_helpers_dispatch, extracted
// from hbc.rs in round 358
// (2026-12-17). Split of src/hbc.rs,
// same method as rounds 14-357: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of macro_helpers,
// one level shallower here). The
// inverse check in move358.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// No blank or exempt lines in the
// body.
//
// SECOND round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357 patch (batch
// 347-356; push confirmed in remote
// main as 09467ea over ed1a43c). Push
// preparation comes at batch close,
// after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,705 lines; census358.log in
// ~/workspace/hr-gate358/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// data_store_check and alias_prepare
// tie at 25, finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num and
// cg_f64_operand tie at 21, unify_ret
// and cg_dyn_minmax tie at 20,
// main_params_as_nil_locals and
// cg_val_discard_arg tie at 19,
// macro_helpers and aview_candidates
// tie at 18, check_iif_out_rawdyn
// stands alone at 17, and
// cg_dyn_string_slice and
// cg_div_operand tie at 16.
//
// macro_helpers goes next as the
// smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// data_store_check writes the DATA_OBJ
// thread-local and alias_prepare
// writes ALIAS_INFO; the
// finalize_threads pair rewrites the
// whole emitted assembly for threaded
// programs, and its Windows leg is
// only reached on the Windows target;
// receiver_pin_class and method_lookup
// read the CLASSES table (the former
// also builds the ambiguity error);
// main is the process entry point with
// the borrow-retry child-process
// dance; cg_num and cg_f64_operand
// emit assembly from codegen call
// sites; unify_ret reads three
// thread-locals and the method-results
// state; cg_dyn_minmax and
// cg_val_discard_arg emit assembly
// from codegen modules;
// main_params_as_nil_locals rewrites
// the main AST and writes two
// thread-locals; aview_candidates runs
// the greatest-fixed-point iteration
// over every signature, mutating its
// table; check_iif_out_rawdyn calls
// type_expr three times over mutable
// checker state (env and sigs) and
// builds its own rejection; and
// cg_dyn_string_slice and
// cg_div_operand emit assembly with
// label allocation. This assembly is
// pure: it reads only its two
// arguments, writes no shared state,
// allocates no labels and calls
// nothing; the lf_str! include paths
// resolve identically because this
// module also lives in src/ and the
// macro is defined before the mod
// declarations (finalize_trace
// precedent). Its single call site
// (finalize_trace, only when
// MACRO_CONTEXT is set) keeps calling
// the hbc.rs wrapper with name and
// signature exact, so no caller
// changes.
//
// What it does: assemble the macro
// runtime helper text appended to a
// macro-context program: MACRO_SHIMS,
// then memvar_shims.s, then
// memvar_field_shims.s only when the
// program uses DBF (field-first
// bare-name resolution; those shims
// reference DBF runtime symbols),
// then macro_call_shims.s, then the
// target's MACRO_FAIL text, then
// generated/hrmacro.s with its
// @HRM_RODATA@ placeholder replaced
// by the target rodata section
// (.section .rdata,"r" on Windows,
// .section .rodata otherwise, which
// also covers the Mach-O legs that
// reach here). Measured quirks, kept
// as they are: a DBF-plain program
// still gets MACRO_FAIL_LINUX from
// the finalize_trace surroundings but
// none of this text, and an
// assign-only macro program carries
// the whole helper text while
// hbc_macro_eval itself is absent
// from the emitted assembly.
//
// AUDIT: the return type is String;
// the tail expression moves whole
// with the body, so the wrapper tail
// call returns exactly what the
// original returned. No early return,
// break or continue; the if on
// dbf_used and the match on target
// move whole. No closure, no
// recursion. No thread-local or
// static is read or written and no
// declaration moves; dbf_used arrives
// as an argument, read by the caller
// from DBF_USED exactly as before.
// Free names via super:: the Target
// type and the MACRO_SHIMS,
// MACRO_FAIL_LINUX and
// MACRO_FAIL_WINDOWS constants only,
// plus the lf_str! macro in textual
// scope.
//
// DESIGN (whole body as one helper):
// the piece order and the two
// conditional choices (field shims,
// rodata section) are one judgement
// over one helper text; splitting
// them would publish a partial
// assembly for no gain. The
// whole-body input is already exactly
// the caller's: target and dbf_used
// in, the helper text out.
//
// EQUIVALENCE: the same pieces are
// appended in the same order under
// the same conditions, and the same
// string is returned to the caller,
// exactly as before.

use super::{Target, MACRO_FAIL_LINUX, MACRO_FAIL_WINDOWS, MACRO_SHIMS};

pub(crate) fn macro_helpers_dispatch(target: Target, dbf_used: bool) -> String {
let rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
let mut h = String::from(MACRO_SHIMS);
h.push_str(lf_str!("memvar_shims.s"));
if dbf_used {
    // Field-first bare-name resolution: embedded only in DBF-used programs.
    // The shim references the DBF runtime symbols, which are only present
    // when the program uses DBF seams.
    h.push_str(lf_str!("memvar_field_shims.s"));
}
h.push_str(lf_str!("macro_call_shims.s"));
h.push_str(match target {
    Target::Windows => MACRO_FAIL_WINDOWS,
    _ => MACRO_FAIL_LINUX,
});
h.push_str(&lf_str!("../generated/hrmacro.s").replace("@HRM_RODATA@", rodata));
h
}
