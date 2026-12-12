// type_expr_call_mutex2, extracted from hbc.rs in
// round 252 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-251: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces and no line carries an
// odd number of double quotes), so the dedent cannot
// touch string content. The inverse check in
// move252.py re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 251: type_expr is 2,181 lines
// and almost all of it is the single Expr::Call arm
// (2,145 lines). This is the second half of the
// threads/mutex/pvalue run split in round 251:
// hb_mutexnotify..hb_pvalue (187 lines, between the
// round-251 dispatcher guard and the user-call setup
// `let si = match sigs.iter().position(...)`), 6
// is_builtin if-blocks covering 7 names
// (hb_mutexnotify and hb_mutexnotifyall share one
// two-name block), every block tail an unconditional
// return. The alternative was the eval..val run (294
// lines) whose conditions are mixed (args.len/shape
// guards and repeated names), so this clean tramo goes
// first.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 6 verbatim block
// conditions in their original order (the first
// condition is itself the notify/notifyall two-name
// disjunction, kept verbatim), then `return
// type_expr_call_mutex2::type_expr_call_mutex2(id,
// args, env, sigs, n);`. No mixed conditions: every
// block condition is a pure is_builtin test (the
// args.len/shape checks live inside the blocks), so
// the guard disjunction is exact. args keeps the
// caller's &Vec<Expr> type. If no condition holds,
// control falls to the user-call setup exactly as
// before; if one holds, this fn re-tests the same
// conditions in the same order and the matching block
// runs. is_builtin is pure for a fixed id (it only
// reads the USER_FUNC_NAMES thread-local and compares
// names; nothing between the guard and the re-test
// mutates it), so the duplicated tests cannot change
// the outcome or any state. The span carries 33 return
// statements and no break/continue; the returns are
// equivalent here because this fn returns the same
// Result<Ty, String> and the caller returns its value
// directly, so a return from either fn delivers the
// same value to the same caller. The `?` propagations
// likewise return the same Err. Every block tail is an
// unconditional block-level `return Ok(...)`, so
// whichever guard condition held, the matching block
// returns; the trailing unreachable! is therefore dead
// by construction, not a new failure mode.
// Match/arm order is untouched: the guard sits where
// hb_mutexnotify stood, after the round-251 guard and
// before the user-call setup.
// The blocks type hb_mutexNotify/NotifyAll,
// hb_mutexSubscribe, hb_mutexSubscribeNow,
// hb_threadOnce, hb_mutexQueueInfo and hb_PValue.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// is_builtin, type_expr, fd2c_ix, ty_name;
// thread-locals THREADS, MUTEX, CUR_FN, ROOT_PARAMS,
// IN_BLOCK. All resolve via super::.
// Closures capture only pattern bindings / locals by
// reference (thread-local `.with` setters/getters, the
// sigs find predicate, the ROOT_PARAMS map_or closure).
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    fd2c_ix, is_builtin, ty_name, type_expr, Expr, Local, Sig, Ty,
    CUR_FN, IN_BLOCK, MUTEX, ROOT_PARAMS, THREADS,
};

