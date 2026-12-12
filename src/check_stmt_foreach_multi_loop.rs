// check_stmt_foreach_multi_loop, extracted from hbc.rs
// in round 226 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-225: the code moved verbatim,
// modulo a uniform four-space dedent of all 236 lines
// (the match sits inside the check_stmts for loop, so
// it is one level shallower here, as in the cg_stmts
// and round-225 extractions); the span has no blank
// lines. It carries no multiline-string continuations
// (every line indents at least twelve spaces and a
// string scan finds no literal spanning lines), so the
// dedent cannot touch string content. The inverse
// check in move226.py re-indents and compares 0 lines
// different, before writing hbc.rs. Second arm
// extraction from check_stmts, the statement checker:
// the ForEachMulti, Switch, Try, CatchBind, Break,
// Exit and Loop arms (seven match arms), the next
// contiguous run without a continue to the check_stmts
// loop once the single ForEach arm before it (which
// carries such a continue) is skipped. No arm carries
// a guard. A single or-pattern replacement arm where
// ForEachMulti stood; match order and exhaustiveness
// are preserved exactly (a handles guard would break
// exhaustiveness: the check_stmts match has no
// wildcard arm, round-209 lesson). The span carries
// 21 return statements, all of them return Err, 0
// continue and 1 break, the break internal to the
// Loop arm's context scan (it leaves that arm's own
// for loop, not the check_stmts loop). The returns
// are equivalent here because the replacement arm
// propagates this fn's Result with the question
// operator, so the same Err leaves check_stmts either
// way; the vas::observe call after the match is
// skipped on the error path in both shapes. The falls
// flag crosses by value in and back out as the Ok
// payload, so the arm bodies keep their falls
// assignments verbatim and the caller reassigns falls
// from the result before the observe call, exactly as
// the inline arms left it. ForEachMulti checks the
// lockstep multi-enumeration: duplicate variables,
// plain-variable collections of iterable types, the
// loop variable not being its own collection,
// declared read-only loop variables with the enum
// thread-local stacks pushed around the body check,
// string-body and borrowed-value restrictions, moved
// variables across the back edge and the post-loop
// join with saved slot types restored. Switch types
// the selector (integer, string or dynamic), checks
// the fall-through arm chain plus OTHERWISE under a
// non-loop context and joins the no-match, chain-end
// and exit paths into falls. Try checks the body
// under a sequence context, the CATCH variable
// (dynamic, not a for counter, auto-declared when
// new) and the FINALLY body under its own context,
// and always falls through. CatchBind pins the
// generated CATCH binding to a writable dynamic slot.
// Break types its value (integer, string or dynamic)
// and clears falls. Exit and Loop reject use from
// TRY/FINALLY contexts and outside a loop (Exit also
// allows switch), snapshot moved state for Exit and
// reject moved variables across the Loop back edge.
// FREE NAMES: types ChkCtx, Expr, Local, Sig, Stmt,
// Ty; fns apply_moves, check_stmts,
// foreach_coll_untouched, foreach_lv_int_ok,
// foreach_lv_readonly, foreach_string_body_safe,
// type_expr, ty_name; const PLAIN_SEQ; thread-locals
// ENUM_INDEX_CHECK, ENUM_KEY_CHECK, ENUM_VALUE_CHECK.
// All resolve via super::. Closures capture only arm
// parameters and locals. All nine dispatcher
// parameters are used, so no underscore prefixes.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    apply_moves, check_stmts, foreach_coll_untouched,
    foreach_lv_int_ok, foreach_lv_readonly,
    foreach_string_body_safe, type_expr, ty_name, ChkCtx,
    Expr, Local, Sig, Stmt, Ty, ENUM_INDEX_CHECK,
    ENUM_KEY_CHECK, ENUM_VALUE_CHECK, PLAIN_SEQ,
};

