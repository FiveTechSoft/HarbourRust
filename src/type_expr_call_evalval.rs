// type_expr_call_evalval, extracted from hbc.rs in
// round 254 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-253: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces and no line carries
// an odd number of double quotes), so the dedent
// cannot touch string content. The inverse check in
// move254.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 253: type_expr is 1,820 lines
// and almost all of it is the single Expr::Call arm
// (1,784 lines). This round takes the eval..val run
// (294 lines, between the hash dispatcher guard and
// the timestamp::family dispatch), 20 if-blocks, every
// block tail an unconditional return.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 20 verbatim block
// conditions in their original order, each condition
// parenthesised, then `return
// type_expr_call_evalval::type_expr_call_evalval(e,
// id, args, env, sigs, n);` (e is passed whole: the
// iif block reads it). args keeps the caller's
// &Vec<Expr> type. If no condition holds, control
// falls to the timestamp::family dispatch exactly as
// before; if one holds, this fn re-tests the same
// conditions in the same order and the matching block
// runs.
// MIXED CONDITIONS, audited one by one: 17 conditions
// are pure is_builtin tests, array-any of pure
// is_builtin tests, or plain id equality (__mvput,
// __mvexist, INTERNAL_MEMVAR_READ, &). Three are mixed:
// the Dyn string-consumer block (lower/upper/alltrim/
// trim/ltrim/rtrim with args.len()==1 and a Dyn-var /
// hash-cell / hb_defaultvalue-call shape test on
// args[0]), the Dyn slice block (left/right with
// args.len()==2 and the same shape test), and the Dyn
// val block (val with args.len()==1 and a Dyn-var
// shape test). Their extra tests are pure reads:
// args.len(), matches! shape tests, and
// env.iter().rev().any(...) predicates that only read
// name/ty/moved; the array-any closures only capture
// id by reference, and the Expr::Call shape's inner id
// binding shadows the outer one exactly as before.
// is_builtin is pure for a fixed id (it only reads the
// USER_FUNC_NAMES thread-local and compares names).
// Nothing between the guard and the re-test mutates
// env, args, id or USER_FUNC_NAMES, and short-circuit
// order inside each condition is preserved verbatim
// (args[0] is only indexed after the args.len test
// holds), so the duplicated tests cannot change the
// outcome or any state, and cannot panic where the
// original would not. REPEATED NAMES: lower/upper/
// trim-family, left/right and val each appear in a
// mixed block and again in a later pure block; the
// guard disjoins both conditions verbatim and this fn
// re-tests in original order, so a typed shape that
// fails the mixed condition falls through to the pure
// block exactly as before, and a Dyn shape still hits
// the mixed block first. No block can fall out of the
// span: every block tail is an unconditional
// block-level return (eval's `return Ok(match ...);`,
// iif's `return Err(...)`, the one-line
// INTERNAL_MEMVAR_READ return, the apply_moves;return
// pairs), so whichever guard condition held, the
// matching block returns; the trailing unreachable!
// is therefore dead by construction, not a new
// failure mode, and no handled-signal design is
// needed.
// The span carries 81 return statements, no break and
// three continues inside the strdiff/atrepl/numtoken
// argument loops (which move with their loops); the
// returns are equivalent here because this fn returns
// the same Result<Ty, String> and the caller returns
// its value directly. The `?` propagations likewise
// return the same Err.
// Match/arm order is untouched: the guard sits where
// eval stood, after the hash guard and before the
// timestamp::family dispatch.
// The blocks type Eval, IIf, the Dyn string consumers
// and slices, LTrim/RTrim/AllTrim/Trim, Upper/Lower,
// Left/Right, StrDiff, AtRepl, NumToken, hb_At, At,
// the macro memvar put/exist/read and macro-text
// forms, PadC/Rat/Stuff/IsDigit/IsAlpha/IsUpper/
// IsLower/StrZero, PadL and Val (Dyn and static).
// FREE NAMES: types BRet, Expr, Local, Sig, Ty; fns
// apply_moves, is_builtin, is_output_call, type_expr,
// val_lowering_gap; modules check_str_num_args,
// iif_mixed, macro_m1, optional_empty,
// str_builtin_arity, str_builtin_kinds, str_builtin_ty;
// const INTERNAL_MEMVAR_READ; thread-locals
// CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, EVAL_HINT,
// MACRO_CONTEXT, MIXED_IIF_OK. All resolve via super::.
// Closures capture only pattern bindings / locals by
// reference (the array-any and env predicates, the
// val_lowering_gap name test, thread-local readers).
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    apply_moves, check_str_num_args, iif_mixed, is_builtin,
    is_output_call, macro_m1, optional_empty, str_builtin_arity,
    str_builtin_kinds, str_builtin_ty, type_expr, val_lowering_gap,
    BRet, Expr, Local, Sig, Ty, CURDIR_LINUX_NATIVE,
    DECIMAL_LOCAL_PROFILE, EVAL_HINT, INTERNAL_MEMVAR_READ,
    MACRO_CONTEXT, MIXED_IIF_OK,
};

