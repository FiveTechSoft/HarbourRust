// stmt_may_raise_or_call, extracted from hbc.rs in round 199
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-198: the code moved verbatim. This is the whole top-level
// function L17106-L17141 (36 lines by brace count) pre-move,
// with NO own comment above it (lesson 190): the blank L17105
// sits above it; the comment block L17092-L17103 + the enum
// L17104 document the CgFrame enum (lesson 195), and the
// comment L17143+ documents the ovf jump / f64_intmul_guard
// below ("The jump an overflowing fixed-i64 operation takes"
// names the overflow jump, not this fn). The splice removes
// the fn + the blank below it (L17142) = 37 lines, leaving
// exactly one blank (L17105) between the enum (L17104) and
// the L17143 comment. One mod line is added after mod
// expr_may_raise_or_call (hbc.rs L173): mod
// stmt_may_raise_or_call. hbc.rs: 27621 -> 27585 lines
// (-36 net).
// NAME SHARING: the module is named the same as the fn, so
// the one external call site qualifies to the module path
// (round-160 lesson (2)):
// stmt_may_raise_or_call::stmt_may_raise_or_call(...), and
// the fn keeps its name inside src/stmt_may_raise_or_call.rs
// (no _helper suffix, rounds 159/161/166 precedent).
// ONE mechanical qualification inside the moved body: the
// `pure` closure line called `expr_may_raise_or_call(e, env,
// sigs)` bare; inside this module the bare name would denote
// the imported MODULE, not the fn that lives in it, so the
// line is qualified to
// `expr_may_raise_or_call::expr_may_raise_or_call(e, env,
// sigs)`. No other line of the body changes.
// (Correction, found by move199.py's own pre-checks: the
// `pure` line was ALREADY qualified in round 198, when
// expr_may_raise_or_call moved out -- the body therefore
// moves truly verbatim, and the qualified form resolves in
// this module via the import line below.)
// Separability audit (before touching anything): ZERO returns
// in the span (word-boundary regex, lesson 119), ZERO break,
// ZERO continue. TWO closures, both moving verbatim (lesson
// 120): `|e: &Expr|` (the `pure` helper, captures only `env`/
// `sigs`, parameters of the fn) and `|v|` (the Assign-arm
// `env.iter().rev().find`, captures only `id`, a match-arm
// binding). The `|` counts are noisy: `Ty::I64 | Ty::F64 |
// Ty::Bool | Ty::NumLocal` alternations in matches! args and
// the `Stmt::Assign(_, id, e) | Stmt::Local(_, id, e)` arm
// pattern are NOT closures (lesson 194). TWO `match`
// keywords (`match s`, inner `match e`; the `matches!` macro
// does not count, lesson 187 -- 4 `matches!` occurrences),
// EIGHT `=>`, ZERO nested fn items. Free names in CODE:
// `Stmt`, `Expr`, `CgLocal`, `Sig`, `Ty`, `expr_ty` (5
// uses), `expr_may_raise_or_call` (1 already-qualified call,
// round 198 -- the `pure` line reads
// `expr_may_raise_or_call::expr_may_raise_or_call(...)`, so
// the body moves truly verbatim). `cg_memvar_put` appears ONLY in
// a comment (the Assign-arm note "the store routes through
// cg_memvar_put (a call)") -- not a code free name. The
// module needs the one import line below.
// Labels: the fn emits NO labels at all -- it returns bool
// and emits no asm: no dot-labels, no numeric labels, no
// fresh_lbl, no `call hbc_` in code (the `hbc_dyn_to_log`
// mention is inside a comment).
// Call sites: hbc.rs:17535 (the trace gate in cg_stmts).
// Post-move it lands at -36: L17499. No other src file calls
// the fn (expr_may_raise_or_call.rs mentions the name in
// prose comments only, 3x).
// Coverage note: probes in ~/workspace/hr-gate199/probes/,
// verified on the before binary (probe199.py, PROBE199 OK,
// 290 probes x 2 modes -- 14 new + 276 round-198/197/196/
// 195/194/193/192/191/190/189/188/187/186/185/184/183/182/
// 181/180/179/178/177/176/175/174/173/172/171/170/169
// controls). The marker is the trace-string prefix "  at ",
// emitted as bytes 32,32,97,116,32 in the string tables: 1
// fn-entry trace per function + 1 per traced statement + 1
// per ovf stub of an untraced checked-I64 stmt. FALSE means
// UNTRACED: Assign plain scalar pure (trace 3), Ret None
// (trace 2), Exit/Loop (trace 4 each); TRUE means traced:
// Assign Dyn (4), memvar (4), call rhs (5), Dyn rhs (4),
// Ret Dyn (6), If Dyn (6), While Dyn (9 -- stmt trace AND
// the While-header gate trace, hbc.rs L18183), For Dyn (7),
// bare call stmt (5), `?` stmts (3). All 8 arms pinned.

use super::{expr_may_raise_or_call, expr_ty, CgLocal, Expr, Sig, Stmt, Ty};

pub(crate) fn stmt_may_raise_or_call(s: &Stmt, env: &[CgLocal], sigs: &[Sig]) -> bool {
    let pure = |e: &Expr| !expr_may_raise_or_call::expr_may_raise_or_call(e, env, sigs);
    match s {
        Stmt::Assign(_, id, e) | Stmt::Local(_, id, e) => {
            // off==0 targets are memvars: the store routes through
            // cg_memvar_put (a call) even when the declared type is scalar.
            let plain = matches!(env.iter().rev().find(|v| v.name == *id),
                Some(v) if v.off > 0 && matches!(v.ty, Ty::I64 | Ty::F64 | Ty::Bool | Ty::NumLocal));
            // Assignment context: a Dyn rhs (literal NIL included) stored
            // into a scalar slot materializes through a coercion helper,
            // so the rhs must be statically scalar as well as pure.
            let rhs_scalar = matches!(expr_ty::expr_ty(e, env, sigs), Ty::I64 | Ty::F64 | Ty::Bool | Ty::NumLocal);
            !(plain && pure(e) && rhs_scalar)
        }
        Stmt::Ret(_, e) => match e {
            None => false,
            Some(e) => !(pure(e) && matches!(expr_ty::expr_ty(e, env, sigs), Ty::I64 | Ty::F64 | Ty::Bool | Ty::NumLocal)),
        },
        // Logical context: the top-level condition feeds cg_cond_jump,
        // whose fallback calls hbc_dyn_to_log for ANY Dyn-typed value
        // (hk266 NIL, hk267 int, string). Purity of the expression is not
        // enough - a literal NIL is pure yet Dyn - so a condition is
        // silent only when its complete type is statically Bool.
        Stmt::If(_, c, _, _) | Stmt::While(_, c, _) => {
            !(pure(c) && expr_ty::expr_ty(c, env, sigs) == Ty::Bool)
        }
        // Numeric context: For bounds are checked I64, but guard on the
        // type as well so no coercion helper can ever run untraced.
        Stmt::For(_, _, a, b, c, _) => {
            !(pure(a) && pure(b) && pure(c)
                && expr_ty::expr_ty(a, env, sigs) == Ty::I64 && expr_ty::expr_ty(b, env, sigs) == Ty::I64)
        }
        Stmt::Exit(_) | Stmt::Loop(_) => false,
        _ => true,
    }
}
