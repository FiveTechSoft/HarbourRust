// The `altd`/`ctinit`/`ctexit` + `hbc_blocknil` `Expr::Call` arms of
// `cg_expr_inner`, extracted from hbc.rs in round 134 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-133: the code moved
// verbatim. This is the run L15762-15767 pre-move (6 lines, 2 arms,
// 4 names), confirmed by ~/workspace/hr-gate134/audit134.py -- the
// figures inherited from the round-133 note were exact.
// Separability audit (before touching anything; audit134.py): the two
// arms are a single contiguous run among the top-level `Call` arms,
// found by exact guard text; 0 `return` / 0 `break` / 0 `continue`;
// 0 closures; braces 2/2 in the span. The bodies use ONLY `out`
// (1 time each); `id` appears only in the guards. The two guards
// are disjoint (the exact name `hbc_blocknil` can never satisfy
// `is_builtin(id, "altd"|"ctinit"|"ctexit")`), so collapsing them
// into one dispatcher arm placed exactly where the first arm stood
// preserves match order (after the `cg_hbc_set_datefmt`
// dispatcher, before the `cg_hbc_main_arg` dispatcher).
// No CODE mention of `"altd"`, `"ctinit"`, `"ctexit"` or
// `"hbc_blocknil"` exists in any src/cg_*.rs dispatcher (the hits
// in cg_hbc_main_arg.rs, cg_hbc_quit.rs and cg_hbc_set_datefmt.rs
// are comments only), so no earlier `handles` claims these names.
// One dispatch arm placed exactly where the first arm stood
// preserves the order.
// Forced deviations from the usual dispatcher shape:
// (a) the bodies use `id` ZERO times (only the guards do), so --
// like rounds 82-89, 91, 93-99, 101-104, 106-107, 109-120 and 122
// -- the dispatcher takes NO `id` parameter. The guard inspects
// ONLY `id`, so `handles` is the plain one-parameter form
// `handles(id: &str) -> bool` (round-115 precedent). The dispatch
// arm passes only `id` to `handles`.
// (b) the bodies use ONLY `out` (1 time each); `args`/`env`/
// `sigs`/`strs`/`target` ZERO times, so the dispatcher takes only
// (`out`) -- the smallest dispatcher signature of the
// round-54-133 runs (round-132's `cg_hbc_quit` also took only
// `out`). `args` is not even bound: the original guard patterns
// are `Expr::Call(id,_)`, and the dispatch arm keeps
// `Expr::Call(id, _)`.
// (c) the bodies use bare `e` ZERO times, so the dispatcher needs
// NO extra `e` parameter (round-77/79/80/84 lesson).
// (d) the only free name is `is_builtin` (src/builtin_names.rs),
// imported via `use super::is_builtin;`. It reads the
// USER_FUNC_NAMES thread-local: it returns false when the user
// defined a function with that name, so a user `ALTD()` call never
// reaches this arm (verified by the altd_user fixture: 0 arm
// sites in main, the call goes to the user function).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L8018 admits
// `altd`/`ctinit`/`ctexit` only as a STATEMENT -- the value form
// is rejected with "`ALTD()` is accepted only as a statement in
// this increment (it has no value here; a user function ALTD
// overrides it)" -- and `expr_ty` L16700 returns `Ty::I64` for
// them. `hbc_blocknil` is generated internally by
// `bare_block_locals` (hbc.rs L3946): a bare `LOCAL cb` whose first
// mention is `cb := <call>` to a user function whose last
// statement returns a block literal is typed through
// `hbc_blocknil(call)`, which emits no code and no call;
// `type_expr` L8026 and `expr_ty` L16695 return the type of
// `args[0]` for it.
// Semantics: all four names are no-ops returning 0 -- the arm
// emits a single `xor %eax, %eax`. `ALTD()`/`CTINIT()`/`CTEXIT()`
// are the debugger / CT-library entry points, unimplemented in
// this increment; `hbc_blocknil` only types the declaration.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate134/cov-before/, covcheck134.py, both modes):
// 4 probes -- ALTD() statement ("\na\nb"), mixed-case AlTd()
// statement ("\na\nb", is_builtin is case-insensitive),
// ctinit()/ctexit() statements ("\nx\ny"), and the hbc_blocknil
// probe (bare LOCAL + call to a function returning `{|| 42}`,
// "\nok") -- plus 4 compile rejections with the named error
// (altd_value_print/assign/return, ctinit_value) and 3 fixtures:
// tests/altd-stmt/altd_stmt.prg (1 site, "\na\nb"),
// tests/altd-user/altd_user.prg (0 sites -- user override --
// "\nbefore\nuser altd\nafter") and tests/ct1/ct_basic.prg
// (2 sites, run matches ct_basic.oracle).
// Marker note (rounds 108/110/114/118/123 lesson): the marker is
// `xor %eax, %eax`, but that instruction also occurs in runtime
// helpers (heap spinlock, rep stosb zeroing), so the classifier
// counts it ONLY inside the `hbc_fn_main:` ... `.Lret_main:`
// segment: 1 ALTD() site -> 1, 2 ct sites -> 2, 1 hbc_blocknil
// site -> 1, user override -> 0.
// `?` prints "\n" + the value; strings print unpadded, no
// trailing newline.
// Coverage re-verified identical on the after binary (cov-after/
// byte-identical to cov-before/, excluding the linked .bin/.exe
// files: the round-129 lesson -- `as` records the input .s path as
// an STT_FILE symbol in the linked binary, so binaries differ by
// directory even when the .s files are byte-identical).
// The next inline arm after the splice is printed by move134.py.
use super::is_builtin;

/// True when `id` is `altd`/`ctinit`/`ctexit` (case-insensitive
/// builtin match, false when the user defined a function with that
/// name) or exactly `hbc_blocknil` -- exactly the two original
/// guards, verbatim:
/// `is_builtin(id,"altd")||is_builtin(id,"ctinit")||is_builtin(id,"ctexit")`
/// and `id=="hbc_blocknil"`.
/// Positional: the dispatcher must stay exactly where the first arm
/// stood (after the `cg_hbc_set_datefmt` dispatcher, before the
/// `cg_hbc_main_arg` dispatcher).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "altd") || is_builtin(id, "ctinit") || is_builtin(id, "ctexit") || id == "hbc_blocknil"
}

/// Codegen for `altd`/`ctinit`/`ctexit`/`hbc_blocknil`: the moved
/// arms, verbatim -- both emitted the same single instruction.
/// A no-op returning 0.
pub(crate) fn cg_altd_blocknil_builtin(out: &mut String) {
    out.push_str("    xor %eax, %eax\n");
}