pub(crate) fn type_expr_call_evalval(e: &Expr, id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id, "eval") {
        // eval(b, a1..an): b is a codeblock value. Extra arguments
        // are evaluated and IGNORED, as Harbour does (probes c7 and
        // c7b: side effects run, the result ignores them); fewer
        // arguments than parameters are a COMPILE error here
        // (Harbour fails at runtime with an interactive dialog -
        // probe c8). Arguments are integers in this increment.
        if args.is_empty() {
            return Err(format!("line {}: `eval` needs a codeblock as its first argument", n));
        }
        let t0 = type_expr(&args[0], env, sigs, n)?;
        let (k, bk) = match t0 {
            Ty::Block(k, bk) => (k, bk),
            _ => return Err(format!("line {}: `eval` expects a codeblock as its first argument", n)),
        };
        if args.len() - 1 < k {
            return Err(format!("line {}: codeblock takes {} argument(s), `eval` got {}", n, k, args.len() - 1));
        }
        let scoped = match &args[0] { Expr::Var(v) => super::eval_call_scope::at_call(n, v), _ => None };
        let bid = match &args[0] { Expr::BlockLit(i, _, _) => Some(*i), Expr::Var(v) => EVAL_HINT.with(|m| m.borrow().1.get(v).copied()), _ => None };
        let want: Vec<Ty> = bid.and_then(|b| EVAL_HINT.with(|m| m.borrow().0.get(&b).cloned())).unwrap_or_default();
        if bk == BRet::StrOwn && (args.len() != k + 1
            || bid.map_or(true, |id| !super::local_eval_string::returns_owned_string(id))
            || !args[1..].iter().all(|arg| matches!(arg, Expr::Str(_)))) {
            return Err(format!("line {}: string-valued Eval requires its original local block and literal string arguments", n));
        }
        for (i, a) in args[1..].iter().enumerate() {
            let w = if i < k {
                scoped.and_then(|bid| super::eval_call_scope::param(bid, i))
                    .or_else(|| want.get(i).copied()).unwrap_or(Ty::I64)
            } else { Ty::I64 };
            if type_expr(a, env, sigs, n)? != w {
                return Err(format!("line {}: codeblock arguments must be integers in this increment (a string argument needs a block literal bound to a variable whose every Eval call passes a string literal in that position)", n));
            }
        }
        // A NIL-only block returns the payload-free Dyn pair
        // (oracle t1b: `? eval(b)` prints NIL after the body ran).
        return Ok(match bk { BRet::Int => Ty::I64, BRet::Nil => Ty::Dyn, BRet::Bool => Ty::Bool, BRet::StrOwn => Ty::StrOwn });
    }
    if is_builtin(id, "iif") {
        if let Some(p)=optional_empty::selected(e) {
            if optional_empty::current(p) && env.iter().rev().any(|v|v.name==p&&v.ty==Ty::AView&&!v.moved) {return Ok(Ty::AView);}
        }
        // iif(cond, a, b) (oracle hk321): LAZY - only the chosen
        // branch evaluates (side effects on the dead branch do
        // not happen). Branches unify: identical scalar types,
        // or F64 absorbs an I64 side through the 63zd boundary
        // conversion (dec 0 + provenance length). Anything else
        // (Dyn, arrays, owned strings, mismatched scalars) keeps
        // a named rejection.
        if args.len() != 3 {
            return Err(format!("line {}: `iif` takes 3 arguments, got {}", n, args.len()));
        }
        // Clean-room Round increment: a Dyn condition reads its
        // logical payload (tag 3) at runtime; any other payload is
        // the catchable type error.
        let tcond = type_expr(&args[0], env, sigs, n)?;
        // A literal/empty NIL condition is not a runtime Dyn
        // value; it stays the static rejection (oracle t994).
        if (tcond != Ty::Bool && tcond != Ty::Dyn)
            || (tcond == Ty::Dyn && matches!(args[0], Expr::Nil)) {
            return Err(format!("line {}: `iif` condition must be logical", n));
        }
        let ta = type_expr(&args[1], env, sigs, n)?;
        let tb = type_expr(&args[2], env, sigs, n)?;
        if ta == tb && matches!(ta, Ty::I64 | Ty::Bool | Ty::Str | Ty::F64) { return Ok(ta); }
        // NIL-producing arms use the existing Dyn pair but own no
        // payload. Do not generalize this to Dyn variables/owned
        // tag4 strings without a separate transfer/lifetime design.
        let nil_arm = |e: &Expr| matches!(e, Expr::Nil)
            || matches!(e, Expr::Call(id, _) if is_output_call(id));
        if ta == Ty::Dyn && tb == Ty::Dyn && nil_arm(&args[1]) && nil_arm(&args[2]) { return Ok(Ty::Dyn); }
        if matches!((ta, tb), (Ty::F64, Ty::I64) | (Ty::I64, Ty::F64)) { return Ok(Ty::F64); }
        // Owned-string unification (63zf, hk329): the result is
        // OWNED. A borrowed side materializes a clone only when
        // its arm is taken; an owned-variable side moves only
        // when its arm is taken (laziness keeps single ownership).
        if matches!(ta, Ty::Str | Ty::StrOwn) && matches!(tb, Ty::Str | Ty::StrOwn) { return Ok(Ty::StrOwn); }
        if iif_mixed::iif_mixed(&args[1], &args[2], ta, tb) {
            if MIXED_IIF_OK.with(|s| s.borrow().contains(&(e as *const Expr as usize))) { return Ok(Ty::Dyn); }
            return Err(format!("line {}: a mixed-type `iif` result (an owned tagged value) is only supported directly as the last item of an output statement, in an assignment or initializer of a dynamic variable, and in return; consumers such as arithmetic, comparison, hb_ntos, call arguments, indexes and integer slots do not release it when they raise an error", n));
        }
        return Err(format!("line {}: `iif` branches must share a scalar type (float absorbs an int side), got {:?} and {:?}", n, ta, tb));
    }
    if ["lower","upper","alltrim","trim","ltrim","rtrim"].iter().any(|b|is_builtin(id,b)) && args.len()==1 && (matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) || matches!(&args[0],Expr::Index(v,_) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Hash&&!l.moved)) || matches!(&args[0],Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue"))) {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: Dyn string consumers require ordinary Linux without threads or macros in this increment",n));}
        if type_expr(&args[0],env,sigs,n)?!=Ty::Dyn {return Err(format!("line {}: Dyn string consumer argument changed type during checking",n));}
        apply_moves(&args[0],env,sigs,false);return Ok(Ty::StrOwn);
    }
    if ["ltrim", "rtrim", "alltrim", "trim"].iter().any(|b| is_builtin(id,b)) {
        if args.len()!=1 { return Err(format!("line {}: `{}` takes one argument in this increment",n,id)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `{}` expects a string",n,id));
        }
        return Ok(Ty::StrOwn);
    }
    if ["upper", "lower"].iter().any(|b| is_builtin(id,b)) {
        // Upper/Lower (ERP string batch, issue #1): a byte-wise
        // case flip over an ASCII-letter range; the result is an
        // owned copy (Harbour value semantics), the input borrows.
        if args.len()!=1 { return Err(format!("line {}: `{}` takes exactly one argument in this increment",n,id)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `{}` expects a string",n,id));
        }
        return Ok(Ty::StrOwn);
    }
    if ["left","right"].iter().any(|b|is_builtin(id,b)) && args.len()==2 && (matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) || matches!(&args[0],Expr::Index(v,_) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Hash&&!l.moved)) || matches!(&args[0],Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue"))) {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: Dyn string slices require ordinary Linux without threads or macros in this increment",n));}
        if type_expr(&args[0],env,sigs,n)?!=Ty::Dyn {return Err(format!("line {}: Dyn slice source changed type during checking",n));}
        apply_moves(&args[0],env,sigs,false);
        if type_expr(&args[1],env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: Dyn string slice length must be a typed integer in this increment",n));}
        apply_moves(&args[1],env,sigs,false);return Ok(Ty::StrOwn);
    }
    if ["left", "right"].iter().any(|b| is_builtin(id,b)) {
        // Left/Right (issue #1): a bounded slice of the borrowed
        // input; the result is an owned copy.
        if args.len()!=2 { return Err(format!("line {}: `{}` takes two arguments in this increment",n,id)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `{}` expects a string",n,id));
        }
        let tl = type_expr(&args[1],env,sigs,n)?;
        if !matches!(tl,Ty::I64|Ty::Dyn) {
            return Err(format!("line {}: `{}` length is an integer",n,id));
        }
        // A Dyn length is admitted on every program: integers are
        // exact, floats truncate toward zero at run time (Harbour
        // parity), a non-numeric keeps the registered behavior (Left
        // argument error, Right 0).
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"strdiff") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: StrDiff requires ordinary Linux without threads or macros in this increment",n));}
        if !(2..=5).contains(&args.len()) {return Err(format!("line {}: StrDiff takes two to five arguments",n));}
        for (i,a) in args.iter().enumerate() {
            if matches!(a,Expr::Nil) && i>=2 {continue;}
            let t=type_expr(a,env,sigs,n)?;
            if i<2 {
                if !matches!(t,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: StrDiff texts must be typed strings in this increment",n));}
                if let Expr::Str(lit)=a { if lit.is_empty() {return Err(format!("line {}: StrDiff with an empty text literal is not modelled (the reference program crashes)",n));} }
            } else if t!=Ty::I64 {return Err(format!("line {}: StrDiff weights require typed integers or NIL literals in this increment",n));}
            else if let Expr::Int(v)=a { if !v.parse::<i64>().map_or(false,|x| (0..=65535).contains(&x)) {return Err(format!("line {}: StrDiff weight literal outside 0..65535 is not modelled (the reference wraps in 32-bit arithmetic)",n));} }
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id,"atrepl") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: AtRepl requires ordinary Linux without threads or macros in this increment",n));}
        if !(3..=6).contains(&args.len()) {return Err(format!("line {}: AtRepl takes three to six arguments",n));}
        for (i,a) in args.iter().enumerate() {
            if matches!(a,Expr::Nil) && i>=3 {continue;}
            let t=type_expr(a,env,sigs,n)?;
            if i<3 {
                if !matches!(t,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: AtRepl strings must be typed strings in this increment",n));}
            } else if i==4 {
                if t!=Ty::Bool {return Err(format!("line {}: AtRepl mode flag requires a typed logical or NIL literal in this increment",n));}
            } else if t!=Ty::I64 {return Err(format!("line {}: AtRepl count and ignore arguments require typed integers or NIL literals in this increment",n));}
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"numtoken") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: NumToken requires ordinary Linux without threads or macros in this increment",n));}
        if !(1..=3).contains(&args.len()) {return Err(format!("line {}: NumToken takes one to three arguments",n));}
        for (i,a) in args.iter().enumerate() {
            if matches!(a,Expr::Nil) {continue;}
            let t=type_expr(a,env,sigs,n)?;
            if i<2 {
                if !matches!(t,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: NumToken strings must be typed strings or NIL literals in this increment",n));}
            } else if t!=Ty::I64 {return Err(format!("line {}: NumToken skip width requires a typed integer or NIL literal in this increment",n));}
        }
        return Ok(Ty::I64);
    }
    if super::builtin_names::is_hb_rat(id) {
        if !(2..=4).contains(&args.len()) {return Err(format!("line {}: hb_RAt takes two to four arguments", n));}
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_RAt requires ordinary Linux without threads or PRIVATE/PUBLIC/macro context", n));}
        for (i,a) in args.iter().enumerate() {
            if i<2 {
                if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_RAt expects typed strings", n));}
            } else if !matches!(a,Expr::Nil) && type_expr(a,env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: hb_RAt bounds require I64 or literal NIL", n));}
        }
        // A later operand cannot call or unwind while an earlier snapshot is live.
        // The existing general expression cleanup is not safe for nested operands.
        fn plain_bound(e: &Expr, env: &[Local]) -> bool {
            match e {
                Expr::Int(_) | Expr::Nil => true,
                Expr::Var(name) => env.iter().any(|v| v.name == *name),
                // Preserve spellings such as -9223372036854775807-1.
                Expr::Bin('+' | '-' | '*', a, b) => {
                    plain_bound(a, env) && plain_bound(b, env) && super::fold_int(e).is_some()
                }
                _ => false,
            }
        }
        let string_leaf = |a: &Expr| matches!(a, Expr::Str(_))
            || matches!(a, Expr::Var(name) if env.iter().any(|v| v.name == *name));
        if !args[..2].iter().all(string_leaf) || !args[2..].iter().all(|a| plain_bound(a, env)) {
            return Err(format!("line {}: hb_RAt requires strings and bounds stored in locals or supplied as literals; computed operands can unwind", n));
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id,"hb_at") {
        if !(2..=4).contains(&args.len()) {return Err(format!("line {}: hb_At takes two to four arguments",n));}
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_At requires ordinary Linux without threads or PRIVATE/PUBLIC/macro context",n));}
        for (i,a) in args.iter().enumerate() {
            if i<2 {
                let t=type_expr(a,env,sigs,n)?;
                let iterator=i==1 && t==Ty::Dyn && CURDIR_LINUX_NATIVE.with(|v|v.get())
                    && matches!(&args[0],Expr::Str(_)) && args.iter().skip(2).all(|e|matches!(e,Expr::Int(_)|Expr::Nil))
                    && matches!(a,Expr::Var(id) if env.iter().rev().any(|v|v.name==*id && v.ro));
                if !matches!(t,Ty::Str|Ty::StrOwn) && !iterator {return Err(format!("line {}: hb_At expects typed strings or a readonly iterator with constant needle/bounds",n));}
            } else if !matches!(a,Expr::Nil) && type_expr(a,env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: hb_At bounds require I64 or literal NIL in this increment",n));}
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id, "at") {
        // At(search, text) (issue #1): case-sensitive 1-based
        // position or 0; the two-argument form only (the optional
        // Harbour start argument is the named next step).
        if args.len()!=2 { return Err(format!("line {}: `At` takes two arguments in this increment",n)); }
        for a in args.iter() {
            if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {
                return Err(format!("line {}: `At` expects two strings",n));
            }
        }
        return Ok(Ty::I64);
    }
    if id=="__mvput" {
        MACRO_CONTEXT.with(|c|c.set(true));
        if args.len()!=2||!matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn|Ty::Dyn){return Err(macro_m1::limit(n,"macro lvalue name must be a string"));}
        if !matches!(type_expr(&args[1],env,sigs,n)?,Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Dyn){return Err(macro_m1::limit(n,"macro lvalue value type is outside scalar storage"));}
        return Ok(Ty::Bool);
    }
    if id=="__mvexist" {
        MACRO_CONTEXT.with(|c|c.set(true));
        if args.len()!=1||!matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: __mvExist expects one string",n));}
        return Ok(Ty::Bool);
    }
    if id==INTERNAL_MEMVAR_READ {return Ok(Ty::Dyn);}
    if id=="&" {
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn|Ty::Dyn) {
            return Err(macro_m1::limit(n, "macro text must be a string"));
        }
        return Ok(Ty::Dyn);
    }
    if ["padc","rat","stuff","isdigit","isalpha","isupper","islower","strzero"].iter().any(|b|is_builtin(id,b)) {
        // String batch pinned against Harbour 3.2.0 (docs/
        // STRING-EXTRA-2026-11-15.md). Positions are fixed kinds:
        // 's' string (borrowed), 'i' integer.
        let Some(kinds)=str_builtin_kinds::str_builtin_kinds(id,args.len()) else {
            return Err(format!("line {}: `{}` takes {} arguments in this increment",n,id,str_builtin_arity::str_builtin_arity(id)));
        };
        if is_builtin(id,"strzero") {
            check_str_num_args::check_str_num_args(id,args,env,sigs,n)?;
            return Ok(Ty::StrOwn);
        }
        for (i,(a,k)) in args.iter().zip(kinds).enumerate() {
            let t=type_expr(a,env,sigs,n)?;
            let ok=if *k==b's' {matches!(t,Ty::Str|Ty::StrOwn)} else {t==Ty::I64||(is_builtin(id,"padc")&&t==Ty::Dyn)};
            if !ok { return Err(format!("line {}: `{}` argument {} must be {} in this increment",n,id,i+1,if *k==b's' {"a string"} else {"an integer"})); }
        }
        return Ok(str_builtin_ty::str_builtin_ty(id));
    }
    if is_builtin(id, "padl") {
        // PadL(c, width [, fill]) (issue #1): right-aligned pad.
        // The fill must be a string (its first byte is the pad
        // byte; an explicit empty fill pads NUL bytes, as Harbour reads the
        // terminator; width <= 0 is the empty string).
        if args.len()!=2 && args.len()!=3 { return Err(format!("line {}: `PadL` takes two or three arguments in this increment",n)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `PadL` expects a string",n));
        }
        let tw = type_expr(&args[1],env,sigs,n)?;
        if !matches!(tw,Ty::I64|Ty::Dyn) {
            return Err(format!("line {}: `PadL` width is an integer",n));
        }
        // A Dyn width is admitted on every program: integers exact,
        // floats truncate toward zero at run time (Harbour parity), a
        // non-numeric width is 0 (oracle dc_str_p/dc_log_p).
        if args.len()==3 && !matches!(type_expr(&args[2],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `PadL` fill is a string",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"val") && args.len()==1 && matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) {
        // VAL of a dynamic (untyped LOCAL) variable: a string is parsed
        // like the static case; any other runtime value is the same
        // catchable Argument error as a statically non-string argument.
        // Same gate as the other Dyn string consumers.
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: Dyn string consumers require ordinary Linux without threads or macros in this increment",n));}
        apply_moves(&args[0],env,sigs,false);
        return Ok(Ty::F64);
    }
    if is_builtin(id, "val") {
        // Clean-room Val, behaviour fitted from the black-box
        // oracle spec only (val-oracle-spec):
        // - any arity and any static argument types are admitted;
        //   every argument is fully checked, so an unknown call or
        //   a builtin with a bad arity stays the generic checker's
        //   named error, never a downstream panic.
        // - no argument, or a first argument of non-string static
        //   type, is the catchable runtime "Argument error"
        //   (C_0303-C_0314, D_0322, D_0325), not a compile error.
        // - extras are EVALUATED for their effects and their
        //   values ignored (D_0323/D_0324; the oracle cannot
        //   distinguish evaluation of extras - chosen model,
        //   matching the Round increment's argument order).
        // - a Dyn or NumLocal first argument is a named rejection
        //   of this increment (the oracle exercises static types
        //   only; Harbour's dynamic dispatch is UNVERIFIED here).
        // Array/hash literal arguments are admitted element-wise
        // (C_0310/C_0311). Codegen asserts the same classifier.
        for a in args.iter() {
            if let Some(gap) = val_lowering_gap(a, &|nm: &str| env.iter().any(|l| l.name == nm && matches!(l.ty, Ty::Arr(_)))) {
                return Err(format!("line {}: `Val` with {} is not covered in this increment (no expression lowering; outside the oracle; Harbour's runtime behaviour for this shape is UNVERIFIED here)", n, gap));
            }
        }
        if args.is_empty() { return Ok(Ty::F64); }
        for (i, a) in args.iter().enumerate() {
            match a {
                Expr::ArrLit(es) => { for e in es { type_expr(e, env, sigs, n)?; } }
                Expr::HashLit(kvs) => { for (k, v) in kvs { type_expr(k, env, sigs, n)?; type_expr(v, env, sigs, n)?; } }
                _ => {
                    let t = type_expr(a, env, sigs, n)?;
                    // A NIL first argument is Harbour's runtime
                    // Argument error (C_0303), not a rejection.
                    if i == 0 && matches!(t, Ty::Dyn | Ty::NumLocal) && !matches!(a, Expr::Nil) {
                        return Err(format!("line {}: `Val` with a dynamic first argument is not covered in this increment", n));
                    }
                }
            }
        }
        return Ok(Ty::F64);
    }
    unreachable!("evalval builtin dispatcher guard")
}
