// type_expr_seq_var, extracted from hbc.rs in round 221
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-220: the code moved verbatim, with NO dedent
// (the match sits at the same depth in this fn as in
// type_expr, so all 114 arm lines are byte-identical);
// the span carries no blank lines and no
// multiline-string continuations. The inverse check in
// move221.py compares 0 lines different, before writing
// hbc.rs. First arm extraction from type_expr, the
// expression type checker: the Seq, Set, Int, Float,
// FloatV, Str, Inc and Var arms (seven match arms, the
// Float arm covering two variants), the first contiguous
// run of the match, moved together. No arm carries a
// guard. A single or-pattern replacement arm where Seq
// stood; match order and exhaustiveness are preserved
// exactly (a handles guard would break exhaustiveness:
// the type_expr match has no wildcard arm, round-209
// lesson). The span carries 13 return statements and no
// break/continue; they are equivalent here because the
// match is the tail expression of type_expr and this fn
// returns the same Result, so a return from either fn
// delivers the same value to the same caller. Seq types
// a parenthesized comma list element by element in a
// list-local env, rejecting owned Dyn, array and block
// element results (borrowed strings, Dyn variables and
// nil-returning output calls excepted) and propagating
// moved flags back to the caller env. Set types inline
// assignment as an expression: integer/logical values in
// the portable subset, scalar Dyn and Date under the
// decimal-local profile, and a fresh string RHS into an
// owned-string local returning StrOwn; undeclared,
// read-only, by-reference and type-mismatched targets
// are named errors. Int, Float/FloatV and Str are the
// literal arms. Inc types expression ++/--: integer
// locals, plus Dyn locals under the decimal-local
// profile outside macro, byref, static and shared
// storage. Var looks the name up in env, rejecting
// undefined and moved values.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// apply_moves, is_output_call, is_sarr, static_dyn,
// type_expr; thread-locals CURDIR_LINUX_NATIVE,
// DECIMAL_LOCAL_PROFILE, IN_BLOCK, MACRO_CONTEXT,
// THREADS. All resolve via super::.
// 14 closures (13 named, 1 empty) capture only arm
// parameters and locals.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    apply_moves, is_output_call, is_sarr, static_dyn,
    type_expr, Expr, Local, Sig, Ty, CURDIR_LINUX_NATIVE,
    DECIMAL_LOCAL_PROFILE, IN_BLOCK, MACRO_CONTEXT, THREADS,
};

