// type_expr_call_arrtype, extracted from hbc.rs in
// round 250 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-249: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces and no line carries an
// odd number of double quotes), so the dedent cannot
// touch string content. The inverse check in
// move250.py re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 249: type_expr is 2,752 lines
// and almost all of it is the single Expr::Call arm
// (2,716 lines). The alternatives were valtype+len
// alone (236 lines, a subset of this span) and the
// threads/mutex/pvalue run (472, over the tramo size,
// to split in two); the contiguous afill..len run
// (354 lines, between the string/file dispatcher guard
// and the hash dispatcher guard) is the clean tramo:
// one theme (array construction and type/length
// queries), 6 is_builtin if-blocks covering 7 names,
// every block tail an unconditional return.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 6 verbatim
// is_builtin conditions (7 names) in their original
// order, then `return
// type_expr_call_arrtype::type_expr_call_arrtype(e, id,
// args, env, sigs, n);`. The whole call expression e
// is passed because the valtype block reads it
// (method_valtype::active/check), and args keeps the
// caller's &Vec<Expr> type because hb_isstring clones
// it into a synthetic ValType call. If no condition
// holds, control falls to the hash guard exactly as
// before; if one holds, this fn re-tests the same
// conditions in the same order and the matching block
// runs. is_builtin is pure for a fixed id (it only
// reads the USER_FUNC_NAMES thread-local and compares
// names; nothing between the guard and the re-test
// mutates it), so the duplicated tests cannot change
// the outcome or any state. The span carries 59 return
// statements, 0 break and 0 continue; the returns are
// equivalent here because this fn returns the same
// Result<Ty, String> and the caller returns its value
// directly, so a return from either fn delivers the
// same value to the same caller. The `?` propagations
// likewise return the same Err. Block tails: afill,
// array, hb_isstring, hb_isnumeric/hb_isarray and
// valtype end in an unconditional block-level return;
// len ends in `return match type_expr(...) { ... _ =>
// return Err(...) };`, also unconditional. So
// whichever guard condition held, the matching block
// returns; the trailing unreachable! is therefore dead
// by construction, not a new failure mode.
// Match/arm order is untouched: the guard sits where
// afill stood, after the string/file guard and before
// the hash guard.
// The blocks type the AFill(Array(n), constant)
// expression, the Array(n[, m[, k[, l]]]) constructor,
// the hb_IsString / hb_IsNumeric / hb_IsArray tag
// predicates, ValType (incl. the method_valtype and
// shared-local paths and casilla shapes) and Len over
// arrays, subarrays, strings, hashes and hash cells.
// FREE NAMES: types Expr, Local, Sig, Ty and
// ValtypeScalarCopy; fns dbf_result, fd2c_ix,
// is_builtin, is_output_call, is_sarr, static_dyn,
// type_expr, valtype_float_arithmetic; modules
// dyn_live_ck, method_arrays, method_results,
// method_valtype, shared_local, timestamp;
// thread-locals CURDIR_LINUX_NATIVE, CUR_FN,
// DECIMAL_LOCAL_PROFILE, ENUM_VALUE_CHECK,
// MACRO_CONTEXT, THREADS; constants INTERNAL_STOD,
// INTERNAL_STR_ARRAY, INTERNAL_VALTYPE. All resolve
// via super::. Closures capture only pattern bindings /
// locals by reference (thread-local `.with` readers,
// iterator find/any/map predicates, the hb_IsString
// map_err). NAME SHARING: module and fn share the
// name, so the caller qualifies to the module path
// (round-200 precedent).

use super::{
    dbf_result, dyn_live_ck, fd2c_ix, is_builtin,
    is_output_call, is_sarr, method_arrays,
    method_results, method_valtype, shared_local,
    static_dyn, timestamp, type_expr,
    valtype_float_arithmetic, Expr, Local, Sig, Ty,
    ValtypeScalarCopy, CURDIR_LINUX_NATIVE, CUR_FN,
    DECIMAL_LOCAL_PROFILE, ENUM_VALUE_CHECK,
    INTERNAL_STOD, INTERNAL_STR_ARRAY, INTERNAL_VALTYPE,
    MACRO_CONTEXT, THREADS,
};

