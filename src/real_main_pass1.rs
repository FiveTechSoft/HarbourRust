// real_main_pass1, extracted from hbc.rs in round 237
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-236: the code moved verbatim, modulo a
// four-space dedent (the block sits one level
// shallower here). The span has 0 blank lines and no
// multiline-string continuation lines (the only
// odd-quote lines are the L19673-L19674 comment), so
// every line dedents cleanly; the inverse check in
// move237.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Second extraction from real_main (1,185 lines
// before this round, after round 236 moved the
// Pass-2 tail; parse_stmts 2,494 and type_expr 3,302
// are larger, check_stmts 935 stays blocked by its
// post-match observe). Re-measured structure: CLI
// ~120, preprocessing/parsing ~100, FIELD/extern/
// class preparation and lowering ~385, the @x byref
// prescan ~75, Pass 1 inference 447, post-inference
// guards ~90. The Pass-1 block is the clean separable
// phase inside the 200-450 target: measured free
// locals are only funcs (mutated via pin_params),
// byref_params/byref_locals (read-only) and llvm
// (Copy); its only products are
// sigs and has_main, declared inside the span and
// returned explicitly as a tuple. The preparation/
// lowering block (~385) was the alternative but
// produces funcs/externs/field_decls while prog is
// still read afterwards, a wider splice.
// The moved span is the whole Pass 1: method_arrays/
// shared_local/optional_empty/cell_len/method_results/
// method_valtype pre-passes, the inline-IIf return
// seed and all-returns-nil helpers (nested fns, moved
// with the span), the seeded signature view, and the
// order-independent inference fixpoint loop with its
// convergence cap, override-compatibility checks and
// converged-round error emission.
// AUDIT: 0 return at real_main level (the code
// `return` hits are inside the nested all_returns_nil/
// inline_ret_seed fns, which move with the span; the
// rest are comments/strings), 3 break and 6 continue,
// all inside loops contained in the span (the
// fixpoint loop itself and inner searches), so they
// keep their targets; braces 171/171, 10
// process::exit calls and 27 thread-local .with
// accesses unchanged (thread-locals stay defined in
// hbc.rs, shared, not moved). Closures capture only
// parameters and locals of the span. The tuple return
// `(sigs, has_main)` after the span and the call-site
// destructuring are the only added code; no token of
// the span is rewritten. has_main is set inside the
// loop when f.name == "main" and sigs is assigned
// before the converged break, exactly as before.
// PARAMETERS (the span's free locals, measured):
// funcs is mutated by pin_params in the fixpoint
// loop (funcs.iter_mut()) and passed by &mut
// reference, so the caller's funcs sees the same
// mutations; byref_params and byref_locals are read
// only and passed by reference; llvm is Copy. No other
// real_main local is referenced (args, pos, target,
// macho, instrument, prog, field_decls,
// byref_variants, externs and the no_* flags have
// 0 hits in the span).
// FREE NAMES: types ChkCtx, Expr, Func, Local, Sig,
// Stmt, Ty; fns alias_prepare, aview_array_evidence,
// aview_candidates, catch_finally_return, check_stmts,
// class_is_a, eval_hints, has_value_return,
// is_builtin, method_lookup, pin_params, prescan_dyn,
// root_param, set_numeric, string_iterator_observer,
// ty_name, type_expr, visit_stmts_ref; sibling
// modules cell_len,
// method_arrays, method_results, method_valtype,
// optional_empty, shared_local; thread-locals
// CLASSES, CURDIR_LINUX_NATIVE, CUR_FN,
// CUR_METHOD_CLASS, CUR_PARAMS, DATA_OBJ,
// DEFAULT_ENABLED, ESCAPE_BLOCKS, ESC_ENV_USED,
// HASH_I64_LITERAL, MACRO_CONTEXT, METHOD_CLASS,
// OBJ_NARROW, PERSISTENT_BLOCK_RETURNS,
// PERSISTENT_INTEGER_BLOCKS, RETAGGED_DATE,
// SEND_SITES, SYNTH_NEW, USER_FUNC_NAMES; std import
// process. All resolve via super::.
// NAME SHARING: module and fn share the name, so the
// call site qualifies to the module path
// (round-200 precedent).

