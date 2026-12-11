// expr_may_raise_or_call, extracted from hbc.rs in round 198
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-197: the code moved verbatim. This is the whole top-level
// function L17111-L17163 (53 lines by brace count) pre-move,
// WITH its 6-line comment L17105-L17110, which documents this
// fn (lesson 190): "Per-statement trace elision: the trace
// slot is observed only by operations that raise and by calls
// ... so a statement that provably cannot raise and contains
// no call can skip its trace write" names exactly this fn's
// contract -- the trace-elision predicate -- not the CgFrame
// enum above it (whose doc block is L17088-L17102, lesson 195)
// and not stmt_may_raise_or_call below it. The splice removes
// the blank (L17104) + the comment + the fn = 60 lines, leaving
// exactly one blank (L17105) between the enum (L17104) and
// `fn stmt_may_raise_or_call` (L17106). One mod line is added
// after mod arena_return_rewind (hbc.rs L172): mod
// expr_may_raise_or_call. hbc.rs: 27680 -> 27621 lines
// (-59 net).
// NAME SHARING: the module is named the same as the fn, so
// the three external call sites qualify to the module path
// (round-160 lesson (2)):
// expr_may_raise_or_call::expr_may_raise_or_call(...), and the
// fn keeps its name inside src/expr_may_raise_or_call.rs (no
// _helper suffix, rounds 159/161/166 precedent). The 9 internal
// recursive calls stay bare inside the module.
// Separability audit (before touching anything): SIX returns
// in the span (word-boundary regex, lesson 119) -- all
// `return true;`, each internal to the fn's OWN body inside its
// own match arms, so a whole-fn verbatim move preserves them
// (precedent 186; also rounds 194/197). ZERO break, ZERO
// continue. TWO closures, both moving verbatim (lesson 120):
// `|t: Ty|` (the `scalar` helper, captures nothing -- only its
// own parameter `t`) and `|v|` (the Var-arm find, captures only
// `id`, a parameter of the fn). The `|` counts are noisy:
// `Ty::A | Ty::B` alternations in matches! args, `'+' | '-'`
// and the `Expr::LAnd(a, b) | Expr::LOr(a, b)` arm pattern are
// NOT closures (lesson 194). TWO `match` keywords (`match e`,
// inner `match op`; the `matches!` macro does not count, lesson
// 187), TEN `=>`, ZERO nested fn items. Free names in CODE:
// `expr_ty` (7 uses), `Ty`, `Expr`, `CgLocal`, `Sig`, `CmpOp`.
// `cg_memvar_put` appears ONLY in a comment (the Var-arm note
// "its writes cg_memvar_put") -- not a code free name. The
// module needs the one import line below.
// Labels: the fn emits NO labels at all -- it returns bool and
// emits no asm: no dot-labels, no numeric labels, no fresh_lbl,
// no runtime call in code (the hbc_dyn_to_log, hbc_dyn_to_i64,
// hrmacro_lookup, hbc_f64range_error mentions are all inside
// comments).
// Call sites: hbc.rs:17166 (the `pure` closure inside
// stmt_may_raise_or_call -- the NEXT fn, round-199 candidate),
// hbc.rs:18242 (the While-header trace gate in cg_stmts),
// src/bin_concat.rs:8 (bin_concat::selected; bin_concat uses
// `use super::*;`, so the module name is in scope there).
// Post-move they land at -59: L17107, L18183 (bin_concat
// unchanged, still L8). No other src file calls the fn
// (arena_return_rewind.rs mentions the name in prose only, 2x).
// Coverage note: probes in ~/workspace/hr-gate198/probes/,
// verified on the before binary (probe198.py, PROBE198 OK,
// 276 probes x 2 modes -- 21 new + 255 round-197/196/195/
// 194/193/192/191/190/189/188/187/186/185/184/183/182/181/
// 180/179/178/177/176/175/174/173/172/171/170/169 controls).
// The marker is the trace-string prefix "  at ", emitted as
// bytes 32,32,97,116,32 in the string tables: 1 fn-entry trace
// per function + 1 per traced statement + 1 per ovf stub of an
// untraced checked-I64 stmt. All 8 arms are pinned: Var
// scalar-local (trace 3), Var Dyn (4), Var memvar (4), Bin `+`
// (5, incl. ovf stub), Bin `-` (5), Bin `*` I64 (5, incl. ovf
// stub -- I64 `*` IS checked, own slip corrected in
// measure198), Bin `*` F64 (5, traced), Bin `/` (5, traced),
// Cmp Eq I64 (5), Cmp Contains (6), LAnd Bool (5), LAnd Dyn
// (7), LNot Bool (4), LNot Dyn (6), Stmt::Ret pure I64 (5,
// via the `pure` closure), Stmt::If Bool (4), Stmt::If Dyn
// (6, run rc 1 BASE/1066 -- NIL is not a condition), While
// over `a < 3` (4 -- a Cmp expression's TYPE is Bool, so it is
// untraced with no header trace; pins the L18242 site by
// absence), While over a Bool LAnd (5), Stmt::For I64 bounds
// (4), Call rhs default arm (5). The bin_concat call site is
// covered by the gate sample (concat programs, byte-identical
// .s before/after).

