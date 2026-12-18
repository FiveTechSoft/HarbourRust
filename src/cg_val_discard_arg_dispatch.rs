// cg_val_discard_arg_dispatch,
// extracted from hbc.rs in round 363
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-362: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// cg_val_discard_arg, one level
// shallower here). The inverse check
// in move363.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body; the nine-line
// comment block above the function
// stays in hbc.rs with the wrapper.
//
// SEVENTH round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357/358/359/360/361/
// 362 patch (batch 347-356; push
// confirmed in remote main as
// 09467ea over ed1a43c). Push
// preparation comes at batch close,
// after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,640 lines; census363.log in
// ~/workspace/hr-gate363/): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_check
// and alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num and
// cg_f64_operand tie at 21, unify_ret
// and cg_dyn_minmax tie at 20, and
// main_params_as_nil_locals and
// cg_val_discard_arg tie at 19, the
// smallest remaining span in this
// sweep.
//
// cg_val_discard_arg goes next as the
// smaller blast radius of the tie:
// main_params_as_nil_locals rewrites
// the main AST in place and writes
// the MAIN_DELIVERS and
// MAIN_ARGS_USED thread-locals, a
// whole-program entry decision; the
// larger spans above it write or read
// program-wide thread-locals
// (compute_int_only, data_store_check,
// alias_prepare, unify_ret), rewrite
// the whole emitted assembly
// (finalize_threads pair, whose
// Windows leg is only reached on the
// Windows target), read the CLASSES
// table (receiver_pin_class,
// method_lookup), are the process
// entry point (main), or emit
// assembly over more operand shapes
// with their own label frames
// (cg_num, cg_f64_operand,
// cg_dyn_minmax). This body is a pure
// structural walk: array and hash
// literals are opened element-wise,
// everything else delegates to
// cg_round_discard_arg with the
// expr_ty type. No shared state is
// read or written directly. Its eight
// external call sites (Val invalid
// and extra arguments in
// cg_pad_val_builtins, hb_ATokens
// invalid first, separator, flags
// and extras in cg_hb_atokens, ASort
// invalid first and shared fourth
// non-block argument in
// cg_array_builtins) keep calling the
// hbc.rs wrapper with name and
// signature exact, so no caller
// changes.
//
// What it does: evaluate one
// Val-style argument for its effects
// and release any owned temporary,
// exactly like cg_round_discard_arg,
// except that array/hash literals
// (which have no expression lowering
// of their own) are evaluated
// ELEMENT-WISE, recursing at every
// depth - array elements in order,
// hash key then value per pair - so
// Val({}) and Val({{1}}) still raise
// the caller's runtime Argument error
// after the elements' effects happen,
// and a nested aggregate never falls
// into cg_round_discard_arg, whose
// cg_expr has no array-literal
// lowering.
//
// AUDIT: the return type is (); no
// return, break or continue anywhere,
// the match is the only exit. No
// closures. Recursion: three
// self-calls (array element, hash
// key, hash value) in the same order
// and number as before, resolved
// through super::cg_val_discard_arg,
// the hbc.rs wrapper, so each level
// re-enters exactly as before. The
// only other calls are
// expr_ty::expr_ty and
// cg_round_discard_arg, once each, in
// the non-literal arm, in the same
// order. No thread-local or static
// is read or written directly and no
// declaration moves; no fresh_lbl
// call, so no label order or number
// changes (labels inside
// cg_round_discard_arg are minted by
// that callee, unchanged). Free names
// via super:: cg_val_discard_arg,
// cg_round_discard_arg, the expr_ty
// module, and the CgLocal, Expr, Sig
// and Target types only.
//
// DESIGN (whole body as one helper):
// the literal walk and the scalar
// delegation share one argument and
// one discard contract; splitting by
// literal kind would publish a
// half-opened aggregate for no gain.
// The whole-body input is already
// exactly the callers': the argument
// expression, environment,
// signatures, string table, output
// and target in, effects emitted out.
//
// EQUIVALENCE: the same elements are
// visited in the same order at every
// depth, the same expr_ty judgement
// and cg_round_discard_arg release
// run for every non-literal, and the
// same assembly is emitted into out,
// exactly as before.

use super::{cg_round_discard_arg, cg_val_discard_arg, expr_ty, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_val_discard_arg_dispatch(a: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
match a {
    Expr::ArrLit(es) => {
        for e in es {
            cg_val_discard_arg(e, env, sigs, strs, out, target);
        }
    }
    Expr::HashLit(kvs) => {
        for (k, v) in kvs {
            cg_val_discard_arg(k, env, sigs, strs, out, target);
            cg_val_discard_arg(v, env, sigs, strs, out, target);
        }
    }
    _ => {
        let t = expr_ty::expr_ty(a, env, sigs);
        cg_round_discard_arg(a, t, env, sigs, strs, out, target);
    }
}
}