use super::{
    alias_prepare, aview_array_evidence,
    aview_candidates, catch_finally_return, cell_len,
    check_stmts, class_is_a, eval_hints,
    has_value_return, is_builtin, method_arrays,
    method_lookup, method_results, method_valtype,
    optional_empty, pin_params, prescan_dyn, process,
    root_param, set_numeric, shared_local,
    string_iterator_observer, ty_name, type_expr,
    visit_stmts_ref,
    ChkCtx, Expr, Func, Local, Sig, Stmt, Ty, CLASSES,
    CURDIR_LINUX_NATIVE, CUR_FN, CUR_METHOD_CLASS,
    CUR_PARAMS, DATA_OBJ, DEFAULT_ENABLED,
    ESCAPE_BLOCKS, ESC_ENV_USED, HASH_I64_LITERAL,
    MACRO_CONTEXT, METHOD_CLASS, OBJ_NARROW,
    PERSISTENT_BLOCK_RETURNS,
    PERSISTENT_INTEGER_BLOCKS, RETAGGED_DATE,
    SEND_SITES, SYNTH_NEW, USER_FUNC_NAMES,
};

pub(crate) fn real_main_pass1(funcs: &mut Vec<Func>, llvm: bool, byref_params: &std::collections::HashMap<String, Vec<usize>>, byref_locals: &std::collections::HashMap<String, std::collections::HashSet<String>>) -> (Vec<Sig>, bool) {
// Pass 1: semantic analysis - types, ownership/move, signatures.
// ORDER-INDEPENDENT inference (oracle hk253: Harbour resolves calls
// to functions defined later in the file, including mutual and self
// recursion): `view` always holds a COMPLETE signature table - every
// function in the file, seeded with placeholder types (i64 params,
// void return) before round 1. Each round re-infers every function
// from the AST against `view`; a function's freshly computed entry
// lands in `cur` and is only read by the NEXT round. Errors from a
// round that is not yet converged may depend on placeholder types,
// so they are collected and only emitted by the round that proves
// convergence (its checks ran against the stable table).
// Termination is justified by finite progress, not a guessed round
// count: an entry only moves placeholder -> concrete and then UP the
// finite pin-merge lattice (i64 < Dyn, DArr < DArr2 < DArr3 < DArr4,
// ...), and the per-call-site borrowed/arr_moved flags only flip
// false -> true, so every non-converged round strictly increases the
// summed lattice height and the round count is bounded by `cap`
// below. Reaching the cap means the monotonicity argument broke -
// an explicit diagnostic, never a silent assumption.
method_arrays::init(&funcs);
if let Err(e)=method_arrays::validate(&funcs){eprintln!("error: {}",e);process::exit(1);}
ESCAPE_BLOCKS.with(|set|{let mut set=set.borrow_mut();set.clear();if !llvm{for f in funcs.iter(){if let Some((Stmt::Ret(_,Some(Expr::BlockLit(bid,_,_))),pre))=f.stmts.split_last(){if pre.iter().all(|x|matches!(x,Stmt::Static(..))){set.insert(*bid);}}}}});
ESC_ENV_USED.with(|v| v.set(false));
super::eval_call_scope::split_two_widths(funcs);
eval_hints(&funcs);
super::local_eval_string::analyze(funcs);
super::LLVM_NIL_STRING_LOCALS.with(|m| {
    let mut m=m.borrow_mut();
    m.clear();
    if super::LLVM_STRING_COPY.with(|v|v.get()) {
        for f in funcs.iter() {
            let names=super::llvm_scalar::dominated_nil_strings(f);
            if !names.is_empty() {m.insert(f.name.clone(),names);}
        }
    }
});
shared_local::init(&funcs);
if shared_local::active() && llvm {eprintln!("error: local shared arrays require the native Linux backend in A2");process::exit(1);}
if let Err(e)=shared_local::validate(&funcs){eprintln!("error: {}",e);process::exit(1);}
if !shared_local::active() {optional_empty::analyze(&funcs);cell_len::analyze(&funcs);}
method_results::init(&funcs);
if method_results::active() && llvm {eprintln!("error: B1 method results require the native Linux backend");process::exit(1);}
if let Err(e)=method_results::validate(&funcs){eprintln!("error: {}",e);process::exit(1);}
method_valtype::analyze(&funcs);
// Native GUI object evidence can now climb the class hierarchy rather
// than going directly to Dyn. Allow for that finite chain in both arg_ev
// and the inferred parameter pin; leave other profiles' bound unchanged.
let gui_parent_depth = if super::gui_native::active() {
    CLASSES.with(|classes| {
        let table = classes.borrow();
        table.iter().map(|class| {
            let mut depth = 0usize;
            let mut parent = class.parent;
            while let Some(ci) = parent {
                depth += 1;
                parent = table[ci as usize].parent;
            }
            depth
        }).max().unwrap_or(0)
    })
} else { 0 };
let cap = 2 + (4 + 2 * gui_parent_depth) * funcs.iter().map(|f| f.params.len() + 1).sum::<usize>();
// A single inline-IF return can carry its own concrete base-case
// anchor before recursive signatures exist (stock recursiv.prg).
// This is ONLY a provisional scalar seed: every arm and every call
// must pass ordinary type checking against the converged table before
// codegen. Do not seed unknown calls/owned values or mixed return sites.
// Every return of the function is bare `return` / `return nil`
// (AST-stable fact, safe to compute once before the fixpoint).
fn all_returns_nil(f: &Func) -> bool {
    fn rs<'a>(ss: &'a [Stmt], out: &mut Vec<&'a Stmt>) {
        for s in ss {
            match s {
                Stmt::Ret(..) => out.push(s),
                Stmt::If(_, _, a, b) => { rs(a, out); rs(b, out); }
                Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => rs(b, out),
                Stmt::Switch(_, _, arms, otherwise) => { for (_, _, b) in arms { rs(b, out); } if let Some((_, ob)) = otherwise { rs(ob, out); } }
                _ => {}
            }
        }
    }
    let mut out = Vec::new();
    rs(&f.stmts, &mut out);
    !out.is_empty() && out.iter().all(|s| matches!(*s, Stmt::Ret(_, None)))
}
fn inline_ret_seed(f: &Func) -> Option<Ty> {
    fn literal(e: &Expr) -> Option<Ty> {
        match e {
            Expr::Int(_) => Some(Ty::I64),
            Expr::Float(..) | Expr::FloatV(..) => Some(Ty::F64),
            Expr::Log(_) => Some(Ty::Bool),
            Expr::Str(_) => Some(Ty::Str),
            _ => None,
        }
    }
    let mut returns = Vec::new();
    fn collect<'a>(ss: &'a [Stmt], out: &mut Vec<Option<&'a Expr>>) {
        for s in ss {
            match s {
                Stmt::Ret(_, e) => out.push(e.as_ref()),
                Stmt::If(_, _, a, b) => { collect(a, out); collect(b, out); }
                Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => collect(b, out),
                _ => {}
            }
        }
    }
    collect(&f.stmts, &mut returns);
    let persistent:std::collections::HashSet<&String>=f.stmts.iter().filter_map(|s|if let Stmt::Static(_,id,Expr::Nil)=s {Some(id)}else{None}).collect();
    if !returns.is_empty() && returns.iter().all(|r|matches!(r,Some(Expr::Index(id,_)) if persistent.contains(id))) {return Some(Ty::Dyn);}
    if returns.len() != 1 { return None; }
    if let Some(Expr::Call(id, args)) = returns[0] {
        if is_builtin(id, "iif") && args.len() == 3 {
            return match (literal(&args[1]), literal(&args[2])) {
                (Some(a), Some(b)) if a == b => Some(a),
                (Some(a), None) | (None, Some(a)) => Some(a),
                _ => None,
            };
        }
    }
    None
}
USER_FUNC_NAMES.with(|u| *u.borrow_mut() = funcs.iter().map(|f| f.name.to_ascii_lowercase()).collect());
let mut view: Vec<Sig> = funcs.iter().map(|f| Sig {
    nil_ret_only: all_returns_nil(f),
    name: f.name.clone(),
    borrowed: vec![false; f.params.len()],
    arr_moved: vec![false; f.params.len()],
    aview: vec![false; f.params.len()],
    params: vec![Ty::I64; f.params.len()],
    ret: if f.name == "main" { None } else { inline_ret_seed(f) },
    inferred: vec![false; f.params.len()],
    string_iter_copy: f.params.iter().map(|p| string_iterator_observer(f, p)).collect(),
    arg_ev: vec![None; f.params.len()],
    nil_ev: vec![false; f.params.len()],
}).collect();
let sigs: Vec<Sig>;
let mut has_main = false;
let mut round = 0usize;
loop {
    round += 1;
    if round > cap {
        eprintln!("error: internal: type inference did not converge after {} rounds (monotone-refinement bound exceeded; please report this input)", cap);
        process::exit(1);
    }
    SEND_SITES.with(|ss| ss.borrow_mut().clear());
    let mut cur: Vec<Sig> = Vec::with_capacity(funcs.len());
    let before = view.clone();
    let dobj_before = DATA_OBJ.with(|m| m.borrow().clone());
    let i64key_before = HASH_I64_LITERAL.with(|v| v.get());
    let aview_safe = aview_candidates(&funcs, &view, true);
    let aview_intent = aview_candidates(&funcs, &view, false);
    // Argument evidence (arg_ev) is NOT reset between rounds: the
    // only recorded fact is "some call site passed a float", and
    // float-typedness is monotone across the fixpoint (literals and
    // float locals are stable; a callee's float return only flips
    // I64 -> F64 as its own parameter merges upward), so a sticky
    // recording cannot rest on a stale mid-convergence reading.
    let mut first_err: Option<String> = None;
    let mut fn_errs: Vec<(String, String)> = Vec::new();
    let mut first_pin_err: Option<String> = None;
    let mut uninferred_parameter = false;
    for (fi, f) in funcs.iter_mut().enumerate() {
        if f.name == "main" { has_main = true; }
        // Pin parameter types. On failure, keep the PREVIOUS view entry
        // (ains.prg diagnosis): resetting to i64 placeholders made the
        // table RETREAT down the lattice, so a stable pin conflict
        // (recursive array-parameter call, line-77 "array parameters
        // are not in this increment") oscillated I64 <-> DArr until the
        // round cap fired as an internal error. Carrying the view entry
        // forward keeps the table monotone: the conflict recurs every
        // round, the round converges, and the converged round reports
        // the pin error by name. (The body-first contract still holds:
        // the pin error is reported only when the body checks clean.)
        let (mut ptys, mut inferred, pin_err) = match pin_params(f, &view) {
            Ok((pin, e)) => {
                let inf: Vec<bool> = pin.iter().map(|x| x.is_some()).collect();
                (pin.into_iter().map(|x| x.unwrap_or(Ty::I64)).collect(), inf, e)
            }
            Err(m) => (view[fi].params.clone(), view[fi].inferred.clone(), Some(m)),
        };
        // Method functions: the implicit leading `Self` parameter is
        // pinned to the defining class and always final.
        let mci = METHOD_CLASS.with(|m| m.borrow().get(&f.name).copied());
        if let Some(ci) = mci {
            ptys[0] = Ty::Obj(ci);
            inferred[0] = true;
        }
        for i in 0..ptys.len() {
            if method_results::parameter(&f.name,&f.params[i]) {ptys[i]=Ty::Dyn;view[fi].aview[i]=false;continue;}
            if root_param(&f.name,&f.params[i]) {ptys[i]=Ty::Dyn;view[fi].aview[i]=false;continue;}
            let evidence = aview_array_evidence(&f.stmts,&f.params[i]);
            // Cell-classification evidence pins a view only when the
            // body is strictly view-implementable. Evidence plus an
            // escape/mutation intent keeps the pin so the named
            // rejection fires - never a silent fallback to the owned
            // contract. Evidence with only whole reads (t412) stays
            // on its old measured contract.
            if shared_local::parameter(&f.name,i) {ptys[i]=Ty::Dyn;view[fi].aview[i]=false;continue;}
            if optional_empty::parameter(&f.name,i) || view[fi].aview[i] || ptys[i]==Ty::AView || (evidence && aview_safe[fi][i]) || (evidence && !aview_intent[fi][i]) {
                view[fi].aview[i] = true;
                ptys[i] = Ty::AView;
            }
        }
        if f.params.iter().enumerate().any(|(i,_)| view[fi].aview[i] && !aview_intent[fi][i] && !optional_empty::parameter(&f.name,i) && !cell_len::parameter(&f.name,i)) {
            if first_err.is_none() { first_err = Some(format!("array-view parameter of `{}` cannot escape, mutate, be captured, or pass to an unknown/owned route (ains piece 1b)", f.name)); }
        }
        // Parameters enter the frame as owned locals: integer arguments copy,
        // string arguments own their payload (native GUI ordinary methods
        // copy named strings; other routes may transfer). A parameter
        // some caller passes as `@p` is BORROWED from that caller instead
        // (hk216): the flag rejects moving it out (the caller keeps it).
        let brp: std::collections::HashSet<usize> = byref_params.get(&f.name).cloned().unwrap_or_default().into_iter().collect();
        let byref_names: std::collections::HashSet<String> = byref_locals.get(&f.name).cloned().unwrap_or_default();
        let dyn_names = prescan_dyn(f, &view, &ptys);
        set_numeric(f);
        // Direct self-recursion retry (fib piece). A recursive call
        // that precedes every RETURN of its own function deadlocks
        // the fixpoint on "`f` never returns a value" (fib.prg):
        // the body check aborts at the call, no return is reached,
        // the table converges with the error still pending. When the
        // unaided check fails with EXACTLY that error naming THIS
        // function, retry the body once with the function's own
        // table entry seeded by the return its checked prefix
        // already accumulated (early-return shapes keep their
        // precise inference) or Dyn when no return was reached (a
        // tagged return; the exact type is not provable without
        // running). A failed retry restores the entry and reports
        // the ORIGINAL error, so pinned rejections keep their
        // diagnostic (t1004/t1005); mutual recursion never names
        // itself here and keeps the limit (t1360). The fixpoint
        // re-verifies the seeded entry against the body's recomputed
        // return on the next round, so a wrong seed cannot
        // stabilize. Call-site flags accumulated in `view` by the
        // aborted pass are monotone and stay (same discipline as
        // mid-round errors elsewhere).
        let mut env: Vec<Local> = Vec::new();
        for (i, p) in f.params.iter().enumerate() {
            env.push(Local { name: p.clone(), ty: ptys[i], moved: false, ro: false, byref: brp.contains(&i), kd: false });
        }
        let mut ret = None;
        let mut top_ctxs: Vec<ChkCtx> = Vec::new();
        CUR_FN.with(|c| *c.borrow_mut() = f.name.clone());
        CUR_PARAMS.with(|c| *c.borrow_mut() = f.params.clone());
        RETAGGED_DATE.with(|c| c.borrow_mut().retain(|(g, _)| *g != f.name));
        CUR_METHOD_CLASS.with(|c| c.set(match mci { Some(ci) => ci as i64, None => -1 }));
        alias_prepare(&f.stmts);
        let mut res = check_stmts(&f.stmts, &mut env, &mut view, &mut ret, &mut top_ctxs, &dyn_names, &byref_names, catch_finally_return(&f.stmts));
        if let Err(m) = &res {
            let self_deadlock = m.contains("never returns a value")
                && m.contains(&format!("`{}`", f.name));
            if self_deadlock {
                let first = (m.clone(), ret);
                let saved = view[fi].ret;
                // A validated final direct STATIC block can seed its
                // recursive factory without pretending its ABI is Dyn.
                // Check it in the already checked prefix environment;
                // no tail free name may refer to a detached local.
                let mut block_seed_error=None;
                let block_tail=matches!(f.stmts.last(),Some(Stmt::Ret(_,Some(Expr::BlockLit(..)))));
                let block_seed=if CURDIR_LINUX_NATIVE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) {
                    if let Some(Stmt::Ret(line,Some(e @ Expr::BlockLit(id,_,_))))=f.stmts.last() {
                        let mut probe_env=env.clone();
                        match type_expr(e,&mut probe_env,&mut view,*line) {
                            Ok(t @ Ty::Block(..)) if PERSISTENT_INTEGER_BLOCKS.with(|v|v.borrow().contains(id))=>Some(t),
                            Err(e)=>{block_seed_error=Some(format!("recursive STATIC block factory tail validation: {}",e));None},
                            _=>{block_seed_error=Some("recursive STATIC block factory tail has no canonical integer STATIC capture".to_owned());None},
                        }
                    }else{None}
                }else{
                    if block_tail {block_seed_error=Some("recursive STATIC block factory requires ordinary Linux without threads or macros".to_owned());}
                    None
                };
                if block_seed.is_some(){PERSISTENT_BLOCK_RETURNS.with(|v|{v.borrow_mut().insert(f.name.clone());});}
                view[fi].ret = ret.or(block_seed).or(Some(Ty::Dyn));
                let mut env2: Vec<Local> = Vec::new();
                for (i, p) in f.params.iter().enumerate() {
                    env2.push(Local { name: p.clone(), ty: ptys[i], moved: false, ro: false, byref: brp.contains(&i), kd: false });
                }
                let mut ret2 = None;
                let mut top_ctxs2: Vec<ChkCtx> = Vec::new();
                alias_prepare(&f.stmts);
                let res2 = check_stmts(&f.stmts, &mut env2, &mut view, &mut ret2, &mut top_ctxs2, &dyn_names, &byref_names, catch_finally_return(&f.stmts));
                if res2.is_ok() {
                    res = res2;
                    ret = ret2;
                    top_ctxs = top_ctxs2;
                    env = env2;
                } else {
                    view[fi].ret = saved;
                    res = Err(if let Some(reason)=block_seed_error {reason}
                        else if block_seed.is_some() {format!("recursive STATIC block factory body is incompatible with its validated tail: {}",res2.unwrap_err())}
                        else {first.0});
                    ret = first.1;
                }
            }
        }
        f.dyn_names = dyn_names;
        if res.is_ok() {
            OBJ_NARROW.with(|m| {
                let mut m = m.borrow_mut();
                for v in &env {
                    if let Ty::Obj(ci) = v.ty { m.insert((f.name.clone(), v.name.clone()), ci); }
                }
            });
        }
        if let Err(m) = res {
            fn_errs.push((f.name.clone(), m.clone()));
            if first_err.is_none() { first_err = Some(m); }
        }
        if f.name == "main" {
            if has_value_return(&f.stmts) && first_err.is_none() {
                first_err = Some("main must end with `return` or `return nil` in this PoC".to_string());
            }
            ret = None; // main's own `return nil` is NIL, never a usable value
        }
        if let Some(m) = pin_err {
            if std::env::var("HBC_INFER_TRACE").is_ok() {
                eprintln!("infer round {}: {} pin_err: {}", round, f.name, m);
            }
            if m.starts_with("cannot infer the type of parameter") { uninferred_parameter = true; }
            if first_pin_err.is_none() { first_pin_err = Some(m); }
        }
        cur.push(Sig { name: f.name.clone(), string_iter_copy: view[fi].string_iter_copy.clone(), nil_ret_only: view[fi].nil_ret_only, borrowed: vec![false; ptys.len()], arr_moved: vec![false; ptys.len()], aview: vec![false; ptys.len()], params: ptys.clone(), ret, inferred, arg_ev: view[fi].arg_ev.clone(), nil_ev: view[fi].nil_ev.clone() });
        f.ret = ret;
    }
    // Types/returns converge by fresh re-inference (cur) against the
    // pre-round table (before); the call-site flags live ONLY in
    // `view`, where they accumulate across the whole round
    // (monotone false -> true), so a late caller in this round is
    // not lost by an early copy.
    let converged = cur.len() == before.len()
        && HASH_I64_LITERAL.with(|v| v.get()) == i64key_before
        && DATA_OBJ.with(|m| *m.borrow() == dobj_before)
        && cur.iter().zip(before.iter()).all(|(c, b)| c.name == b.name && c.params == b.params && c.ret == b.ret && c.inferred == b.inferred)
        && view.iter().zip(before.iter()).all(|(v, b)| v.name == b.name && v.borrowed == b.borrowed && v.arr_moved == b.arr_moved && v.aview == b.aview
            // New float-argument evidence recorded THIS round feeds
            // only the NEXT round's pins: convergence must wait for
            // it (63zd; monotone None -> Some, so it stabilizes).
            && v.arg_ev == b.arg_ev && v.nil_ev == b.nil_ev);
    if std::env::var("HBC_INFER_TRACE").is_ok() {
        for (c, b) in cur.iter().zip(before.iter()) {
            if c.params != b.params || c.ret != b.ret || c.inferred != b.inferred {
                eprintln!("infer round {}: {} params {:?} -> {:?} ret {:?} -> {:?} inferred {:?} -> {:?}", round, c.name, b.params, c.params, b.ret, c.ret, b.inferred, c.inferred);
            }
        }
        for (v, b) in view.iter().zip(before.iter()) {
            if v.borrowed != b.borrowed || v.arr_moved != b.arr_moved || v.aview != b.aview {
                eprintln!("infer round {}: {} flags borrowed {:?} -> {:?} arr_moved {:?} -> {:?} aview {:?} -> {:?}", round, v.name, b.borrowed, v.borrowed, b.arr_moved, v.arr_moved, b.aview, v.aview);
            }
        }
    }
    if converged && DATA_OBJ.with(|m| !m.borrow().is_empty()) {
        // Object-valued DATA uses a non-atomic reference count: sharing such a
        // slot across threads would be a silent miscompile. Any thread or
        // mutex call in the program is a named rejection (declared limit).
        let mut thr = false;
        for f in funcs.iter() {
            visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e: &Expr| {
                if let Expr::Call(id, _) = e {
                    let l = id.to_ascii_lowercase();
                    if l.starts_with("hb_thread") || l.starts_with("hb_mutex") { thr = true; }
                }
            });
        }
        if thr {
            eprintln!("error: object-valued DATA together with threads (hb_threadStart / hb_mutex*) is not in this increment: the object reference count is not atomic, so the program is rejected instead of compiled with a possible data race");
            process::exit(1);
        }
    }
    if converged {
        // This round's checks already ran against the stable table:
        // its errors are final, not placeholder artifacts.
        // Body-first, the established contract (t66, t323): a body
        // error names the misuse more specifically than a pin
        // failure; the pin error is reported only when the body
        // checks clean. Placeholder artifacts cannot hide inside
        // body errors because call-site checks against uninferred
        // parameters are skipped, so a body error that survives to
        // the converged round never rests on a placeholder.
        if !DEFAULT_ENABLED.with(|v|v.get()) && uninferred_parameter {
            // Run the fixpoint again with the tagged slot for those parameters.
            DEFAULT_ENABLED.with(|v|v.set(true));
            round = 0;
            continue;
        }
        if let Some(mut m) = first_err.or(first_pin_err) {
            // A caller's "`g` never returns a value" is only a symptom
            // when g's own body failed with a different error: report
            // that real error instead of the masked symptom.
            if m.contains("never returns a value") {
                // Follow the chain of symptoms to the first real error (C11: a synthesized
                // default New sits between the caller and the Init that actually failed).
                let mut text = m.clone();
                let mut hops = 0;
                let mut found: Option<(String, String)> = None;
                while hops < 6 {
                    hops += 1;
                    match fn_errs.iter().find(|(g, e)| text.contains(&format!("`{}`", g)) && *e != text && !text.contains(e.as_str())) {
                        Some((g, e)) if !e.contains("never returns a value") => { found = Some((g.clone(), e.clone())); break; }
                        Some((_, e)) => { text = e.clone(); }
                        None => break,
                    }
                }
                if let Some((g, real)) = found {
                    m = format!("{} (in function `{}`; callers only see a never-returns-a-value symptom)", real, g);
                }
            }
            {
                let named: Vec<String> = SYNTH_NEW.with(|x| x.borrow().iter().cloned().collect());
                if let Some(nn) = named.iter().find(|x| m.contains(&format!("`{}`", x))) {
                    if m.contains(" takes ") {
                        m = format!("{} [`{}` is the default New of a class that has an Init and takes Init's parameters: Harbour ignores extra arguments, this increment rejects them; declared limit, see tests/classes/README.md (C11)]", m, nn);
                    } else {
                    m = format!("{} [`{}` is the default New of a class that has an Init: it forwards its own arguments to Init, which this increment cannot always type; declared limit, see tests/classes/README.md (C11). Workaround: pass a literal for each parameter at some call, or write your own METHOD New CONSTRUCTOR]", m, nn);
                    }
                }
            }
            eprintln!("error: {}", m);
            process::exit(1);
        }
        // Merge fresh types with the accumulated flags.
        for (c, v) in cur.iter_mut().zip(view.iter()) {
            c.borrowed = v.borrowed.clone();
            c.arr_moved = v.arr_moved.clone();
            c.aview = v.aview.clone();
        }
        // Virtual dispatch: a send whose static receiver class is R reaches R's method for the
        // message or any override declared in a descendant of R, through one slot. Those methods
        // must agree on each parameter's representation and on the return representation, or the
        // program is a named rejection (oracle min1 / g6: an integer and a string override reached
        // by one forwarding method compiled and failed at run time). Overrides no send can reach
        // (receiver statically a leaf, or unrelated classes) are not compared.
        {
            let all_sites: Vec<(String, u32, bool)> = SEND_SITES.with(|ss| ss.borrow().iter().cloned().collect());
            let mut sites: Vec<(String, u32)> = all_sites.iter().map(|(m, r, _)| (m.clone(), *r)).collect();
            sites.dedup();
            for (msg, r) in sites {
                let value_used = all_sites.iter().any(|(m, rr, u)| *m == msg && *rr == r && *u);
                let mut reach: Vec<String> = Vec::new();
                if let Some((_, f)) = method_lookup(r, &msg) { reach.push(f); }
                let ncls = CLASSES.with(|c| c.borrow().len() as u32);
                for q in 0..ncls {
                    if q != r && class_is_a(q, r) {
                        let own = CLASSES.with(|c| { let t = c.borrow(); t[q as usize].slots.iter().find(|(n, _)| *n == msg).map(|(_, f)| f.clone()) });
                        if let Some(f) = own { if !reach.contains(&f) { reach.push(f); } }
                    }
                }
                if reach.len() < 2 { continue; }
                let idxs: Vec<usize> = reach.iter().filter_map(|f| cur.iter().position(|sg| sg.name == *f)).collect();
                let maxp = idxs.iter().map(|&i| cur[i].params.len()).max().unwrap_or(0);
                for p in 1..maxp {
                    let tys: std::collections::BTreeSet<String> = idxs.iter().filter(|&&i| p < cur[i].params.len()).map(|&i| ty_name(cur[i].params[p].clone()).to_string()).collect();
                    if tys.len() > 1 {
                        eprintln!("error: overrides of message `{}` declare incompatible representations for parameter {} ({}) and a send on class `{}` can reach them through one virtual slot (Harbour accepts it; named rejection, oracle min1)", msg, p, tys.iter().cloned().collect::<Vec<_>>().join(" vs "), CLASSES.with(|c| c.borrow()[r as usize].name.clone()));
                        process::exit(1);
                    }
                }
                if !value_used { continue; }
                let rets: std::collections::BTreeSet<String> = idxs.iter().map(|&i| match &cur[i].ret { Some(t) => ty_name(t.clone()).to_string(), None => "none".to_string() }).collect();
                if rets.len() > 1 {
                    eprintln!("error: overrides of message `{}` return incompatible representations ({}) and a send on class `{}` can reach them through one virtual slot (Harbour accepts it; named rejection)", msg, rets.iter().cloned().collect::<Vec<_>>().join(" vs "), CLASSES.with(|c| c.borrow()[r as usize].name.clone()));
                    process::exit(1);
                }
            }
        }
        sigs = cur;
        break;
    }
    // Not converged: drop this round's errors (they may rest on
    // placeholder types) and refine the table for the next round:
    // types from this round, flags keep accumulating in place.
    for (v, c) in view.iter_mut().zip(cur.into_iter()) {
        v.params = c.params;
        v.ret = c.ret;
        v.inferred = c.inferred;
    }
}
    (sigs, has_main)
}
