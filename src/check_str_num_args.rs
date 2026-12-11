// check_str_num_args, extracted from hbc.rs in round 163
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-162: the code moved verbatim. This is the whole top-level
// function L15453-L15461 (9 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate163/audit163.py (AUDIT163 OK).
// The batch comment above it (L15447-L15452) STAYS in hbc.rs:
// it describes the whole Str batch (round-158 precedent).
// Separability audit (before touching anything): the function
// checks the numeric arguments of `str` / `strzero` -- arg 0
// I64|F64 (or Dyn for `str`, which sets the STR_DYN flag),
// width/dec I64 -- and returns Result<(), String>. It contains
// exactly ONE return, `return Err(...)`, INTERNAL to this fn
// (it returns from check_str_num_args itself, not from a caller
// or dispatcher, so this is NOT the round-54-161 return case);
// 0 break / 0 continue on code lines (word-boundary regex,
// comments and strings stripped first, round-119/149/153
// lessons). Exactly ONE closure form, `|c|` in
// STR_DYN.with(|c|c.set(true)), capturing nothing -- only its
// own parameter (round-120 lesson). Parameter use (signature +
// body): id 5 / args 2 / env 3 / sigs 3 / n 4. Free names
// exactly {is_builtin, dyn_num_arg_ty, type_expr, STR_DYN, Ty,
// Expr, Local, Sig} (the fn's own name, the Ty::I64/F64/Dyn
// variants and the Result Err/Ok variants are not free names,
// round-159/162 lessons), so the module needs exactly one
// `use super` statement (see below). No return-equivalence
// argument is needed: the fn returns a value and its single
// return is internal. The fn gains pub(crate): it is called
// from hbc.rs (the crate root).
// Two call sites, both qualified with the module path and both
// already using `?`: the `strzero` branch (hbc.rs L7258) and
// the `str` branch (hbc.rs L7592).
// Coverage note: probes in ~/workspace/hr-gate163/probes/,
// verified on the before binary (probe163.py, 0 failures): the
// Dyn positive (PRIVATE d, `Str(d)` -> "\n         5", 1
// `call hbc_str_dyn_fail`), the round-162 int/f64 controls
// through both call sites, all seven rejection arms (arg-1
// "an integer or a float" vs arg-2/3 "an integer", including
// the StrZero Dyn rejection proving Dyn admission is
// `str`-only), and fixtures strfmt.prg (86 f64 calls) and the
// round-157 kinds_batch probe. The checker emits no code, so
// coverage is the run + the rejections.
use super::{dyn_num_arg_ty, is_builtin, type_expr, Expr, Local, Sig, STR_DYN, STR_PRELUDE, INTERNAL_STR_PRELUDE, Ty};

pub(crate) fn check_str_num_args(id: &str, args: &[Expr], env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<(), String> {
    for (i,a) in args.iter().enumerate() {
        let t=if i==0 && is_builtin(id,"str") { dyn_num_arg_ty(a,env,sigs,n)? } else { type_expr(a,env,sigs,n)? };
        let ok=if i==0 {matches!(t,Ty::I64|Ty::F64)||(is_builtin(id,"str")&&t==Ty::Dyn)} else {t==Ty::I64};
        if i==0&&t==Ty::Dyn&&is_builtin(id,"str"){if id==INTERNAL_STR_PRELUDE{STR_PRELUDE.with(|c|c.set(true));}else{STR_DYN.with(|c|c.set(true));}}
        if !ok { return Err(format!("line {}: `{}` argument {} must be {} in this increment",n,id,i+1,if i==0 {"an integer or a float"} else {"an integer"})); }
    }
    Ok(())
}