use super::{expr_ty, CgLocal, CmpOp, Expr, Sig, Ty};

// Per-statement trace elision: the trace slot is observed only by
// operations that raise and by calls (error traces, ProcLine/ProcName in
// callees), and every such statement writes its own location first, so a
// statement that provably cannot raise and contains no call can skip its
// trace write with byte-identical observable behaviour (stdout, stderr,
// error callstacks, ProcLine results).
pub(crate) fn expr_may_raise_or_call(e: &Expr, env: &[CgLocal], sigs: &[Sig]) -> bool {
    let scalar = |t: Ty| matches!(t, Ty::I64 | Ty::F64 | Ty::Bool | Ty::NumLocal);
    match e {
        // A bare variable is silent only as a plain scalar local: a Dyn
        // casilla materializes through hbc_dyn_to_log / hbc_dyn_to_i64 in
        // logical and numeric contexts (named type errors, hk266/hk267),
        // and an off==0 slot is a memvar - its reads call hrmacro_lookup
        // and its writes cg_memvar_put. Both keep the trace write.
        Expr::Var(id) => !matches!(env.iter().rev().find(|v| v.name == *id),
            Some(v) if v.off > 0 && matches!(v.ty, Ty::I64 | Ty::F64 | Ty::Bool | Ty::NumLocal)),
        Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Log(_) | Expr::Nil => false,
        Expr::Bin(op, a, b) => {
            let ta = expr_ty::expr_ty(a, env, sigs);
            let tb = expr_ty::expr_ty(b, env, sigs);
            if !scalar(ta) || !scalar(tb) { return true; }
            match op {
                // A checked I64 overflow does not count: its jump goes
                // through a stub that writes the statement's location
                // (ovf_jump), so the statement still stops at the right line.
                '+' | '-' => expr_may_raise_or_call(a, env, sigs) || expr_may_raise_or_call(b, env, sigs),
                // Numeric-local and float `*` carry the guarded decimal-sum
                // call (hbc_f64range_error).
                '*' => {
                    if ta != Ty::I64 || tb != Ty::I64 { return true; }
                    expr_may_raise_or_call(a, env, sigs) || expr_may_raise_or_call(b, env, sigs)
                }
                // `/`, `%`, `^`: named error paths (division by zero, range).
                _ => true,
            }
        }
        Expr::Cmp(op, a, b) => {
            if matches!(op, CmpOp::Contains) { return true; }
            let ta = expr_ty::expr_ty(a, env, sigs);
            let tb = expr_ty::expr_ty(b, env, sigs);
            if !scalar(ta) || !scalar(tb) { return true; }
            expr_may_raise_or_call(a, env, sigs) || expr_may_raise_or_call(b, env, sigs)
        }
        // Logical combinators coerce each operand: a Dyn operand goes
        // through hbc_dyn_to_log and can raise the named type error, so
        // only statically-Bool operands stay silent.
        Expr::LAnd(a, b) | Expr::LOr(a, b) => {
            if expr_ty::expr_ty(a, env, sigs) != Ty::Bool || expr_ty::expr_ty(b, env, sigs) != Ty::Bool { return true; }
            expr_may_raise_or_call(a, env, sigs) || expr_may_raise_or_call(b, env, sigs)
        }
        Expr::LNot(a) => {
            if expr_ty::expr_ty(a, env, sigs) != Ty::Bool { return true; }
            expr_may_raise_or_call(a, env, sigs)
        }
        // Calls, indexing (bound checks), ++/-- (jo), sequences, strings
        // and anything else keep their trace write.
        _ => true,
    }
}
