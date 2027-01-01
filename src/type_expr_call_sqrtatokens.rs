// type_expr_call_sqrtatokens, extracted from hbc.rs
// in round 255 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-254: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces and no line carries
// an odd number of double quotes), so the dedent
// cannot touch string content. The inverse check in
// move255.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 254: type_expr is 1,539 lines
// and almost all of it is the single Expr::Call arm
// (1,503 lines). This round takes the sqrt..hb_atokens
// run (240 lines, between the datearr dispatcher guard
// and the hb_jsonencode block), 19 if-blocks.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 19 verbatim block
// conditions in their original order, each condition
// parenthesised, then `return
// type_expr_call_sqrtatokens::
// type_expr_call_sqrtatokens(id, args, env, sigs, n);`
// (the span never reads the whole call expression, so
// it is not passed). args keeps the caller's
// &Vec<Expr> type. If no condition holds, control
// falls to the hb_jsonencode block exactly as before;
// if one holds, this fn re-tests the same conditions
// in the same order and the matching block runs.
// MIXED CONDITION, audited: 18 conditions are pure
// is_builtin tests or an array-any of pure is_builtin
// tests (sqrt/exp/log). One is mixed: the Dyn substr
// block (substr with (2..=3).contains(&args.len()) and
// a Dyn-var / hb_defaultvalue-call shape test on
// args[0]). Its extra tests are pure reads: args.len(),
// the range contains, a matches! shape test, and an
// env.iter().rev().any(...) predicate that only reads
// name/ty; the array-any closures only capture id by
// reference, and the Expr::Call shape's inner id
// binding shadows the outer one exactly as before.
// is_builtin is pure for a fixed id (it only reads the
// USER_FUNC_NAMES thread-local and compares names).
// Nothing between the guard and the re-test mutates
// env, args, id or USER_FUNC_NAMES, and short-circuit
// order inside the condition is preserved verbatim
// (args[0] is only indexed after the args.len range
// test holds), so the duplicated tests cannot change
// the outcome or any state, and cannot panic where the
// original would not. REPEATED NAME: substr appears in
// the mixed block and again in the next, pure block;
// the guard disjoins both conditions verbatim and this
// fn re-tests in original order, so a typed shape or a
// wrong arity that fails the mixed condition falls
// through to the pure block exactly as before, and a
// Dyn shape still hits the mixed block first. No block
// can fall out of the span: 16 block tails are
// unconditional returns, int/abs end in `return match
// ...;` and descend ends in a match whose every arm
// returns, so whichever guard condition held, the
// matching block returns; the trailing unreachable!
// is therefore dead by construction, not a new
// failure mode, and no handled-signal design is
// needed.
// The span carries 62 return statements, no break and
// no continue; the returns are equivalent here because
// this fn returns the same Result<Ty, String> and the
// caller returns its value directly. The `?`
// propagations likewise return the same Err.
// Match/arm order is untouched: the guard sits where
// sqrt stood, after the datearr guard and before the
// hb_jsonencode block.
// The blocks type Sqrt/Exp/Log, Tone, hb_IdleSleep,
// Mod, Int, Abs, Str, hb_NToS, hb_CStr, SubStr (Dyn
// and static), PadR, Date, ErrorLevel,
// hb_MilliSeconds, Seconds, Time, Descend and
// hb_ATokens.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// apply_moves, arg_consumes_var, dyn_num_arg_ty,
// is_builtin, ty_name, type_expr, val_lowering_gap,
// val_quiet_arg; module check_str_num_args;
// thread-locals CURDIR_LINUX_NATIVE,
// DECIMAL_LOCAL_PROFILE, ERRORLEVEL_USED, MACRO_CONTEXT.
// All resolve via super::. Closures capture only
// pattern bindings / locals by reference (the array-any
// and env predicates, the val_lowering_gap name test,
// thread-local readers).
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    apply_moves, arg_consumes_var, check_str_num_args,
    dyn_num_arg_ty, is_builtin, ty_name, type_expr,
    val_lowering_gap, val_quiet_arg, Expr, Local, Sig, Ty,
    CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE,
    ERRORLEVEL_USED, MACRO_CONTEXT, PCOUNT_PROFILE,
};

