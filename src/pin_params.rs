// Parameter-type inference (`pin_params`), extracted from hbc.rs
// in round 53 (2026-12-08). Twenty-ninth split of src/hbc.rs,
// same method as rounds 14-52: the code moved verbatim, comments
// included. `pin_params` walks a function's body and pins each
// parameter to the type the body evidence (and the call-site
// evidence in `sigs`) forces, returning the partial pins plus
// the first uninferable-parameter error, if any.
//
// Separability audit (before touching anything): the whole
// 1,295-line block (lines 4940-6231 of the old hbc.rs) moves as
// one module: `pin_params` plus its 12 nested helpers
// (`is_param`, `str_ret_builtin`, `str_evidence`, `f64_typed`,
// `str_typed`, `date_typed`, `setpin`, `pin_dateish`,
// `pin_vars`, `walk`, `walk_stmts`, `any_nil_ret`) and the
// local `ParamUse` struct. The helpers are nested fns, so they
// take no captures and call each other by unqualified name; at
// module level they keep working unchanged. Free identifiers:
// the AST types (`Func`, `Sig`, `Ty`, `Expr`, `Stmt`, `BRet`),
// nine free fns of hbc.rs (`byref_param`, `enum_protocol_method`,
// `foreach_string_asc_evidence`, `receiver_pin_class`,
// `retyped_val_param`, `root_param`, `str_builtin_kinds`,
// `string_iterator_observer`, `ty_name`), three re-exported
// helpers (`is_builtin`, `is_output_call`, `visit_stmts_ref`),
// six thread-locals (`DECIMAL_LOCAL_PROFILE`, `DEFAULT_DYN`,
// `DEFAULT_ENABLED`, `MACRO_CONTEXT`, `METHOD_CLASS`,
// `THREAD_RUNTIME_NAMES` -- all stay in hbc.rs, they are read
// here and `DEFAULT_DYN` is also written, via `super::`), and
// eight sibling modules used qualified (`cell_len`,
// `expr_shape`, `method_arrays`, `method_results`,
// `method_valtype`, `optional_empty`, `shared_local`,
// `timestamp`). All resolve via `super::`, same pattern as
// SCOPES in class_body.rs (round 44) and AMP_STRINGS in
// factor_primary.rs (round 34).
//
// Mechanical changes, all forced by the move: the 12 nested
// helpers are dedented 4 spaces to module level (their bodies
// follow); the `ParamUse` struct + its derive move out of the
// `pin_params` body to module level; `pin_params` itself is
// `pub(crate)` and re-exported from hbc.rs so its single call
// site needs no edit. The nested `tname` fn stays nested inside
// `setpin`, which is legal at module level too.
use super::{class_is_a, byref_param, enum_protocol_method, foreach_string_asc_evidence, is_builtin, is_output_call, receiver_pin_class, retyped_val_param, root_param, str_builtin_kinds::str_builtin_kinds, string_iterator_observer, ty_name, visit_stmts_ref, BRet, Expr, Func, Sig, Stmt, Ty, DECIMAL_LOCAL_PROFILE, DEFAULT_DYN, DEFAULT_ENABLED, INTERNAL_CELL_INC, INTERNAL_MEMVAR_READ, MACRO_CONTEXT, METHOD_CLASS, THREAD_RUNTIME_NAMES};
use super::{cell_len, expr_shape, method_arrays, method_results, method_valtype, optional_empty, shared_local, timestamp};

#[derive(Clone,Default)]
struct ParamUse { printed:bool, len_line:Option<usize> }

pub(crate) fn pin_params(f: &Func, sigs: &[Sig]) -> Result<(Vec<Option<Ty>>, Option<String>), String> {
    let n = f.params.len();
    let mut pin: Vec<Option<Ty>> = vec![None; n];
    for (i,p) in f.params.iter().enumerate() {
        if method_results::parameter(&f.name,p){pin[i]=Some(Ty::Dyn);}
        if shared_local::parameter(&f.name,i) || shared_local::value_parameter(&f.name,i) {pin[i]=Some(Ty::Dyn);}
        if retyped_val_param(f,p) {
            if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {
                return Err("retyped VAL parameters require ordinary Linux without threads or macros in this increment".to_string());
            }
            if byref_param(&f.name,i) {return Err("retyped VAL parameters cannot be passed by reference in this increment".to_string());}
            pin[i]=Some(Ty::Dyn);
        }
    }
    // Direct Date consumers establish parameter evidence before enclosing
    // arithmetic is visited (for example d - DoW(d) + 2).
    visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{
        if let Expr::Call(id,args)=e {
            if ["dtos","dtoc","day","month","year","dow","cdow","cmonth"].iter().any(|b|is_builtin(id,b)) {
                if let Some(Expr::Var(v))=args.first(){if let Some(i)=f.params.iter().position(|p|p==v){if pin[i].is_none(){pin[i]=Some(Ty::Date);}}}
            }
        }
    });
    let mut lit: Vec<(String, Ty)> = Vec::new(); // literal-initialized locals
    // Keep whole-variable print and weak Len evidence together during the walk.
    let mut printed: Vec<ParamUse> = vec![ParamUse::default(); n];
    // Root-reference parameters keep tagged storage regardless of how their
    // current value is used. Their full body still passes ordinary checking.
    for(i,p)in f.params.iter().enumerate(){if root_param(&f.name,p){pin[i]=Some(Ty::Dyn);}}
    // Clean-room Round increment: a parameter the body BOTH inspects with
    // ValType and uses as an iif condition is genuinely variant (the Round
    // spec's Show(id, r) receives numbers, logicals and strings at different
    // call sites); no single scalar pin is honest. Pin the tagged union.
    for (i, p) in f.params.iter().enumerate() {
        if pin[i].is_some() { continue; }
        let mut vt = false;
        let mut ic = false;
        visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
            if let Expr::Call(id, args) = e {
                if is_builtin(id, "valtype") && matches!(args.first(), Some(Expr::Var(v)) if v == p) { vt = true; }
                if is_builtin(id, "iif") && matches!(args.first(), Some(Expr::Var(v)) if v == p) { ic = true; }
            }
        });
        if vt && ic { pin[i] = Some(Ty::Dyn); }
    }
    // Once defaulted, a parameter keeps the tagged slot in later rounds, so the
    // fixpoint stays monotone (mutual recursion without evidence, t694).
    DEFAULT_DYN.with(|m|for (name,i) in m.borrow().iter(){if *name==f.name && *i<n {pin[*i]=Some(Ty::Dyn);}});
    for i in 0..n { if !shared_local::parameter(&f.name,i) && (optional_empty::parameter(&f.name,i) || cell_len::parameter(&f.name,i)) {pin[i]=Some(Ty::AView);} }
    for i in 0..n {if method_valtype::parameter(&f.name,i) {pin[i]=Some(Ty::Dyn);}}
    // Method functions: the implicit leading `Self` parameter is pinned
    // to the defining class (no body evidence needed).
    if let Some(ci) = METHOD_CLASS.with(|m| m.borrow().get(&f.name).copied()) {
        pin[0] = Some(Ty::Obj(ci));
    }
    // ains piece 1b (spec v3): a parameter the call-site fixpoint already
    // flipped to an array view keeps that pin across rounds. Its body uses
    // are validated under the read-only view rules by the body check, so
    // pinning only absorbs the evidence (setpin) - never conflicts with it.
    if let Some(prior) = sigs.iter().find(|s| s.name == f.name) {
        for (i, av) in prior.aview.iter().enumerate() {
            if *av && i < n { pin[i] = Some(Ty::AView); }
        }
    }
