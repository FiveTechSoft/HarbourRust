// type_expr_call_thread, extracted from hbc.rs in
// round 251 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-250: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces and no line carries an
// odd number of double quotes), so the dedent cannot
// touch string content. The inverse check in
// move251.py re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 250: type_expr is 2,402 lines
// and almost all of it is the single Expr::Call arm
// (2,366 lines). The threads/mutex/pvalue run (472) is
// split in two; this is the first half,
// hb_threadstart..hb_mutexeval (227 lines, between the
// pcount block and hb_mutexnotify), one theme (thread
// lifecycle and the basic mutex operations), 12
// is_builtin if-blocks, every block tail an
// unconditional return. The alternatives were the
// second half hb_mutexnotify..hb_pvalue (245) and the
// eval..val run (294, mixed conditions to audit).
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 12 verbatim
// is_builtin conditions in their original order, then
// `return
// type_expr_call_thread::type_expr_call_thread(id,
// args, env, sigs, n);`. No mixed conditions: every
// block condition is a pure is_builtin test (the
// args.len/shape checks live inside the blocks), so
// the guard disjunction is exact. args keeps the
// caller's &Vec<Expr> type. If no condition holds,
// control falls to hb_mutexnotify exactly as before;
// if one holds, this fn re-tests the same conditions
// in the same order and the matching block runs.
// is_builtin is pure for a fixed id (it only reads the
// USER_FUNC_NAMES thread-local and compares names;
// nothing between the guard and the re-test mutates
// it), so the duplicated tests cannot change the
// outcome or any state. The span carries 42 return
// statements; the returns are equivalent here because
// this fn returns the same Result<Ty, String> and the
// caller returns its value directly, so a return from
// either fn delivers the same value to the same
// caller. The `?` propagations likewise return the
// same Err. The single break and single continue sit
// inside the arg_ev for-loop in hb_threadstart and
// keep their loop. Every block tail is an
// unconditional block-level `return Ok(...)`, so
// whichever guard condition held, the matching block
// returns; the trailing unreachable! is therefore dead
// by construction, not a new failure mode.
// Match/arm order is untouched: the guard sits where
// hb_threadstart stood, after pcount and before
// hb_mutexnotify. The 4-line Threads F2 comment between
// hb_threadwaitforall and hb_mutexcreate moves with
// the span.
// The blocks type hb_threadStart (@f() and name-string
// forms, literal arg_ev trail), hb_threadJoin/Wait/
// Self/ID/IsMain/Detach/WaitForAll and hb_mutexCreate/
// Lock/Unlock/Eval.
// FREE NAMES: types Expr, Local, Sig, Ty and BRet; fns
// is_builtin, type_expr; thread-locals THREADS, MUTEX,
// THREAD_RUNTIME_NAMES. All resolve via super::.
// Closures capture only pattern bindings / locals by
// reference (thread-local `.with` setters, the sigs
// find/position predicates). NAME SHARING: module and
// fn share the name, so the caller qualifies to the
// module path (round-200 precedent).

use super::{
    is_builtin, type_expr, BRet, Expr, Local, Sig, Ty,
    MUTEX, THREADS, THREAD_RUNTIME_NAMES,
};

