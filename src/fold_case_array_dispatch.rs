// fold_case_array_dispatch, extracted
// from hbc.rs in round 356
// (2026-12-17). Split of src/hbc.rs,
// same method as rounds 14-355: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// fold_case_array, one level
// shallower here). The inverse check
// in move356.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body.
//
// TENTH and LAST round of batch
// 347-356, accumulated uncommitted on
// 6ce6eb56 plus rounds 347-355
// (arg_consumes_var,
// foreach_string_asc_evidence,
// bare_local_is_for_counter,
// expr_uses_dbf, aview_array_evidence,
// expr_mentions, free_vars,
// expr_has_call, expr_names). Push
// preparation comes after this round,
// at batch close.
//
// Re-measured on that tree (hbc.rs
// 9,729 lines; census356.log in
// ~/workspace/hr-gate356/): below the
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
// stands alone at 17, and max_line,
// fold_case_array, cg_dyn_string_slice
// and cg_div_operand tie at 16.
//
// fold_case_array goes next as the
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
// thread-locals; macro_helpers
// assembles the macro shim text
// (target and DBF variants) for every
// program that reaches finalize_trace;
// aview_candidates runs the
// greatest-fixed-point iteration over
// every signature, mutating its
// table; check_iif_out_rawdyn calls
// type_expr three times over mutable
// checker state (env and sigs) and
// builds its own rejection; and of
// the same-span four, cg_dyn_string_
// slice and cg_div_operand emit
// assembly with label allocation,
// while max_line recurses over the
// whole statement tree for the
// try/finally line accounting. This
// fold is pure: it reads only the
// case-label token slice and the line
// number, writes no shared state,
// emits nothing and calls nothing.
// Its one call site (the SWITCH case
// parser, after fold_case_integer
// declines) keeps calling the hbc.rs
// wrapper with name and signature
// exact, so no caller changes.
//
// What it does: recognize exactly
// {int, int, ...}[int] as a case
// label and answer the selected cell
// as a decimal string, so the caller
// can register it as an integer case
// literal. Any other token shape, any
// cell that is not a single integer
// token, and any i64 parse failure in
// a cell or in the subscript answers
// Ok(None) and the caller rejects the
// label as not one literal constant
// (E0055). A subscript that parses
// but is zero or past the last cell
// is this function's own error:
// literal case array index out of
// bounds (E0041), with the label's
// line. Measured quirks, kept as
// they are: every cell is parsed,
// selected or not, so an overflowing,
// string, expression or call cell
// poisons the whole fold; a negative
// cell or subscript is Minus plus Int
// tokens and never matches the
// pattern, so it falls to E0055 and
// never reaches E0041; an overflowing
// subscript likewise answers None,
// not E0041; and leading zeros in a
// cell or the subscript normalize
// through the i64 round trip, so a
// folded 007 duplicates a plain
// CASE 7 in the caller's check.
//
// AUDIT: the return type is
// Result<Option<String>, String>; the
// early returns move whole with the
// body, so the wrapper tail call
// returns exactly what the original
// returned on every path, error
// string included. No break or
// continue; the one for loop over the
// comma-split cells moves whole. The
// split closure is a plain matches!
// test capturing nothing. No
// recursion and no other call: the
// only operations are pattern
// matching, i64 parsing and string
// formatting. No thread-local or
// static is read or written and no
// declaration moves; the explanatory
// comment above the wrapper stays in
// hbc.rs. Free names via super:: the
// Tok type only. The one call site
// keeps calling the hbc.rs wrapper
// with name and signature exact, so
// the caller is unchanged.
//
// DESIGN (whole body as one helper):
// the pattern, the cell scan and the
// bounds decision are one judgement
// over one token slice; splitting
// them would publish a partial fold
// for no gain. The whole-body input
// is already exactly the caller's:
// the tokens and the line in, the
// folded value or the verdict out.
//
// EQUIVALENCE: the same token shapes
// are accepted, the same cells are
// parsed in the same order, the same
// value string, None or E0041 error
// is returned to the caller, exactly
// as before.

use super::Tok;

pub(crate) fn fold_case_array_dispatch(tokens: &[Tok], line: usize) -> Result<Option<String>, String> {
let [Tok::LBrace, cells @ .., Tok::RBrace, Tok::LBracket, Tok::Int(pos), Tok::RBracket] = tokens else {
    return Ok(None);
};
let mut values = Vec::new();
for cell in cells.split(|t| matches!(t, Tok::Comma)) {
    let [Tok::Int(text)] = cell else { return Ok(None) };
    let Ok(value) = text.parse::<i64>() else { return Ok(None) };
    values.push(value);
}
let Ok(pos) = pos.parse::<i64>() else { return Ok(None) };
let Some(value) = usize::try_from(pos).ok().and_then(|n| n.checked_sub(1)).and_then(|n| values.get(n)) else {
    return Err(format!("line {}: literal `case` array index out of bounds (Harbour Error E0041)", line));
};
Ok(Some(value.to_string()))
}