pub(crate) fn type_expr_seq_var(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    match e {
        Expr::Seq(es) => {
            let mut local = env.to_vec();
            let mut last = Ty::I64;
            for (i, e) in es.iter().enumerate() {
                let t = type_expr(e, &mut local, sigs, n)?;
                // Only direct output calls and calls to functions whose
                // every return is bare/`nil` (ret None) add a payload-free
                // NIL result. Generic Dyn variables/calls retain the
                // ownership limit.
                let nil_output = matches!(e, Expr::Call(id, _) if is_output_call(id) || sigs.iter().any(|s| s.name == *id && s.nil_ret_only));
                // Borrowed strings (literals and borrowed parameters) are
                // rodata views: discarding them owns and frees nothing
                // (parexpr.prg's ("some", "text", "IF Working")).
                // A Dyn VARIABLE element is a borrowed slot view: the
                // read owns nothing, so discarding it is safe and every
                // consumer already handles Dyn values (parexpr's
                // `( y := 10, y )`). Owned Dyn temporaries keep the limit.
                let dyn_var = t == Ty::Dyn && matches!(e, Expr::Var(_));
                let gui_effect = i + 1 < es.len() && super::gui_native::action_effect(e, t);
                if !matches!(t, Ty::I64 | Ty::Bool | Ty::F64 | Ty::Str | Ty::StrOwn) && !nil_output && !dyn_var && !gui_effect {
                    return Err(format!("line {}: parenthesized comma expressions support numeric/logical/borrowed-string results only in the portable subset; ordinary Linux additionally accepts typed owned strings; owned Dyn, array and block results remain a named limit", n));
                }
                if t == Ty::StrOwn && (!CURDIR_LINUX_NATIVE.with(|v|v.get()) || THREADS.with(|v|v.get())) {
                    return Err(format!("line {}: owned-string comma lists are measured only on ordinary Linux without threads", n));
                }
                apply_moves(e, &mut local, sigs, false);
                last = t;
            }
            // Effects inside the list also precede sibling expressions.
            // Keep the caller's ownership state, not only the list-local
            // checks, so `(consume(s),1) + Len(s)` cannot read freed memory.
            for (outer, inner) in env.iter_mut().zip(local.iter()) {
                outer.moved |= inner.moved;
            }
            Ok(last)
        }
        Expr::Set(id, rhs) => {
            // Inline assignment as an expression (parexpr; probe px2):
            // the value is the NEW content. This increment restricts the
            // new content to integers/logicals in the portable subset.
            // Ordinary Linux additionally admits scalar Dyn into a Dyn
            // slot, returning an independent owned snapshot, and Date into
            // an existing Date slot. Static float, string and container
            // shapes remain named limits.
            let t = type_expr(rhs, env, sigs, n)?;
            let dyn_inline = t==Ty::Dyn && DECIMAL_LOCAL_PROFILE.with(|v|v.get());
            let date_inline = t==Ty::Date && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && env.iter().any(|v|v.name==*id && v.ty==Ty::Date);
            // Inline string assignment into an owned-string local
            // (`? ( s := "x" )`, and `s += "x"` through the compound
            // desugar; oracle h11/h3/h13). The RHS must be a fresh
            // expression (literal, concatenation, call), never a bare
            // variable: a variable RHS is a move, and an inline move of
            // an owned string stays a named limit here. The slot gets its
            // own copy and the expression value another (Harbour value
            // semantics), so the expression types StrOwn. Codeblock bodies
            // keep their own gates (a block string parameter is borrowed;
            // captures keep the CLOSURE-1/2 rejections).
            let str_inline = matches!(t, Ty::Str | Ty::StrOwn)
                && !matches!(&**rhs, Expr::Var(_))
                && !IN_BLOCK.with(|v| v.get())
                && env.iter().any(|v| v.name == *id && matches!(v.ty, Ty::Str | Ty::StrOwn));
            if !matches!(t, Ty::I64 | Ty::Bool) && !dyn_inline && !date_inline && !str_inline {
                return Err(format!("line {}: inline `:=` in an expression supports integer/logical values only in this increment; floats, strings, Dyn, arrays and blocks remain a named limit", n));
            }
            let idx = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: assignment to undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[idx].ro {
                return Err(format!("line {}: cannot assign to the `for` loop variable `{}` (it advances only via the loop itself)", n, id));
            }
            if env[idx].byref {
                return Err(format!("line {}: inline `:=` through a by-reference parameter is not in this increment", n));
            }
            let slot = env[idx].ty;
            // Mirror of the statement Dyn rule (probe n2: reassignment
            // re-tags a live variable), extended to logicals (tag 3,
            // parexpr's `IF ( y := .T. )`).
            let ok = slot == t || (slot == Ty::Dyn && matches!(t, Ty::I64 | Ty::Bool)) || (str_inline && matches!(slot, Ty::Str | Ty::StrOwn));
            if !ok {
                return Err(format!("line {}: type mismatch in assignment to `{}`", n, id));
            }
            apply_moves(rhs, env, sigs, false);
            // Reassignment makes a moved variable live again (Rust too).
            env[idx].moved = false;
            if str_inline { return Ok(Ty::StrOwn); }
            Ok(t)
        }
        Expr::Int(_) => Ok(Ty::I64),
        Expr::Float(..) | Expr::FloatV(..) => Ok(Ty::F64),
        Expr::Str(_) => Ok(Ty::Str),
        Expr::Inc(id, _, _) => {
            let v = env.iter().find(|v| v.name == *id)
                .ok_or_else(|| format!("line {}: undefined variable `{}`", n, id))?;
            if v.moved { return Err(format!("line {}: use of moved value `{}`", n, id)); }
            if v.ro { return Err(format!("line {}: expression ++/-- cannot modify read-only variable `{}`", n, id)); }
            if v.ty==Ty::Dyn {
                if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || v.byref || static_dyn(id) || is_sarr(id) {
                    return Err(format!("line {}: Dyn expression ++/-- requires ordinary Linux non-macro local storage; PRIVATE/PUBLIC, static, shared and byref storage are outside this increment",n));
                }
                return Ok(Ty::I64);
            }
            if v.ty != Ty::I64 {
                return Err(format!("line {}: expression ++/-- supports integer variable lvalues only; floats, Dyn and other lvalues remain a named limit", n));
            }
            Ok(Ty::I64)
        }
        Expr::Var(id) => match env.iter().find(|v| v.name == *id) {
            None => Err(format!("line {}: undefined variable `{}`", n, id)),
            Some(v) if v.moved && matches!(v.ty, Ty::Date | Ty::I64) => Err(format!(
                "line {}: `{}` may hold a date or an integer here (live paths disagreed at a join); store a value into it before using it", n, id)),
            Some(v) if v.moved => Err(format!(
                "line {}: use of moved value `{}` (heap values - strings and dynamic arrays - move on assignment, call or return; they do not copy)", n, id)),
            Some(v) if matches!(v.ty, Ty::DArrObj(_)) => Err(format!("line {}: object array {} A1 is a local owner; use AAdd, Len or an indexed object (no escape, alias or whole-array value)",n,id)),
            Some(v) => Ok(v.ty),
        },
        _ => unreachable!("type_expr_seq_var: only Seq..Var arms reach here"),
    }
}
