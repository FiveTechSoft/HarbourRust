// type_expr_bin_cmp, extracted from hbc.rs in round 222
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-221: the code moved verbatim, with NO dedent
// (the match sits at the same depth in this fn as in
// type_expr, so all 438 arm lines are byte-identical,
// including the 3 blank lines; the span carries no
// multiline-string continuations). The inverse check in
// move222.py compares 0 lines different, before writing
// hbc.rs. Second arm extraction from type_expr, the
// expression type checker: the Bin, Nil, ByRef, RefEval,
// FuncRef, Log, LNot, LAnd|LOr and Cmp arms (nine match
// arms, the LAnd arm covering two variants), the
// contiguous run after the Call arm, moved together. No
// arm carries a guard. A single or-pattern replacement
// arm where Bin stood; match order and exhaustiveness
// are preserved exactly (a handles guard would break
// exhaustiveness: the type_expr match has no wildcard
// arm, round-209 lesson). The span carries 71 return
// statements, 0 break and 1 continue. The returns are
// equivalent here because the match is the tail
// expression of type_expr and this fn returns the same
// Result, so a return from either fn delivers the same
// value to the same caller. The continue is internal to
// a for loop inside the Bin arm itself (the FD1
// Dyn-operand scan over the two sides), not to any
// enclosing fn loop, so it moves verbatim too -- unlike
// the cg_stmts Assign/AAdd arms, whose continue targets
// the dispatcher loop. Bin types the binary operators:
// the FD1 floaty-Dyn rejection scan, date arithmetic
// (date +/- days, date - date), mixed numeric LOCAL
// arithmetic, string + concatenation and string -
// trailing-space concatenation returning StrOwn, the
// Dyn+Dyn and Dyn/string runtime-dispatch routes, DBF
// decimal cell arithmetic, % and ^ as doubles, and the
// integer/float arithmetic tail with its named
// rejections. Nil types as Dyn. ByRef, RefEval and
// FuncRef are named errors outside their single valid
// positions (call argument, message receiver,
// hb_threadStart first argument). Log types as Bool.
// LNot and LAnd|LOr require logical (Bool or Dyn)
// operands and return Bool. Cmp types the comparisons:
// $ string containment, object == identity with named
// rejections for the other object operators, NIL
// comparisons, exact string ==, dynamic-array and hash
// reference identity, date and numeric ordering, and
// the mixed-type named rejections.
// FREE NAMES: types CmpOp, Expr, Local, Sig, Ty; fns
// dynplus_marked, fd1_data_read, mark_dynplus,
// mul_mixed_tys, ty_name, type_expr; sibling modules
// dyn_expr_owned, method_arrays, method_results,
// shared_local; thread-locals CURDIR_LINUX_NATIVE,
// DBF_USED, DECIMAL_LOCAL_PROFILE, FD1_FLOATY,
// FD1_PENDING, FD2_FLOAT_VARS, INT_ONLY_DATA,
// MACRO_CONTEXT. All resolve via super::.
// 16 closures capture only arm parameters and locals.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    dyn_expr_owned, dynplus_marked, fd1_data_read,
    mark_dynplus, method_arrays, method_results,
    mul_mixed_tys, shared_local, ty_name, type_expr,
    CmpOp, Expr, Local, Sig, Ty, CURDIR_LINUX_NATIVE,
    DBF_USED, DECIMAL_LOCAL_PROFILE, FD1_FLOATY,
    FD1_PENDING, FD2_FLOAT_VARS, INT_ONLY_DATA,
    MACRO_CONTEXT,
};

