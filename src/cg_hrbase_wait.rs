// The `hrbase_wait` (bare `WAIT`, with or without a prompt string)
// `Expr::Call` arm of `cg_expr_inner`, extracted from hbc.rs in round 93
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-92: the code
// moved verbatim. This is the single arm L15893-15899 (7 lines), confirmed
// by ~/workspace/hr-gate93/audit93.py, exactly as the round-92 note said --
// unlike hb_cstr, which was 34 lines not 61, and padr, 24 not 73.
// Separability audit (before touching anything; audit93.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), so one dispatch arm placed exactly where it stood preserves
// match order exactly; the only earlier `Expr::Call` arms are `@dynchain`/
// `@dynchain_d` (disjoint ids), the dbf-result dispatcher (dbf names),
// `iif`, the round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the `__defaultnil`/
// `hb_default` and `hb_defaultvalue` arms, `abs` (Dyn), `min`/`max`
// (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64) and `hb_ntos`
// (Dyn), the round-83 `hb_cstr` dispatcher, the `str`/`hb_ntos` arm, the
// round-84 `cg_substr` dispatcher, the round-85 `cg_padr` dispatcher, the
// round-86 `cg_hb_atokens` dispatcher, the round-87 `cg_hb_jsonencode`
// dispatcher, the round-88 `cg_hb_jsondecode` dispatcher, the round-89
// `cg_ctod` dispatcher, the round-90 `cg_hb_flink` dispatcher, the
// round-91 `cg_transform` dispatcher and the round-92 `cg_hb_sha1`
// dispatcher -- all disjoint from `hrbase_wait`, and no other dispatcher
// `handles` mentions it (the other `hrbase_wait` mentions are the parser
// guards at L1252-1253, the `type_expr` guard at L7969, the `apply_moves`
// guard at L13824 and the `expr_ty` guard at L17051 -- different
// functions, not this match; filtered by the exact guard text
// `id=="hrbase_wait"`, round-91 lesson). 0 `return` / 0 `break` /
// `continue`; brace balance 4/4; no nested fns; the only closure is `|v|`
// (the `THREADS` check), which does not shadow `e`. No line the scanner
// blanks, so no round-79 dedent hazard: every body line starts with 12 or
// 16 spaces. Free identifiers all resolve via `super::`: thread-local
// `THREADS` (hbc.rs `thread_local!`, same `super::THREADS` precedent as
// cg_valtype.rs); type `Expr` (enum variants `Expr::Str` / `Expr::Call`
// resolve through it); `format!` / `eprintln!` are std macros.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89 and 91, unlike rounds 90/92 -- the dispatcher takes NO
// `id` parameter, and `handles` is the plain `==` of the original guard
// (not `is_builtin`: the guard was a plain equality, and the semantics
// must stay byte-identical).
// (b) the body uses `env`, `sigs` and `target` ZERO times (it only touches
// `args`, `strs`, `out`), so -- first time for these three params -- they
// are underscore-prefixed (`_env`, `_sigs`, `_target`) to keep the uniform
// dispatcher signature without raising the warning count (round-74
// lesson: the `_id` precedent in cg_cell_inc.rs / cg_valtype.rs).
// `args` keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson). The only closure is `|v|`.
// (d) the body calls `process::exit(1)` under `THREADS` -- moved verbatim
// with identical effect, and this module has its own `use std::process;`
// (round-75 precedent: hbc.rs imports it privately at L132, so a child
// module cannot rely on `super::process`; cg_hb_flink.rs and
// cg_hb_sha1.rs do exactly this, rounds 90/92).
// (e) every body line starts with 12 or 16 spaces, so the dedent strips
// the usual 8 spaces per line (12 -> 4, 16 -> 8, the function-body level
// -- NOT the 4-space dedent of rounds 84/89, where the body sat inside an
// extra `if`; the round-89 lesson still applies: verify the real indent
// level before fixing the dedent). The inverse check below proves 0 lines
// different. Every line keeps its own trailing newline (round-60 lesson);
// brace balance of this module is verified ignoring braces inside
// comments and string literals (round-68 lesson, stateful scanner). The
// arm has a guard, so no final `unreachable!` arm is needed -- the match
// keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm.
// The single dispatch arm sits exactly where the arm stood (after the
// `cg_hb_sha1` dispatcher, before `hbc_set_decimals`), so guard order is
// unchanged. The `cg_expr_inner` match DOES close as the last statement
// of the function (match closes L16220, fn L16221, per audit93.py) --
// the round-88 correction to the round-87 note, re-confirmed here; a
// `return` in a moved body would have been equivalent after all; this
// body has 0 returns either way.
//
use std::process;

use super::{CgLocal, Expr, Sig, Target, THREADS};

/// True when `id` is exactly `hrbase_wait` (plain `==`, as the guard was).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_hb_sha1` dispatcher, before `hbc_set_decimals`).
pub(crate) fn handles(id: &str) -> bool {
    id == "hrbase_wait"
}

/// Codegen for bare `WAIT` (with or without a prompt): the moved arm, verbatim.
pub(crate) fn cg_hrbase_wait_builtin(args: &Vec<Expr>, _env: &[CgLocal], _sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, _target: Target) {
    if THREADS.with(|v|v.get()){eprintln!("error: bare WAIT does not support threads in this increment");process::exit(1);}
    if let Some(Expr::Str(prompt))=args.first() {
        let i=strs.len();strs.push(format!("\n{}",prompt));
        out.push_str(&format!("    lea .Lstr{i}(%rip), %rsi\n    mov ${}, %edx\n    call hbc_base_wait_prompt\n",prompt.len()+1));
    } else {out.push_str("    call hbc_base_wait\n");}
}
