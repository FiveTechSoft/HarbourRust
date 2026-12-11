// str_needs_f64, extracted from hbc.rs in round 162
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-161: the code moved verbatim. This is the whole top-level
// function L15462-L15464 (3 lines) plus its one-line header
// comment L15461, pre-move, confirmed by
// ~/workspace/hr-gate162/audit162.py (AUDIT162 OK).
// Separability audit (before touching anything): the function
// is a pure predicate -- it returns bool and contains no
// return / break / continue on code lines (word-boundary regex,
// comments stripped first, round-119/149 lesson); no closures
// -- the only bars are the `||` or-operator (round-120 lesson);
// parameter use args 2 / env 1 / sigs 1 in the body (3 / 2 / 2
// with the signature); free names exactly {expr_ty, Ty, Expr,
// CgLocal, Sig} (F64 is the Ty::F64 variant, covered by Ty),
// so the module needs exactly one `use super` statement (see
// below). No return-equivalence argument is needed: the fn
// returns a value and contains no return/break/continue. The fn
// gains pub(crate): it is called from other modules.
// Two call sites, both qualified with the module path: the
// `str` f64 arm guard (src/cg_str_f64.rs:111, `handles`) and
// cg_str_builtin's `strzero` branch (src/cg_str_builtin_helper.rs). The
// cg_str_f64.rs import line is textually unchanged: it now
// imports the MODULE (round-160 lesson (2)). The header comment
// L15461 moves WITH the fn (round-159/160 precedent): it
// describes only this fn.
// Coverage note: probes in ~/workspace/hr-gate162/probes/,
// verified on the before binary (probe162.py, 0 failures):
// StrZero 3-arg int + F64 2-arg (f64 path, 1 `call hbc_str_f64`),
// StrZero 1/2-arg int (int path, 0 f64 calls, 1
// `call hbc_str_int_field`), Str 3-arg int + F64 (f64 path via
// `handles`), Str 1/2-arg int (generic arm) -- plus 2 checker
// rejections and fixtures strfmt.prg (86 f64 calls) and the
// round-157 kinds_batch probe. The predicate emits no code, so
// coverage is the (f64, intfield) marker pair + exact stdout.
use super::{expr_ty, CgLocal, Expr, Sig, Ty};

// The float path: a float value, or any explicit dec argument.
pub(crate) fn str_needs_f64(args: &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool {
    args.len()==3 || expr_ty::expr_ty(&args[0],env,sigs)==Ty::F64
}
