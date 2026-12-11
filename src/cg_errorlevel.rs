// The `errorlevel` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 129 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-128: the code moved verbatim.
// This is the single arm L15747-15750 pre-move (4 lines, 1 name),
// confirmed by ~/workspace/hr-gate129/audit129.py -- the figure
// inherited from the round-128 note was exact.
// Separability audit (before touching anything; audit129.py): the arm
// is the only top-level arm of the `cg_expr_inner` match whose guard
// is `is_builtin(id, "errorlevel")` (74 top-level Call arms). The
// other `errorlevel` mentions in hbc.rs are in other functions (the
// checker admission L7800, `apply_moves` L13830, `expr_ty` L16690)
// or in the runtime epilogue (`.data` emission L23572, exit syscall
// L23661, lifecycle guard L28675) -- none of them is a `handles`.
// No CODE mention of `"errorlevel"` exists in any src/cg_*.rs
// dispatcher, so no overlap. One dispatch arm placed exactly where
// the arm stood preserves the order (after the `date` arm, before
// the `hb_milliseconds` arm). The arm has NO sibling `errorlevel`
// arm anywhere in the match, so order is trivially preserved.
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 3/3 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15916) -- moot here anyway,
// since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so --
// like rounds 82-89, 91, 93-99, 101-104, 106-107, 109-120 and 122
// -- the dispatcher takes NO `id` parameter. And the guard inspects
// ONLY `id`, so `handles` is the plain one-parameter form
// `handles(id: &str) -> bool` (round-115 precedent, unlike rounds
// 114/122 where the guard also inspected args/env/sigs). The
// dispatch arm passes only `id` to `handles`.
// (b) the body uses `args` 2, `env` 1, `sigs` 1, `strs` 1, `out` 3
// and `target` 1 times -- every parameter is used, so NONE carries
// the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) nothing stays behind as a helper: the arm calls `cg_expr`
// directly (the recursive codegen entry, already used this way by
// other dispatchers) and emits the `hbc_errorlevel` moves inline.
// `cg_expr` and `is_builtin` are imported by name via
// `use super::{...}`; `CgLocal`, `Expr`, `Sig` and `Target`
// likewise. `is_builtin` is used only by `handles` (the guard).
// The `ERRORLEVEL_USED` thread-local is NOT touched by this arm:
// it is set in `type_expr` (hbc.rs L7804) and read by the `.data`
// emission, the exit syscall and the lifecycle guard -- all outside
// the moved span, so the split does not disturb the lifecycle.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7800 admits
// `errorlevel` with zero or one I64 argument, ordinary Linux
// without macros; `expr_ty` returns `Ty::I64`. So the arm is
// exercised by every `ErrorLevel()` getter and `ErrorLevel(n)`
// setter -- in BOTH gate modes, with no target gate on this path.
// Semantics (tests/errorlevel/README.md, oracle core694428e1):
// getter reads `hbc_errorlevel` (sign-extended to %rax); setter
// evaluates its argument FIRST (nested setters work), then loads
// the prior value to %rdx, stores the new value, and returns the
// prior value in %rax. The final process status is the low 8 bits
// of the stored value, via the exit syscall in the epilogue.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate129/cov-before/, covcheck129.py, both modes):
// 7 probes -- getter (`ErrorLevel()` -> "0", 2
// `hbc_errorlevel(%rip)` uses: 1 getter + 1 exit mov), setter
// (`ErrorLevel(7), ErrorLevel()` -> "0 7", rc 7, 4 uses: 1 setter
// + 1 getter + 1 exit), negative (`ErrorLevel(-1)` -> "0 -1",
// rc 255, low-8 wrap), nested (`ErrorLevel(ErrorLevel(7))` -> "7
// 0", 6 uses: 2 setters + 1 getter + 1 exit), expression arg
// (`ErrorLevel(3+4)` -> "0 7"), Var arg (`LOCAL n := 42` ->
// "0 42", rc 42), wrap (`ErrorLevel(258)` -> "0 258", rc 2) --
// plus 2 compile rejections with the named error
// (`ErrorLevel(1, 2)` "takes zero or one i64 argument",
// `ErrorLevel("hi")` "setter requires i64") -- plus the 8
// tests/errorlevel/ fixtures (changed-exit rc 11, getter-setter
// rc 2, nested rc 0, quit rc 7, reject-llvm rc 7 with empty
// stdout -- it compiles on Linux, the rejection is LLVM-only --
// reject-windows rc 7 likewise, startup rc 9, wrap32 rc 1) and
// the 8 reject-* fixtures, all rc 1 with the named error
// (reject-strdyn and reject-thread fail at the lifecycle guard
// "excludes threads and macros").
// Marker note (rounds 108/110/114/118/123 lesson): the marker is
// `hbc_errorlevel(%rip)` -- total uses = 1 per getter site + 2
// per setter site + 1 exit mov; stores (`mov %eax,
// hbc_errorlevel(%rip)`) = setter sites. The `.data` label
// `hbc_errorlevel:` and the exit `mov hbc_errorlevel(%rip), %edi`
// are emitted once per program by the epilogue, not by this arm,
// so they are asserted as present (1 each), not as arm markers.
// `?` prints each value in a field of 10 with no trailing newline.
// Coverage re-verified identical on the after binary (cov-after/
// byte-identical to cov-before/, including the .run files). The
// next inline arm after the splice is printed by move129.py.
use super::{cg_expr, is_builtin, CgLocal, Expr, Sig, Target};
/// True when `id` is the `errorlevel` builtin -- exactly the
/// original guard, verbatim: `is_builtin(id, "errorlevel")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `date` arm, before the `hb_milliseconds` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "errorlevel")
}

/// Codegen for `errorlevel`: the moved arm, verbatim. With no
/// argument it reads the stored status (sign-extended); with one
/// argument it evaluates the argument first, then loads the prior
/// value, stores the new one, and returns the prior value.
pub(crate) fn cg_errorlevel_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if args.is_empty(){out.push_str("    movslq hbc_errorlevel(%rip), %rax\n");}
    else {cg_expr(&args[0],env,sigs,strs,out,target);out.push_str("    movslq hbc_errorlevel(%rip), %rdx\n    mov %eax, hbc_errorlevel(%rip)\n    mov %rdx, %rax\n");}
}
