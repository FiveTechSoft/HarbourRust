// check_stmt_ret_for, extracted from hbc.rs in round
// 225 (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-224: the code moved verbatim, modulo a
// uniform four-space dedent of the 291 nonblank lines
// (the match sits inside the check_stmts for loop, so
// it is one level shallower here, as in the cg_stmts
// extractions); the 1 blank line moves as-is. The span
// carries no multiline-string continuations (every
// nonblank line indents at least twelve spaces and a
// string scan finds no literal spanning lines), so the
// dedent cannot touch string content. The inverse check
// in move225.py re-indents and compares 0 lines
// different, before writing hbc.rs. First arm
// extraction from check_stmts, the statement checker:
// the Ret with value, Ret without value, If, While and
// For arms (five match arms), the first contiguous run
// of reasonable size without a continue to the
// check_stmts loop (SendStmt alone is six lines; the
// SelfSet..Print arms all carry such a continue, and
// Local/Static also reads the loop index and the
// statement list). No arm carries a guard. A single
// or-pattern replacement arm where Ret stood; match
// order and exhaustiveness are preserved exactly (a
// handles guard would break exhaustiveness: the
// check_stmts match has no wildcard arm, round-209
// lesson). The span carries 22 return statements, all
// of them return Err, 0 break and 0 continue. The
// returns are equivalent here because the replacement
// arm propagates this fn's Result with the question
// operator, so the same Err leaves check_stmts either
// way; the vas::observe call after the match is
// skipped on the error path in both shapes. The falls
// flag crosses by value in and back out as the Ok
// payload, so the arm bodies keep their falls
// assignments verbatim and the caller reassigns falls
// from the result before the observe call, exactly as
// the inline arms left it. Ret with a value rejects
// return from TRY/FINALLY contexts, types the value
// (float, static-array, codeblock and empty-array
// routes), unifies the return type and clears falls.
// Ret without a value unifies NIL and clears falls.
// If types the condition, checks both branches on
// cloned envs, merges moved/tag/pin state (with the
// statically-date-guarded fold fallback) and sets
// falls to the branch join. While types the condition,
// checks the body under a loop context, rejects moved
// or re-tagged variables across the back edge and
// joins pre/body/exit state. For checks the step
// (dynamic-step profile gate), bounds (integer, with
// the Dyn TO route), counter reuse, checks the body
// under a loop context and joins state the same way.
// FREE NAMES: types ChkCtx, Expr, Local, Sig, Stmt, Ty;
// fns allow_mixed_iif, apply_moves, check_stmts,
// cond_mentions_date, date_static_cond,
// dyn_for_reads_only, expr_mentions,
// fd2b_has_float_lit, free_vars, mark_dynplus,
// type_expr, unify_ret; sibling modules dyn_expr_owned,
// method_arrays, method_results, module_static,
// shared_local; thread-locals CURDIR_LINUX_NATIVE,
// CUR_FN, DECIMAL_LOCAL_PROFILE, ESCAPE_BLOCKS,
// FOR_LOCAL_NAMES, LLVM_DYNAMIC_STEP_PROFILE,
// MACRO_CONTEXT, PERSISTENT_BLOCK_RETURNS,
// PERSISTENT_INTEGER_BLOCKS, RETYPED_VAL_FUNCTIONS,
// THREADS. All resolve via super::. Closures capture
// only arm parameters and locals (the If merge closure
// captures the branch results and envs by move, as
// inline). All nine dispatcher parameters are used, so
// no underscore prefixes.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    allow_mixed_iif, apply_moves, check_stmts, cond_mentions_date,
    date_static_cond, dyn_expr_owned, dyn_for_reads_only,
    expr_mentions, fd2b_has_float_lit, free_vars, mark_dynplus,
    method_arrays, method_results, module_static, shared_local,
    type_expr, unify_ret, ChkCtx, Expr, Local, Sig, Stmt, Ty,
    CURDIR_LINUX_NATIVE, CUR_FN, DECIMAL_LOCAL_PROFILE,
    ESCAPE_BLOCKS, FOR_LOCAL_NAMES, LLVM_DYNAMIC_STEP_PROFILE,
    MACRO_CONTEXT, PERSISTENT_BLOCK_RETURNS,
    PERSISTENT_INTEGER_BLOCKS, RETYPED_VAL_FUNCTIONS, THREADS,
};