pub(crate) fn type_expr_call_thread(id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id, "hb_threadstart") {
        // hb_threadStart(@f(), a1..an) - own clone+futex runtime
        // (threads F1). The FIRST argument must be a `@f()`
        // reference to a compile-time-known user function (Harbour
        // also accepts codeblocks and name strings: named rejection
        // here). Arguments marshal BY VALUE: strings deep-copied,
        // objects retained (atomic refcount under the MT blob).
        // Extra arguments are dropped (the convention carries no
        // count, and PCount is already a named rejection, so the
        // drop is unobservable); missing ones pad NIL (Harbour's
        // lax arity, oracle p17). The handle is a Dyn PTR (tag 14,
        // Harbour ValType "P").
        THREADS.with(|c| c.set(true));
        if args.is_empty() {
            return Err(format!("line {}: `hb_threadStart` needs at least a `@f()` function reference", n));
        }
        let fname = match &args[0] {
            Expr::FuncRef(f) => f.clone(),
            e if matches!(type_expr(e,env,sigs,n)?,Ty::Str | Ty::StrOwn) => {
                for a in &args[1..] {
                    let ta=type_expr(a,env,sigs,n)?;
                    if !matches!(ta,Ty::I64 | Ty::Bool | Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::Obj(_)) {
                        return Err(format!("line {}: thread name arguments use the same scalar/string/object ABI as `@f()`",n));
                    }
                }
                THREAD_RUNTIME_NAMES.with(|v|v.set(true));
                return Ok(Ty::Dyn);
            }
            _ => return Err(format!("line {}: `hb_threadStart`'s first argument must be `@f()`, the name of a function of this program, or a codeblock that only uses its own parameters (a block that captures enclosing locals is not in this increment)", n)),
        };
        if fname.eq_ignore_ascii_case("main") {
            return Err(format!("line {}: `hb_threadStart` cannot start the program's Main on a thread", n));
        }
        let sig = match sigs.iter().find(|s| s.name == fname) {
            Some(s) => s.clone(),
            None => return Err(format!("line {}: `hb_threadStart` references unknown function `{}`", n, fname)),
        };
        for (pi, pt) in sig.params.iter().enumerate() {
            if !matches!(pt, Ty::I64 | Ty::Dyn | Ty::Obj(_)) {
                return Err(format!("line {}: `hb_threadStart` target parameters are integers, objects or dynamic values in this increment (parameter {} of `{}`)", n, pi + 1, fname));
            }
        }
        let ret_ok = sig.nil_ret_only || matches!(sig.ret, None | Some(Ty::I64) | Some(Ty::Bool) | Some(Ty::Dyn) | Some(Ty::Str) | Some(Ty::StrOwn) | Some(Ty::Obj(_)));
        if !ret_ok {
            return Err(format!("line {}: `hb_threadStart` target returns integer, logical, string, object or dynamic in this increment (`{}`)", n, fname));
        }
        for a in &args[1..] {
            let ta = type_expr(a, env, sigs, n)?;
            if !matches!(ta, Ty::I64 | Ty::Bool | Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::Obj(_)) {
                return Err(format!("line {}: `hb_threadStart` arguments are scalar, string or object values in this increment (no floats, dates, arrays, hashes or codeblocks)", n));
            }
        }
        // F3 (a): a literal argument pins the target's parameter
        // like a regular call site's literal evidence (the
        // multiarg trail). threadStart targets take I64/Dyn/Obj
        // parameters, so the trail is: Int -> I64, Str/Log ->
        // the tagged union (Harbour's parameter is a variant; a
        // scalar body pin absorbs into Dyn by the established
        // merge rules), an explicit NIL forces the tagged union.
        // Only PRESENT arguments register - omitted trailing
        // parameters keep the F1 padding behavior (no nil_ev
        // from here). Sticky across fixpoint rounds like every
        // other arg_ev writer.
        if let Some(ti) = sigs.iter().position(|s| s.name == fname) {
            for (i, a) in args[1..].iter().enumerate() {
                if i >= sigs[ti].arg_ev.len() { break; }
                if matches!(a, Expr::Nil) {
                    sigs[ti].nil_ev[i] = true;
                    continue;
                }
                let ev = match a {
                    Expr::Int(_) => Some(Ty::I64),
                    Expr::Str(_) | Expr::Log(_) => Some(Ty::Dyn),
                    _ => None,
                };
                if let Some(e) = ev {
                    sigs[ti].arg_ev[i] = match (sigs[ti].arg_ev[i], e) {
                        (None, x) => Some(x),
                        (Some(x), y) if x == y => Some(x),
                        (Some(Ty::I64), Ty::F64) | (Some(Ty::F64), Ty::I64) => Some(Ty::F64),
                        (Some(_), _) => Some(Ty::Dyn),
                    };
                }
            }
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_threadjoin") {
        // hb_threadJoin(th [, @r]) -> logical; a successful join
        // CONSUMES the handle (second join: .F. + NIL, th28).
        THREADS.with(|c| c.set(true));
        if args.is_empty() || args.len() > 2 {
            return Err(format!("line {}: `hb_threadJoin` takes a thread handle and an optional `@result`", n));
        }
        if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_threadJoin` expects a thread handle (a dynamic PTR value)", n));
        }
        if args.len() == 2 {
            match &args[1] {
                Expr::ByRef(vn) => {
                    let vt = type_expr(&Expr::Var(vn.clone()), env, sigs, n)?;
                    if vt != Ty::Dyn {
                        return Err(format!("line {}: `hb_threadJoin`'s `@result` variable must be dynamic in this increment", n));
                    }
                }
                _ => return Err(format!("line {}: `hb_threadJoin`'s second argument must be a `@variable`", n)),
            }
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_threadwait") {
        THREADS.with(|c| c.set(true));
        if args.is_empty() || args.len() > 2 {
            return Err(format!("line {}: `hb_threadWait` takes a thread handle and an optional timeout in seconds", n));
        }
        if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_threadWait` expects a thread handle (a dynamic PTR value)", n));
        }
        if args.len() == 2 && !matches!(type_expr(&args[1], env, sigs, n)?, Ty::I64 | Ty::F64) {
            return Err(format!("line {}: `hb_threadWait`'s timeout is a number of seconds", n));
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id, "hb_threadself") {
        THREADS.with(|c| c.set(true));
        if !args.is_empty() {
            return Err(format!("line {}: `hb_threadSelf` takes no arguments", n));
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_threadid") {
        // hb_threadID([th]) -> numeric (Harbour ValType "N",
        // oracle th30b): the kernel tid, unique per thread.
        // With a handle, the tid the worker stored at boot.
        // A join-CONSUMED handle still maps (F1 blocks live
        // until process exit), so it keeps returning the id -
        // named F3 convention, not a Harbour oracle.
        THREADS.with(|c| c.set(true));
        if args.len() > 1 {
            return Err(format!("line {}: `hb_threadID` takes an optional thread handle", n));
        }
        if args.len() == 1 && type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_threadID`'s optional argument is a thread handle (a dynamic PTR value)", n));
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id, "hb_threadismain") {
        // hb_threadIsMain() -> logical: .T. on the main thread,
        // .F. on a worker (oracle th30b).
        THREADS.with(|c| c.set(true));
        if !args.is_empty() {
            return Err(format!("line {}: `hb_threadIsMain` takes no arguments", n));
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_threaddetach") {
        THREADS.with(|c| c.set(true));
        if args.len() != 1 || type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_threadDetach` takes a thread handle (a dynamic PTR value)", n));
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_threadwaitforall") {
        THREADS.with(|c| c.set(true));
        if !args.is_empty() {
            return Err(format!("line {}: `hb_threadWaitForAll` takes no arguments", n));
        }
        return Ok(Ty::Dyn);
    }
    // Threads F2: mutexes (own futex runtime, MutexBlock). The
    // handle is a Dyn PTR (tag 14, Harbour ValType "P"), the same
    // representation as a thread handle. Semantics measured
    // against Harbour @694428e1 (probes mt01-mt14, tests/threads).
    if is_builtin(id, "hb_mutexcreate") {
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if !args.is_empty() {
            return Err(format!("line {}: `hb_mutexCreate` takes no arguments", n));
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_mutexlock") {
        // hb_mutexLock(m [, timeoutSecs]) -> logical (.T.
        // acquired / .F. timeout, mt09). Recursive per thread
        // (mt03). The timeout is a number of seconds.
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if args.is_empty() || args.len() > 2 {
            return Err(format!("line {}: `hb_mutexLock` takes a mutex and an optional timeout in seconds", n));
        }
        if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_mutexLock` expects a mutex (a dynamic PTR value)", n));
        }
        if args.len() == 2 && !matches!(type_expr(&args[1], env, sigs, n)?, Ty::I64 | Ty::F64) {
            return Err(format!("line {}: `hb_mutexLock`'s timeout is a number of seconds", n));
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_mutexunlock") {
        // -> logical .T. (mt02). Unlocking a mutex the calling
        // thread does not own is a runtime error (declared F2
        // divergence path: stderr + the thread dies, main
        // survives - the same route as an error in a thread).
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if args.len() != 1 || type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_mutexUnlock` takes a mutex (a dynamic PTR value)", n));
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_mutexeval") {
        // hb_mutexEval(m, {|| ...}): lock, evaluate, unlock; the
        // result is the codeblock's return (mt11). Only
        // ZERO-ARGUMENT codeblocks with an INTEGER return in F2
        // (the `eval` machinery covers exactly that shape).
        THREADS.with(|c| c.set(true));
        MUTEX.with(|c| c.set(true));
        if args.len() != 2 || type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
            return Err(format!("line {}: `hb_mutexEval` takes a mutex (a dynamic PTR value) and a codeblock", n));
        }
        match type_expr(&args[1], env, sigs, n)? {
            Ty::Block(0, BRet::Int) => {}
            Ty::Block(_, _) => return Err(format!("line {}: `hb_mutexEval`'s codeblock takes no arguments and returns an integer in this increment", n)),
            _ => return Err(format!("line {}: `hb_mutexEval`'s second argument must be a codeblock", n)),
        }
        return Ok(Ty::I64);
    }
    unreachable!("thread/mutex builtin dispatcher guard")
}
