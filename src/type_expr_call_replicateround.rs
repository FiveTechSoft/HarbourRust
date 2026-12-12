// type_expr_call_replicateround, extracted from hbc.rs
// in round 257 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-256: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces, no line ends with a
// backslash, and no line has an odd quote count), so
// the dedent cannot touch string content. The inverse
// check in move257.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 256: type_expr is 1,120 lines
// and almost all of it is the single Expr::Call arm
// (1,084 lines). This round takes the replicate..round
// run (154 lines, between the jsoncurdir dispatcher
// guard and the pcount block), 7 if-blocks.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 7 verbatim block
// conditions in their original order, each condition
// parenthesised, then `return
// type_expr_call_replicateround::
// type_expr_call_replicateround(id, args, env, sigs,
// n);` (the span never reads the whole call expression,
// so it is not passed). args keeps the caller's
// &Vec<Expr> type and env the &mut [Local] slice (the
// output block clones it into item_env and merges moved
// flags back, exactly as before). If no condition
// holds, control falls to the pcount block exactly as
// before; if one holds, this fn re-tests the same
// conditions in the same order and the matching block
// runs.
// CONDITION PURITY, audited: all 7 conditions are a
// single is_builtin test, except the output block's
// is_output_call(id). is_builtin only reads the
// USER_FUNC_NAMES thread-local (borrow + contains on
// the lowercased id) and compares names
// case-insensitively, plus the hb_bchar->chr and
// hb_bcode->asc aliases; is_output_call is an any() of
// is_builtin over qout/qqout/outstd/outerr. Neither
// mutates id, args, env or USER_FUNC_NAMES, and
// nothing between the guard and the re-test mutates
// them either, so the duplicated tests cannot change
// the outcome or any state and cannot panic. No name
// repeats among the seven conditions, so no
// fall-through between blocks of the span is possible:
// either the guard matches the same first block the
// original chain would, or no block matches and
// control falls to pcount. (User functions named
// replicate/qout/chr/space/asc/strtran/round are
// reserved by the code generator, so the
// USER_FUNC_NAMES override path is unreachable for
// these names anyway; the purity argument does not
// rely on that.) No block can fall out of the span:
// every block tail is an unconditional return, so
// whichever guard condition held, the matching block
// returns; the trailing unreachable! is therefore dead
// by construction, not a new failure mode, and no
// handled-signal design is needed.
// The span carries 27 return statements, no break and
// one continue (inside the output block's item loop,
// which moves with it); the returns are equivalent
// here because this fn returns the same Result<Ty,
// String> and the caller returns its value directly.
// The `?` propagations likewise return the same Err.
// Match/arm order is untouched: the guard sits where
// replicate stood, after the jsoncurdir guard and
// before the pcount block.
// The blocks type Replicate, the QOut/QQOut/OutStd/
// OutErr output calls, Asc (typed and Dyn-var), StrTran,
// Space, Chr and Round (including its lowering-gap
// classifier and runtime Argument-error forms).
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// apply_moves, check_iif_out_rawdyn, dyn_num_arg_ty,
// is_builtin, is_output_call, mark_dynplus,
// round_lowering_gap, type_expr; module method_results;
// thread-locals DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT.
// All resolve via super::. Closures capture only
// pattern bindings / locals by reference, plus env by
// reference in the round_lowering_gap classifier
// closure and the thread-local readers.
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    apply_moves, check_iif_out_rawdyn, dyn_num_arg_ty,
    is_builtin, is_output_call, mark_dynplus,
    method_results, round_lowering_gap, type_expr, Expr,
    Local, Sig, Ty, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT,
};