pub(crate) fn check_stmt_ret_for(s: &Stmt, env: &mut Vec<Local>, sigs: &mut Vec<Sig>, ret: &mut Option<Ty>, ctxs: &mut Vec<ChkCtx>, dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>, mixed_finally_line: Option<usize>, falls_in: bool) -> Result<bool, String> {
    let mut falls = falls_in;
    match s {
        Stmt::Ret(n, Some(e)) => {
            if ctxs.iter().any(|c| c.is_try) {
                return Err(format!("line {}: `return` from within a TRY body is a Harbour compile error (E0025: invalid RETURN from within of SEQUENCE code)", n));
            }
            if ctxs.iter().any(|c| c.is_fin) {
                return Err(format!("line {}: `return` from within a FINALLY block is not in this increment (Harbour defers it through the unwind; CATCH bodies take a normal `return`)", n));
            }
            allow_mixed_iif(e);
            // FD2b: a `+ - *` RETURN takes the by-kind Dyn route (a float payload is combined by kind).
            // Return expressions in the opted-in functions must retain
            // runtime numeric kinds just as assignments and print do.
            if RETYPED_VAL_FUNCTIONS.with(|v|v.borrow().contains(&CUR_FN.with(|c|c.borrow().clone()))) || (matches!(e, Expr::Bin('+' | '-' | '*', ..)) && !fd2b_has_float_lit(e)) { mark_dynplus(e,env,sigs,*n);}
            let t = type_expr(e, env, sigs, *n)?;
            if t==Ty::NumLocal {return Err(format!("line {}: mixed numeric LOCAL return ABI is not in this increment",n));}
            if t == Ty::F64 {
                // Float return (63zd): the caller receives a COPY of
                // the {value, metadata} pair - scalars own nothing
                // (oracles hk302-hk306). A float return must agree
                // with every other return of the function: mixed
                // int/float returns stay a named rejection through
                // unify_ret - Harbour's item KIND varies per path
                // there and arithmetic on the result differs beyond
                // the measured dec-0 byte shape (oracle hk312).
                *ret = Some(unify_ret(*ret, Ty::F64, *n, mixed_finally_line)?);
                falls = false;
            } else if let Ty::Arr(_) = t {
                // Returning a static array materializes a dynamic
                // COPY the caller owns (33m). Oracle hk99: Harbour's
                // local array survives the return and the caller gets
                // a fully working array; a fresh owner matches that
                // observably for the measured non-aliasing shape.
                // Only a variable return this increment.
                if !matches!(e, Expr::Var(_)) {
                    return Err(format!("line {}: a static array return is a variable in this increment", n));
                }
                apply_moves(e, env, sigs, false);
                *ret = Some(unify_ret(*ret, Ty::DArr, *n, mixed_finally_line)?);
                falls = false;
            } else
            {
            if let Ty::Block(..) = t {
                // A direct integer-STATIC block is a process-lifetime
                // code pointer. Its prologue reconstructs canonical
                // storage addresses; no callee-frame environment escapes.
                let closed_block=matches!(e,Expr::BlockLit(_,ps,es) if es.iter().all(|x|{let mut ns=Vec::new();free_vars(x,&mut ns);ns.iter().all(|v|ps.contains(v))}));
                let persistent=closed_block||matches!(e,Expr::BlockLit(bid,_,_) if ESCAPE_BLOCKS.with(|set|set.borrow().contains(bid)))||matches!(e,Expr::BlockLit(id,_,_)if PERSISTENT_INTEGER_BLOCKS.with(|v|v.borrow().contains(id)))
                    || matches!(e,Expr::Call(id,_)if CUR_FN.with(|v|*v.borrow()==*id) && PERSISTENT_BLOCK_RETURNS.with(|v|v.borrow().contains(id)));
                if !persistent {return Err(format!("line {}: codeblocks cannot be returned in this increment (only direct canonical integer STATIC blocks have a frame-independent return)",n));}
            }

            if t == Ty::DArrU && (!CURDIR_LINUX_NATIVE.with(|v|v.get()) || THREADS.with(|v|v.get())) {
                return Err(format!("line {}: cannot return an empty array whose element type was never pinned by `AAdd`", n));
            }
            // Preserve the unpinned empty-array kind across the return.
            // The caller may choose its element kind with the first AAdd;
            // defaulting it to integers here would lose that contract.
            // Returning a borrowed parameter is a value COPY (hk237):
            // Harbour hands the caller the string value while the
            // owner's variable keeps it; codegen copies through the
            // pointer. Scalars copy by the same rule (hk236).
            apply_moves(e, env, sigs, true);
            *ret = Some(unify_ret(*ret, t, *n, mixed_finally_line)?);
            falls = false;
            }
        }
        Stmt::Ret(n, None) => {
            if ctxs.iter().any(|c| c.is_try) {
                return Err(format!("line {}: `return` from within a TRY body is a Harbour compile error (E0025: invalid RETURN from within of SEQUENCE code)", n));
            }
            if ctxs.iter().any(|c| c.is_fin) {
                return Err(format!("line {}: `return` from within a FINALLY block is not in this increment (Harbour defers it through the unwind; CATCH bodies take a normal `return`)", n));
            }
            // `return` / `return nil` return NIL (probe n1c): the Dyn
            // value {tag=1}. Mixed `return 5` / `return nil` unifies to
            // a Dyn return (probe n2) - Harbour behaviour, not a
            // registered difference.
            *ret = Some(unify_ret(*ret, Ty::Dyn, *n, mixed_finally_line)?);
            falls = false;
        }
        Stmt::If(n, cond, then_s, else_s) => {
            mark_dynplus(cond, env, sigs, *n);
            let ct = type_expr(cond, env, sigs, *n)?;
            if method_results::active() && ct==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(cond){return Err(format!("line {}: B1 Dyn conditions are outside scope",n));}
            apply_moves(cond, env, sigs, false);
            if !matches!(ct, Ty::Bool | Ty::Dyn) {
                return Err(format!("line {}: `if` needs a comparison (e.g. `if x >= 1`); a bare value is not a condition in this PoC", n));
            }
            let outer = env.len();
            let mut env_then = env.clone();
            let ft_r = check_stmts(then_s, &mut env_then, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line);
            let mut env_else = env.clone();
            let fe_r = check_stmts(else_s, &mut env_else, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line);
            let mut folded = false;
            if let (Err(_), _) | (_, Err(_)) = (&ft_r, &fe_r) {
                // A branch guarded by a condition that is constant for a
                // statically date-typed variable is Harbour's dynamic
                // fallback for other types: when the two-branch check
                // fails, only the live branch is checked. Units whose
                // two-branch check passes take the original merge below,
                // so previously compiling programs keep their exact env
                // effects and codegen byte stream.
                if cond_mentions_date(cond, env) {
                    if let Some(k) = date_static_cond(cond, env) {
                        falls = check_stmts(if k { then_s } else { else_s }, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
                        folded = true;
                    }
                }
            }
            if !folded {
            // Merge on a scratch env: a merge failure (a divergent
            // date/integer re-tag) still falls back to the static-guard
            // fold below, with env untouched.
            let merged: Result<(bool, Vec<Local>, bool), String> = (|| {
                let ft = ft_r?;
                let fe = fe_r?;
                let mut poisoned = false;
                let mut env_m = env.clone();
                for k in 0..outer {
                    env_m[k].moved = env_then[k].moved || env_else[k].moved;
                    // A date/integer re-tag must agree on every branch
                    // that falls through (one tag per slot); a branch
                    // that returns does not reach the join. Agreement
                    // adopts the new tag.
                    let retag = |a: Ty, b: Ty| matches!((a, b), (Ty::Date, Ty::I64) | (Ty::I64, Ty::Date));
                    let cand_t = if ft { Some(env_then[k].ty) } else { None };
                    let cand_e = if fe { Some(env_else[k].ty) } else { None };
                    if cand_t.map_or(false, |t2| retag(env[k].ty, t2)) || cand_e.map_or(false, |t2| retag(env[k].ty, t2)) {
                        let agree = cand_t.map_or(true, |t2| cand_e.map_or(true, |t3| t2 == t3));
                        if agree {
                            env_m[k].ty = cand_t.or(cand_e).unwrap();
                        } else {
                            // Live paths disagree on the tag: the 8
                            // bytes are valid either way, so the slot
                            // becomes store-only (a use would need one
                            // tag; a store re-tags it outright).
                            env_m[k].moved = true;
                            poisoned = true;
                        }
                    }
                    // STRARR-1: an unpinned empty array pinned in one branch
                    // as a string array (and unpinned or the same in the other) is pinned after
                    // the IF; a pin only narrows the unknown element type.
                    if env_m[k].ty == Ty::DArrU {
                        let pinned = |t: Ty| t == Ty::DArrS;
                        let (a, b) = (env_then[k].ty, env_else[k].ty);
                        if pinned(a) && (b == a || b == Ty::DArrU) { env_m[k].ty = a; }
                        else if pinned(b) && a == Ty::DArrU { env_m[k].ty = b; }
                    }
                }
                Ok((ft || fe, env_m, poisoned))
            })();
            match merged {
                Ok((f, env_m, poisoned)) => {
                    // A store-only join is a lossy fallback: when the
                    // guard is statically known, the live branch alone
                    // is the better truth.
                    if poisoned && cond_mentions_date(cond, env) {
                        if let Some(k) = date_static_cond(cond, env) {
                            falls = check_stmts(if k { then_s } else { else_s }, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
                            folded = true;
                        }
                    }
                    if !folded { env.clone_from(&env_m); falls = f; }
                }
                Err(e) => {
                    if cond_mentions_date(cond, env) {
                        if let Some(k) = date_static_cond(cond, env) {
                            falls = check_stmts(if k { then_s } else { else_s }, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
                            folded = true;
                        }
                    }
                    if !folded { return Err(e); }
                }
            }
            }
        }
        Stmt::While(n, cond, body) => {
            mark_dynplus(cond, env, sigs, *n);
            let ct = type_expr(cond, env, sigs, *n)?;
            if method_results::active() && ct==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(cond){return Err(format!("line {}: B1 Dyn conditions are outside scope",n));}
            apply_moves(cond, env, sigs, false);
            if !matches!(ct, Ty::Bool | Ty::Dyn) {
                return Err(format!("line {}: `while` needs a comparison (e.g. `while x >= 1`); a bare value is not a condition in this PoC", n));
            }
            let outer = env.len();
            let pre: Vec<bool> = env.iter().map(|v| v.moved).collect();
            let mut env_body = env.clone();
            ctxs.push(ChkCtx { is_loop: true, is_try: false, is_fin: false, pre, exits: Vec::new() });
            let fb = check_stmts(body, &mut env_body, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
            let wctx = ctxs.pop().expect("frame pushed above");
            let pre = wctx.pre;
            let wexits = wctx.exits;
            // A variable moved on a path that reaches the next
            // iteration must be live again there (Rust's loop rule).
            if fb {
                for k in 0..outer {
                    if !pre[k] && env_body[k].moved {
                        return Err(format!("line {}: `{}` is moved inside the `while` body and not reassigned before `enddo` (the next iteration would use a moved value)", n, env[k].name));
                    }
                }
            }
            // Post-loop state: the body may run zero times, may fall
            // through, and may leave via any `exit` - join them all.
            for k in 0..outer {
                if matches!((env[k].ty, env_body[k].ty), (Ty::Date, Ty::I64)) {
                    return Err(format!("line {}: `{}` is re-tagged between date and integer inside a `while` body; the next iteration would see the other tag", n, env[k].name));
                }
                env[k].moved = pre[k] || (fb && env_body[k].moved) || wexits.iter().any(|xs| xs[k]);
                // Element-type pinning is monotonic: an AAdd inside the
                // body pins the outer variable for every later use too
                // (the body ran at least... may run zero times - but a
                // pin only NARROWS the unknown element type, so joining
                // it forward is sound: unpinned loops still reject at
                // the use site if the body never pins).
                if env[k].ty == Ty::DArrU && matches!(env_body[k].ty, Ty::DArr | Ty::DArr2 | Ty::DArrDyn | Ty::DArrS) {
                    env[k].ty = env_body[k].ty;
                }
            }
        }
        Stmt::For(n, var, start, end, step, body) => {
            if !matches!(step,Expr::Int(_)) {
                if (!(CURDIR_LINUX_NATIVE.with(|v|v.get())&&DECIMAL_LOCAL_PROFILE.with(|v|v.get()))&&!LLVM_DYNAMIC_STEP_PROFILE.with(|v|v.get()))||MACRO_CONTEXT.with(|v|v.get())||shared_local::active() {
                    return Err(format!("line {}: dynamic FOR STEP requires ordinary Linux without threads/macros/shared captures",n));
                }
                let before=env.clone();
                if type_expr(step,env,sigs,*n)?!=Ty::I64 {return Err(format!("line {}: dynamic FOR STEP must be a typed integer",n));}
                apply_moves(step,env,sigs,false);
                if before.iter().zip(env.iter()).any(|(a,b)|!a.moved&&b.moved){return Err(format!("line {}: repeated FOR STEP cannot consume an owner",n));}
            }
            let ts = type_expr(start, env, sigs, *n)?;
            apply_moves(start, env, sigs, false);
            // type_expr itself can mark argument moves. Snapshot BEFORE
            // checking TO, then reject an owner consumed by any path.
            let before_end = env.clone();
            let te = type_expr(end, env, sigs, *n)?;
            apply_moves(end, env, sigs, false);
            if before_end.iter().zip(env.iter()).any(|(a,b)| !a.moved && b.moved) {
                return Err(format!("line {}: repeated `for` TO must not consume an owned local", n));
            }
            // Ordinary local Dyn TO is reloaded at every condition and
            // compared numerically without truncating decimal bounds.
            // START/STEP/counter remain integer, with no captured/byref
            // bound or dynamic STEP in this bounded increment.
            let dyn_to = te==Ty::Dyn && ts==Ty::I64 && matches!(step,Expr::Int(_))
                && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get())
                && !MACRO_CONTEXT.with(|v|v.get()) && !shared_local::active()
                && matches!(end,Expr::Var(id) if FOR_LOCAL_NAMES.with(|m|m.borrow().contains(id)) && !byref_names.contains(id));
            if (ts != Ty::I64 && !(method_arrays::active()&&ts==Ty::Dyn)) || (te != Ty::I64 && !dyn_to && !(method_arrays::active()&&te==Ty::Dyn)) {
                return Err(format!("line {}: `for` bounds must be integers", n));
            }
            // Harbour REUSES a visible integer variable as the loop
            // counter (oracle hk323 / exit.prg: `for x := 1 to 5`
            // over an outer `x` leaves x at 5, no shadowing). A
            // non-integer or read-only slot keeps a named rejection.
            let reuse = if let Some(pos) = env.iter().position(|v| v.name == *var) {
                let dyn_counter=env[pos].ty==Ty::Dyn && !env[pos].ro && !env[pos].byref
                    && FOR_LOCAL_NAMES.with(|m|m.borrow().contains(var))
                    && !byref_names.contains(var) && !module_static::is_module_binding(var)
                    && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get())
                    && !MACRO_CONTEXT.with(|v|v.get()) && !shared_local::active()
                    && ts==Ty::I64 && (te==Ty::I64 || dyn_to) && !expr_mentions(start,var) && dyn_for_reads_only(body,end,var);
                if (env[pos].ty != Ty::I64 && !dyn_counter) || env[pos].ro {
                    return Err(format!("line {}: `for` loop variable `{}` reuses a non-integer or read-only slot in this PoC", n, var));
                }
                true
            } else { false };
            if !reuse {
                env.push(Local { name: var.clone(), ty: Ty::I64, moved: false, ro: true, byref: false, kd: false });
            }
            let outer = env.len();
            let pre: Vec<bool> = env.iter().map(|v| v.moved).collect();
            let mut env_body = env.clone();
            ctxs.push(ChkCtx { is_loop: true, is_try: false, is_fin: false, pre, exits: Vec::new() });
            let fb = check_stmts(body, &mut env_body, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
            let fctx = ctxs.pop().expect("frame pushed above");
            let pre = fctx.pre;
            let fexits = fctx.exits;
            if fb {
                for k in 0..outer {
                    if !pre[k] && env_body[k].moved {
                        return Err(format!("line {}: `{}` is moved inside the `for` body and not reassigned before `next` (the next iteration would use a moved value)", n, env[k].name));
                    }
                }
            }
            for k in 0..outer {
                env[k].moved = pre[k] || (fb && env_body[k].moved) || fexits.iter().any(|xs| xs[k]);
                if env[k].ty == Ty::DArrU && matches!(env_body[k].ty, Ty::DArr | Ty::DArr2 | Ty::DArrDyn | Ty::DArrS) {
                    env[k].ty = env_body[k].ty;
                }
            }
            env.truncate(if reuse { outer } else { outer - 1 });
        }
        _ => unreachable!("check_stmt_ret_for: only Ret/If/While/For arms reach here"),
    }
    Ok(falls)
}
