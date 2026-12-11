// The `INTERNAL_MEMVAR_READ` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 116 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-115: the code moved verbatim.
// This is the single arm L15962-15966 (5 lines), confirmed
// by ~/workspace/hr-gate116/audit116.py -- the figure inherited from
// the round-115 note was exact.
// Separability audit (before touching anything; audit116.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `Expr::Call(id,args) if id==INTERNAL_MEMVAR_READ=>{` (round-91
// lesson). The guard is a plain `==` against the `INTERNAL_MEMVAR_READ`
// const (`"\0memvar_read"`, builtin_names.rs:32), so it cannot match any
// other builtin. The other `INTERNAL_MEMVAR_READ` mentions in hbc.rs
// (L7375 type_expr, L13777 apply_moves, L16879 expr_ty) are in other
// functions, not this match, and the re-export at L123 is just the
// `pub(crate) use` line. No other dispatcher's `handles` mentions the
// name (checked programmatically over every src/*.rs). One dispatch arm
// placed exactly where it stood preserves match order exactly. 0 `return` /
// 0 `break` / 0 `continue`; brace balance 2/2; no nested
// fns; no `process::exit`; ZERO closures in the body. The audit flags 0
// string-continuation lines: the single `push_str` string line has its
// own trailing newline (round-60 lesson); the audit's blanked-text
// `hrmacro_lookup` "MISSING" marker lives inside that string literal,
// which the stateful scanner blanks -- the raw span line L15965 confirms
// it is present (round-115 lesson). The arm has a guard, so no final
// `unreachable!` arm is needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the
// `cg_strtran_space_builtins` dispatcher, before the `__mvput` arm), so
// guard order is unchanged. The `cg_expr_inner` match DOES close as the
// last statement of the function (match closes L16075, fn L16076, per
// audit116.py) -- moot here anyway, since the body has 0 returns. The
// name `cg_memvar_read` has no double underscore, so no round-98
// `non_snake_case` hazard.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-115 -- the
// dispatcher takes NO `id` parameter. The guard inspects ONLY `id`
// (`id==INTERNAL_MEMVAR_READ`), so `handles` is the plain one-parameter
// form: `handles(id: &str) -> bool` (round-115 precedent).
// (b) the body uses `args` 1, `strs` 2 and `out` 2 times, and `env` /
// `sigs` / `target` ZERO times -- so the dispatcher takes ONLY
// `(args, strs, out)`, every parameter used, NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) body indent histogram {12: 3}: the 3 body lines all start with 12
// spaces, so the dedent strips the usual 8 spaces per line (12 -> 4,
// the function-body level). The inverse check below proves 0 lines
// different.
// (e) `cg_memvar_context` and `INTERNAL_MEMVAR_READ` are imported by
// name via `use super::{...}` (precedent: `cg_asc_dyn` imports
// `cg_data_value` and `expr_ty`, `cg_fclose` imports `cg_expr` and
// `expr_ty`, all the same way); `Expr` likewise. `format!` is a std
// macro (used by the body, no import needed).
// Reachability note (verified against the parser before writing this,
// round-102 lesson): the arm is produced only by `factor_primary_ident`
// (factor_primary.rs:108-114) for the explicit MEMVAR-read syntax
// `m->name` / `memvar->name` (case-insensitive `m`/`memvar`, then
// `->` and a literal identifier; `check_global_ident` on the name;
// requires ordinary Linux native, else a named compile error; sets
// MACRO_CONTEXT). `type_expr` at hbc.rs L7375 returns `Ok(Ty::Dyn)`
// for it; `expr_ty` at L16879 likewise. The sibling `Expr::Var` arm at
// L15680 emits the same `hrmacro_lookup` call for a plain-name read of
// an off==0 memvar slot -- a DIFFERENT arm, not moved here, and the
// coverage check distinguishes the two by the `m->` syntax in the
// source, not by the symbol alone (round-108/110/114 lesson).
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate116/cov-before/, covcheck116.py, all rc 0 in both
// modes): the 6 tests/memvar-read/ fixtures (scalars, scope, ownership,
// limit-indexed, limit-store, limit-dynamic) all use explicit `m->` /
// `MEMVAR->` / `M->` reads and all emit `call hrmacro_lookup` in the
// `.s`; plus 3 new probes in ~/workspace/hr-gate116/probes/ (see the
// note). Coverage re-verified identical on the after binary: PASS.
// The next inline arm after the splice is L15964-15979 (verified in the spliced lines by move116.py -- not a pre-splice estimate): `Expr::Call(id,args) if id=="__mvput"=>{` -- the NEXT candidate (round 117); audit its separability (return/break/continue, closures, id uses, branch coverage) before moving it.
use super::{cg_memvar_context, Expr, INTERNAL_MEMVAR_READ};
/// True when `id` is the internal memvar-read marker -- exactly the
/// original guard, verbatim: `id==INTERNAL_MEMVAR_READ`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_strtran_space_builtins` dispatcher, before the
/// `__mvput` arm).
pub(crate) fn handles(id: &str) -> bool {
    id == INTERNAL_MEMVAR_READ
}

/// Codegen for an explicit MEMVAR read (`m->name` / `memvar->name`):
/// the moved arm, verbatim. The literal name is registered in `strs`,
/// the memvar context is emitted, and the name is looked up at runtime
/// with `hrmacro_lookup`.
pub(crate) fn cg_memvar_read_builtin(args: &Vec<Expr>, strs: &mut Vec<String>, out: &mut String) {
    let name=match &args[0]{Expr::Str(v)=>v,_=>unreachable!("internal literal name")};
    let ix=strs.len();strs.push(name.clone());cg_memvar_context(out);
    out.push_str(&format!("    lea .Lstr{}(%rip), %rsi\n    mov ${}, %edx\n    call hrmacro_lookup\n",ix,name.len()));
}