fn is_param(f: &Func, id: &str) -> Option<usize> {
    f.params.iter().position(|p| p == id)
}
// Evidence that an expression is a string at pin time: a literal, a
// literal-initialized local, or a call whose signature returns one.
// String-returning builtins are string evidence too (clean-room Round
// increment: the spec's Show() concatenates hb_ntos/Str/hb_CStr results
// with a Dyn parameter).
fn str_ret_builtin(id: &str) -> bool {
    ["str", "hb_ntos", "hb_cstr", "upper", "lower", "left", "right",
     "trim", "ltrim", "rtrim", "alltrim", "substr", "padr", "padl",
     "padc", "replicate", "space", "chr", "strtran", "stuff", "hb_eol",
     "valtype", "transform", "strzero"].iter().any(|b| is_builtin(id, b))
}
fn str_evidence(e: &Expr, lit: &[(String, Ty)], sigs: &[Sig]) -> bool {
    match e {
        Expr::Str(_) => true,
        Expr::Var(v) => lit.iter().any(|(x, t)| x == v && matches!(*t, Ty::Str | Ty::StrOwn)),
        Expr::Call(id, _) => sigs.iter().any(|s| s.name == *id && matches!(s.ret, Some(Ty::Str) | Some(Ty::StrOwn)))
            || str_ret_builtin(id),
        Expr::Bin('+', a, b) => str_evidence(a, lit, sigs) || str_evidence(b, lit, sigs),
        _ => false,
    }
}
// Evidence that an expression is float-TYPED at pin time (63zd): a
// float literal or fold, a literal-initialized float local, a call
// whose signature returns a float, a parameter already pinned F64, or
// arithmetic that yields a double - Harbour divides EVERY numeric
// pair as doubles (oracle hk292), so `/` is always
// float-typed, while +,-,* are float-typed when either side is.
fn f64_typed(e: &Expr, lit: &[(String, Ty)], sigs: &[Sig], f: &Func, pin: &[Option<Ty>]) -> bool {
    match e {
        Expr::Seq(es) => f64_typed(es.last().expect("nonempty"), lit, sigs, f, pin),
        Expr::Set(_, r) => f64_typed(r, lit, sigs, f, pin),
        Expr::Float(..) | Expr::FloatV(..) => true,
        Expr::Var(v) => lit.iter().any(|(x, t)| x == v && *t == Ty::F64)
            || is_param(f, v).map(|i| pin[i] == Some(Ty::F64)).unwrap_or(false),
        Expr::Call(id, _) => sigs.iter().any(|s| s.name == *id && s.ret == Some(Ty::F64)),
        Expr::Bin(op, a, b) => *op == '/' || *op == '%' || *op == '^' || f64_typed(a, lit, sigs, f, pin) || f64_typed(b, lit, sigs, f, pin),
        _ => false,
    }
}
fn str_typed(e: &Expr, lit: &[(String, Ty)], sigs: &[Sig], f: &Func, pin: &[Option<Ty>]) -> bool {
    match e {
        Expr::Str(_) => true,
        Expr::Var(v) => lit.iter().any(|(x, t)| x == v && matches!(*t, Ty::Str | Ty::StrOwn))
            || is_param(f, v).map(|i| matches!(pin[i], Some(Ty::Str | Ty::StrOwn))).unwrap_or(false),
        Expr::Call(id, _) => sigs.iter().any(|s| s.name == *id && matches!(s.ret, Some(Ty::Str | Ty::StrOwn)))
            || str_ret_builtin(id),
        Expr::Bin('+', a, b) => str_typed(a, lit, sigs, f, pin) || str_typed(b, lit, sigs, f, pin),
        _ => false,
    }
}
// Date producers/locals supply assignment evidence without treating a
// packed date as an integer. Unknown calls still provide no evidence.
fn date_typed(e: &Expr, lit: &[(String, Ty)], sigs: &[Sig], f: &Func, pin: &[Option<Ty>]) -> bool {
    match e {
        Expr::Var(v) => lit.iter().any(|(x,t)| x == v && *t == Ty::Date)
            || is_param(f,v).map(|i|pin[i] == Some(Ty::Date)).unwrap_or(false),
        Expr::Call(id,_) => ["date","stod","hb_stod","ctod"].iter().any(|b|is_builtin(id,b))
            || sigs.iter().any(|s|s.name == *id && s.ret == Some(Ty::Date)),
        Expr::Bin('+'|'-',a,b) => date_typed(a,lit,sigs,f,pin) && !date_typed(b,lit,sigs,f,pin),
        Expr::Seq(es) => es.last().map_or(false,|e|date_typed(e,lit,sigs,f,pin)),
        Expr::Set(_,r) => date_typed(r,lit,sigs,f,pin),
        _ => false,
    }
}
fn setpin(pin: &mut Vec<Option<Ty>>, idx: usize, ty: Ty, n: usize) -> Result<(), String> {
    fn tname(t: Ty) -> &'static str {
        match t {
            Ty::I64 => "an integer",
            Ty::NumLocal => "a runtime I64/F64 LOCAL",
            Ty::F64 => "a float",
            Ty::Date => "a date",
            Ty::Str => "a string",
            Ty::Dyn => "a NIL-capable value",
            Ty::StrOwn => "a string",
            Ty::DArrS => "an array of strings",
            Ty::Hash => "a hash",
            _ => "a value of another type",
        }
    }
    match pin[idx] {
        // ains piece 1b: a view parameter absorbs pin evidence; the
        // body check validates its uses under the view rules.
        Some(Ty::AView) => Ok(()),
        Some(Ty::Dyn) if shared_local::active() => Ok(()),
        None => { pin[idx] = Some(ty); Ok(()) }
        Some(t) if t == ty => Ok(()),
        // A receiver can use an inherited member and a member introduced
        // by a descendant. Keep the narrower compatible object type, so
        // both member accesses are valid regardless of source order.
        Some(Ty::Obj(a)) if matches!(ty, Ty::Obj(b) if class_is_a(b, a)) => {
            pin[idx] = Some(ty);
            Ok(())
        }
        Some(Ty::Obj(a)) if matches!(ty, Ty::Obj(b) if class_is_a(a, b)) => Ok(()),
        // A parameter used numerically in one place and as NIL in
        // another pins to the tagged union (probe n2: x := NIL / x := 9).
        Some(t) if matches!((t, ty), (Ty::I64, Ty::Dyn) | (Ty::Dyn, Ty::I64)) => {
            pin[idx] = Some(Ty::Dyn);
            Ok(())
        }
        // Whole-array evidence (len(p)) and nested evidence (p[i][j],
        // len(p[i])) describe the same array of arrays (oracle pr1).
        Some(t) if matches!((t, ty), (Ty::DArr, Ty::DArr2) | (Ty::DArr2, Ty::DArr)) => {
            pin[idx] = Some(Ty::DArr2);
            Ok(())
        }
        Some(t) if matches!((t, ty), (Ty::DArr, Ty::DArr3) | (Ty::DArr3, Ty::DArr) | (Ty::DArr2, Ty::DArr3) | (Ty::DArr3, Ty::DArr2)) => {
            pin[idx] = Some(Ty::DArr3);
            Ok(())
        }
        // Four-level evidence (p[i][j][k][l], len(p[i][j][k])) merges
        // with every shallower whole-array evidence (hk111).
        Some(t) if matches!((t, ty), (Ty::DArr, Ty::DArr4) | (Ty::DArr4, Ty::DArr) | (Ty::DArr2, Ty::DArr4) | (Ty::DArr4, Ty::DArr2) | (Ty::DArr3, Ty::DArr4) | (Ty::DArr4, Ty::DArr3)) => {
            pin[idx] = Some(Ty::DArr4);
            Ok(())
        }
        // Whole-array evidence (len(p) pins DArr) merges with
        // string-element evidence (AAdd(p, "x"), p[i] := "x", p[i] in
        // a string context): an array of strings (hb_HKeys shape).
        Some(t) if matches!((t, ty), (Ty::DArr, Ty::DArrS) | (Ty::DArrS, Ty::DArr)) => {
            pin[idx] = Some(Ty::DArrS);
            Ok(())
        }
        // len(p) pins a flat dynamic array and a string key pins a
        // hash; both layouts carry the count in the same word and
        // len() of a hash is its pair count (oracle hk11), so the
        // hash pin - the evidence that can tell the two apart - wins.
        Some(t) if matches!((t, ty), (Ty::DArr, Ty::Hash) | (Ty::Hash, Ty::DArr)) => {
            pin[idx] = Some(Ty::Hash);
            Ok(())
        }
        // NIL/comparison evidence pins Dyn and a string assignment
        // pins StrOwn; the tagged union already carries owned
        // strings (tag 4), so Dyn absorbs the string pin (63ze;
        // t659/t662: `v := "callee"` after `if v = NIL`).
        Some(t) if matches!((t, ty), (Ty::Dyn, Ty::StrOwn) | (Ty::StrOwn, Ty::Dyn) | (Ty::Dyn, Ty::Str) | (Ty::Str, Ty::Dyn)) => {
            pin[idx] = Some(Ty::Dyn);
            Ok(())
        }
        // The hbnf idiom `IF dGivenDate == NIL` + `dGivenDate := Date()`:
        // the NIL comparison pins Dyn, the date assignment pins Date.
        // A typed date slot can never HOLD Nil here - an omitted
        // argument stays rejected by the nil_ev rule and `p := NIL`
        // fails at the checker - so the date pin wins and the NIL
        // comparison folds to .F. (Harbour: a date never equals NIL).
        Some(t) if matches!((t, ty), (Ty::Dyn, Ty::Date) | (Ty::Date, Ty::Dyn)) => {
            pin[idx] = Some(Ty::Date);
            Ok(())
        }
        Some(t) => Err(format!("line {}: parameter used as both {} and {}", n, tname(t), tname(ty))),
    }
}
// Pin-local date detection: mirrors date_typed but needs only the
// pieces that can pin a parameter (locals are no-ops here, so `lit`
// is not consulted).
fn pin_dateish(e: &Expr, f: &Func, pin: &[Option<Ty>]) -> bool {
    match e {
        Expr::Var(v) => is_param(f, v).map(|i| pin[i] == Some(Ty::Date)).unwrap_or(false),
        Expr::Call(id, _) => ["date", "stod", "hb_stod", "ctod"].iter().any(|b| is_builtin(id, b)),
        Expr::Bin('+' | '-', a, b) => pin_dateish(a, f, pin) && !pin_dateish(b, f, pin),
        Expr::Seq(es) => es.last().map_or(false, |e| pin_dateish(e, f, pin)),
        Expr::Set(_, r) => pin_dateish(r, f, pin),
        _ => false,
    }
}
// Pin parameter vars appearing directly (not under a call) in e.
fn pin_vars(f: &Func, e: &Expr, ty: Ty, pin: &mut Vec<Option<Ty>>, n: usize) -> Result<(), String> {
    if matches!(e,Expr::Var(v) if root_param(&f.name,v) || retyped_val_param(f,v)){return Ok(());}

    // String parameters are uniformly OWNED strings (StrOwn): the
    // callee owns and frees its parameter, a rodata argument is
    // copied at the call boundary; an owned argument normally moves,
    // except at the native GUI method value boundary where the caller
    // clones named strings. One kind keeps callee freeing unambiguous.
    let ty = if ty == Ty::Str { Ty::StrOwn } else { ty };
    // Float evidence pins a VARIABLE only (63zd): the operands of a
    // float-typed compound expression may legitimately stay integers
    // (Harbour promotes them inside float arithmetic), so there is
    // nothing to pin through. The same applies to a Date consumer:
    // a compound Date expression can contain integer day offsets.
    if matches!(ty, Ty::F64 | Ty::Date) {
        return match e {
            Expr::Seq(es) => pin_vars(f, es.last().expect("nonempty"), ty, pin, n),
            Expr::Var(id) => { if let Some(i) = is_param(f, id) { setpin(pin, i, ty, n)?; } Ok(()) }
            _ => Ok(()),
        };
    }
    match e {
        Expr::Seq(es) => pin_vars(f, es.last().expect("nonempty"), ty, pin, n),
        Expr::Set(id, r) => {
            // The target receives the value at this use's type (like
            // the ++/-- pin); the right side flows at the same type.
            if let Some(i) = is_param(f, id) { setpin(pin, i, ty, n)?; }
            pin_vars(f, r, ty, pin, n)
        }
        Expr::Inc(id, _, _) => { if let Some(i) = is_param(f, id) { setpin(pin, i, Ty::I64, n)?; } Ok(()) }
        Expr::Var(id) => { if let Some(i) = is_param(f, id) { setpin(pin, i, ty, n)?; } Ok(()) }
        // Date arithmetic inside an integer context: `d - d` is an
        // integer, but its operands stay dates - drilling I64 into
        // the subtree would mis-pin a date parameter (hbnf idiom
        // `n := dGivenDate - dGivenDate + 1`).
        Expr::Bin(op, a, b) if matches!(op, '+' | '-') && pin_dateish(a, f, pin) => {
            pin_vars(f, a, Ty::Date, pin, n)?;
            if !pin_dateish(b, f, pin) { pin_vars(f, b, Ty::I64, pin, n)?; }
            Ok(())
        }
        Expr::Bin(op, a, b) => {
            // A nested `+` in a string context is itself concatenation
            // (clean-room Round increment: Show()'s chained OutStd);
            // keep the string pin instead of forcing integer evidence.
            let t = if *op == '+' && matches!(ty, Ty::Str | Ty::StrOwn) { Ty::Str } else { Ty::I64 };
            pin_vars(f, a, t, pin, n)?;
            pin_vars(f, b, t, pin, n)
        }
        // A comparison has a logical result, not logical operands.
        // Its own walk supplies operand evidence (including NIL Dyn).
        Expr::Cmp(..) if ty==Ty::Bool => Ok(()),
        Expr::Cmp(_, a, b) => { pin_vars(f, a, ty, pin, n)?; pin_vars(f, b, ty, pin, n) }
        Expr::Log(_) => Ok(()),
        Expr::LNot(a) => pin_vars(f, a, Ty::Bool, pin, n),
        Expr::LAnd(a, b) | Expr::LOr(a, b) => { pin_vars(f, a, Ty::Bool, pin, n)?; pin_vars(f, b, Ty::Bool, pin, n) }
        Expr::Call(_, _) => Ok(()), // call arguments pin via the callee's signature, not the outer context
        Expr::SelfObj | Expr::SelfGet(_) => Ok(()),
        Expr::Send(_, _, _) => Ok(()), // like a call: nothing pins through the message syntax
        Expr::ArrLit(es) => { for e in es { pin_vars(f, e, Ty::I64, pin, n)?; } Ok(()) }
        Expr::IdxCompound(id, ie, _, re) => {
            if is_param(f, id).map(|pi| pin[pi] == Some(Ty::AView)).unwrap_or(false) {
                // ains piece 1b: a compound write THROUGH a view is a
                // mutation attempt - the body check rejects it by name;
                // pinning only types the operands.
                pin_vars(f, ie, Ty::I64, pin, n)?;
                return pin_vars(f, re, Ty::I64, pin, n);
            }
            if is_param(f, id).is_some() {
                // Fixed arrays cannot be parameters here, so an
                // indexed compound assignment never pins one.
                return Err(format!("line {}: `a[i] op= e` through a parameter is not in this increment (fixed arrays cannot be parameters)", n));
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, re, Ty::I64, pin, n)
        }
        Expr::Index(id, ie) => {
            if root_param(&f.name,id) || shared_local::named(&f.name,id) {return pin_vars(f,ie,Ty::I64,pin,n);}
            if is_param(f, id).map(|pi| pin[pi] == Some(Ty::AView)).unwrap_or(false) {
                // ains piece 1b: indexing a view parameter is a read;
                // pinning only types the index expression.
                return pin_vars(f, ie, Ty::I64, pin, n);
            }
            if is_param(f, id).is_some() {
                // p["key"]: a literal string key pins a hash parameter
                // (oracles hk11/hk12).
                if matches!(**ie, Expr::Str(_)) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, n)?;
                // p[i] in a string context (compared against a string
                // or passed to a string parameter): the parameter is
                // an array of strings (the hb_HKeys shape).
                } else if ty == Ty::StrOwn {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArrS, pin, n)?;
                } else if ty == Ty::I64 {
                    // p[i] read in an integer context (a comparison
                    // like `if qtys[i] > 0` or arithmetic): the element
                    // is a scalar, so the parameter is a flat dynamic
                    // array (the t435 mut(x) shape). Without this the
                    // named call-argument rejection fired for a plain
                    // element read, and the failed round left the
                    // function's other pins unlanded, surfacing a
                    // stale round-1 error (`len` expects an array) at
                    // an unrelated line. Conflicts at call sites
                    // (an element used where the caller passes a
                    // different array kind) still reject by name.
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr, pin, n)?;
                } else {
                    return Err(format!("line {}: array parameters are not in this increment", n));
                }
            }
            pin_vars(f, ie, Ty::I64, pin, n)
        }
        Expr::Index2(id, ie, ie2) => {
            if is_param(f, id).is_some() {
                // Reading p[i][j] pins the parameter to an array of
                // arrays (oracle pr1).
                pin_vars(f, &Expr::Var(id.clone()), Ty::DArr2, pin, n)?;
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, ie2, Ty::I64, pin, n)
        }
        Expr::Index3(id, ie, ie2, ie3) => {
            if is_param(f, id).is_some() {
                // Reading p[i][j][k] pins the parameter to an array of
                // arrays of arrays (oracle pr9).
                pin_vars(f, &Expr::Var(id.clone()), Ty::DArr3, pin, n)?;
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, ie2, Ty::I64, pin, n)?;
            pin_vars(f, ie3, Ty::I64, pin, n)
        }
        Expr::Index4(id, ie, ie2, ie3, ie4) => {
            if is_param(f, id).is_some() {
                // Reading p[i][j][k][l] pins the parameter to an array of
                // arrays of arrays (oracle pr9).
                pin_vars(f, &Expr::Var(id.clone()), Ty::DArr4, pin, n)?;
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, ie2, Ty::I64, pin, n)?;
            pin_vars(f, ie3, Ty::I64, pin, n)?;
            pin_vars(f, ie4, Ty::I64, pin, n)
        }
        _ => Ok(()),
    }
}
fn walk(f: &Func, e: &Expr, sigs: &[Sig], lit: &[(String, Ty)], pin: &mut Vec<Option<Ty>>, printed: &mut Vec<ParamUse>, n: usize) -> Result<(), String> {
    if let Expr::Send(o,_,aa)=e {if matches!(o.as_ref(),Expr::Var(p) if method_results::parameter(&f.name,p)){for a in aa{walk(f,a,sigs,lit,pin,printed,n)?;}return Ok(());}}
    if !method_results::active() && method_valtype::active(&f.name,e) {return Ok(());}
    match e {
        Expr::Seq(es) => { for e in es { walk(f, e, sigs, lit, pin, printed, n)?; } Ok(()) }
        // Inline assignment (parexpr): a write alone pins nothing;
        // the right side is walked at its own use types and reads of
        // the target pin it where they happen.
        Expr::Set(_, r) => walk(f, r, sigs, lit, pin, printed, n),
        Expr::Inc(id, _, _) => pin_vars(f, &Expr::Var(id.clone()), Ty::I64, pin, n),
        Expr::Bin(op, a, b) => {
            // String `+` (oracle hk215): a `+` with string evidence on
            // either side pins both sides to strings, not integers.
            let str_side = str_evidence(a, lit, sigs) || str_evidence(b, lit, sigs)
                || matches!(a.as_ref(), Expr::Var(v) if is_param(f, v).map(|i| matches!(pin[i], Some(Ty::Str | Ty::StrOwn))).unwrap_or(false))
                || matches!(b.as_ref(), Expr::Var(v) if is_param(f, v).map(|i| matches!(pin[i], Some(Ty::Str | Ty::StrOwn))).unwrap_or(false));
            // Float arithmetic (63zd): a float-typed operand of
            // +,-,* pins a parameter operand F64. Division pins
            // nothing: `p / 2` is float-VALUED with an integer p
            // (oracle hk292), so p keeps its own type
            // and is converted by our floating-point operation.
            let f64_side = *op != '/' && (f64_typed(a, lit, sigs, f, pin) || f64_typed(b, lit, sigs, f, pin));
            if matches!(*op,'+'|'-') && date_typed(a,lit,sigs,f,pin) {
                pin_vars(f,a,Ty::Date,pin,n)?;
                if !date_typed(b,lit,sigs,f,pin){pin_vars(f,b,Ty::I64,pin,n)?;}
            } else if *op == '+' && str_side {
                pin_vars(f, a, Ty::Str, pin, n)?;
                pin_vars(f, b, Ty::Str, pin, n)?;
            } else if f64_side {
                pin_vars(f, a, Ty::F64, pin, n)?;
                pin_vars(f, b, Ty::F64, pin, n)?;
            } else {
                pin_vars(f, a, Ty::I64, pin, n)?;
                pin_vars(f, b, Ty::I64, pin, n)?;
            }
            walk(f, a, sigs, lit, pin, printed, n)?;
            walk(f, b, sigs, lit, pin, printed, n)
        }
        Expr::Cmp(_, a, b) => {
            let ta = match a.as_ref() {
                Expr::Str(_) => Some(Ty::Str),
                Expr::Int(_) => Some(Ty::I64),
                Expr::Float(..) | Expr::FloatV(..) => Some(Ty::F64),
                Expr::Nil => Some(Ty::Dyn),
                Expr::Var(v) => lit.iter().find(|(x, _)| x == v).map(|(_, t)| *t),
                _ => None,
            };
            let tb = match b.as_ref() {
                Expr::Str(_) => Some(Ty::Str),
                Expr::Int(_) => Some(Ty::I64),
                Expr::Float(..) | Expr::FloatV(..) => Some(Ty::F64),
                Expr::Nil => Some(Ty::Dyn),
                Expr::Var(v) => lit.iter().find(|(x, _)| x == v).map(|(_, t)| *t),
                _ => None,
            };
            if let Some(t) = ta { pin_vars(f, b, t, pin, n)?; }
            if let Some(t) = tb { pin_vars(f, a, t, pin, n)?; }
            walk(f, a, sigs, lit, pin, printed, n)?; walk(f, b, sigs, lit, pin, printed, n)
        }
        Expr::Log(_) => Ok(()),
        Expr::LNot(a) => { pin_vars(f, a, Ty::Bool, pin, n)?; walk(f, a, sigs, lit, pin, printed, n) }
        Expr::LAnd(a, b) | Expr::LOr(a, b) => {
            // A comparison operand produces its own logical value; the
            // evidence its own comparison supplies (n <= 30 pins n
            // i64) must not be overridden with a Bool pin from the
            // logical form (the ERP `n <= 30 .and. n > 0`, blocker 3.3
            // of FiveTechSoft/HarbourRust#1). Pin Bool only through
            // operand shapes that do not self-type (bare values).
            if !matches!(a.as_ref(), Expr::Cmp(..) | Expr::LAnd(..) | Expr::LOr(..)) {
                pin_vars(f, a, Ty::Bool, pin, n)?;
            }
            if !matches!(b.as_ref(), Expr::Cmp(..) | Expr::LAnd(..) | Expr::LOr(..)) {
                pin_vars(f, b, Ty::Bool, pin, n)?;
            }
            walk(f, a, sigs, lit, pin, printed, n)?;
            walk(f, b, sigs, lit, pin, printed, n)
        }
        Expr::Call(id, args) => {
            // Native GUI event parameters have a fixed block ABI even if
            // the wrapper method is never called in this program.
            if super::gui_native::arity(id).is_some() {
                for (i, a) in args.iter().enumerate() {
                    if super::gui_native::callback_argument(id, i) {
                        if let Expr::Var(v) = a {
                            if let Some(j) = is_param(f, v) {
                                setpin(pin, j, Ty::Block(0, BRet::Int), n)?;
                            }
                        }
                    }
                    walk(f, a, sigs, lit, pin, printed, n)?;
                }
                return Ok(());
            }
            if id==INTERNAL_CELL_INC {if expr_shape::cell_path(&args[0]).map_or(false,|(v,_)|is_param(f,v).is_some()){return Err(format!("line {}: cell increment through parameters is outside this increment",n));}return walk(f,&args[0],sigs,lit,pin,printed,n);}
            if is_output_call(id) {
                for a in args {
                    if let Expr::Var(v) = a {
                        if let Some(i) = is_param(f, v) { printed[i].printed = true; }
                    }
                    walk(f, a, sigs, lit, pin, printed, n)?;
                }
                return Ok(());
            }
            if is_builtin(id, "hb_memcheck") {
                return Ok(());
            }
            if is_builtin(id, "procline") || is_builtin(id, "procname") {
                for a in args { pin_vars(f,a,Ty::I64,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id, "len") && !args.is_empty() {
                match &args[0] {
                    Expr::Index(v, _) if is_param(f, v).is_some() => {
                        // len(p[i]) borrows a child: the parameter is an
                        // array of arrays (oracle pr1).
                        pin_vars(f, &Expr::Var(v.clone()), Ty::DArr2, pin, n)?;
                    }
                    Expr::Index2(v, _, _) if is_param(f, v).is_some() => {
                        // len(p[i][j]) borrows two levels: the parameter
                        // is an array of arrays of arrays (oracle pr9).
                        pin_vars(f, &Expr::Var(v.clone()), Ty::DArr3, pin, n)?;
                    }
                    Expr::Index3(v, _, _, _) if is_param(f, v).is_some() => {
                        // len(p[i][j][k]) borrows three levels: the
                        // parameter is a four-level array (hk111).
                        pin_vars(f, &Expr::Var(v.clone()), Ty::DArr4, pin, n)?;
                    }
                    // Len is weak collection evidence. Defer a direct
                    // parameter until string evidence from the full body
                    // is known, independently of statement order.
                    Expr::Var(v) if is_param(f,v).is_some() => {
                        let i=is_param(f,v).unwrap();
                        if printed[i].len_line.is_none() {printed[i].len_line=Some(n);}
                    },
                    _ => pin_vars(f, &args[0], Ty::DArr, pin, n)?,
                }
                return walk(f, &args[0], sigs, lit, pin, printed, n);
            }
            if ["asc", "ltrim", "rtrim", "alltrim", "trim"].iter().any(|b| is_builtin(id,b)) {
                for a in args { pin_vars(f,a,Ty::Str,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"hb_base64decode") {
                for a in args {walk(f,a,sigs,lit,pin,printed,n)?;}return Ok(());
            }
            if is_builtin(id,"hb_strformat") {
                for a in args {walk(f,a,sigs,lit,pin,printed,n)?;}
                return Ok(());
            }
            if ["upper", "lower"].iter().any(|b| is_builtin(id,b)) {
                for a in args { pin_vars(f,a,Ty::Str,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"wordrem")||is_builtin(id,"wordonly")||is_builtin(id,"wordone")||is_builtin(id,"charrepl") {for (k,a) in args.iter().enumerate() {if k==3 {walk(f,a,sigs,lit,pin,printed,n)?;} else {pin_vars(f,a,Ty::Str,pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}}return Ok(());}
            if is_builtin(id,"charodd")||is_builtin(id,"chareven")||is_builtin(id,"charmix")||is_builtin(id,"charshl")||is_builtin(id,"charshr")||is_builtin(id,"charrll")||is_builtin(id,"charrlr") {for (k,a) in args.iter().enumerate() {if k==1 && !is_builtin(id,"charmix") {walk(f,a,sigs,lit,pin,printed,n)?;} else {pin_vars(f,a,Ty::Str,pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}}return Ok(());}
            if is_builtin(id,"charswap")||is_builtin(id,"charrem")||is_builtin(id,"charone")||is_builtin(id,"charonly")||is_builtin(id,"charmirr")||is_builtin(id,"wordswap") {for (k,a) in args.iter().enumerate() {if k==1 && (is_builtin(id,"charmirr")||is_builtin(id,"wordswap")) {walk(f,a,sigs,lit,pin,printed,n)?;} else {pin_vars(f,a,Ty::Str,pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}}return Ok(());}
            if is_builtin(id,"charadd")||is_builtin(id,"charand")||is_builtin(id,"charor")||is_builtin(id,"charxor")||is_builtin(id,"charsub") {for a in args {pin_vars(f,a,Ty::Str,pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}return Ok(());}
            if is_builtin(id,"hb_bat")||is_builtin(id,"hb_brat") {for a in args {pin_vars(f,a,Ty::Str,pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}return Ok(());}
            if is_builtin(id,"hb_bsubstr") {
                for (k,a) in args.iter().enumerate() {pin_vars(f,a,if k==0 {Ty::Str} else {Ty::I64},pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}
                return Ok(());
            }
            if ["left", "right", "hb_bleft", "hb_bright"].iter().any(|b| is_builtin(id,b)) {
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Str,pin,n)?; walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                if args.len() > 1 { pin_vars(f,&args[1],Ty::I64,pin,n)?; walk(f,&args[1],sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"hb_fileexists")||is_builtin(id,"hb_direxists")||is_builtin(id,"hb_strisutf8")||is_builtin(id,"hb_blen") {for a in args {pin_vars(f,a,Ty::Str,pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}return Ok(());}
            if is_builtin(id,"hb_numtohex") {
                for a in args { pin_vars(f,a,Ty::I64,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"hb_fnamesplit") {
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Str,pin,n)?; walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                for a in args.iter().skip(1) { if let Expr::ByRef(vn)=a {pin_vars(f,&Expr::Var(vn.clone()),Ty::Dyn,pin,n)?;} }
                return Ok(());
            }
            if is_builtin(id,"asciisum") {
                for a in args { if !matches!(a,Expr::Nil) {pin_vars(f,a,Ty::Str,pin,n)?;} walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"charnot") || is_builtin(id,"charlist") || is_builtin(id,"hb_memoread") || is_builtin(id,"getenv") || is_builtin(id,"hb_dirsepadd") || is_builtin(id,"hb_dirsepdel") || is_builtin(id,"hb_dirseptoos") || is_builtin(id,"hb_hextostr") || is_builtin(id,"hb_fnameext") || is_builtin(id,"hb_fnameextset") || is_builtin(id,"hb_fnameextsetdef") || is_builtin(id,"hb_fnamenameext") || is_builtin(id,"hb_fnamename") || is_builtin(id,"hb_fnamedir") || is_builtin(id,"hb_strtohex") || is_builtin(id,"hb_asciiupper") || is_builtin(id,"hb_asciilower") || is_builtin(id,"hb_hextonum") || is_builtin(id,"hb_base64encode") {
                for a in args {pin_vars(f,a,Ty::Str,pin,n)?;walk(f,a,sigs,lit,pin,printed,n)?;}
                return Ok(());
            }
            if is_builtin(id,"strdiff") {
                for (i,a) in args.iter().enumerate() {
                    if !matches!(a,Expr::Nil) {pin_vars(f,a,if i<2 {Ty::Str} else {Ty::I64},pin,n)?;}
                    walk(f,a,sigs,lit,pin,printed,n)?;
                }
                return Ok(());
            }
            if is_builtin(id,"atrepl") {
                for (i,a) in args.iter().enumerate() {
                    if !matches!(a,Expr::Nil) {pin_vars(f,a,if i<3 {Ty::Str} else if i==4 {Ty::Bool} else {Ty::I64},pin,n)?;}
                    walk(f,a,sigs,lit,pin,printed,n)?;
                }
                return Ok(());
            }
            if is_builtin(id,"numtoken") {
                for (i,a) in args.iter().enumerate() {
                    if !matches!(a,Expr::Nil) {pin_vars(f,a,if i<2 {Ty::Str} else {Ty::I64},pin,n)?;}
                    walk(f,a,sigs,lit,pin,printed,n)?;
                }
                return Ok(());
            }
            if is_builtin(id,"hb_at") || super::builtin_names::is_hb_rat(id) {
                for (i,a) in args.iter().enumerate() {
                    if i<2 {pin_vars(f,a,Ty::Str,pin,n)?;}
                    else if !matches!(a,Expr::Nil) {pin_vars(f,a,Ty::I64,pin,n)?;}
                    walk(f,a,sigs,lit,pin,printed,n)?;
                }
                return Ok(());
            }
            if is_builtin(id,"at") {
                for a in args { pin_vars(f,a,Ty::Str,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if id==INTERNAL_MEMVAR_READ {return Ok(());}
            if id=="__mvput" { for a in args { walk(f,a,sigs,lit,pin,printed,n)?; } return Ok(()); }
            if id=="&" {
                // Macro text is a string; nothing pins through it.
                for a in args { pin_vars(f,a,Ty::Str,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if let Some(kinds)=str_builtin_kinds(id,args.len()) {
                // String-batch builtins (PadC/RAt/Stuff/Is*/StrZero):
                // each position pins to its fixed kind.
                for (a,k) in args.iter().zip(kinds) {
                    pin_vars(f,a,if *k==b's' {Ty::Str} else {Ty::I64},pin,n)?;
                    walk(f,a,sigs,lit,pin,printed,n)?;
                }
                return Ok(());
            }
            if is_builtin(id,"padl") {
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Str,pin,n)?; walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                if args.len() > 1 { pin_vars(f,&args[1],Ty::I64,pin,n)?; walk(f,&args[1],sigs,lit,pin,printed,n)?; }
                if args.len() > 2 { pin_vars(f,&args[2],Ty::Str,pin,n)?; walk(f,&args[2],sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"val") {
                // Every argument is evaluated at runtime (extras for
                // their effects), so every argument is walked; the
                // first still pins string evidence.
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Str,pin,n)?; }
                for a in args { walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"dtos") || is_builtin(id,"year") || ["day","month","dow","cdow","cmonth","dtoc"].iter().any(|b|is_builtin(id,b)) {
                // Date arguments borrow; a bare parameter argument is
                // date evidence (Harbour: FUNCTION f(d) ... CDoW(d)).
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Date,pin,n)?; walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if timestamp::family(id){
                if is_builtin(id,"hb_stot") && !args.is_empty(){pin_vars(f,&args[0],Ty::Str,pin,n)?;}
                for a in args {walk(f,a,sigs,lit,pin,printed,n)?;}return Ok(());
            }
            if is_builtin(id,"stod") || is_builtin(id,"hb_stod") {
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Str,pin,n)?; walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"ascan") {
                // The array borrows by address; the target borrows.
                if !args.is_empty() { walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                if args.len() > 1 { walk(f,&args[1],sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"aclone") || is_builtin(id,"atail") {
                if !args.is_empty() { walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"asort") {
                for a in args { walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if ["sqrt","exp","log","mod"].iter().any(|b|is_builtin(id,b)) {
                for a in args { walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"int") || is_builtin(id,"abs") {
                // Int/Abs are the polymorphic numeric pair: the checker
                // admits i64 AND f64 operands (a mixed numeric LOCAL is
                // the named ABI rejection below, like every builtin).
                // Pinning the argument i64 here collided with the float
                // evidence of another use - "parameter used as both an
                // integer and a float" on `x := x * 1.5` + `int(x)` -
                // the same false-conflict class 052c5f8 fixed for Bool.
                // Pin nothing through the argument itself; the walk
                // still pins the compound shapes inside it.
                if !args.is_empty() { walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"__defaultnil") || is_builtin(id,"hb_default") {
                if let Some(Expr::ByRef(vn))=args.first() {pin_vars(f,&Expr::Var(vn.clone()),Ty::Dyn,pin,n)?;}
                for a in args.iter().skip(1) {walk(f,a,sigs,lit,pin,printed,n)?;}
                return Ok(());
            }
            if is_builtin(id,"str") || is_builtin(id,"hb_ntos") {
                for a in args { pin_vars(f,a,Ty::I64,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"substr") {
                if let Some(a)=args.first() { pin_vars(f,a,Ty::Str,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                for a in args.iter().skip(1) { pin_vars(f,a,Ty::I64,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"padr") {
                // Arity belongs to the checker; never index past args[0]
                // here - PadR() with no arguments must reach the checker's
                // named rejection, not panic the compiler (t1403).
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Str,pin,n)?; walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                if args.len() > 1 { for a in &args[1..] { pin_vars(f,a,Ty::I64,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; } }
                return Ok(());
            }
            if is_builtin(id,"replicate") {
                if !args.is_empty() { pin_vars(f,&args[0],Ty::Str,pin,n)?; walk(f,&args[0],sigs,lit,pin,printed,n)?; }
                if args.len() > 1 { for a in &args[1..] { pin_vars(f,a,Ty::I64,pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; } }
                return Ok(());
            }
            if is_builtin(id,"strtran") {
                for (i,a) in args.iter().enumerate() { pin_vars(f,a,if i<3 {Ty::Str} else {Ty::I64},pin,n)?; walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id,"space") {
                // Numeric-polymorphic like Int/Abs: argument context must not
                // force a valid F64 parameter back into the I64 channel.
                for a in args { walk(f,a,sigs,lit,pin,printed,n)?; }
                return Ok(());
            }
            if is_builtin(id, "chr") {
                for a in args { pin_vars(f, a, Ty::I64, pin, n)?; walk(f, a, sigs, lit, pin, printed, n)?; }
                return Ok(());
            }
            if is_builtin(id, "hb_mutexlock") || is_builtin(id, "hb_mutexunlock") || is_builtin(id, "hb_mutexeval") || is_builtin(id, "hb_mutexnotify") || is_builtin(id, "hb_mutexnotifyall") || is_builtin(id, "hb_mutexsubscribe") || is_builtin(id, "hb_mutexsubscribenow") || is_builtin(id, "hb_mutexqueueinfo") || is_builtin(id, "hb_threadid") {
                // The mutex handle is a dynamic PTR value: pin evidence
                // (mt05/mt07/mt09 workers receive it as a parameter).
                if !args.is_empty() { pin_vars(f, &args[0], Ty::Dyn, pin, n)?; }
                for a in args { walk(f, a, sigs, lit, pin, printed, n)?; }
                return Ok(());
            }
            if is_builtin(id, "eval") {
                // eval(b, a1..an) PINS a codeblock parameter (33p):
                // the arity evidence is the argument count. Harbour
                // tolerates EXTRA ignored arguments (probes c7/c7b);
                // with a parameter the pin must match the block's
                // arity exactly - a conservative named rejection, not
                // a miscompile (registered limitation).
                if !args.is_empty() {
                    pin_vars(f, &args[0], Ty::Block(args.len() - 1, BRet::Int), pin, n)?;
                    // The extra eval arguments are integers here (same
                    // contract as the checker), so they pin I64 too.
                    for a in &args[1..] { pin_vars(f, a, Ty::I64, pin, n)?; }
                }
                for a in args { walk(f, a, sigs, lit, pin, printed, n)?; }
                return Ok(());
            }
            if is_builtin(id, "array") {
                // Array(n[, m]) dimensions are integers (oracles
                // m3/m10); a parameter used as a dimension pins I64.
                for a in args { pin_vars(f, a, Ty::I64, pin, n)?; walk(f, a, sigs, lit, pin, printed, n)?; }
                return Ok(());
            }
            if is_builtin(id, "hb_pvalue") {
                // hb_PValue(n): the index is an integer (multiarg).
                if args.len() == 1 {
                    pin_vars(f, &args[0], Ty::I64, pin, n)?;
                    return walk(f, &args[0], sigs, lit, pin, printed, n);
                }
            }
            if let Some(sig) = sigs.iter().find(|v| v.name == *id) {
                for (i, a) in args.iter().enumerate() {
                    // Only GENUINELY inferred parameter types are
                    // evidence; pinning against a fixpoint placeholder
                    // would launder it into a concrete type (63o).
                    if i < sig.params.len() && sig.inferred.get(i).copied().unwrap_or(false) {
                        match a {
                            Expr::ByRef(vn) => pin_vars(f, &Expr::Var(vn.clone()), sig.params[i], pin, n)?,
                            _ => pin_vars(f, a, sig.params[i], pin, n)?,
                        }
                    }
                }
            }
            for a in args { walk(f, a, sigs, lit, pin, printed, n)?; }
            Ok(())
        }
        Expr::ArrLit(es) => {
            for e in es { pin_vars(f, e, Ty::I64, pin, n)?; walk(f, e, sigs, lit, pin, printed, n)?; }
            Ok(())
        }
        Expr::IdxCompound(id, ie, _, re) => {
            if is_param(f, id).is_some() {
                return Err(format!("line {}: `a[i] op= e` through a parameter is not in this increment (fixed arrays cannot be parameters)", n));
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, re, Ty::I64, pin, n)?;
            walk(f, ie, sigs, lit, pin, printed, n)?;
            walk(f, re, sigs, lit, pin, printed, n)
        }
        Expr::Index(id, ie) => {
            if is_param(f, id).is_some() {
                // p["key"]: a string key pins a hash parameter
                // (oracles hk11/hk12); a numeric index pins a DYNAMIC
                // array (fixed arrays cannot be parameters here).
                if str_evidence(ie, lit, sigs) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, n)?;
                } else {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr, pin, n)?;
                }
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            walk(f, ie, sigs, lit, pin, printed, n)
        }
        Expr::Index2(id, ie, ie2) => {
            if is_param(f, id).is_some() {
                // Reading p[i][j] pins the parameter to an array of
                // arrays (oracle pr1).
                pin_vars(f, &Expr::Var(id.clone()), Ty::DArr2, pin, n)?;
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, ie2, Ty::I64, pin, n)?;
            walk(f, ie, sigs, lit, pin, printed, n)?;
            walk(f, ie2, sigs, lit, pin, printed, n)
        }
        Expr::Index3(id, ie, ie2, ie3) => {
            if is_param(f, id).is_some() {
                // Reading p[i][j][k] pins the parameter to an array of
                // arrays of arrays (oracle pr9).
                pin_vars(f, &Expr::Var(id.clone()), Ty::DArr3, pin, n)?;
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, ie2, Ty::I64, pin, n)?;
            pin_vars(f, ie3, Ty::I64, pin, n)?;
            walk(f, ie, sigs, lit, pin, printed, n)?;
            walk(f, ie2, sigs, lit, pin, printed, n)?;
            walk(f, ie3, sigs, lit, pin, printed, n)
        }
        Expr::Index4(id, ie, ie2, ie3, ie4) => {
            if is_param(f, id).is_some() {
                // Reading p[i][j][k][l] pins the parameter one level
                // deeper (hk103).
                pin_vars(f, &Expr::Var(id.clone()), Ty::DArr4, pin, n)?;
            }
            pin_vars(f, ie, Ty::I64, pin, n)?;
            pin_vars(f, ie2, Ty::I64, pin, n)?;
            pin_vars(f, ie3, Ty::I64, pin, n)?;
            pin_vars(f, ie4, Ty::I64, pin, n)?;
            walk(f, ie, sigs, lit, pin, printed, n)?;
            walk(f, ie2, sigs, lit, pin, printed, n)?;
            walk(f, ie3, sigs, lit, pin, printed, n)?;
            walk(f, ie4, sigs, lit, pin, printed, n)
        }
        Expr::DArrNew => Ok(()),
        Expr::SelfObj | Expr::SelfGet(_) => Ok(()),
        Expr::Send(o, name, args) => {
            if method_arrays::active(){
                for(_,id)in method_results::choices(name){if let Some(sg)=sigs.iter().find(|s|s.name==id){for(i,a)in args.iter().enumerate(){if sg.inferred.get(i+1)==Some(&true){pin_vars(f,a,sg.params[i+1],pin,n)?;}}}}
            }
            // A send on a parameter pins it to the highest class in
            // the member's unique declaring branch; ambiguity is a
            // named error, the no-owner case keeps the Dyn pin for
            // the checker's named rejection.
            if let Expr::Var(v) = o.as_ref() {
                if let Some(i) = is_param(f, v) {
                    if method_results::parameter(&f.name,v){for a in args{walk(f,a,sigs,lit,pin,printed,n)?;}return Ok(());}
                    if let Some(root) = receiver_pin_class(name).map_err(|m| format!("line {}: {}", n, m))? {
                        setpin(pin, i, Ty::Obj(root), n)?;
                    }
                }
            }
            walk(f, o, sigs, lit, pin, printed, n)?;
            for a in args { walk(f, a, sigs, lit, pin, printed, n)?; }
            Ok(())
        }
        _ => Ok(()),
    }
}
fn walk_stmts(f: &Func, stmts: &[Stmt], sigs: &[Sig], lit: &mut Vec<(String, Ty)>, pin: &mut Vec<Option<Ty>>, printed: &mut Vec<ParamUse>, nil_ret: bool) -> Result<(), String> {
    for st in stmts {
        match st {
            Stmt::MemvarDecl(..)|Stmt::MemvarUse(..)=>{},
            Stmt::Local(n, name, e) | Stmt::Static(n, name, e) => {
                walk(f, e, sigs, lit, pin, printed, *n)?;
                if date_typed(e, lit, sigs, f, pin) { lit.push((name.clone(), Ty::Date)); }
                match e {
                    Expr::Str(_) => lit.push((name.clone(), Ty::Str)),
                    Expr::Int(_) => lit.push((name.clone(), Ty::I64)),
                    Expr::Float(..) | Expr::FloatV(..) => lit.push((name.clone(), Ty::F64)),
                    _ => {}
                }
            }
            Stmt::Assign(n, id, e) | Stmt::MemvarSet(n, _, id, e) => {
                // `x := NIL` pins a parameter to the tagged union.
                if matches!(e, Expr::Nil) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::Dyn, pin, *n)?;
                }
                if date_typed(e, lit, sigs, f, pin) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::Date, pin, *n)?;
                }
                // `x := <float-typed>` pins a parameter F64 (63zd).
                if f64_typed(e, lit, sigs, f, pin) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::F64, pin, *n)?;
                }
                // `x := <string>` pins a parameter Str (63ze; hk324 /
                // passref.prg: a byref-received string parameter is
                // assigned in the callee - the byref remap turns the
                // pinned Str into RefStrOwn at codegen).
                if str_typed(e, lit, sigs, f, pin) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::Str, pin, *n)?;
                }
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::Print(n, es, _) => {
                for e in es {
                    // A whole-variable print is Dyn evidence for a
                    // parameter (hk257/hk259): Harbour accepts a
                    // string, an integer, .T./.F. or NIL through a
                    // print-only parameter.
                    if let Expr::Var(v) = e {
                        if let Some(idx) = is_param(f, v) { printed[idx].printed = true; }
                    }
                    walk(f, e, sigs, lit, pin, printed, *n)?;
                }
            }
            Stmt::Ret(n, Some(e)) => {
                // Mixed return (a value here, bare `return` / `return
                // nil` elsewhere): the value is tagged, so a returned
                // parameter pins Dyn (probe n2).
                if nil_ret { pin_vars(f, e, Ty::Dyn, pin, *n)?; }
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::Ret(_, None) => {}
            Stmt::Try(_, tb, tc, tf) => {
                walk_stmts(f, tb, sigs, lit, pin, printed, nil_ret)?;
                if let Some((_, cb)) = tc { walk_stmts(f, cb, sigs, lit, pin, printed, nil_ret)?; }
                if let Some(fb) = tf { walk_stmts(f, fb, sigs, lit, pin, printed, nil_ret)?; }
            }
            Stmt::CatchBind(..) => {}
            Stmt::Break(n, e) => { walk(f, e, sigs, lit, pin, printed, *n)?; }
            Stmt::If(n, c, a, b) => {
                walk(f, c, sigs, lit, pin, printed, *n)?;
                walk_stmts(f, a, sigs, lit, pin, printed, nil_ret)?;
                walk_stmts(f, b, sigs, lit, pin, printed, nil_ret)?;
            }
            Stmt::While(n, c, body) => {
                walk(f, c, sigs, lit, pin, printed, *n)?;
                walk_stmts(f, body, sigs, lit, pin, printed, nil_ret)?;
            }
            Stmt::For(n, _, a, b, step, body) => {
                // for bounds are i64 by construction (integer counters
                // only): they pin a parameter used as a bound (t61).
                pin_vars(f, a, Ty::I64, pin, *n)?;
                pin_vars(f, b, Ty::I64, pin, *n)?;
                pin_vars(f, step, Ty::I64, pin, *n)?; walk(f,step,sigs,lit,pin,printed,*n)?;
                walk(f, a, sigs, lit, pin, printed, *n)?; walk(f, b, sigs, lit, pin, printed, *n)?;
                walk_stmts(f, body, sigs, lit, pin, printed, nil_ret)?;
            }
            Stmt::ForEachMulti(n, _, cs, body, _) => {
                for c in cs { walk(f, c, sigs, lit, pin, printed, *n)?; }
                walk_stmts(f, body, sigs, lit, pin, printed, nil_ret)?;
            }
            Stmt::ForEach(n, lv, c, body, _) => {
                // ASC of the iterator supplies string evidence for an
                // otherwise unconstrained collection parameter. It is
                // not a caller-shape guess: incompatible callers reject.
                if foreach_string_asc_evidence(body, lv) {
                    let copied = if let Expr::Var(p) = c { string_iterator_observer(f, p) } else { false };
                    pin_vars(f, c, if copied { Ty::StrOwn } else { Ty::Str }, pin, *n)?;
                }
                walk(f, c, sigs, lit, pin, printed, *n)?;
                walk_stmts(f, body, sigs, lit, pin, printed, nil_ret)?;
            }
            Stmt::Switch(n, sel, arms, otherwise) => {
                walk(f, sel, sigs, lit, pin, printed, *n)?;
                for (_, _, body) in arms {
                    walk_stmts(f, body, sigs, lit, pin, printed, nil_ret)?;
                }
                if let Some((_, obody)) = otherwise {
                    walk_stmts(f, obody, sigs, lit, pin, printed, nil_ret)?;
                }
            }
            Stmt::ArrSet(n, id, ie, e) => {
                // p["key"] := v: a string key pins a hash parameter
                // (oracle hk11); p[i] := "x": a string value pins an
                // array of strings; a scalar value pins a flat dynamic
                // array (a borrowed middle array writes scalars this
                // way - oracle hk86).
                if str_evidence(ie, lit, sigs) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                } else if str_evidence(e, lit, sigs) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArrS, pin, *n)?;
                } else if is_param(f, id).is_some() {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr, pin, *n)?;
                }
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::HDel(n, id, e) => {
                // hb_HDel's target is a hash (hk155): pins a
                // parameter; the key's string shape is enforced by
                // the semantic pass.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::HDelAt(n, id, e) => {
                // hb_HDelAt's target is a hash (hk187): pins a
                // parameter; the position's integer shape is
                // enforced by the semantic pass.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::HClear(n, id) => {
                // hb_HClear's target is a hash (hk191): pins a
                // parameter.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
            }
            Stmt::HFill(n, id, e) => {
                // hb_HFill's target is a hash (hk192): pins a
                // parameter; the value shape is enforced by the
                // semantic pass.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::HSetCaseMatch(n, id, e) => {
                // hb_HSetCaseMatch's target is a hash (hk169): pins
                // a parameter; the flag's integer shape is enforced
                // by the semantic pass.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::HSet(n, id, ke, ve) => {
                // hb_HSet's target is a hash (hk159): pins a
                // parameter; key and value shapes are enforced by
                // the semantic pass.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                walk(f, ke, sigs, lit, pin, printed, *n)?;
                walk(f, ve, sigs, lit, pin, printed, *n)?;
            }
            Stmt::HMerge(n, id, s) => {
                // hb_HMerge's target AND source are hashes (hk164):
                // both pin parameters; the semantic pass enforces
                // the shapes.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                pin_vars(f, &Expr::Var(s.clone()), Ty::Hash, pin, *n)?;
            }
            Stmt::HCopy(n, id, s2, se, ce) => {
                // hb_HCopy's source AND target are hashes (hk195):
                // both pin parameters; start/count pin as integers.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Hash, pin, *n)?;
                pin_vars(f, &Expr::Var(s2.clone()), Ty::Hash, pin, *n)?;
                if let Some(e) = se { walk(f, e, sigs, lit, pin, printed, *n)?; }
                if let Some(e) = ce { walk(f, e, sigs, lit, pin, printed, *n)?; }
            }
            Stmt::AAdd(n, id, e) => {
                // AAdd's target is a dynamic array: pins a parameter.
                // A string element pins an array of strings (the
                // hb_HKeys shape); an ARRAY literal element pins one
                // level deeper (a borrowed middle of a three-level
                // array grows this way - oracle hk94); anything else
                // keeps the flat pin.
                if str_evidence(e, lit, sigs) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArrS, pin, *n)?;
                } else if matches!(e, Expr::ArrLit(es) if es.iter().any(|x| matches!(x, Expr::ArrLit(_) | Expr::DArrNew))) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr3, pin, *n)?;
                } else if matches!(e, Expr::ArrLit(_)) {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr2, pin, *n)?;
                } else {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr, pin, *n)?;
                    pin_vars(f, e, Ty::I64, pin, *n)?;
                }
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::ASize(n, id, e) => {
                pin_vars(f, &Expr::Var(id.clone()), Ty::DArr, pin, *n)?;
                pin_vars(f, e, Ty::I64, pin, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::AIns(n, id, ie) | Stmt::ADel(n, id, ie) => {
                // ains P2 stage 2: the mutator root pins Dyn.
                pin_vars(f, &Expr::Var(id.clone()), Ty::Dyn, pin, *n)?;
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
            }
            Stmt::AFill(n, id, e, se, ce) => {
                pin_vars(f, &Expr::Var(id.clone()), Ty::Dyn, pin, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
                for oe in se.iter().chain(ce.iter()) {
                    pin_vars(f, oe, Ty::I64, pin, *n)?;
                    walk(f, oe, sigs, lit, pin, printed, *n)?;
                }
            }
            Stmt::AAddSub(n, id, ie, e) | Stmt::ASizeSub(n, id, ie, e) => {
                if is_param(f, id).is_some() {
                    // AAdd/ASize on p[i] pins the parameter to an array
                    // of arrays; the callee owns the moved value.
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr2, pin, *n)?;
                }
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                pin_vars(f, e, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::ArrSet2(n, id, ie, ie2, e) => {
                if is_param(f, id).is_some() {
                    // Writing p[i][j] pins the parameter to an array of
                    // arrays; the callee owns the moved value, so the
                    // caller cannot observe this write (see the
                    // registered sharing difference, probes pr2/pr5).
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr2, pin, *n)?;
                }
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                pin_vars(f, ie2, Ty::I64, pin, *n)?;
                pin_vars(f, e, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
                walk(f, ie2, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::SelfSet(n, _, e) | Stmt::SendStmt(n, e) | Stmt::CallStmt(n, e) => {
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::SendSet(n, o, name, e) => {
                if let Expr::Var(v) = o {
                    if let Some(i) = is_param(f, v) {
                        if let Some(root) = receiver_pin_class(name).map_err(|m| format!("line {}: {}", n, m))? {
                            setpin(pin, i, Ty::Obj(root), *n)?;
                        }
                    }
                }
                walk(f, o, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::AAddSub3(n, id, ie, ie2, ie3, e) | Stmt::ASizeSub3(n, id, ie, ie2, ie3, e) => {
                if is_param(f, id).is_some() {
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr4, pin, *n)?;
                }
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                pin_vars(f, ie2, Ty::I64, pin, *n)?;
                pin_vars(f, ie3, Ty::I64, pin, *n)?;
                pin_vars(f, e, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
                walk(f, ie2, sigs, lit, pin, printed, *n)?;
                walk(f, ie3, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::AAddSub2(n, id, ie, ie2, e) | Stmt::ASizeSub2(n, id, ie, ie2, e) => {
                if is_param(f, id).is_some() {
                    // AAdd/ASize on p[i][j] pins the parameter to an
                    // array of arrays of arrays; the callee owns the
                    // moved value.
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr3, pin, *n)?;
                }
                // AAdd/ASize on a[i][j]: indices and value pin i64
                // (oracle pr8: indices first, then the value).
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                pin_vars(f, ie2, Ty::I64, pin, *n)?;
                pin_vars(f, e, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
                walk(f, ie2, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::ArrSet3(n, id, ie, ie2, ie3, e) => {
                if is_param(f, id).is_some() {
                    // Writing p[i][j][k] pins the parameter to an array
                    // of arrays of arrays; the callee owns the moved
                    // value, so the caller cannot observe this write
                    // (registered sharing difference, oracle pr9).
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr3, pin, *n)?;
                }
                // a[i][j][k] := v: indices and value pin i64 (oracle
                // pr6). Three-level parameters stay rejected, so no
                // parameter pinning here.
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                pin_vars(f, ie2, Ty::I64, pin, *n)?;
                pin_vars(f, ie3, Ty::I64, pin, *n)?;
                pin_vars(f, e, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
                walk(f, ie2, sigs, lit, pin, printed, *n)?;
                walk(f, ie3, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::ArrSet4(n, id, ie, ie2, ie3, ie4, e) => {
                if is_param(f, id).is_some() {
                    // Writing p[i][j][k][l] pins the parameter to an array
                    // of arrays of arrays; the callee owns the moved
                    // value, so the caller cannot observe this write
                    // (registered sharing difference, oracle pr9).
                    pin_vars(f, &Expr::Var(id.clone()), Ty::DArr4, pin, *n)?;
                }
                // a[i][j][k] := v: indices and value pin i64 (oracle
                // pr6). Three-level parameters stay rejected, so no
                // parameter pinning here.
                pin_vars(f, ie, Ty::I64, pin, *n)?;
                pin_vars(f, ie2, Ty::I64, pin, *n)?;
                pin_vars(f, ie3, Ty::I64, pin, *n)?;
                pin_vars(f, ie4, Ty::I64, pin, *n)?;
                pin_vars(f, e, Ty::I64, pin, *n)?;
                walk(f, ie, sigs, lit, pin, printed, *n)?;
                walk(f, ie2, sigs, lit, pin, printed, *n)?;
                walk(f, ie3, sigs, lit, pin, printed, *n)?;
                walk(f, ie4, sigs, lit, pin, printed, *n)?;
                walk(f, e, sigs, lit, pin, printed, *n)?;
            }
            Stmt::Exit(_) | Stmt::Loop(_) => {}
        }
    }
    Ok(())
}
fn any_nil_ret(stmts: &[Stmt]) -> bool {
    stmts.iter().any(|s| match s {
        Stmt::Ret(_, None) => true,
        Stmt::If(_, _, a, b) => any_nil_ret(a) || any_nil_ret(b),
        Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => any_nil_ret(b),
        _ => false,
    })
}
    let nil_ret = any_nil_ret(&f.stmts);
    walk_stmts(f, &f.stmts, sigs, &mut lit, &mut pin, &mut printed, nil_ret)?;
    for i in 0..n {
        if let Some(line)=printed[i].len_line {
            let string_arg=matches!(sigs.iter().find(|s|s.name==f.name).and_then(|s|s.arg_ev.get(i)).copied().flatten(),Some(Ty::Str|Ty::StrOwn));
            if pin[i].is_none() && string_arg {pin[i]=Some(Ty::StrOwn);}
            if !matches!(pin[i],Some(Ty::Str|Ty::StrOwn)) {pin_vars(f,&Expr::Var(f.params[i].clone()),Ty::DArr,&mut pin,line)?;}
        }
    }
    // Report the first uninferable parameter, but return the partial pins:
    // one uninferable parameter must not mask the evidence of the others
    // (an i64 placeholder for a string parameter turned a later
    // `param == "literal"` into the Dyn/integer `==` named rejection,
    // hiding the real problem - probes v2/v3 in the 63k notes).
    let mut pin_err = None;
    // Float arguments observed at call sites (63zd, oracles hk303/hk306:
    // Harbour passes the same numeric parameter integers in one call and
    // floats in another; the integer converts at the boundary). Merged
    // with the body's own evidence: I64 body + float argument -> F64; a
    // body Dyn stays Dyn (the float call site is then the registered
    // Dyn-payload covered limit); any other body type conflicts by name.
    let self_ev: Vec<Option<Ty>> = sigs.iter().find(|s| s.name == f.name)
        .map(|s| s.arg_ev.clone())
        .unwrap_or_else(|| vec![None; n]);
    let nil_ev: Vec<bool> = sigs.iter().find(|s| s.name == f.name)
        .map(|s| s.nil_ev.clone())
        .unwrap_or_else(|| vec![false; n]);
    for (i, p) in f.params.iter().enumerate() {
        match (pin[i], self_ev[i]) {
            (Some(Ty::I64), Some(Ty::F64)) => pin[i] = Some(Ty::F64),
            (Some(Ty::Dyn), _) | (_, None) => {}
            (Some(t), Some(Ty::F64)) if t != Ty::F64 => {
                if pin_err.is_none() {
                    pin_err = Some(format!("parameter `{}` of function `{}` is {} by its body but receives a float argument", p, f.name, ty_name(t)));
                }
            }
            (Some(a), Some(b)) if a == b => {}
            // C16: the body already pins an object class; an object argument is only evidence for a
            // parameter the body leaves open, so the body's pin stays (the pre-C16 behaviour).
            (Some(Ty::Obj(_)), Some(Ty::Obj(_))) => {}
            // An integer argument to a float parameter converts at the
            // boundary (63zd; oracles hk302/hk303/hk307).
            (Some(Ty::F64), Some(Ty::I64)) => {}
            // Borrowed vs owned string is one family at this boundary.
            (Some(Ty::StrOwn), Some(Ty::Str)) | (Some(Ty::Str), Some(Ty::StrOwn)) => {}
            // Varying argument types across call sites merge to the tagged
            // union in the evidence itself; the body's scalar pin absorbs
            // into it (Harbour retypes the parameter per call).
            (Some(t), Some(Ty::Dyn)) if matches!(t, Ty::I64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::F64) => {
                pin[i] = Some(Ty::Dyn);
            }
            (Some(t), Some(e)) => {
                if pin_err.is_none() {
                    pin_err = Some(format!("parameter `{}` of function `{}` is {} by its body but a call passes {}", p, f.name, ty_name(t), ty_name(e)));
                }
            }
            _ => {}
        }
        // Print as the sole non-copy evidence pins the tagged union
        // (oracles hk257/hk259). This runs AFTER the walk so pinning
        // evidence (arithmetic, concatenation, known-type compare) wins
        // order-independently (hk260/hk261). Print-only still wins over
        // a float argument: Dyn has no float payload (covered limit at
        // the call site).
        if pin[i].is_none() && printed[i].printed {
            pin[i] = Some(Ty::Dyn);
        }
        // A float argument as the SOLE evidence pins F64.
        if pin[i].is_none() {
            pin[i] = self_ev[i];
        }
        // Omitted trailing arguments (multiarg): Harbour fills them with
        // NIL, so the parameter must carry NIL - the tagged union absorbs
        // any scalar pin. A float, array, hash or codeblock pin conflicts
        // with the NIL fill by name: Dyn has no such payload in this
        // increment (the float-payload representation decision is pending).
        if nil_ev.get(i).copied().unwrap_or(false) && !optional_empty::parameter(&f.name,i) {
            pin[i] = match pin[i] {
                None | Some(Ty::Dyn) => Some(Ty::Dyn),
                Some(Ty::I64) | Some(Ty::Bool) | Some(Ty::Str) | Some(Ty::StrOwn) | Some(Ty::F64) => Some(Ty::Dyn),
                Some(t) => {
                    if pin_err.is_none() {
                        pin_err = Some(format!("parameter `{}` of function `{}` is {} by its body but a call site omits it; Harbour fills it with NIL and this increment's Dyn casilla cannot carry {}", p, f.name, ty_name(t), ty_name(t)));
                    }
                    pin[i]
                }
            };
        }
        // A runtime thread name may select an otherwise uncalled identity
        // function. Only fill truly unpinned scalar-ABI parameters; never
        // write sticky argument evidence into unrelated array/float bodies.
        if pin[i].is_none() && THREAD_RUNTIME_NAMES.with(|v|v.get())
            && f.name != "main" && !METHOD_CLASS.with(|m|m.borrow().contains_key(&f.name))
            && pin.iter().all(|t|matches!(t, None | Some(Ty::I64) | Some(Ty::Dyn) | Some(Ty::Obj(_)))) {
            pin[i] = Some(Ty::Dyn);
        }
        // No evidence in the body nor at any call site: the parameter travels in a
        // tagged slot and accepts any value, as in Harbour. By-reference parameters
        // keep the rejection: their slot is the caller's.
        if pin[i].is_none() && DEFAULT_ENABLED.with(|v|v.get()) && !byref_param(&f.name,i) {
            pin[i] = Some(Ty::Dyn);
            DEFAULT_DYN.with(|m|{m.borrow_mut().insert((f.name.clone(),i));});
        }
        // Object FOR EACH (S12a; own probes fe1-fe5): the synthetic
        // protocol sends pass the Dyn loop variable by reference, so the
        // pointee of __enumStart/__enumskip's first declared parameter
        // (call-site index 1, after Self) is Dyn even when no user call
        // site spells `@x`.
        if i == 1 && byref_param(&f.name, i) {
            if enum_protocol_method(&f.name) {
                // Forced, not defaulted: the caller's slot is the Dyn
                // loop variable whatever the body writes into it.
                pin[i] = Some(Ty::Dyn);
            }
        }
        if pin[i].is_none() && pin_err.is_none() {
            pin_err = Some(format!("cannot infer the type of parameter `{}` of function `{}` (returning or copying it is not enough; print it, use it in arithmetic, or compare it against a value of known type)", p, f.name));
        }
    }
    Ok((pin, pin_err))
}