pub(crate) fn type_expr_call_sqrtatokens(id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if ["sqrt","exp","log"].iter().any(|b|is_builtin(id,b)) {
        if args.len()!=1 { return Err(format!("line {}: `{}` takes exactly one numeric argument in this increment",n,id)); }
        if !matches!(dyn_num_arg_ty(&args[0],env,sigs,n)?, Ty::I64 | Ty::F64 | Ty::NumLocal | Ty::Dyn) {
            return Err(format!("line {}: `{}` expects a numeric argument",n,id));
        }
        return Ok(Ty::F64);
    }
    if is_builtin(id,"tone") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: Tone requires ordinary Linux GTSTD without threads/macros",n));}
        if args.len() != 2 || !matches!(&args[0], Expr::Int(_) | Expr::Float(..) | Expr::Var(_))
            || !matches!(&args[1], Expr::Int(_) | Expr::Float(..)) {
            return Err(format!("line {}: Tone requires a numeric literal or I64 frequency variable and a numeric duration literal", n));
        }
        let frequency = type_expr(&args[0], env, sigs, n)?;
        let duration = type_expr(&args[1], env, sigs, n)?;
        if !matches!(frequency, Ty::I64 | Ty::F64) || !matches!(duration, Ty::I64 | Ty::F64)
            || matches!(&args[0], Expr::Var(_)) && frequency != Ty::I64 {
            return Err(format!("line {}: Tone requires an I64 frequency variable or numeric literals", n));
        }
        let ticks=match &args[1]{Expr::Int(v)=>v.parse::<f64>().unwrap_or(f64::NAN),Expr::Float(v,_)=>v.parse::<f64>().unwrap_or(f64::NAN),_=>unreachable!()};
        if !ticks.is_finite() || !(0.0..=182.0).contains(&ticks) {return Err(format!("line {}: Tone duration literal requires finite0..182ticks in this increment",n));}
        return Ok(Ty::Dyn);
    }
    if super::builtin_names::is_ft_sleep(id) {
        if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || MACRO_CONTEXT.with(|v| v.get()) {
            return Err(format!("line {}: ft_Sleep requires native Linux without threads or macros", n));
        }
        let [seconds] = args.as_slice() else {
            return Err(format!("line {}: ft_Sleep expects one duration and no initial clock argument", n));
        };
        let ty = type_expr(seconds, env, sigs, n)?;
        let parsed_text = ty == Ty::Dyn && matches!(seconds, Expr::Call(id, args)
            if is_builtin(id, "val") && args.len() == 1 && !super::EXTERNS.with(|names| names.borrow().contains(id)));
        if !parsed_text && !matches!(ty, Ty::I64 | Ty::F64 | Ty::NumLocal) {
            return Err(format!("line {}: ft_Sleep expects a checked number or Val duration", n));
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_idlesleep") {
        // hb_idleSleep([nSeconds]) (oracle-measured): negative is a
        // no-op, zero serves the idle queue once (no idle tasks in
        // this runtime, so an immediate return), positive sleeps.
        // Returns NIL. Dyn args follow hb_parnd: numeric payloads
        // convert, NIL/other tags default to 0.
        if args.len() > 1 { return Err(format!("line {}: `hb_idleSleep` takes at most one numeric argument in this increment",n)); }
        if let Some(a) = args.first() {
            if !matches!(type_expr(a,env,sigs,n)?, Ty::I64 | Ty::F64 | Ty::NumLocal | Ty::Dyn) {
                return Err(format!("line {}: `hb_idleSleep` expects a numeric argument",n));
            }
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "mod") {
        if args.len()!=2 { return Err(format!("line {}: `Mod` takes two numeric arguments in this increment",n)); }
        for a in args {
            if !matches!(dyn_num_arg_ty(a,env,sigs,n)?, Ty::I64 | Ty::F64 | Ty::NumLocal | Ty::Dyn) {
                return Err(format!("line {}: `Mod` expects numeric arguments",n));
            }
        }
        return Ok(Ty::F64);
    }
    if is_builtin(id, "int") {
        // Int(n) (issue #1): truncation toward zero; i64 is the
        // identity, f64 converts (no named probe for the f64 case). Dyn is the named
        // limit (a NIL payload would be a Harbour dialog).
        if args.len()!=1 { return Err(format!("line {}: `Int` takes exactly one argument in this increment",n)); }
        return match dyn_num_arg_ty(&args[0],env,sigs,n)? {
            Ty::I64 | Ty::NumLocal => Ok(Ty::I64),
            Ty::F64 | Ty::Dyn => Ok(Ty::I64),
            t => Err(format!("line {}: `Int` takes a numeric value, got {}", n, ty_name(t))),
        };
    }
    if is_builtin(id, "abs") {
        // Abs(n) (issue #1): the type is preserved (i64/f64 pair
        // conventions, NumLocal included).
        if args.len()!=1 { return Err(format!("line {}: `Abs` takes exactly one argument in this increment",n)); }
        return match dyn_num_arg_ty(&args[0],env,sigs,n)? {
            t @ (Ty::I64 | Ty::F64 | Ty::NumLocal | Ty::Dyn) => Ok(t),
            t => Err(format!("line {}: `Abs` takes a numeric value, got {}", n, ty_name(t))),
        };
    }
    // Str/hb_ntos (achoice piece; oracles str-probes s1-s5): integer
    // to decimal text. Width/default/asterisk rules are oracle-pinned
    // in the runtime helpers; decimals stay out (no float formatting
    // semantics assumed - a float argument keeps a named rejection).
    if is_builtin(id,"str") {
        // Str(n [, width [, dec]]): integer n without dec keeps the
        // exact integer field; a float n or an explicit dec goes
        // through hbc_str_f64 (Harbour Str() sizing, docs/
        // STR-DECIMALS-2026-11-15.md).
        if args.len()<1 || args.len()>3 { return Err(format!("line {}: `str` takes 1 to 3 arguments in this increment",n)); }
        check_str_num_args::check_str_num_args(id,args,env,sigs,n)?;
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_ntos") {
        if args.len()!=1 { return Err(format!("line {}: `hb_ntos` takes one argument in this increment",n)); }
        let ta = type_expr(&args[0],env,sigs,n)?;
        // ains piece 1b step (c): a Dyn argument (an array/view
        // cell) converts through the verified tag-0 guard
        // hbc_dyn_to_i64; any other tag at runtime is the clean
        // registered type error, never a crash. The cell stays
        // borrowed - never freed here.
        // Clean-room Round increment: floats admitted (Show() column 1
        // renders the trimmed Str() image); Dyn dispatches on the
        // payload kind at runtime.
        if !matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn) {
            return Err(format!("line {}: `hb_ntos` expects a numeric argument in this increment",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_cstr") {
        // hb_CStr(x): strings pass through, numbers render the Str()
        // default image (the oracle's raw columns), a Dyn dispatches
        // on the payload kind. Other static types: named rejection.
        if args.len()!=1 { return Err(format!("line {}: `hb_cstr` takes one argument in this increment",n)); }
        let ta = type_expr(&args[0],env,sigs,n)?;
        if !matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::Date) {
            return Err(format!("line {}: `hb_cstr` expects a string, date or numeric argument in this increment",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"substr") && (2..=3).contains(&args.len()) && (matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) || matches!(&args[0],Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue"))) {
        if !PCOUNT_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: Dyn SubStr requires ordinary Linux or Windows without threads or macros in this increment",n));}
        if type_expr(&args[0],env,sigs,n)?!=Ty::Dyn {return Err(format!("line {}: Dyn SubStr source changed type during checking",n));}
        apply_moves(&args[0],env,sigs,false);
        for a in &args[1..] {if type_expr(a,env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: Dyn SubStr position/length must be typed integers in this increment",n));}apply_moves(a,env,sigs,false);}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"substr") {
        if !(2..=3).contains(&args.len()) { return Err(format!("line {}: `substr` takes 2 or 3 arguments in this increment",n)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `substr` expects a string as its first argument",n));
        }
        let mut float_bound = false;
        let mut dyn_bound = false;
        for a in &args[1..] {
            match type_expr(a,env,sigs,n)? {
                Ty::I64 => {},
                Ty::F64 => float_bound = true,
                Ty::Dyn => dyn_bound = true,
                _ => return Err(format!("line {}: `substr` expects integer position/length in this increment",n)),
            }
        }
        if float_bound && (dyn_bound || !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get())) {
            return Err(format!("line {}: F64 SubStr position/length requires typed bounds on ordinary Linux without threads or macros",n));
        }
        if float_bound && !matches!(&args[0], Expr::Str(_))
            && args[1..].iter().any(|a| !matches!(a, Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Var(_))) {
            return Err(format!("line {}: F64 SubStr with a nonliteral source requires literal or variable bounds",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"padr") {
        if args.len()!=2 { return Err(format!("line {}: `padr` takes 2 arguments in this increment",n)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `padr` expects a string as its first argument",n));
        }
        if !matches!(type_expr(&args[1],env,sigs,n)?,Ty::I64|Ty::Dyn) {
            return Err(format!("line {}: `padr` expects an integer width",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"date") {
        if !args.is_empty() { return Err(format!("line {}: `date` takes no arguments",n)); }
        return Ok(Ty::Date);
    }
    if is_builtin(id,"errorlevel") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: ErrorLevel requires ordinary Linux without macros",n));}
        if args.len()>1 {return Err(format!("line {}: ErrorLevel takes zero or one i64 argument in this increment",n));}
        if args.len()==1 && type_expr(&args[0],env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: ErrorLevel setter requires i64 in this increment",n));}
        ERRORLEVEL_USED.with(|v|v.set(true));return Ok(Ty::I64);
    }
    if is_builtin(id,"hb_milliseconds") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_MilliSeconds requires ordinary Linux without threads or macros in this increment",n));}
        if !args.is_empty() {return Err(format!("line {}: hb_MilliSeconds currently supports no arguments; ignored argument effects are outside this increment",n));}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"seconds") {
        if !args.is_empty() { return Err(format!("line {}: `seconds` takes no arguments",n)); }
        return Ok(Ty::F64);
    }
    if is_builtin(id,"time") {
        if !args.is_empty() { return Err(format!("line {}: `time` takes no arguments",n)); }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"descend") {
        if args.len()!=1 { return Err(format!("line {}: `Descend` takes one argument in this increment",n)); }
        match type_expr(&args[0],env,sigs,n)? {
            Ty::Str | Ty::StrOwn => return Ok(Ty::StrOwn),
            Ty::Date => return Ok(Ty::I64),
            Ty::Bool => return Ok(Ty::Bool),
            Ty::I64 | Ty::F64 => return Ok(Ty::F64),
            other => return Err(format!("line {}: `Descend` takes a string, date, logical or number in this increment ({})", n, ty_name(other))),
        }
    }
    if is_builtin(id,"hb_atokens") {
        // Clean-room hb_ATokens, behaviour fitted from the
        // black-box oracle spec only (atokens-oracle-spec):
        // - any arity and any static argument types are admitted;
        //   every argument is fully checked, so an unknown call
        //   or a builtin with a bad arity stays the generic
        //   checker's named error, never a downstream panic.
        // - no argument, or a first argument of non-string static
        //   type, is the catchable runtime "Argument error"
        //   (C_1600-C_1636, D_1641), not a compile error.
        // - separator: a string (multi-byte, empties kept; an
        //   EMPTY separator string falls back to the default,
        //   A_0066-A_0070), logical .T. (single whole-string
        //   token, C_1607/C_1637/C_1638) or anything else (NIL,
        //   .F., numbers, dates, arrays, blocks: the default
        //   space separator with empty tokens dropped).
        // - lSkip/lDQOnly: logical arguments gate quote-skipping;
        //   any other static type counts as .F. (UNVERIFIED -
        //   the oracle exercises only logicals there).
        // - extras beyond the fourth argument are EVALUATED for
        //   their effects and ignored (D_1642/D_1643; the oracle
        //   cannot distinguish evaluation of extras - chosen
        //   model, matching the Round increment).
        // - Dyn/NumLocal arguments other than a NIL literal are
        //   a named rejection of this increment (the oracle
        //   exercises static types only; Harbour's dynamic
        //   dispatch is UNVERIFIED here). Array/hash literal
        //   arguments are admitted element-wise.
        // Codegen asserts the same classifier.
        for a in args.iter() {
            if let Some(gap) = val_lowering_gap(a, &|nm: &str| env.iter().any(|l| l.name == nm && matches!(l.ty, Ty::Arr(_)))) {
                return Err(format!("line {}: `hb_ATokens` with {} is not covered in this increment (no expression lowering; outside the oracle; Harbour's runtime behaviour for this shape is UNVERIFIED here)", n, gap));
            }
        }
        let borrowed_iterator = args.len()==2 && matches!(&args[1],Expr::Str(_))
            && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())
            && matches!(&args[0],Expr::Var(id) if env.iter().rev().any(|v|v.name==*id && v.ty==Ty::Dyn && v.ro));
        let mut borrowed: Vec<Option<String>> = vec![None; args.len()];
        let mut owned_tmp: Vec<bool> = vec![false; args.len()];
        for (i, a) in args.iter().enumerate() {
            match a {
                Expr::ArrLit(es) => { for e in es { type_expr(e, env, sigs, n)?; } }
                Expr::HashLit(kvs) => { for (k, v) in kvs { type_expr(k, env, sigs, n)?; type_expr(v, env, sigs, n)?; } }
                _ => {
                    let t = type_expr(a, env, sigs, n)?;
                    if matches!(t, Ty::Dyn | Ty::NumLocal) && !matches!(a, Expr::Nil) && !(i==0 && borrowed_iterator) {
                        return Err(format!("line {}: `hb_ATokens` with a dynamic argument is not covered in this increment", n));
                    }
                    if matches!(t, Ty::Str | Ty::StrOwn) {
                        if let Expr::Var(v) = a { borrowed[i] = Some(v.clone()); }
                        else if matches!(t, Ty::StrOwn) { owned_tmp[i] = true; }
                    }
                }
            }
        }
        // The codegen arm holds the string arguments' pointers in
        // stack slots until every argument has been evaluated, so:
        // - a borrowed string variable in the string or separator
        //   position must not be consumed or rebound by a LATER
        //   argument (hb_ATokens(s, Consume(s)) would otherwise
        //   call the helper on freed bytes);
        // - an OWNED string temporary in those positions stays
        //   live across the later arguments, so every later
        //   argument must be a non-raising form (a throw would
        //   leak the temporary - no unwind cleanup in this
        //   increment).
        for i in [0usize, 1usize] {
            if i < args.len() {
                if let Some(v) = &borrowed[i] {
                    if let Some((j, _)) = args[i + 1..].iter().enumerate().find(|(_, a)| arg_consumes_var(v, a)) {
                        return Err(format!("line {}: `hb_ATokens` argument {} may consume or rebind the borrowed string `{}` of argument {} (conservative aliasing limit - aliasing between arguments is outside this increment, and a pure observer such as Len(`{}`) trips it too; copy the string or bind it to another variable first)", n, i + 2 + j, v, i + 1, v));
                    }
                }
                if owned_tmp[i] && args[i + 1..].iter().any(|a| !val_quiet_arg(a, env) && !matches!(a,Expr::Call(id,aa) if is_builtin(id,"hb_eol") && aa.is_empty())) {
                    return Err(format!("line {}: `hb_ATokens` with an owned string temporary in argument {} followed by an argument that can raise is outside this increment (no unwind cleanup); bind the string to a variable first", n, i + 1));
                }
            }
        }
        return Ok(Ty::DArrS);
    }
    unreachable!("sqrtatokens builtin dispatcher guard")
}
