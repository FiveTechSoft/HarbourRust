// The `descend` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 130 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-129: the code moved verbatim.
// This is the single arm L15758-15790 pre-move (33 lines, 1 name),
// confirmed by ~/workspace/hr-gate130/audit130.py -- the figure
// inherited from the round-129 note was exact.
// Separability audit (before touching anything; audit130.py): the arm
// is the only top-level arm of the `cg_expr_inner` match whose guard
// is `is_builtin(id, "descend")` (74 top-level Call arms). The other
// `descend` mentions in hbc.rs are in other functions (the checker
// admission L7820, `apply_moves` L13837, `expr_ty` L16694) or in the
// FOR EACH trailing-keyword parse L1367 and the object-enumeration
// `lDescend` protocol (comments only) -- none of them is a `handles`.
// No CODE mention of `"descend"` exists in any src/cg_*.rs
// dispatcher, so no overlap. One dispatch arm placed exactly where
// the arm stood preserves the order (after the `errorlevel`
// dispatcher, before the `cg_hb_atokens` dispatcher). The arm has NO
// sibling `descend` arm anywhere in the match, so order is
// trivially preserved.
// 0 `return` / 0 `break` / 0 `continue`; 0 closures (`matches!` is
// a macro, round-109 lesson); braces 10/10 in the span. The
// `cg_expr_inner` match DOES close as the last statement of the
// function (fn ends L15914) -- moot here anyway, since the body
// has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so --
// like rounds 82-89, 91, 93-99, 101-104, 106-107, 109-120 and 122
// -- the dispatcher takes NO `id` parameter. And the guard inspects
// ONLY `id`, so `handles` is the plain one-parameter form
// `handles(id: &str) -> bool` (round-115 precedent, unlike rounds
// 114/122 where the guard also inspected args/env/sigs). The
// dispatch arm passes only `id` to `handles`.
// (b) the body uses `args` 9, `env` 8, `sigs` 8, `strs` 5, `out` 12
// and `target` 5 times -- every parameter is used, so NONE carries
// the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) nothing stays behind as a helper: the arm calls `cg_value`,
// `cg_expr`, `cg_f64_load` and `expr_ty` directly, all already used
// this way by other dispatchers, and emits the `hbc_descend_*`
// calls inline. `cg_value`, `cg_expr`, `cg_f64_load`, `expr_ty`,
// `is_builtin` and `Ty` are imported by name via
// `use super::{...}`; `CgLocal`, `Expr`, `Sig` and `Target`
// likewise. `is_builtin` is used only by `handles` (the guard);
// `Ty` is needed by the body's `match` on the argument type.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7820 admits
// `descend` with exactly one argument -- Str|StrOwn -> StrOwn,
// Date -> I64, Bool -> Bool, I64|F64 -> F64 -- and any other kind
// (Dyn, NIL, arrays) is the named compile error "`Descend` takes
// a string, date, logical or number in this increment (...)";
// `expr_ty` L16694 mirrors it. So the arm is exercised by every
// `Descend(x)` with a statically known string/date/logical/number
// argument -- in BOTH gate modes, with no target gate on this path.
// A Dyn argument never reaches the arm (compile error, not a
// runtime branch).
// Semantics (tests/descend-func/README.md, oracle Harbour 3.2
// rtl/descend.c): a string maps every byte b to 256-b into an owned
// copy (length preserved; a single NUL byte maps to NUL through the
// formula); a date returns the integer 5231808 - julian day (the
// packed civil date goes through hbc_date_days plus the 1970-01-01
// anchor JDN 2440588); a number returns -value as a double (default
// 10.2 metadata); a logical flips. The Str/StrOwn branch frees a
// temporary owned argument with hbc_freestr after the call (the
// `temp` spill); a Var argument is not freed.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate130/cov-before/, covcheck130.py, both modes):
// 12 probes -- str literal (`Asc(Descend("A"))` -> 191, 1
// `hbc_descend_str`), str Var (`LOCAL s := "abc"`, `Asc(Descend(s))`
// -> 159), str temp (`Asc(Descend("a"+"b"))` -> 159, 1 temp spill),
// str empty (`Len(Descend(""))` -> 0), date (`Descend(0d20260101)`
// -> 2770766, 1 `hbc_descend_date`), date empty (`Descend(CToD(""))`
// -> 3510780, the DECLARED gap pinned in date_empty.ours: the
// oracle gives 5231808, this increment gives 3510780), bool
// (`Descend(.T.), Descend(.F.)` -> ".F. .T.", zero descend calls),
// int (`Descend(5)` -> -5.00, `Descend(5) == -5` -> .T., 2
// `hbc_descend_num`), int Var (`LOCAL n := 42`, `Descend(n)` ->
// -42.00), f64 (`Descend(1.5) == -1.5` -> .T.), f64 Var (`LOCAL f
// := 1.5`, `Descend(f) == -1.5` -> .T.), f64 expression (`Descend(f
// + 1.0) == -2.5` -> .T.) -- plus 5 compile rejections with the
// named error (`Descend()` and `Descend(1, 2)` "takes one argument
// in this increment", `Descend(NIL)` and a Dyn `Descend(d)` "takes
// a string, date, logical or number in this increment (a dynamic
// value)", `Descend({1})` "... (an array)") -- plus the 7 existing
// fixtures: tests/descend-func/programs/descend_func.prg (4 str /
// 3 date / 5 num / 0 temp, output byte-exact vs
// expected/descend_func.linux.out) and tests/descend1/ grid68 (68
// num), ctx_int (19 num), ctx_dbl (8 num), ctx_assign (21 num),
// boundary (34 num), date_empty (2 date) -- all vs their oracle
// captures (date_empty vs .ours + the in-range line == oracle,
// check.sh logic). `bash tests/descend1/check.sh` on the before
// binary: ALL GREEN, 6/6.
// Marker notes (rounds 108/110/114/118/123 lesson): the markers are
// `call hbc_descend_str` / `call hbc_descend_date` / `call
// hbc_descend_num`. `call hbc_freestr` is NOT a clean temp marker
// (the Asc/? output paths also free strings: 1 freestr in the
// non-temp str probes, 2 in the temp one); the temp marker is the
// tight 4-line spill sequence `mov %rax, 16(%rsp)` / `mov %rdx,
// 24(%rsp)` / `mov (%rsp), %rdi` / `call hbc_freestr` -- 1 in the
// temp probe, 0 in every other probe and in descend_func (whose
// four str arguments are all literals). A loose `mov %rax,
// 16(%rsp)` count is WRONG: the `"a"+"b"` concat and the outer
// `"[" + Descend(...) + "]"` concat emit the same spill.
// Pre-existing finding, NOT a regression and NOT in the moved arm:
// the emitted DESCEND_HELPER's `hbc_descend_date` contains `sub
// %rax, %r10d`, which GNU `as` rejects ("register type mismatch
// for `sub`"). hbc's own assembler (the direct-build path) accepts
// it and the date branch works end to end (check.sh ALL GREEN, the
// date probes run and print 2770766 / 3510780). So date coverage
// runs via hbc direct build, not via gcc-linking the .s; the .s
// markers still prove the branch. The helper text lives in
// src/asm_helpers.rs (DESCEND_HELPER) and is untouched by this
// round; fixing the operand size is a separate change.
// `?` prints each value in a field of 10 with no trailing newline;
// logicals print ".F." / ".T." with a single space between
// comma-separated values.
// Coverage re-verified identical on the after binary (cov-after/
// byte-identical to cov-before/, excluding the linked .bin files:
// the round-129 lesson -- `as` records the input .s path as an
// STT_FILE symbol in the linked binary, so .bin files differ by
// directory even when the .s files are byte-identical).
// The next inline arm after the splice is printed by move130.py.
use super::{cg_expr, cg_f64_load, cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `descend` builtin -- exactly the
/// original guard, verbatim: `is_builtin(id, "descend")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `errorlevel` dispatcher, before the `cg_hb_atokens`
/// dispatcher).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "descend")
}

/// Codegen for `descend`: the moved arm, verbatim. Strings map every
/// byte to 256-b (owned copy, temporary freed), dates invert the
/// packed civil date around 5231808, numbers negate as double and
/// logicals flip.
pub(crate) fn cg_descend_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Descend(x): strings map every byte to 256-b (owned copy),
    // dates invert the packed civil date around 5231808, numbers
    // negate as double (default 10.2 metadata) and logicals flip.
    match expr_ty::expr_ty(&args[0], env, sigs) {
        Ty::Str | Ty::StrOwn => {
            let temp = expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            if temp { out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"); }
            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_descend_str\n");
            if temp {
                out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $32, %rsp\n");
            }
        }
        Ty::Date => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hbc_descend_date\n");
        }
        Ty::Bool => {
            cg_expr(&args[0],env,sigs,strs,out,target);
            out.push_str("    xor $1, %eax\n");
        }
        _ => {
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::F64 {
                cg_f64_load(&args[0],env,sigs,strs,out,target);
            } else {
                cg_expr(&args[0],env,sigs,strs,out,target);
                out.push_str("    cvtsi2sd %rax, %xmm0\n");
            }
            out.push_str("    call hbc_descend_num\n");
        }
    }
}