pub(crate) fn type_expr_call_arrtype(e: &Expr, id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id, "afill") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || shared_local::active() {
            return Err(format!("line {}: AFill expression requires ordinary Linux native without shared-array context", n));
        }
        if args.len()!=2 || !matches!(&args[0],Expr::Call(id,aa) if is_builtin(id,"array") && aa.len()==1)
            || !matches!(&args[1],Expr::Int(_)|Expr::Log(_)|Expr::Nil) {
            return Err(format!("line {}: AFill expression supports only Array(n) with constant integer/logical/NIL fill and no optional range", n));
        }
        if type_expr(&args[0],env,sigs,n)? != Ty::DArr {unreachable!("single Array dimension");}
        return Ok(Ty::DArr);
    }
    if is_builtin(id, "array") {
        // Array(n[, m[, k]]) constructor (oracles m3/m10/a0/avar/pr7).
        // Harbour accepts more dimensions and answers Array() /
        // Array(-1) with dialogs that hang headless (BASE/1111,
        // BASE/1131): arity errors are compile errors here and a
        // negative dimension is a clean runtime error - registered
        // failure modes, same error conditions.
        if args.is_empty() {
            return Err(format!("line {}: `Array` needs at least one dimension", n));
        }
        if args.len() > 4 {
            return Err(format!("line {}: `Array` with more than four dimensions is not in this increment", n));
        }
        for a in args {
            if !matches!(type_expr(a, env, sigs, n)?, Ty::I64 | Ty::Dyn) {
                return Err(format!("line {}: `Array` dimensions are integers", n));
            }
        }
        if id == INTERNAL_STR_ARRAY && args.len() == 1 { return Ok(Ty::DArrS); }
        return Ok(match args.len() { 1 => Ty::DArr, 2 => Ty::DArr2, 3 => Ty::DArr3, _ => Ty::DArr4 });
    }
    if is_builtin(id, "hb_isstring") {
        // Scalar/string predicate measured against the Harbour oracle.
        // Reuse the existing read-only ValType contract for indexed
        // values and Dyn. Never allocate, move or retain an argument.
        if args.is_empty() { return Ok(Ty::Bool); }
        if args.len() != 1 {
            return Err(format!("line {}: `HB_ISSTRING` supports zero or one argument in this increment (extra-argument effects are not covered)", n));
        }
        match &args[0] {
            Expr::Log(_) | Expr::Float(..) | Expr::FloatV(..) => {}
            Expr::Var(_) => { type_expr(&args[0], env, sigs, n)?; }
            _ => {
                if let Expr::Index(v, key) = &args[0] {
                    if env.iter().rev().find(|x| x.name == *v).map(|x| x.ty) == Some(Ty::Hash)
                        && !matches!(&**key, Expr::Str(_) | Expr::Var(_)) {
                        return Err(format!("line {}: `HB_ISSTRING` hash keys must be literals or variables in this increment (assign an owned temporary first)", n));
                    }
                }
                let vt = Expr::Call(INTERNAL_VALTYPE.to_string(), args.clone());
                type_expr(&vt, env, sigs, n).map_err(|e| format!("{} (HB_ISSTRING uses the measured ValType read contract)", e))?;
            }
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray") {
        // HB_ISNUMERIC/HB_ISARRAY(x) (ains piece 1b): runtime tag
        // tests on measured shapes, mirroring ValType's measured
        // roots. A scalar Dyn casilla reads tag 0 (numeric) / tag 6
        // (array); a child-array casilla {ptr, len} is never numeric
        // and is an array iff its ptr is non-null. Static types
        // classify at compile time. Borrows - never moves. Deeper
        // indexing and other expressions are named rejections.
        if args.len() != 1 {
            return Err(format!("line {}: `{}` takes one argument", n, id));
        }
        if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&shared_local::literal(&args[0]){return Ok(Ty::Bool);}
        if shared_local::active()&&matches!(&args[0],Expr::Index2(v,..)|Expr::Index3(v,..)|Expr::Index4(v,..)if shared_local::current(v)&&env.iter().any(|x|x.name==*v&&x.ty==Ty::Dyn)){type_expr(&args[0],env,sigs,n)?;return Ok(Ty::Bool);}
        if shared_local::active()&&matches!(&args[0],Expr::Call(c,aa)if is_builtin(c,"atail")&&matches!(aa.as_slice(),[Expr::Var(v)]if shared_local::current(v))){type_expr(&args[0],env,sigs,n)?;return Ok(Ty::Bool);}
        match &args[0] {
            Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_) | Expr::Float(..) | Expr::FloatV(..) => {}
            Expr::Var(v) => {
                // The whole variable is validated BEFORE codegen:
                // measured static types only (verifier blockvar /
                // hashvar panics: Block and Hash have no tag-test
                // representation here), never a moved owner
                // (verifier movedowner). Dyn is a borrowed tag test.
                match env.iter().rev().find(|x| x.name == *v) {
                    Some(x) if x.moved => return Err(format!("line {}: use of moved value `{}`", n, v)),
                    Some(x) => match x.ty {
                        // ains P2 stage 1: hb_isarray over a Dyn
                        // variable dispatches on the runtime tag
                        // (6 or 8). hb_isnumeric also admits a Dyn variable.
                        Ty::Dyn if is_builtin(id, "hb_isarray") => {}
                        Ty::Dyn => {
                            if MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_isnumeric Dyn variable requires non-macro local storage; PRIVATE/PUBLIC and macro contexts are outside this increment",n));}
                        },
                        Ty::I64 | Ty::F64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::DArrRef | Ty::DArrRef2 | Ty::DArrDyn | Ty::AView | Ty::Arr(_) | Ty::Date => {}
                        _ => return Err(format!("line {}: `{}` over this variable type is not measured in this PoC", n, id)),
                    },
                    None => return Err(format!("line {}: `{}` names no visible variable", n, v)),
                }
            }
            Expr::Index(v, ie) => {
                // Root AND index are validated BEFORE codegen
                // (verifier floatindex / stringindex /
                // unknownindex panics): the root is a measured
                // array type and not moved; the index type-checks
                // (an unknown call is the nominal unknown-function
                // error) and is an integer expression.
                match env.iter().rev().find(|x| x.name == *v) {
                    Some(x) if x.moved => return Err(format!("line {}: use of moved value `{}`", n, v)),
                    Some(x) => match x.ty {
                        Ty::Dyn if static_dyn(v) || is_sarr(v) => {}
                        Ty::AView | Ty::DArr | Ty::DArrDyn | Ty::DArr2 | Ty::DArrS | Ty::DArr4 => {}
                        _ => return Err(format!("line {}: `{}` over this array depth is not measured in this PoC", n, id)),
                    },
                    None => return Err(format!("line {}: `{}` names no visible variable", n, v)),
                }
                if type_expr(ie, env, sigs, n)? != Ty::I64 {
                    return Err(format!("line {}: `{}` index must be an integer expression in this PoC", n, id));
                }
            }
            _ => return Err(format!("line {}: `{}` over this expression is not measured in this PoC", n, id)),
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "valtype") {
        let _scalar_copy=ValtypeScalarCopy::enter();
        if !method_results::active() && method_valtype::active(&CUR_FN.with(|c|c.borrow().clone()),e) {return method_valtype::check(e,env,sigs,n);}
        // ValType(x): a one-character type tag (hk88-hk92). Borrows
        // its argument; the argument evaluates fully with its
        // effects (hk89). Only measured shapes: literals, plain
        // variables, and one/two-level casillas of measured roots.
        // Deeper indexing and other expressions are named
        // rejections - unmeasured, never inferred across depths.
        if args.len() != 1 {
            return Err(format!("line {}: `ValType` takes one argument", n));
        }
        if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&shared_local::literal(&args[0]){return Ok(Ty::Str);}
        if shared_local::active()&&matches!(&args[0],Expr::Index2(v,..)|Expr::Index3(v,..)|Expr::Index4(v,..)if shared_local::current(v)&&env.iter().any(|x|x.name==*v&&x.ty==Ty::Dyn)){type_expr(&args[0],env,sigs,n)?;return Ok(Ty::Str);}
        // Argument checking can consume owned locals. Cache a call's
        // checked type so shape guards and the final type check do not
        // apply its moves again.
        let checked_call_ty = if matches!(&args[0],Expr::Call(..)) || (matches!(&args[0],Expr::Bin(..)) && valtype_float_arithmetic(&args[0])) || matches!(&args[0],Expr::Cmp(..)) {
            Some(type_expr(&args[0],env,sigs,n)?)
        } else { None };
        match &args[0] {
            Expr::Call(id,aa) if shared_local::active()&&is_builtin(id,"atail")&&matches!(aa.as_slice(),[Expr::Var(v)]if shared_local::current(v))=>{},
            Expr::Send(..) if method_results::send(&args[0]) && dyn_live_ck::dyn_live_ck(&args[0], env) => {} ,
            Expr::Send(o,_,aa) if timestamp::scalar_empty() && aa.is_empty() && matches!(o.as_ref(),Expr::Var(_)) && type_expr(&args[0],env,sigs,n)?==Ty::Dyn => {},
            // S13: ValType(x:__enumbase()) on an array enumerator
            // (hk_ebase: "A"). The send itself is checked by the
            // __enumbase arm (which also rejects the hash base).
            Expr::Send(o,m,aa) if CURDIR_LINUX_NATIVE.with(|v|v.get()) && m.eq_ignore_ascii_case("__enumbase") && aa.is_empty()
                && matches!(o.as_ref(),Expr::Var(v) if ENUM_VALUE_CHECK.with(|v2|v2.borrow().iter().rev().find(|(n,_,_,_)|n==v).map_or(false,|(_,ok,_,_)|*ok)))
                && type_expr(&args[0],env,sigs,n)?==Ty::Dyn => {},
            Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_) | Expr::Nil | Expr::Log(_) | Expr::Var(_) => {}
            Expr::Call(id,..) if id=="&" && checked_call_ty==Some(Ty::Dyn) => {}
            Expr::Call(..) if checked_call_ty==Some(Ty::F64) => {}
            Expr::Call(id,..) if sigs.iter().any(|s|s.name==*id) && matches!(checked_call_ty,Some(Ty::I64|Ty::Bool)) => {}
            Expr::Call(id,..) if sigs.iter().any(|s|s.name==*id) && matches!(checked_call_ty,Some(Ty::Str|Ty::StrOwn)) => {}
            Expr::Bin(..) if valtype_float_arithmetic(&args[0]) && matches!(checked_call_ty,Some(Ty::I64|Ty::F64)) => {}
            Expr::Cmp(_,a,b) if valtype_float_arithmetic(a) && valtype_float_arithmetic(b) && checked_call_ty==Some(Ty::Bool) => {}
            Expr::Call(id, _) if id==INTERNAL_STOD || is_output_call(id) || is_builtin(id,"date") || is_builtin(id,"ctod") || dbf_result(id).is_some() || timestamp::family(id) || (DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&is_builtin(id,"asort")) => {}
            Expr::Index(v, _) => {
                // DArr4 first level: child-array casilla -
                // "A" (hk114, byte-measured via hk117 markers).
                match env.iter().rev().find(|x| x.name == *v).map(|x| x.ty.clone()) {
                    Some(Ty::AView) | Some(Ty::DArr) | Some(Ty::DArrDyn) | Some(Ty::DArr2) | Some(Ty::DArrRef) | Some(Ty::DArrS) | Some(Ty::DArr4) | Some(Ty::Hash) => {}
                    // ains P2 stage 1: ValType(a[i]) on a Dyn-held
                    // array reads the cell tag at runtime (tag-8
                    // guard in codegen).
                    Some(Ty::Dyn) => {}
                    _ => return Err(format!("line {}: `ValType` over this array depth is not measured in this PoC", n)),
                }
            }
            Expr::Index2(v, _, _) => {
                // DArr4 second level: child-array casilla - "A"
                // (hk114); a NIL middle is the registered clean
                // bound-error failure mode.
                match env.iter().rev().find(|x| x.name == *v).map(|x| x.ty.clone()) {
                    Some(Ty::DArr2) | Some(Ty::DArr4) => {}
                    _ => return Err(format!("line {}: `ValType` over this array depth is not measured in this PoC", n)),
                }
            }
            Expr::Index3(v, ..) | Expr::Index4(v, ..) => {
                // hk103: ValType(a[i][j][k]) = "A" (child-array
                // casilla) and ValType(a[i][j][k][l]) = "U" (NIL
                // scalar casilla) on a four-level root.
                match env.iter().rev().find(|x| x.name == *v).map(|x| x.ty.clone()) {
                    Some(Ty::DArr4) => {}
                    _ => return Err(format!("line {}: `ValType` over this array depth is not measured in this PoC", n)),
                }
            }
            _ => return Err(format!("line {}: `ValType` over this expression is not measured in this PoC", n)),
        }
        match &args[0] {
            // a[i] on a DArr2 is a child-array casilla: ValType
            // reads its pointer only (hk90/hk91), never extracts
            // the subarray by value - so the generic Index typing
            // (which rejects that extraction) is bypassed here;
            // the index expression still must type as an integer.
            Expr::Index(v, ie) if matches!(env.iter().rev().find(|x| x.name == *v).map(|x| x.ty.clone()), Some(Ty::DArr2)) => {
                match fd2c_ix(type_expr(ie, env, sigs, n)?, ie, n)? {
                    Ty::I64 | Ty::Dyn => {}
                    _ => return Err(format!("line {}: array index must be an integer", n)),
                }
            }
            Expr::Index(v, ie) if matches!(env.iter().rev().find(|x| x.name == *v).map(|x| x.ty.clone()), Some(Ty::DArr4)) => {
                // hk114: the first-level casilla of a four-level
                // root classifies as the EMPTY string by pointer
                // shape, never extracted - bypass the generic
                // Index typing (which rejects that extraction).
                match fd2c_ix(type_expr(ie, env, sigs, n)?, ie, n)? {
                    Ty::I64 | Ty::Dyn => {}
                    _ => return Err(format!("line {}: array index must be an integer", n)),
                }
            }
            Expr::Index2(v, ie, ie2) if matches!(env.iter().rev().find(|x| x.name == *v).map(|x| x.ty.clone()), Some(Ty::DArr4)) => {
                // Second-level casilla is a child-array {ptr,
                // len}, classified by pointer (hk114) - bypass
                // the generic Index2 typing (which rejects the
                // extraction).
                for ie in [ie, ie2] {
                    match fd2c_ix(type_expr(ie, env, sigs, n)?, ie, n)? {
                        Ty::I64 | Ty::Dyn => {}
                        _ => return Err(format!("line {}: array index must be an integer", n)),
                    }
                }
            }
            Expr::Index3(v, ie, ie2, ie3) if matches!(env.iter().rev().find(|x| x.name == *v).map(|x| x.ty.clone()), Some(Ty::DArr4)) => {
                // The child-array casilla is classified by pointer,
                // never extracted - bypass the generic Index3
                // typing (which rejects that extraction).
                for ie in [ie, ie2, ie3] {
                    match fd2c_ix(type_expr(ie, env, sigs, n)?, ie, n)? {
                        Ty::I64 | Ty::Dyn => {}
                        _ => return Err(format!("line {}: array index must be an integer", n)),
                    }
                }
            }
            e => match if let Some(t)=checked_call_ty {t} else {type_expr(e, env, sigs, n)?} {
                Ty::I64 | Ty::Str | Ty::StrOwn | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::DArrRef | Ty::Arr(_) | Ty::Dyn | Ty::Bool | Ty::Date | Ty::Obj(_) => {}
                // A statically typed hash or codeblock variable.
                Ty::F64 => {}
                Ty::Hash | Ty::Block(..) if matches!(e, Expr::Var(_)) => {}
                _ => return Err(format!("line {}: `ValType` is not measured for this type in this PoC", n)),
            },
        }
        return Ok(Ty::Str);
    }
    if is_builtin(id, "len") {
        if args.len()==1&&DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&shared_local::literal(&args[0]){return Ok(Ty::I64);}
        // len(a): number of elements of an array (probe e4:
        // len({}) == 0). Borrows its argument.
        if args.len() != 1 {
            return Err(format!("line {}: `len` takes one argument", n));
        }
        if let Expr::Var(id) = &args[0] {
            if let Some(v) = env.iter().find(|v| v.name == *id && matches!(v.ty, Ty::DArrObj(_))) {
                if v.moved { return Err(format!("line {}: use of moved object array {}", n, id)); }
                return Ok(Ty::I64);
            }
        }
        match &args[0] {
            Expr::Index(id, ie) => {
                // len(h["k"]): a hash read yields the stored Dyn
                // cell; the consumer tag-checks it at runtime, the
                // same check len of a Dyn variable runs (a string
                // cell its length, anything else the registered
                // clean LEN failure - Harbour's dialog is the
                // documented difference).
                if env.iter().rev().any(|v| v.name == *id && v.ty == Ty::Hash && !v.moved) {
                    if type_expr(&args[0], env, sigs, n)? != Ty::Dyn {
                        return Err(format!("line {}: `len` of a hash cell changed type during checking", n));
                    }
                    return Ok(Ty::I64);
                }
                // len(a[i]): the subarray length, a borrow (probe m6).
                let sarr_root = env.iter().find(|v| v.name == *id).map(|v| v.ty == Ty::Dyn && is_sarr(id)).unwrap_or(false);
                if type_expr(ie, env, sigs, n)? != Ty::I64 && !(sarr_root && type_expr(ie, env, sigs, n)? == Ty::Dyn) {
                    return Err(format!("line {}: array index must be an integer", n));
                }
                if matches!(type_expr(ie, env, sigs, n)?, Ty::Dyn) {} // Dyn index admitted below for sarr
                // STRARR-1: a[i] of an array of strings is a borrowed string; len is its byte count.
                if env.iter().any(|v| v.name == *id && v.ty == Ty::DArrS && !v.moved) {
                    let et = type_expr(&args[0], env, sigs, n)?;
                    if matches!(et, Ty::Str | Ty::StrOwn) {
                        return Ok(Ty::I64);
                    }
                }
                return match env.iter().find(|v| v.name == *id) {
                    // S4: len(a[i]) on a shared module array reads
                    // the cell at runtime: a tag-16 child yields
                    // its object length, a string cell its length,
                    // anything else is the registered LEN failure
                    // (probe p18/p19).
                    Some(v) if v.ty == Ty::Dyn && is_sarr(id) => Ok(Ty::I64),
                    Some(v) if (v.ty == Ty::DArr2 || v.ty == Ty::DArr3 || v.ty == Ty::DArr4) && !v.moved => Ok(Ty::I64),
                    Some(v) if v.ty == Ty::DArr2 || v.ty == Ty::DArr3 || v.ty == Ty::DArr4 => Err(format!("line {}: use of moved value `{}`", n, id)),
                    _ => Err(format!("line {}: `len` of a[i] needs an array of arrays", n)),
                };
            }
            Expr::Index4(id,..) if shared_local::active()&&is_sarr(id)&&env.iter().any(|v|v.name==*id&&v.ty==Ty::Dyn)=>{type_expr(&args[0],env,sigs,n)?;return Ok(Ty::I64);}
            Expr::Index3(id, ie, ie2, ie3) => {
                if shared_local::active()&&is_sarr(id)&&env.iter().any(|v|v.name==*id&&v.ty==Ty::Dyn){type_expr(&args[0],env,sigs,n)?;return Ok(Ty::I64);}
                // len(a[i][j][k]) on a four-level array: borrow
                // three levels (hk103).
                if type_expr(ie, env, sigs, n)? != Ty::I64 || type_expr(ie2, env, sigs, n)? != Ty::I64 || type_expr(ie3, env, sigs, n)? != Ty::I64 {
                    return Err(format!("line {}: array indices must be integers", n));
                }
                return match env.iter().find(|v| v.name == *id) {
                    Some(v) if v.ty == Ty::DArr4 && !v.moved => Ok(Ty::I64),
                    Some(v) if v.ty == Ty::DArr4 => Err(format!("line {}: use of moved value `{}`", n, id)),
                    _ => Err(format!("line {}: `len` of a[i][j][k] needs an array of arrays of arrays of arrays", n)),
                };
            }
            Expr::Index2(id, ie, ie2) => {
                // Shared indexed scalars dispatch LEN at runtime.
                if shared_local::active()&&is_sarr(id)&&env.iter().any(|v|v.name==*id&&v.ty==Ty::Dyn){type_expr(&args[0],env,sigs,n)?;return Ok(Ty::I64);}
                // len(a[i][j]): borrow two levels (oracle pr4).
                if type_expr(ie, env, sigs, n)? != Ty::I64 || type_expr(ie2, env, sigs, n)? != Ty::I64 {
                    return Err(format!("line {}: array indices must be integers", n));
                }
                return match env.iter().find(|v| v.name == *id) {
                    Some(v) if (v.ty == Ty::DArr3 || v.ty == Ty::DArr4) && !v.moved => Ok(Ty::I64),
                    Some(v) if v.ty == Ty::DArr3 || v.ty == Ty::DArr4 => Err(format!("line {}: use of moved value `{}`", n, id)),
                    _ => Err(format!("line {}: `len` of a[i][j] needs an array of arrays of arrays", n)),
                };
            }
            _ => {}
        }
        // S13: len(x:__enumbase()) on an array enumerator reads the
        // container's element count through the borrowed reference
        // (hk_ebase: 2). The send is checked by the __enumbase arm.
        if CURDIR_LINUX_NATIVE.with(|v|v.get()) && matches!(&args[0], Expr::Send(o,m,aa) if m.eq_ignore_ascii_case("__enumbase") && aa.is_empty() && matches!(o.as_ref(),Expr::Var(v) if ENUM_VALUE_CHECK.with(|v2|v2.borrow().iter().rev().find(|(n,_,_,_)|n==v).map_or(false,|(_,ok,_,_)|*ok)))) {
            type_expr(&args[0], env, sigs, n)?;
            return Ok(Ty::I64);
        }
        return match type_expr(&args[0], env, sigs, n)? {
            t @ (Ty::AView | Ty::DArrDyn | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Arr(_) | Ty::Hash) => {
                // Only variables: an array TEMPORARY in expression
                // position has no free point in this increment
                // (the FOR EACH temp machinery does not apply
                // here). Reachable since 33m via static returns;
                // it also existed for dynamic ones - named
                // rejection instead of the cg unreachable.
                if !matches!(&args[0], Expr::Var(_)) {
                    if matches!(&args[0],Expr::Call(id,_) if (id=="dbrlocklist"&&t==Ty::DArr)||(matches!(id.as_str(),"dbstruct"|"directory")&&t==Ty::DArr2&&dbf_result(id)==Some(t))||(id=="rddlist"&&t==Ty::DArrS&&dbf_result(id)==Some(t))) {
                        return Ok(Ty::I64);
                    }
                    if t == Ty::DArrU && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !THREADS.with(|v|v.get()) {
                        return Ok(Ty::I64);
                    }
                    return Err(format!("line {}: `len` of an array temporary is not in this increment (assign it to a variable first)", n));
                }
                Ok(Ty::I64)
            }
            // len() of a string is its byte count (oracle hk217:
            // "abcde" -> 5, "" -> 0). A string PARAMETER under
            // len() still pins an array (the registered pin rule
            // predates string len and Harbour's len is
            // polymorphic) - named limitation, not silent.
            Ty::Str | Ty::StrOwn => Ok(Ty::I64),
            // ains P2 stage 1: len of a Dyn VARIABLE dispatches on
            // the runtime tag (string or tag-8 array: length/count
            // at payload-8; anything else is hbc_len_error).
            Ty::Dyn if matches!(&args[0], Expr::Call(id, _) if matches!(id.as_str(), "fieldget" | "dbffieldref")) || method_arrays::active() || matches!(&args[0], Expr::Var(_)) || (shared_local::active()&&matches!(&args[0],Expr::Call(id,aa)if is_builtin(id,"asort")||(is_builtin(id,"atail")&&matches!(aa.as_slice(),[Expr::Var(v)]if shared_local::current(v))))) => Ok(Ty::I64),
            _ => return Err(format!("line {}: `len` expects an array", n)),
        };
    }
    unreachable!("array/type builtin dispatcher guard")
}