pub(crate) fn type_expr_bin_cmp(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    match e {
        Expr::Bin(op, a, b) => {

            if method_results::active() && (!method_arrays::active() || (dyn_expr_owned::dyn_expr_owned(a)&&!matches!(a.as_ref(),Expr::SelfGet(_))&&type_expr(a,env,sigs,n)?==Ty::Dyn) || (dyn_expr_owned::dyn_expr_owned(b)&&!matches!(b.as_ref(),Expr::SelfGet(_))&&type_expr(b,env,sigs,n)?==Ty::Dyn)) && (type_expr(a,env,sigs,n)?==Ty::Dyn || type_expr(b,env,sigs,n)?==Ty::Dyn){return Err(format!("line {}: B1 Dyn arithmetic/comparison is outside scope; inspect ValType or pass/store the result",n));}
            // `%` takes its operands as doubles by kind: an arithmetic operand with a Dyn side
            // takes the Dyn route so a float payload is combined by kind.
            if *op == '%' { mark_dynplus(a, env, sigs, n); mark_dynplus(b, env, sigs, n); }
            let ta = type_expr(a, env, sigs, n)?;
            let tb = type_expr(b, env, sigs, n)?;
            // FD1 (oracle tests/fd1): `Dyn op int` extracts an integer unless a Dyn-aware
            // consumer marked this node. A DATA read may hold a float at run time; Harbour
            // computes it by kind, this increment would die with a type error. Rejected by name.
            if matches!(*op, '+' | '-' | '*') && (ta == Ty::Dyn || tb == Ty::Dyn) && matches!(ta, Ty::Dyn | Ty::I64) && matches!(tb, Ty::Dyn | Ty::I64)
                && !dynplus_marked(e) {
                for (side, t) in [(a, ta), (b, tb)] {
                    if t != Ty::Dyn { continue; }
                    if fd1_data_read(side, env, sigs, n).is_none() && FD1_FLOATY.with(|v| v.get()) && (matches!(&**side, Expr::Call(id, _) if sigs.iter().any(|s| s.name == *id)) || matches!(&**side, Expr::Send(..)) || matches!(&**side, Expr::Var(v) if FD2_FLOAT_VARS.with(|f| f.borrow().contains(&v.to_lowercase())))) {
                        return Err(format!("line {}: `{}` on a Dyn value outside a Dyn-aware consumer is a covered LIMIT (FD1): the value can hold a float at run time and this increment would fail with a type error", n, op));
                    }
                    if let Some(nm) = fd1_data_read(side, env, sigs, n) {
                        if !INT_ONLY_DATA.with(|v| v.borrow().contains(&nm)) {
                            // decided after inference: only a member that really receives a
                            // non-integer store (or INIT) is rejected (see fd1_final_check)
                            FD1_PENDING.with(|v| { let mut v = v.borrow_mut(); if !v.iter().any(|x| x.0 == n && x.1 == *op && x.2 == nm) { v.push((n, *op, nm)); } });
                        }
                    }
                }
            }
            if ta==Ty::Date || tb==Ty::Date {
                // Date arithmetic (issue #1 "sumar fechas"): date + days
                // and date - days keep the date; date - date is the
                // integer day distance. The packed scalar converts to a
                // day number and back (civil calendar, Howard Hinnant's
                // days_from_civil / civil_from_days); a zero (empty) date
                // stays empty through + and - of days, like Harbour's
                // unassigned-date behavior in this subset.
                if *op=='+' && ta==Ty::Date && tb==Ty::I64 { return Ok(Ty::Date); }
                if *op=='+' && tb==Ty::Date && ta==Ty::I64 { return Ok(Ty::Date); }
                if *op=='-' && ta==Ty::Date && tb==Ty::I64 { return Ok(Ty::Date); }
                if *op=='-' && ta==Ty::Date && tb==Ty::Date { return Ok(Ty::I64); }
                return Err(format!("line {}: date arithmetic is limited to date +/- integer days and date - date in this increment",n));
            }
            if ta==Ty::NumLocal || tb==Ty::NumLocal {
                if !matches!(ta,Ty::I64|Ty::F64|Ty::NumLocal)||!matches!(tb,Ty::I64|Ty::F64|Ty::NumLocal)||!matches!(op,'+'|'-'|'*'|'/') {
                    return Err(format!("line {}: mixed numeric LOCAL arithmetic supports numeric +,-,*,/ only",n));
                }
                return Ok(if *op=='/'||ta==Ty::F64||tb==Ty::F64{Ty::F64}else{Ty::NumLocal});
            }

            // String `+` concatenation (oracle hk215): both operands
            // strings, result a fresh owned buffer copying both - Harbour
            // value semantics, variables keep their own copies.
            if *op == '+' && matches!(ta, Ty::Str | Ty::StrOwn) && matches!(tb, Ty::Str | Ty::StrOwn) {
                return Ok(Ty::StrOwn);
            }
            // String `-` (oracle x1/x2/x3): Harbour concatenates moving the
            // trailing spaces of the LEFT operand to the end of the result
            // ("abc " - "d" is "abcd "); the length is len(a)+len(b). The
            // result is a fresh owned string, like the `+` concat.
            if *op == '-' && matches!(ta, Ty::Str | Ty::StrOwn) && matches!(tb, Ty::Str | Ty::StrOwn) {
                return Ok(Ty::StrOwn);
            }
            // Bounded runtime string concatenation: one statically string
            // operand fixes the result as StrOwn; only string Dyn payloads
            // (kinds 2/4) are valid.
            // Dyn+Dyn with '+' and no DBF: runtime dispatch. Two string
            // payloads concatenate, two integer payloads add; the static
            // result is a Dyn cell (owned for strings).
            if ((matches!(*op, '+' | '-' | '*') && ta == Ty::Dyn && tb == Ty::Dyn) || mul_mixed_tys(*op, ta, tb)) && !DBF_USED.with(|v| v.get()) && dynplus_marked(e) {
                return Ok(Ty::Dyn);
            }
            if *op == '+' && ((ta == Ty::Dyn && matches!(tb, Ty::Str | Ty::StrOwn)) || (tb == Ty::Dyn && matches!(ta, Ty::Str | Ty::StrOwn))) {
                return Ok(Ty::StrOwn);
            }
            // Dyn operands are extracted at runtime: a NIL payload is a
            // clean type error (Harbour's interactive dialog is the
            // registered failure-mode difference, same condition).
            // D3 DBF decimal arithmetic: with DBF active, +,-,*,/ with a
            // Dyn operand over numeric mixes (I64/F64/Dyn) is computed by
            // the runtime cell arithmetic (hrdbf_app_arith): integer fast
            // path preserved, decimal/double widening with Harbour dec
            // rules (max for +,-, sum for *, SET DECIMALS = 2 for /);
            // the static result is a Dyn cell. Without DBF the
            // integer-only extraction for +,-,* below is unchanged; division
            // has a separate by-kind double path outside DBF.
            if matches!(*op, '+' | '-' | '*' | '/' | '%' | '^')
                && (ta == Ty::Dyn || tb == Ty::Dyn)
                && matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn)
                && matches!(tb, Ty::I64 | Ty::F64 | Ty::Dyn)
                && DBF_USED.with(|v| v.get())
            {
                // D5: `%` and `^` join the DBF decimal arithmetic (both
                // always widen to double, dec = SET DECIMALS = 2;
                // oracle test7). Without DBF the existing `%`/`^` arms
                // below are unchanged (static extraction via
                // cg_f64_operand, with the D5 payload fix).
                return Ok(Ty::Dyn);
            }
            // `%` (oracles hk340-hk348): any numeric mix
            // produces a DOUBLE with dec = SET DECIMALS at runtime
            // (observed in hk340-hk348: hk348 shows variable int%int printing
            // 1.00; the other operand mixes are not covered by a capture), so the static type is F64; only literal int%int
            // folds to a LONG at parse (hk340). A zero divisor yields
            // integer-image 0 (hk343/hk344). Dyn payloads extract to
            // i64 first, exactly like +,-,* (NIL payload -> clean type
            // error; Harbour's dialog is the registered difference).
            if *op == '%' {
                if !matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn) || !matches!(tb, Ty::I64 | Ty::F64 | Ty::Dyn) {
                    return Err(format!("line {}: `%` needs numeric operands (strings, logicals and arrays are a Harbour type error, EG_ARG 1085)", n));
                }
                return Ok(Ty::F64);
            }
            if *op == '^' {
                // Power: pow() on the (double) reads of both
                // operands, result ALWAYS a double with dec = SET(2)
                // (oracles hk350-hk354; non-numeric -> EG_ARG 1088).
                // Dyn payloads extract to i64 exactly like % (pow on
                // integral doubles is exact - no truncation divergence
                // like Dyn division).
                if !matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn) || !matches!(tb, Ty::I64 | Ty::F64 | Ty::Dyn) {
                    return Err(format!("line {}: `^` needs numeric operands (strings, logicals and arrays are a Harbour type error, EG_ARG 1088)", n));
                }
                return Ok(Ty::F64);
            }
            if *op == '/' && ta == Ty::I64 && tb == Ty::I64 {
                // Division: every numeric division produces a double
                // with dec = SET DECIMALS (oracle hk292); literal-only
                // division folded at parse (oracle hk291).
                return Ok(Ty::F64);
            }
            if *op == '/' && (matches!(ta, Ty::Dyn) || matches!(tb, Ty::Dyn)) {
                // Division always divides as doubles, so a Dyn operand
                // unpacks BY KIND at runtime (oracles pD1-pD6): int tags
                // convert, a kind-5 float payload unpacks through
                // hbc_float_unpack, and a NIL/string/logical payload is
                // Harbour's BASE/1084 "Argument error: /" - routed to the
                // division-specific description failure mode (clean exit 1,
                // no dialog). Catch exposes a description string, not an Error
                // object. A zero divisor is
                // EG_ZERODIV through hbc_div0_error, like any division.
                // The static result is F64 with dec = SET DECIMALS = 2,
                // identical to a typed division (oracle hk292).
                if !matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn | Ty::NumLocal) || !matches!(tb, Ty::I64 | Ty::F64 | Ty::Dyn | Ty::NumLocal) {
                    return Err(format!("line {}: `/` needs numeric operands (strings, logicals and arrays are a Harbour type error, EG_ARG 1084)", n));
                }
                return Ok(Ty::F64);
            }
            if ta == Ty::F64 || tb == Ty::F64 {
                // Float arithmetic on values (oracles hk279/hk292/hk296:
                // +,- keep dec = max; * sums the decs; / takes SET
                // DECIMALS = 2; integer operands promote with dec 0).
                // Mixed float/string, float/logical, float/array and
                // float/Dyn stay Harbour type errors (BASE/1081+).
                if matches!(ta, Ty::Dyn) || matches!(tb, Ty::Dyn) {
                    // Covered LIMIT for +,-,* (not a Harbour error):
                    // Harbour runs a float op with a number-holding Dyn
                    // fine, and this PoC's Dyn does carry float payloads
                    // (S5), but only `/` unpacks a Dyn operand by kind
                    // (D-I2); +,-,* still extract to i64, so a float
                    // payload would silently truncate. Rejected by name
                    // instead (63zc).
                    return Err(format!("line {}: arithmetic between a NIL-able (Dyn) value and a float is a covered LIMIT of this increment (Harbour runs it when the Dyn holds a number; +,-,* on a Dyn float payload are not unpacked by kind yet - registered divergence, no silent truncation)", n));
                }
                if !matches!(ta, Ty::I64 | Ty::F64) || !matches!(tb, Ty::I64 | Ty::F64) {
                    return Err(format!("line {}: arithmetic needs numeric operands (float mixed with strings, logicals or arrays is a Harbour type error)", n));
                }
                return Ok(Ty::F64);
            }
            if !matches!(ta, Ty::I64 | Ty::Dyn) || !matches!(tb, Ty::I64 | Ty::Dyn) {
                return Err(format!("line {}: arithmetic requires integers", n));
            }
            Ok(Ty::I64)
        }
        Expr::Nil => Ok(Ty::Dyn),
        Expr::ByRef(_) => Err(format!("line {}: `@` is only valid directly as a call argument (hk221)", n)),
        // Unreachable by parsing (`(@x)` is produced only before `:` and
        // the Send arm intercepts it); kept as a named error, fail-closed.
        Expr::RefEval(_) => Err(format!("line {}: `(@x)` is only valid as a message receiver in this increment", n)),
        Expr::FuncRef(_) => Err(format!("line {}: `@f()` function references are only valid as hb_threadStart's first argument in this increment", n)),
        Expr::Log(_) => Ok(Ty::Bool),
        Expr::LNot(a) => {
            if method_results::active() && dyn_expr_owned::dyn_expr_owned(a) && type_expr(a,env,sigs,n)?==Ty::Dyn{return Err(format!("line {}: B1 owned Dyn logical operand is outside scope",n));}
            if !matches!(type_expr(a, env, sigs, n)?, Ty::Bool | Ty::Dyn) {
                return Err(format!("line {}: `.NOT.` needs a logical operand (hk197)", n));
            }
            Ok(Ty::Bool)
        }
        Expr::LAnd(a, b) | Expr::LOr(a, b) => {
            if method_results::active() && ((dyn_expr_owned::dyn_expr_owned(a)&&type_expr(a,env,sigs,n)?==Ty::Dyn)||(dyn_expr_owned::dyn_expr_owned(b)&&type_expr(b,env,sigs,n)?==Ty::Dyn)){return Err(format!("line {}: B1 owned Dyn logical operands are outside scope",n));}
            if !matches!(type_expr(a, env, sigs, n)?, Ty::Bool | Ty::Dyn) || !matches!(type_expr(b, env, sigs, n)?, Ty::Bool | Ty::Dyn) {
                return Err(format!("line {}: `.AND.`/`.OR.` need logical operands (hk197/hk198)", n));
            }
            Ok(Ty::Bool)
        }
        Expr::Cmp(op, a, b) => {
            if method_results::active() && (!method_arrays::active() || (dyn_expr_owned::dyn_expr_owned(a)&&!matches!(a.as_ref(),Expr::SelfGet(_))&&type_expr(a,env,sigs,n)?==Ty::Dyn) || (dyn_expr_owned::dyn_expr_owned(b)&&!matches!(b.as_ref(),Expr::SelfGet(_))&&type_expr(b,env,sigs,n)?==Ty::Dyn)) && (type_expr(a,env,sigs,n)?==Ty::Dyn || type_expr(b,env,sigs,n)?==Ty::Dyn){return Err(format!("line {}: B1 Dyn arithmetic/comparison is outside scope; inspect ValType or pass/store the result",n));}

            // `$` containment (oracle hk341): string-in-string only in
            // this increment - case-sensitive byte scan; an empty or
            // longer-than-haystack needle is .F. (measured). Array
            // membership `$` stays out (registered).
            if matches!(op, CmpOp::Contains) {
                let ta = type_expr(a, env, sigs, n)?;
                let tb = type_expr(b, env, sigs, n)?;
                if matches!(ta, Ty::Str | Ty::StrOwn) && matches!(tb, Ty::Str | Ty::StrOwn) {
                    return Ok(Ty::Bool);
                }
                if ta==Ty::Str && tb==Ty::Dyn && matches!(a.as_ref(),Expr::Str(_)) && matches!(b.as_ref(),Expr::Var(_)) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) && !shared_local::active(){return Ok(Ty::Bool);}
                return Err(format!("line {}: containment `$` is measured for string-in-string only (oracle hk341); array membership is not in this increment", n));
            }
            // Objects (cl7/cl19): `==` is pointer identity. `!=`/`#` is a
            // named rejection (Harbour raises the BASE/1072 dialog,
            // registered acceptance from spike 1); `=` and orderings are
            // unmeasured on objects and rejected by name. Object-vs-scalar
            // (NIL included) is likewise a named rejection in this
            // increment. Calls can consume string arguments while typing.
            // Keep those effects on object paths (which return here), but
            // roll back speculative moves before the scalar pass below.
            {
                let before: Vec<bool> = env.iter().map(|v| v.moved).collect();
                let ta = type_expr(a, env, sigs, n);
                let tb = type_expr(b, env, sigs, n);
                if let (Ok(ta), Ok(tb)) = (ta, tb) {
                    let aobj = matches!(ta, Ty::Obj(_));
                    let bobj = matches!(tb, Ty::Obj(_));
                    if aobj && bobj {
                        return match op {
                            CmpOp::EqEq => Ok(Ty::Bool),
                            CmpOp::Ne => Err(format!("line {}: `!=`/`#` on objects is not in this increment (Harbour raises BASE/1072)", n)),
                            _ => Err(format!("line {}: this comparison is not measured for objects in this increment (`==` identity only)", n)),
                        };
                    }
                    if aobj != bobj {
                        return Err(format!("line {}: comparing an object with {} is not in this increment", n, ty_name(if aobj { tb } else { ta })));
                    }
                }
                for (local, moved) in env.iter_mut().zip(before) { local.moved = moved; }
            }
            // A grown casilla of an array of arrays compares against NIL
            // with `=` / `#` (oracle n4): the borrow reads the child
            // pointer, it never extracts the subarray. A real empty child
            // ({}) owns a block and is NOT NIL.
            if matches!(op, CmpOp::EqEq) {
                // NIL first: the other side may be a casilla read that
                // type_expr rejects by value (hk129), so classify before
                // computing both types.
                if matches!(&**a, Expr::Nil) || matches!(&**b, Expr::Nil) {
                    let other = if matches!(&**a, Expr::Nil) { &**b } else { &**a };
                    if let Expr::Index(v, ie) = other {
                        if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::DArr2 | Ty::DArr3)) {
                            if type_expr(ie, env, sigs, n)? != Ty::I64 {
                                return Err(format!("line {}: array index must be an integer in this increment", n));
                            }
                            return Ok(Ty::Bool);
                        }
                    }
                    let tother = type_expr(other, env, sigs, n)?;
                    if matches!(tother, Ty::Str | Ty::StrOwn | Ty::I64 | Ty::Dyn | Ty::Date) { return Ok(Ty::Bool); }
                    return Err(format!("line {}: `==` against NIL is measured only for numbers, strings, dates, NIL and dynamic casillas (hk128/hk129)", n));
                }
                let ta = type_expr(a, env, sigs, n)?;
                let tb = type_expr(b, env, sigs, n)?;
                if ta==Ty::Date || tb==Ty::Date {
                    if ta==tb { return Ok(Ty::Bool); }
                    // TYPES-6: Date against a Dyn casilla dispatches at runtime (a
                    // timestamp payload answers .F. for `==`, a date payload compares).
                    if ta==Ty::Dyn || tb==Ty::Dyn { return Ok(Ty::Bool); }
                    return Err(format!("line {}: dates compare only with other dates in this increment",n));
                }
                // `==` measured so far. Between integers (hk124: 1==1
                // .T., 1==2 .F.). Between two one-level DYNAMIC array
                // VARIABLES as reference identity (hk126: a==a .T.,
                // a==b .F. even with equal contents - the frame slot
                // holds the heap pointer and that pointer is the
                // identity). Static arrays stay rejected: Harbour
                // compares references while our static arrays are
                // copied into the frame (D5/D7 family), so an element
                // compare would answer .T. where Harbour answers .F.
                if matches!(ta, Ty::I64 | Ty::F64 | Ty::NumLocal) && matches!(tb, Ty::I64 | Ty::F64 | Ty::NumLocal) { return Ok(Ty::Bool); } // numeric `==` compares values like `=` (hk124; floats hk296)
                if ta == Ty::Bool && tb == Ty::Bool { return Ok(Ty::Bool); } // hk202: t == t is .T.
                // NIL handled above (hk128/hk129): identity and equality
                // coincide where NIL is one side; same codegen as `=`.
                // Strings: `==` is the EXACT comparison (hk124: "a"=="a"
                // .T., "a"=="a " .F., "a "=="a" .F.) - not the prefix
                // rule of `=`. Codegen calls hbc_str_xeq.
                if matches!(ta, Ty::Str | Ty::StrOwn) && matches!(tb, Ty::Str | Ty::StrOwn) {
                    return Ok(Ty::Bool);
                }
                if matches!(ta, Ty::DArr | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::Hash) && ta == tb
                    && matches!(&**a, Expr::Var(_)) && matches!(&**b, Expr::Var(_)) {
                    // hk130: nested dynamic arrays answer identity too
                    // (a==a .T., a==b .F.). The frame slot's first qword
                    // is the heap pointer - the identity - at every depth.
                    // hk134: hash variables answer identity the same way
                    // (h==h .T., h==k .F. even with equal contents).
                    return Ok(Ty::Bool);
                }
                // Dynamic casillas (hk132/hk133/hk138/hk140): `==`
                // between two casillas, or between a casilla and a
                // string/integer/logical, dispatches on the runtime tag -
                // string x string is the EXACT byte compare, number x
                // number the value compare, NIL x NIL .T., NIL x
                // payload .F. Mixed number x string raises Harbour's
                // BASE/1070 (hk139/hk139b/hk139c: dialog that hangs
                // headless) - a clean named exit 1 here, registered
                // failure mode, not exact equivalence.
                if (matches!(ta, Ty::Dyn) || matches!(tb, Ty::Dyn))
                    && matches!(ta, Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::I64 | Ty::F64 | Ty::Bool)
                    && matches!(tb, Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::I64 | Ty::F64 | Ty::Bool) {
                    return Ok(Ty::Bool);
                }
                // Codeblocks stay rejected: Harbour's identity is per
                // EVALUATION (hk131: x==x .T., x==y .F. between literals;
                // hk136: make()==make() .F. for the same literal returned
                // twice; hk137: the same literal assigned in two loop
                // iterations is .F.) while our slot holds a per-literal
                // STATIC pointer, which would answer .T. where Harbour
                // says .F. A truthful rejection beats fake compatibility.
                return Err(format!("line {}: `==` is measured only between two integers, between two strings, between two one-level dynamic array variables and against NIL in this increment (hk124/hk126/hk128/hk129); static arrays, codeblocks (identity is per evaluation - hk131/hk136/hk137 - and our slot is per literal) and non-NIL Dyn payloads keep their named rejections (object identity oracles cl7/cl19 stay class-gated)", n));
            }
            if matches!(op, CmpOp::Eq | CmpOp::Ne) {
                let cas = |e: &Expr| matches!(e, Expr::Index(v, _) if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::DArr2 | Ty::DArr3)));
                let idx = if cas(a) && matches!(**b, Expr::Nil) {
                    if let Expr::Index(_, ie) = &**a { Some(ie) } else { None }
                } else if cas(b) && matches!(**a, Expr::Nil) {
                    if let Expr::Index(_, ie) = &**b { Some(ie) } else { None }
                } else { None };
                if let Some(ie) = idx {
                    if type_expr(ie, env, sigs, n)? != Ty::I64 {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    return Ok(Ty::Bool);
                }
            }
            let ta = type_expr(a, env, sigs, n)?;
            let tb = type_expr(b, env, sigs, n)?;
            if ta==Ty::Date || tb==Ty::Date {
                if ta==tb && *op!=CmpOp::Contains { return Ok(Ty::Bool); }
                // TYPES-6: Date against a Dyn casilla dispatches at runtime; a
                // timestamp payload compares by DAY (oracle c3/c4/c6).
                if (ta==Ty::Dyn || tb==Ty::Dyn) && *op!=CmpOp::Contains { return Ok(Ty::Bool); }
                return Err(format!("line {}: dates compare only with other dates in this increment",n));
            }
            // NIL against a string: Harbour answers .F. for `=` (probe n1:
            // "" == NIL is .F., no error). Only `=` / `#` are accepted;
            // ordering NIL is a Harbour runtime error (no headless oracle).
            // Ordering a NIL literal is a Harbour type error (no headless
            // oracle): reject it at compile time. A NIL held in a variable
            // still compares numerically - the documented sentinel cost.
            if (matches!(**a, Expr::Nil) || matches!(**b, Expr::Nil)) && !matches!(op, CmpOp::Eq | CmpOp::Ne) {
                return Err(format!("line {}: NIL only compares with `=` or `#` in this PoC (Harbour raises a type error on ordering NIL)", n));
            }
            let nil_str = (matches!(**a, Expr::Nil) && matches!(tb, Ty::Str | Ty::StrOwn)) || (matches!(**b, Expr::Nil) && matches!(ta, Ty::Str | Ty::StrOwn));
            if nil_str {
                return Ok(Ty::Bool);
            }
            if let Ty::Arr(_) = ta {
                return Err(format!("line {}: arrays do not compare in this increment", n));
            }
            if let Ty::Arr(_) = tb {
                return Err(format!("line {}: arrays do not compare in this increment", n));
            }
            if let Ty::Block(..) = ta {
                return Err(format!("line {}: codeblocks do not compare in this increment", n));
            }
            if ta == Ty::DArr || tb == Ty::DArr {
                return Err(format!("line {}: dynamic arrays do not compare in this increment", n));
            }
            if let Ty::Block(..) = tb {
                return Err(format!("line {}: codeblocks do not compare in this increment", n));
            }
            if ta == Ty::I64 && tb == Ty::I64 {
                return Ok(Ty::Bool);
            }
            if matches!(ta, Ty::I64 | Ty::F64 | Ty::NumLocal) && matches!(tb, Ty::I64 | Ty::F64 | Ty::NumLocal) {
                // Float comparisons: plain IEEE double compare with
                // integer operands converted (oracles hk280/hk296/hk300).
                return Ok(Ty::Bool);
            }
            if ta == Ty::Bool && tb == Ty::Bool && matches!(op, CmpOp::Eq | CmpOp::Ne) {
                // hk202: .T. = .T. is .T., .T. <> .F. is .T.
                return Ok(Ty::Bool);
            }
            if (ta == Ty::Bool || tb == Ty::Bool) && ta != Ty::Dyn && tb != Ty::Dyn {
                // hk202: `.T. = 1` raises Harbour's BASE/1071 argument
                // error at runtime; ordering logicals is unmeasured. A
                // compile-time rejection in both cases (a Dyn operand is
                // dispatched at runtime instead, below).
                return Err(format!("line {}: logicals compare only with another logical under `=`/`#`/`==` (hk202); mixed logical/number raises Harbour's BASE/1071 and stays a compile-time rejection here", n));
            }
            if matches!(ta, Ty::Str | Ty::StrOwn) && matches!(tb, Ty::Str | Ty::StrOwn) {
                // Comparison BORROWS both operands (nothing is moved).
                // Ordering is byte-wise (memcmp-like): no collation.
                let _ = op;
                return Ok(Ty::Bool);
            }
            // Dyn against a Dyn: tag dispatch at runtime (nil = nil is
            // .T.; nil against a payload is .F. under `=` - n1-n3, both
            // directions against string casillas too - hk147; two string
            // casillas compare by content with the prefix rule - hk145;
            // string against integer is a clean named exit 1 mirroring
            // Harbour's BASE/1071 - hk146, registered failure mode).
            if matches!(ta, Ty::Dyn | Ty::I64) && matches!(tb, Ty::Dyn | Ty::I64) {
                return Ok(Ty::Bool);
            }
            if (ta == Ty::Dyn && tb == Ty::Bool) || (ta == Ty::Bool && tb == Ty::Dyn) {
                return Ok(Ty::Bool);
            }
            // Dyn against a string: runtime dispatch on the Dyn tag.
            // `=`/`#`: xBase prefix rule over the right operand's length
            // (hk33/hk37); a NIL casilla is .F./.T. (hk35); a numeric
            // casilla is a clean named exit 1 (hk34/hk38). Ordering:
            // byte-wise over the right operand's length for string
            // casillas (hk36/hk39/hk40/hk43/hk51); NIL or numeric
            // casillas are a clean named exit 1 mirroring Harbour's
            // BASE/1073-1076 error condition (hk41/hk42/hk44-hk50,
            // dialogs that hang headless) - registered failure modes,
            // not exact equivalence.
            if (ta == Ty::Dyn && matches!(tb, Ty::Str | Ty::StrOwn)) || (matches!(ta, Ty::Str | Ty::StrOwn) && tb == Ty::Dyn) {
                return Ok(Ty::Bool);
            }
            if (ta == Ty::Dyn && tb == Ty::F64) || (ta == Ty::F64 && tb == Ty::Dyn) {
                // D4 DBF decimal comparisons: with DBF active a Dyn
                // operand against a float compares BY VALUE at runtime
                // through the hooked helpers (hrdbf_app_equal/compare
                // widen numerics via hrv_equal/hrv_compare; oracle test6,
                // 20/20). Dyn x I64 and Dyn x Dyn already pass above.
                if DBF_USED.with(|v| v.get()) {
                    return Ok(Ty::Bool);
                }
                // Outside DBF a Dyn against a static float compares through the numeric float arm of the Dyn compare helpers
                // (a float or integer payload by value; NIL and strings keep their errors).
                return Ok(Ty::Bool);
            }
            if ta != tb {
                return Err(format!("line {}: cannot compare a string with an integer in this PoC", n));
            }
            Err(format!("line {}: comparisons require integers", n))
        }
        _ => unreachable!("type_expr_bin_cmp: only Bin..Cmp arms reach here"),
    }
}