pub(crate) fn check_stmt_foreach_multi_loop(s: &Stmt, env: &mut Vec<Local>, sigs: &mut Vec<Sig>, ret: &mut Option<Ty>, ctxs: &mut Vec<ChkCtx>, dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>, mixed_finally_line: Option<usize>, falls_in: bool) -> Result<bool, String> {
    let mut falls = falls_in;
    match s {
        Stmt::ForEachMulti(n, vars, colls, body, _) => {
            // Lockstep multi-enumeration (own probes m_len/m_desc/
            // m_write/m_islast/m_mixed, oracle 694428e1): ONE shared
            // 1-based index over as many collections as variables,
            // stopping at the SHORTEST; __enumindex is shared,
            // __enumisfirst/islast compare against each variable's
            // OWN collection length. A count mismatch is Harbour's
            // E0054, rejected by the parser. In this increment every
            // collection is a plain variable of the usual iterable
            // types.
            {
                let mut seen = std::collections::HashSet::new();
                for v in vars {
                    if !seen.insert(v) {
                        return Err(format!("line {}: duplicate `for each` variable in this increment", n));
                    }
                }
            }
            let mut cts = Vec::with_capacity(colls.len());
            for coll in colls.iter() {
                if !matches!(coll, Expr::Var(_)) {
                    return Err(format!("line {}: `for each` with several collections iterates plain variables in this increment (assign the expression to a variable first)", n));
                }
                let ct = type_expr(coll, env, sigs, *n)?;
                apply_moves(coll, env, sigs, false);
                if !matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash | Ty::Str | Ty::StrOwn | Ty::Arr(_)) {
                    return Err(format!("line {}: `for each` needs a flat or string array or a hash in this increment", n));
                }
                cts.push(ct);
            }
            for (var, coll) in vars.iter().zip(colls.iter()) {
                if let Expr::Var(cn) = coll {
                    if cn == var {
                        return Err(format!("line {}: `for each` loop variable cannot be the collection itself", n));
                    }
                }
            }
            let mut saved: Vec<(Ty, bool)> = Vec::with_capacity(vars.len());
            for (var, ct) in vars.iter().zip(cts.iter()) {
                let kp = match env.iter().position(|v| v.name == *var) {
                    Some(k) => k,
                    None => return Err(format!("line {}: `for each` loop variable `{}` must be declared first (Harbour errors BASE/1003 on an undeclared one)", n, var)),
                };
                saved.push((env[kp].ty.clone(), env[kp].ro));
                env[kp].ty = if matches!(ct, Ty::Str | Ty::StrOwn) { Ty::Str } else { Ty::Dyn };
                env[kp].ro = true;
            }
            for (var, ct) in vars.iter().zip(cts.iter()) {
                if matches!(ct, Ty::Str | Ty::StrOwn) && !foreach_string_body_safe(body, var) {
                    return Err(format!("line {}: string `for each` requires an observation-only body (print, pure string/scalar observations, if, exit, loop or bare return) in this increment", n));
                }
            }
            let outer = env.len();
            let pre: Vec<bool> = env.iter().map(|v| v.moved).collect();
            let mut env_body = env.clone();
            ctxs.push(ChkCtx { is_loop: true, is_try: false, is_fin: false, pre, exits: Vec::new() });
            for (var, ct) in vars.iter().zip(cts.iter()) {
                ENUM_KEY_CHECK.with(|v|v.borrow_mut().push((var.clone(),*ct==Ty::Hash)));
                ENUM_INDEX_CHECK.with(|v|v.borrow_mut().push(var.clone()));
                ENUM_VALUE_CHECK.with(|v|v.borrow_mut().push((var.clone(),matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash), matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash), if *ct == Ty::Hash { 1 } else if matches!(ct, Ty::DArrS | Ty::DArrU) { 2 } else { 0 })));
            }
            let checked = check_stmts(body, &mut env_body, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line);
            for _ in vars.iter() {
                ENUM_INDEX_CHECK.with(|v|{v.borrow_mut().pop();});
                ENUM_KEY_CHECK.with(|v|{v.borrow_mut().pop();});
                ENUM_VALUE_CHECK.with(|v|{v.borrow_mut().pop();});
            }
            let fb = checked?;
            let fctx = ctxs.pop().expect("frame pushed above");
            let pre = fctx.pre;
            let fexits = fctx.exits;
            for coll in colls.iter() {
                if let Expr::Var(cn) = coll {
                    let kc = env.iter().position(|v| v.name == *cn).expect("collection exists");
                    if env_body[kc].moved || !foreach_coll_untouched(body, cn) {
                        return Err(format!("line {}: the `for each` collection `{}` cannot be modified, moved or grown inside its own loop in this increment (the loop borrows it)", n, cn));
                    }
                }
            }
            for (var, ct) in vars.iter().zip(cts.iter()) {
                let lv_ok = if matches!(ct, Ty::Str | Ty::StrOwn) {
                    true
                } else if matches!(ct, Ty::Arr(_)) {
                    foreach_lv_int_ok(body, var)
                } else {
                    foreach_lv_readonly(body, var)
                };
                if !lv_ok {
                    return Err(format!("line {}: the `for each` variable `{}` can only be printed, compared or used in arithmetic in this increment - its value borrows from the collection, so it cannot be returned, assigned, passed to a function or stored (registered limitation)", n, var));
                }
            }
            if fb {
                for k in 0..outer {
                    if !pre[k] && env_body[k].moved {
                        return Err(format!("line {}: `{}` is moved inside the `for each` body and not reassigned before `next` (the next iteration would use a moved value)", n, env[k].name));
                    }
                }
            }
            for k in 0..outer {
                env[k].moved = pre[k] || (fb && env_body[k].moved) || fexits.iter().any(|xs| xs[k]);
                if env[k].ty == Ty::DArrU && matches!(env_body[k].ty, Ty::DArr | Ty::DArr2 | Ty::DArrDyn | Ty::DArrS) {
                    env[k].ty = env_body[k].ty;
                }
            }
            for (var, sv) in vars.iter().zip(saved.into_iter()) {
                let kp = env.iter().position(|v| v.name == *var).expect("checker found the local");
                env[kp].ty = sv.0;
                env[kp].ro = sv.1;
            }
        }
        Stmt::Switch(n, sel, arms, otherwise) => {
            let early = otherwise.as_ref().and_then(|(line, body)| {
                arms.get(super::switch_default_index(arms, *line)).map(|(case, _, _)| (*case, body))
            });
            // Every dispatch target is a possible fresh entry. The existing
            // environment chain is safe for this new order only when arms
            // cannot change facts, bind locals, call out, or leave by RETURN.
            if let Some((case, body)) = early {
                let neutral = |body: &[Stmt]| body.iter().all(|s| match s {
                    Stmt::Exit(_) => true,
                    Stmt::Print(_, values, false) => matches!(values.as_slice(), [Expr::Str(text)]
                        if !text.is_empty() && text.len() <= 40 && text.bytes().all(|b| (32..=126).contains(&b))),
                    _ => false,
                });
                if !super::DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || super::MACRO_CONTEXT.with(|v| v.get())
                    || !matches!(sel, Expr::Int(_) | Expr::Var(_))
                    || !neutral(body) || !arms.iter().all(|(_, label, b)| matches!(label, super::CaseLit::Int(text) if text.parse::<i32>().is_ok()) && neutral(b))
                { return Err(super::switch_early_default_limit(case)); }
            }
            let st = type_expr(sel, env, sigs, *n)?;
            if let Some((case, _)) = early {
                if st != Ty::I64 { return Err(super::switch_early_default_limit(case)); }
            }
            apply_moves(sel, env, sigs, false);
            if !matches!(st, Ty::I64 | Ty::Str | Ty::StrOwn | Ty::Dyn) {
                return Err(format!("line {}: `switch` selector must be an integer, string or dynamic value in this increment (booleans, floats, arrays, hashes and objects are a named rejection)", n));
            }
            // Fall-through threads the body chain; OTHERWISE also runs
            // on fall-through (oracle sw-str-trail-a/b), so it checks
            // in the same chain. Post-switch joins the no-match path,
            // the chain end and every `exit` snapshot.
            let outer = env.len();
            let pre: Vec<bool> = env.iter().map(|v| v.moved).collect();
            let mut env_chain = env.clone();
            ctxs.push(ChkCtx { is_loop: false, is_try: false, is_fin: false, pre, exits: Vec::new() });
            let mut any_fall = otherwise.is_none();
            let default_at = otherwise.as_ref().map(|(line, _)| super::switch_default_index(arms, *line));
            let mut check = |body: &[Stmt]| -> Result<(), String> {
                any_fall |= check_stmts(body, &mut env_chain, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
                Ok(())
            };
            for (index, (_, _, body)) in arms.iter().enumerate() {
                if default_at == Some(index) { check(&otherwise.as_ref().unwrap().1)?; }
                check(body)?;
            }
            if default_at == Some(arms.len()) { check(&otherwise.as_ref().unwrap().1)?; }
            let sctx = ctxs.pop().expect("frame pushed above");
            any_fall = any_fall || !sctx.exits.is_empty();
            for k in 0..outer {
                env[k].moved = (if otherwise.is_none() { sctx.pre[k] } else { false })
                    || env_chain[k].moved || sctx.exits.iter().any(|xs| xs[k]);
                if env[k].ty == Ty::DArrU && matches!(env_chain[k].ty, Ty::DArr | Ty::DArr2 | Ty::DArrDyn | Ty::DArrS) {
                    env[k].ty = env_chain[k].ty;
                }
            }
            falls = any_fall;
        }
        Stmt::Try(n, body, catch, finally) => {
            let n = &(*n & !PLAIN_SEQ);
            // TRY body runs under a sequence context (E0025 guards);
            // CATCH and FINALLY bodies are ordinary scopes (oracle:
            // `return` inside CATCH returns normally).
            ctxs.push(ChkCtx { is_loop: false, is_try: true, is_fin: false, pre: env.iter().map(|v| v.moved).collect(), exits: Vec::new() });
            check_stmts(body, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
            ctxs.pop().expect("frame pushed above");
            if let Some((var, cbody)) = catch {
                let mark = env.len();
                if let Some(v) = var {
                    if let Some(l) = env.iter().rev().find(|l| l.name == *v) {
                        if l.ty != Ty::Dyn {
                            return Err(format!("line {}: the CATCH variable `{}` must be dynamic in this increment (declare it without initializer): a Harbour error value does not fit a typed slot", n, v));
                        }
                        if l.ro {
                            return Err(format!("line {}: the CATCH variable `{}` is a `for` counter (read-only)", n, v));
                        }
                    } else {
                        // Auto-declared, scoped to the CATCH body (the
                        // compatibility-header `<-oErr->` declaration, branch-scoped
                        // like every local declared inside a block).
                        env.push(Local { name: v.clone(), ty: Ty::Dyn, moved: false, ro: false, byref: false, kd: false });
                    }
                }
                check_stmts(cbody, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
                env.truncate(mark);
            }
            if let Some(fbody) = finally {
                let mark = env.len();
                ctxs.push(ChkCtx { is_loop: false, is_try: false, is_fin: true, pre: env.iter().map(|v| v.moved).collect(), exits: Vec::new() });
                check_stmts(fbody, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
                ctxs.pop().expect("frame pushed above");
                env.truncate(mark);
            }
            // The body may be interrupted at any point: moves inside it
            // cannot be relied on after the TRY, and the CATCH/FINALLY
            // paths always reach the next statement.
            falls = true;
        }
        Stmt::CatchBind(n, var) => {
            match env.iter().rev().find(|l| l.name == *var) {
                Some(l) if l.ty == Ty::Dyn && !l.ro => {}
                _ => return Err(format!("line {}: internal: CATCH variable `{}` is not a writable dynamic slot", n, var)),
            }
        }
        Stmt::Break(n, e) => {
            let t = type_expr(e, env, sigs, *n)?;
            match t {
                Ty::Dyn | Ty::I64 | Ty::Str | Ty::StrOwn => {}
                other => return Err(format!("line {}: Break() takes an integer, string or dynamic value in this increment ({} landed)", n, ty_name(other))),
            }
            apply_moves(e, env, sigs, true);
            falls = false;
        }
        Stmt::Exit(n) => {
            if ctxs.last().map(|c| c.is_try).unwrap_or(false) {
                return Err(format!("line {}: `exit` from within a TRY body is a Harbour compile error (E0025: invalid EXIT from within of SEQUENCE code)", n));
            }
            if ctxs.last().map(|c| c.is_fin).unwrap_or(false) {
                return Err(format!("line {}: `exit` from within a FINALLY block is not in this increment", n));
            }
            match ctxs.last_mut() {
                None => return Err(format!("line {}: `exit` outside a `while` loop, `for` loop or `switch`", n)),
                Some(c) => {
                    let plen = c.pre.len();
                    c.exits.push(env[..plen].iter().map(|v| v.moved).collect());
                }
            }
            falls = false;
        }
        Stmt::Loop(n) => {
            for c in ctxs.iter().rev() {
                if c.is_loop { break; }
                if c.is_try {
                    return Err(format!("line {}: `loop` from within a TRY body is a Harbour compile error (E0025 parity with EXIT: invalid LOOP from within of SEQUENCE code)", n));
                }
                if c.is_fin {
                    return Err(format!("line {}: `loop` from within a FINALLY block is not in this increment", n));
                }
            }
            let lpre = match ctxs.iter().rev().find(|c| c.is_loop) {
                None => return Err(format!("line {}: `loop` outside a `while` loop or `for` loop", n)),
                Some(c) => &c.pre,
            };
            for k in 0..lpre.len() {
                if !lpre[k] && env[k].moved {
                    return Err(format!("line {}: `{}` is moved inside the `while` body and not reassigned before `loop` (the next iteration would use a moved value)", n, env[k].name));
                }
            }
            falls = false;
        }
        _ => unreachable!("check_stmt_foreach_multi_loop: only ForEachMulti/Switch/Try/CatchBind/Break/Exit/Loop arms reach here"),
    }
    Ok(falls)
}