pub(crate) fn type_expr_call_mutex2(id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id, "hb_mutexnotify") || is_builtin(id, "hb_mutexnotifyall") {
        // hb_mutexNotify(m [, v]): v is ENQUEUED even with zero
        // subscribers; a later subscribe consumes it FIFO
        // (mt06/mt12/mt14). hb_mutexNotifyAll(m [, v]): the
        // value goes ONLY to the subscribers waiting right now
        // (broadcast; a later subscribe does not see it, mt13).
        // The value marshals like a hb_threadStart argument
        // (strings deep-copied, objects retained).
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if args.is_empty() || args.len() > 2 {
            return Err(format!("line {}: `{}` takes a mutex and an optional value", n, id));
        }
        if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `{}` expects a mutex (a dynamic PTR value)", n, id));
        }
        if args.len() == 2 {
            let tv = type_expr(&args[1], env, sigs, n)?;
            if !matches!(tv, Ty::I64 | Ty::Bool | Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::Obj(_)) {
                return Err(format!("line {}: `{}`'s value is a scalar, string or object in this increment (no floats, dates, arrays, hashes or codeblocks)", n, id));
            }
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_mutexsubscribe") {
        // hb_mutexSubscribe(m, timeoutSecs, @val) -> logical.
        // On success @val receives the delivered value; on
        // timeout @val is UNTOUCHED (mt13/mt14). F2 requires an
        // explicit numeric timeout (Harbour's omitted-argument
        // form `hb_mutexSubscribe(m, , @val)` does not parse
        // here) and a DYNAMIC `@val` (same rule as
        // hb_threadJoin's `@result`).
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if args.len() != 3 {
            return Err(format!("line {}: `hb_mutexSubscribe` takes a mutex, a timeout in seconds and a `@variable`", n));
        }
        if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_mutexSubscribe` expects a mutex (a dynamic PTR value)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::I64 | Ty::F64) {
            return Err(format!("line {}: `hb_mutexSubscribe`'s timeout is a number of seconds (explicit in this increment)", n));
        }
        match &args[2] {
            Expr::ByRef(vn) => {
                let vt = type_expr(&Expr::Var(vn.clone()), env, sigs, n)?;
                if vt != Ty::Dyn {
                    return Err(format!("line {}: `hb_mutexSubscribe`'s `@variable` must be dynamic in this increment", n));
                }
            }
            _ => return Err(format!("line {}: `hb_mutexSubscribe`'s third argument must be a `@variable`", n)),
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_mutexsubscribenow") {
        // hb_mutexSubscribeNow(m, timeoutSecs, @val) -> logical.
        // FLUSHES the pending queue, then waits for a FUTURE
        // notification only (F4: sn_a..sn_g). Same argument and
        // `@val` rules as hb_mutexSubscribe (timeout explicit,
        // @val untouched on timeout).
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if args.len() != 3 {
            return Err(format!("line {}: `hb_mutexSubscribeNow` takes a mutex, a timeout in seconds and a `@variable`", n));
        }
        if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_mutexSubscribeNow` expects a mutex (a dynamic PTR value)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::I64 | Ty::F64) {
            return Err(format!("line {}: `hb_mutexSubscribeNow`'s timeout is a number of seconds (explicit in this increment)", n));
        }
        match &args[2] {
            Expr::ByRef(vn) => {
                let vt = type_expr(&Expr::Var(vn.clone()), env, sigs, n)?;
                if vt != Ty::Dyn {
                    return Err(format!("line {}: `hb_mutexSubscribeNow`'s `@variable` must be dynamic in this increment", n));
                }
            }
            _ => return Err(format!("line {}: `hb_mutexSubscribeNow`'s third argument must be a `@variable`", n)),
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_threadonce") {
        // hb_threadOnce(@control [, bBlock]) -> logical (F4
        // oracles ton01/ton02/ton03): a NIL control is claimed
        // by the first caller, who runs the zero-argument block
        // IN ITS OWN THREAD and gets .T.; concurrent callers
        // BLOCK until the block finishes and get .F.; later
        // callers get .F. The block's return is DISCARDED and
        // the control becomes logical .T.. The 1-arg form
        // CLAIMS the slot without running anything (winner gets
        // .T.). The control is shared between threads through a
        // function-local NIL STATIC (a persistent Dyn casilla;
        // file-scope STATICs stay a named rejection).
        // hb_threadOnceInit is a different function and stays a
        // named limit; a non-NIL non-logical initial control is
        // undefined in this increment (Harbour: BASE/3012).
        THREADS.with(|c| c.set(true));
        if args.len() != 1 && args.len() != 2 {
            return Err(format!("line {}: `hb_threadOnce` takes a `@control` variable and an optional codeblock", n));
        }
        match &args[0] {
            Expr::ByRef(vn) => {
                let vt = type_expr(&Expr::Var(vn.clone()), env, sigs, n)?;
                if vt != Ty::Dyn {
                    return Err(format!("line {}: `hb_threadOnce`'s `@control` must be dynamic (a LOCAL or NIL STATIC variable) in this increment", n));
                }
            }
            _ => return Err(format!("line {}: `hb_threadOnce`'s first argument must be a `@control` variable", n)),
        }
        if args.len() == 2 {
            match type_expr(&args[1], env, sigs, n)? {
                Ty::Block(0, _) => {}
                Ty::Block(_, _) => return Err(format!("line {}: `hb_threadOnce`'s codeblock takes no arguments in this increment", n)),
                _ => return Err(format!("line {}: `hb_threadOnce`'s second argument must be a codeblock", n)),
            }
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_mutexqueueinfo") {
        // hb_mutexQueueInfo(m [, @nSubscribers, @nQueueLength])
        // -> logical (oracle mt18: 3-arg returns .T. and fills
        // both counts; the 1-arg form returns a logical, f03).
        // Read under the queue spinlock; nSub>0 is a race
        // window and is not oracled (F3 design).
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if args.len() != 1 && args.len() != 3 {
            return Err(format!("line {}: `hb_mutexQueueInfo` takes a mutex and optionally two `@count` variables", n));
        }
        if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_mutexQueueInfo` expects a mutex (a dynamic PTR value)", n));
        }
        if args.len() == 3 {
            for a in &args[1..] {
                match a {
                    Expr::ByRef(vn) => {
                        let vt = type_expr(&Expr::Var(vn.clone()), env, sigs, n)?;
                        if vt != Ty::Dyn {
                            return Err(format!("line {}: `hb_mutexQueueInfo`'s `@count` variable must be dynamic in this increment", n));
                        }
                    }
                    _ => return Err(format!("line {}: `hb_mutexQueueInfo`'s count arguments must be `@variable`", n)),
                }
            }
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_pvalue") {
        let cur=CUR_FN.with(|c|c.borrow().clone());
        if ROOT_PARAMS.with(|m|m.borrow().get(&cur).map_or(false,|ps|!ps.is_empty())) {
            return Err(format!("line {}: hb_PValue cannot expose a persistent root-reference parameter in this increment",n));
        }
        // hb_PValue(n) (multiarg): the n-th DECLARED parameter of the
        // enclosing function as a Dyn casilla; an out-of-range index
        // is NIL. Extra call arguments beyond the declared list stay
        // rejected (registered limit), so declared parameters are the
        // whole observable range. Every declared parameter must be
        // Dyn-representable: integers, logicals, strings and Dyn
        // casillas tag in place; a FLOAT parameter would need a Dyn
        // float payload tag - the representation decision is pending
        // (63zc family), so it is a named rejection, as are arrays,
        // hashes and codeblocks.
        if args.len() != 1 {
            return Err(format!("line {}: `hb_PValue` takes one argument", n));
        }
        if IN_BLOCK.with(|c| c.get()) {
            return Err(format!("line {}: `hb_PValue` inside a codeblock is not in this increment (it would expose the codeblock's own parameters)", n));
        }
        let ti = type_expr(&args[0], env, sigs, n)?;
        if !matches!(fd2c_ix(ti, &args[0], n)?, Ty::I64 | Ty::Dyn) {
            return Err(format!("line {}: `hb_PValue` takes an integer index", n));
        }
        let cur = CUR_FN.with(|c| c.borrow().clone());
        if let Some(s) = sigs.iter().find(|v| v.name == cur) {
            for (pi, pt) in s.params.iter().enumerate() {
                match pt {
                    Ty::I64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::Dyn | Ty::F64 => {}
                    other => return Err(format!("line {}: `hb_PValue` in `{}` cannot expose parameter #{} ({}) as a Dyn casilla in this increment", n, cur, pi + 1, ty_name(*other))),
                }
            }
        }
        // `main` has no signature entry: command-line arguments are
        // not passed in this increment, so every index is NIL there
        // (registered absence of Harbour's CLI channel).
        return Ok(Ty::Dyn);
    }
    unreachable!("mutex2/pvalue builtin dispatcher guard")
}