pub(crate) fn type_expr_call_replicateround(id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id,"replicate") {
        if args.len()!=2 { return Err(format!("line {}: `replicate` takes 2 arguments in this increment",n)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `replicate` expects a string as its first argument",n));
        }
        if type_expr(&args[1],env,sigs,n)? != Ty::I64 {
            return Err(format!("line {}: `replicate` expects an integer count",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_output_call(id) {
        let mut item_env = env.to_vec();
        for a in args {
            // ains 1b step (c)-next: same bounded raw-cell iif arm
            // as the Print statement path (common output consumer).
            if check_iif_out_rawdyn(a, &mut item_env, sigs, n)? {
                apply_moves(a, &mut item_env, sigs, false);
                continue;
            }
            // Same Dyn consumer rule as the Print statement: a
            // Dyn+Dyn (or mixed Dyn/number) `+ - *` argument takes
            // the by-kind Dyn route, so two string payloads
            // concatenate instead of hitting the integer extraction
            // (a runtime type error) and a following `+ hb_eol()`
            // sees a Dyn left side, not a misrouted I64.
            mark_dynplus(a, &mut item_env, sigs, n);
            let t = type_expr(a, &mut item_env, sigs, n)?;
            if method_results::active() && matches!(t,Ty::Obj(_)) && matches!(a,Expr::Call(..)|Expr::Send(..)){return Err(format!("line {}: B1 typed object output temporaries must first be stored in a local",n));}
            if matches!(t, Ty::Block(..)) { return Err(format!("line {}: cannot print a codeblock in this increment", n)); }
            if matches!(t, Ty::Arr(_) | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash) && !matches!(a, Expr::Var(_)) {
                return Err(format!("line {}: cannot print a temporary array or hash directly in this increment (assign it to a variable and print the variable)", n));
            }
            apply_moves(a, &mut item_env, sigs, false);
        }
        // Item evaluation precedes siblings of the QOut result too.
        for (outer, inner) in env.iter_mut().zip(item_env.iter()) {
            outer.moved |= inner.moved;
        }
        return Ok(Ty::Dyn); // NIL, using the existing tagged return pair.
    }
    if is_builtin(id, "asc") {
        if args.len() != 1 { return Err(format!("line {}: `asc` takes one argument", n)); }
        let ta0 = type_expr(&args[0], env, sigs, n)?;
        if ta0 == Ty::Dyn && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) {
            // DYNSTR-1: a dynamic value is checked at run time.
            apply_moves(&args[0],env,sigs,false);
            return Ok(Ty::I64);
        }
        if !matches!(ta0, Ty::Str | Ty::StrOwn) {
            return Err(format!("line {}: `asc` expects a string (Harbour raises 1107; statically typed here)", n));
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id,"strtran") {
        if !(2..=5).contains(&args.len()) { return Err(format!("line {}: `StrTran` admits 2 through 5 arguments in this increment",n)); }
        for (i,a) in args.iter().enumerate() {
            let ty=type_expr(a,env,sigs,n)?;
            if i<3 && !matches!(ty,Ty::Str|Ty::StrOwn) {
                return Err(format!("line {}: `StrTran` expects typed strings in arguments 1 through 3 (Dyn/coercion not covered)",n));
            }
            if i>=3 && ty!=Ty::I64 {
                return Err(format!("line {}: `StrTran` expects I64 occurrence start/count (F64 truncation and Dyn/default coercion not covered)",n));
            }
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"space") {
        if args.len()!=1 { return Err(format!("line {}: `Space` takes one argument in this increment",n)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64|Ty::F64) {
            return Err(format!("line {}: `Space` expects an I64 or F64 count (Dyn/NumLocal/default coercion not covered)",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id, "chr") {
        if args.len() != 1 { return Err(format!("line {}: `chr` takes one argument", n)); }
        // DYNSTR-2: a float argument truncates toward zero (int64), then the byte mask.
        if !matches!(type_expr(&args[0], env, sigs, n)?, Ty::I64 | Ty::F64) {
            return Err(format!("line {}: `chr` expects an integer in this increment (Harbour converts numeric arguments; Dyn conversion is not covered here)", n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id, "round") {
        // Clean-room Round, behaviour fitted from the black-box
        // oracle spec only:
        // - fewer than two args, or an evaluated arg of non-numeric
        //   static type: runtime "Argument error" throw (catchable
        //   by BEGIN SEQUENCE), not a compile-time rejection.
        // - more than two args: extras are EVALUATED for their
        //   effects and their values are ignored (Harbour VM
        //   argument order; the oracle cannot distinguish -
        //   L_1064's third argument is a literal - so this is a
        //   chosen model, pinned in round_probes_fixes.prg).
        // - dec may be integer or float; a float dec is truncated
        //   toward zero at runtime. A Dyn dec stays a named
        //   rejection of this increment.
        //
        // ONE structural admission rule for the WHOLE call, applied
        // UNCONDITIONALLY before anything else - any arity, any
        // static types, statically valid or not, Dyn dispatch or
        // not: every argument expression, at every depth (including
        // Expr::Seq wrappers and nested call argument lists), must
        // have expression-position lowering. A non-empty array
        // literal, a hash literal, a whole static-array value, a
        // `::name` field read, or a by-reference form outside a
        // call argument has none (cg_expr_inner's ArrLit / HashLit
        // / Ty::Arr / ByRef / FuncRef / SelfGet arms are
        // unreachable). These shapes are outside the oracle (it
        // exercises only `{}`), so they are named rejections of
        // this increment, not claims of oracle equivalence. The
        // codegen arm asserts the SAME classifier.
        for a in args.iter() {
            if let Some(gap) = round_lowering_gap(a, &|nm: &str| env.iter().any(|l| l.name == nm && matches!(l.ty, Ty::Arr(_))), false) {
                return Err(format!("line {}: `round` with {} is not covered in this increment (no expression lowering; outside the oracle; Harbour's runtime behaviour for this shape is UNVERIFIED here)", n, gap));
            }
        }
        // Shape is not semantics: every argument that WILL be
        // evaluated is fully type-checked here, so an unknown
        // call, an unknown variable or a builtin with a bad arity
        // is the generic checker's named error, never a
        // downstream panic (codegen's expr_ty assumes checked
        // expressions).
        if args.is_empty() {
            return Ok(Ty::F64); // Round(): runtime Argument error; nothing evaluates
        }
        let tn = dyn_num_arg_ty(&args[0], env, sigs, n)?;
        if args.len() < 2 {
            return Ok(Ty::F64); // Round(x): runtime Argument error; arg0 evaluated and checked above
        }
        let td = type_expr(&args[1], env, sigs, n)?;
        // dec may be integer or float; a float dec is truncated
        // toward zero at runtime. A NIL dec is Harbour's runtime
        // Argument error (oracle K_1036), emitted by codegen. Any
        // OTHER dynamic dec (Dyn or NumLocal) is a named
        // rejection of this increment WHATEVER the first
        // argument's type: the Dyn-dispatch path does not unpack
        // a dynamic dec either (it would read the tag word as the
        // decimals count - a silent wrong result, now rejected).
        if matches!(td, Ty::NumLocal) || (matches!(td, Ty::Dyn) && !matches!(args[1], Expr::Nil)) {
            return Err(format!("line {}: `round` with a dynamic dec argument is not covered in this increment", n));
        }
        // EVERY extra is type-checked like any other argument,
        // so the checker, apply_moves and codegen all see a
        // validated argument list (an unknown call or a builtin
        // with a bad arity in an extra is the generic checker's
        // named error, never a downstream panic - and apply_moves
        // never walks an unchecked call). Codegen evaluates every
        // extra's effects, so a move apply_moves marks inside an
        // extra is a REAL move.
        for a in args.iter().skip(2) {
            type_expr(a, env, sigs, n)?;
        }
        let _ = (tn, td);
        return Ok(Ty::F64);
    }
    unreachable!("replicateround builtin dispatcher guard")
}
