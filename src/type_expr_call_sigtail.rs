// type_expr_call_sigtail, extracted from hbc.rs
// in round 260 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-259: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// at the tail of the Expr::Call arm of the type_expr
// match, two levels shallower here). Two lines are
// exempt from the dedent and move byte-exact as they
// are: one blank line and one comment line that sat
// at column 0 inside the span. No line ends with a
// backslash, so no multiline-string continuation can
// be touched; the only odd-quote lines are a comment
// pair quoting a diagnostic. The inverse check in
// move260.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 259: type_expr is 699 lines
// and almost all of it is the single Expr::Call arm
// (663 lines). This round takes the whole sig/extern
// tail of the arm (535 lines, from the
// `let si = match sigs...` binding to the arm end):
// resolving the callee (a defined function, an
// EXTERNAL Extend-System C function with its argument
// marshalling checks, a class instantiation, or the
// unknown-function rejection), then for a defined
// function the arity, variadic, byref, array-view,
// middle-cell, Dyn, move and acceptance checks over
// every argument, and the final return-type match.
// DESIGN (whole tail as one helper): the si binding
// crosses into the rest of the arm, so a handled
// split of just the None arms would still leave the
// Some(si) body behind and need si plus the cloned
// sig fields as extra inputs; instead the whole tail
// moves, because its inputs and output are already
// exactly the caller's: id, args, env, sigs, n in,
// Result<Ty, String> out. The caller keeps one line:
//   return type_expr_call_sigtail::
//       type_expr_call_sigtail(id, args, env, sigs, n);
// at the exact position the tail occupied, after the
// last dispatcher guard (hb_mutexnotify..hb_pvalue),
// so every earlier guard still runs first, in order,
// exactly once. The span never reads the whole call
// expression (its only `e` bindings are locals), so
// e is not passed; id keeps the caller's &String
// type, args the &Vec<Expr> type and env the
// &mut [Local] slice.
// EQUIVALENCE: handled vs fall-through does not
// arise: the tail was the end of the arm and every
// path through it returned or fell into the final
// return-type match, whose value was the arm value;
// now the helper returns that same value and the
// caller returns it directly. The 66 return
// statements and the `?` propagations from the
// recursive type_expr calls are unchanged; the 11
// continues stay inside their loops; no break.
// Side effects (thread-local reads and writes, the
// recursive type_expr calls on arguments in their
// original order, sig evidence mutation) run exactly
// once, inside the helper, as before: nothing is
// evaluated in the caller beyond passing the same
// references. Match/arm order is untouched.
// FREE NAMES: types BRet, Expr, Local, Sig, Ty; fns
// aview_mentions, class_find, class_is_a,
// expr_mentions,
// has_dyn_string_concat, is_sarr, mark_dynplus,
// root_position, static_dyn, ty_name, type_expr,
// valtype_scalar_copy; modules block_ret, dyn_float,
// method_arrays, method_results, method_valtype,
// module_static, optional_empty, shared_local,
// timestamp; thread-locals CALL_STMT_CTX, CLASSES,
// CUR_FN, DECIMAL_LOCAL_PROFILE, DEFAULT_DYN,
// EXTERNS, FD1_FLOATY, MACRO_CONTEXT, METHOD_CLASS,
// RETYPED_VAL_FUNCTIONS, SETGET_SEND, SYNTH_NEW,
// VALTYPE_SCALAR_COPY, VARIADIC_HEADERS. All resolve
// via super::. Closures in the span capture only
// locals of the span itself (id, env, sigs, loop
// variables) by reference, as before.
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    aview_mentions, block_ret, class_find, class_is_a,
    dyn_float, expr_mentions,
    has_dyn_string_concat, is_sarr, mark_dynplus,
    method_arrays, method_results, method_valtype,
    module_static, optional_empty, root_position,
    shared_local, static_dyn, timestamp, ty_name,
    type_expr, valtype_scalar_copy, gui_method_string_value, BRet, Expr, Local,
    Sig, Ty, CALL_STMT_CTX, CLASSES, CUR_FN,
    DECIMAL_LOCAL_PROFILE, DEFAULT_DYN, EXTERNS,
    FD1_FLOATY, MACRO_CONTEXT, METHOD_CLASS,
    RETYPED_VAL_FUNCTIONS, SETGET_SEND, SYNTH_NEW,
    VALTYPE_SCALAR_COPY, VARIADIC_HEADERS,
};

// Merge only the static class evidence of related objects. In a native
// GUI program, a TForm and several derived forms legitimately share a
// TLabel/TEdit/etc. constructor: their common ancestor is still an
// object, not a tagged scalar. The ordinary per-call is-a check remains
// authoritative. Unrelated hierarchies, scalar mixes and actual Dyn
// evidence still merge to Dyn, including outside the GUI profile.
fn merge_call_evidence(old: Option<Ty>, new: Ty, join_objects: bool) -> Option<Ty> {
    Some(match (old, new) {
        (None, x) => x,
        (Some(x), y) if x == y => x,
        (Some(Ty::I64), Ty::F64) | (Some(Ty::F64), Ty::I64) => Ty::F64,
        (Some(Ty::Obj(a)), Ty::Obj(b)) if join_objects => {
            // Walk a's parent chain from nearest to farthest. The first
            // ancestor also containing b is the least common ancestor.
            // The result can only stay at the old class or move upward,
            // so evidence is order-independent and remains monotone.
            let mut cur = Some(a);
            let mut common = None;
            while let Some(ci) = cur {
                if class_is_a(b, ci) {
                    common = Some(ci);
                    break;
                }
                cur = CLASSES.with(|c| c.borrow()[ci as usize].parent);
            }
            common.map(Ty::Obj).unwrap_or(Ty::Dyn)
        }
        (Some(_), _) => Ty::Dyn,
    })
}

pub(crate) fn type_expr_call_sigtail(id: &String, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if let Some(arity) = super::gui_native::arity(id) {
        if args.len() != arity { return Err(format!("line {}: invalid native GUI argument count: expected {}", n, arity)); }
        for (i,a) in args.iter().enumerate() {
            let callback = super::gui_native::callback_argument(id, i);
            if matches!(a, Expr::ByRef(_)) { return Err(format!("line {}: GUI by-reference arguments are not supported", n)); }
            match type_expr(a, env, sigs, n)? {
                Ty::Block(0, BRet::Int) if callback => {},
                Ty::I64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::Dyn if !callback => {},
                _ => return Err(format!("line {}: native GUI accepts scalar arguments and zero-argument integer event codeblocks only", n)),
            }
            if has_dyn_string_concat(a,env,sigs) { return Err(format!("line {}: materialize GUI string concatenation into a local first",n)); }
        }
        return Ok(Ty::Dyn);
    }
    if super::com_native::is_native(id) {
        let valid = match id.as_str() {
            "hbccom_create" | "hbccom_release" => args.len() == 1,
            "hbccom_error" | "hbccom_clear" => args.is_empty(),
            "hbccom_put" => args.len() == 3,
            "hbccom_get" | "hbccom_invoke" => (2..=34).contains(&args.len()),
            _ => false,
        };
        if !valid { return Err(format!("line {}: invalid COM argument count", n)); }
        for a in args {
            if matches!(a, Expr::ByRef(_)) { return Err(format!("line {}: COM by-reference arguments are not supported", n)); }
            match type_expr(a, env, sigs, n)? {
                Ty::I64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::Dyn | Ty::F64 => {},
                _ => return Err(format!("line {}: COM accepts scalar or dynamic arguments only", n)),
            }
            if has_dyn_string_concat(a,env,sigs) { return Err(format!("line {}: materialize COM string concatenation into a local first",n)); }
        }
        return Ok(Ty::Dyn);
    }
    let si = match sigs.iter().position(|v| v.name == *id) {
        Some(si) => si,
        None if EXTERNS.with(|c| c.borrow().contains(id)) => {
            // Extend-System C boundary (docs/EXTEND-BRIDGE.md):
            // free arity (omitted arguments read NIL in C through
            // hb_pcount/hb_param); every argument must marshal to
            // a Dyn casilla. Dyn-held arrays cross read-only (2.4)
            // and integer-result codeblocks cross as tag-7 (2.5);
            // hashes, dates and statically-typed arrays stay named
            // rejections; floats cross as tag-5 Dyn casillas
            // (value bits in the payload); the C side only BORROWS
            // during the call.
            if args.len() as u64 > dyn_float::MAX_ARGC {
                return Err(format!("line {}: Extend argument count exceeds INT_MAX",n));
            }
            for a in args.iter() {
                if let Expr::ByRef(vn) = a {
                    // `@x` across the C boundary (milestone 2.2):
                    // x must be a Dyn local so its 16-byte casilla
                    // address can cross; hb_stor* writes through it.
                    match env.iter().find(|x| x.name == *vn) {
                        Some(x) if x.ty == Ty::Dyn => continue,
                        Some(_) => return Err(format!("line {}: `@{}` across the C Extend boundary needs a Dyn (NIL-able) local in this increment (docs/EXTEND-BRIDGE.md)", n, vn)),
                        None => return Err(format!("line {}: `@{}` names no local (docs/EXTEND-BRIDGE.md)", n, vn)),
                    }
                }
                match type_expr(a, env, sigs, n)? {
                    Ty::I64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::Dyn | Ty::F64 => {}
                    // Milestone 2.5: an integer-result codeblock
                    // crosses as a tag-7 Dyn casilla {7, codeptr}.
                    Ty::Block(_, BRet::Int) => {}
                    Ty::Block(_, _) => return Err(format!("line {}: only codeblocks whose body returns an INTEGER cross the C Extend boundary in this increment (docs/EXTEND-BRIDGE.md)", n)),
                    other => return Err(format!("line {}: {} argument cannot cross the C Extend boundary in this increment (docs/EXTEND-BRIDGE.md)", n, ty_name(other))),
                }
            }
            // expr_ty is post-check only: validate every argument
            // before inspecting a producer nested inside it. Invalid
            // names/arities must keep their normal diagnostic.
            for a in args.iter() {
                if has_dyn_string_concat(a,env,sigs) {
                    return Err(format!("line {}: Dyn/string concat temporary across C Extend is not in this increment; materialize into a local first",n));
                }
            }
            return Ok(Ty::Dyn);
        }
        None => {
            // Class instantiation: `Animal()` creates a tag-13
            // object. The constructor never runs implicitly
            // (registered semantics; explicit `:New()` only).
            if let Some(ci) = class_find(id) {
                if !args.is_empty() {
                    return Err(format!("line {}: `{}(...)` with arguments is not in this increment (call `:New(...)` on the instance)", n, id));
                }
                return Ok(Ty::Obj(ci));
            }
            return Err(format!("line {}: unknown function `{}` (must be defined before use; a C extension function is declared with EXTERNAL and its object linked - docs/EXTEND-BRIDGE.md)", n, id));
        }
    };
    if method_valtype::parameter(id,0) && (args.len()!=1 || args.iter().any(|a|matches!(a,Expr::ByRef(_)))) {return Err(format!("line {}: method ValType observer `{}` needs one typed object, not omitted or byref",n,id));}
    let sig_string_copy = sigs[si].string_iter_copy.clone();
    let (sig_params, sig_borrowed, sig_arr_moved, sig_aview, sig_ret, sig_inferred) = {
        let s = &sigs[si];
        (s.params.clone(), s.borrowed.clone(), s.arr_moved.clone(), s.aview.clone(), s.ret, s.inferred.clone())
    };
    if VARIADIC_HEADERS.with(|v|v.borrow().contains_key(id)) {
        for a in args {
            if matches!(a,Expr::ByRef(_)) {return Err(format!("line {}: variadic calls require by-value scalar arguments in this increment",n));}
        }
    }
    if args.len() > sig_params.len() {
        // EXTRA arguments stay rejected (multiarg registered limit):
        // hb_PValue introspection names only the declared list.
        return Err(format!("line {}: `{}` takes {} argument(s), got {}", n, id, sig_params.len(), args.len()));
    }
    for i in 0..sig_params.len() {
        if sig_string_copy[i] && (args.get(i).is_none() || matches!(args.get(i), Some(Expr::ByRef(_)))) {
            return Err(format!("line {}: string iterator observer `{}` requires an explicit by-value string argument", n, id));
        }
        if root_position(id,i) {
            match args.get(i) {
                Some(Expr::ByRef(v)) if static_dyn(v) => {},
                _=>return Err(format!("line {}: persistent root parameter {} of `{}` requires @persistent-root; by-value, omitted and ordinary LOCAL sources are not supported",n,i+1,id)),
            }
        }
    }
    if args.len() < sig_params.len() {
        // Harbour fills omitted trailing parameters with NIL
        // (multiarg). Sticky evidence: the fixpoint forces those
        // parameters to the tagged union (Dyn); codegen pads the
        // boundary with NIL casillas (tag 1). Monotone false->true.
        for i in args.len()..sig_params.len() {
            sigs[si].nil_ev[i] = true;
        }
    }
    // A call with a defaulted-Dyn parameter is screened at runtime for a tag-13 argument (see the call
    // codegen). That screen releases only flat owned casillas (string, float, Dyn), so in the same call no
    // other argument may be `@` (its casilla is a slot ADDRESS) or object-typed (its casilla holds a moved or
    // retained reference): named rejection, a conscious cut of this increment. The checks run INSIDE the
    // argument loop below, reusing the type already computed there (no second type_expr, no extra moves).
    let dd_call = CLASSES.with(|c| !c.borrow().is_empty()) && DEFAULT_DYN.with(|m| m.borrow().iter().any(|(nm, j)| *nm == sigs[si].name && *j < args.len()));
    for (i, a) in args.iter().enumerate() {
        if dd_call && matches!(a, Expr::ByRef(_)) {
            return Err(format!("line {}: a `@` argument (argument {}) in a call to `{}`, which has a parameter without type evidence, is outside the dynamic increment in this increment (the boundary screen for object values could not release it)", n, i + 1, id));
        }
        // An EXPLICIT NIL argument (an empty Argument in the
        // source or a literal NIL) is the same boundary event as
        // a trailing omission: the parameter must carry NIL, so
        // the fixpoint forces it to the tagged union (Dyn).
        if matches!(a, Expr::Nil) && i < sigs[si].nil_ev.len() {
            sigs[si].nil_ev[i] = true;
        }
        // Float-argument evidence for the NEXT inference round
        // (63zd): recorded even against a placeholder parameter,
        // ahead of every per-argument check below. Date scalar
        // evidence is also carried through forwarding/identity calls.
        // Other non-literal types retain their existing contract. A mid-round error
        // here is swallowed on purpose: the placeholder path
        // skips checks anyway, and the inferred path re-runs
        // type_expr below, where the same error propagates.
        if !matches!(a, Expr::ByRef(_)) && i < sigs[si].arg_ev.len() {
            // Literal argument-type evidence (multiarg): integer,
            // string and logical literals are stable across the
            // fixpoint, like the established float trail. Varying
            // types across call sites merge to the tagged union
            // (Harbour retypes the parameter per call; Dyn is that
            // union here); an integer/float mix keeps the 63zd
            // I64 -> F64 lift.
            let ev = match a {
                Expr::Int(_) => Some(Ty::I64),
                Expr::Str(_) => Some(Ty::Str),
                Expr::Log(_) => Some(Ty::Bool),
                // This is an evidence-only pass: it must not leave moves behind, or the
                // real check of the same argument (below) sees its owned variables as
                // already moved (F(G(s), d) was rejected as a use after move).
                _ => {
                    let saved: Vec<Local> = env.to_vec();
                    let ty = type_expr(a, env, sigs, n);
                    env.clone_from_slice(&saved);
                    match ty {
                        Ok(Ty::F64) => Some(Ty::F64),
                        Ok(Ty::Date) => Some(Ty::Date),
                        // Int(...) has an exact I64 result, including when its
                        // operand is a DATA/Dyn value. A method forwarding that
                        // parameter through Int again has no body-only pin:
                        // ignoring the typed call argument creates DEFAULT_DYN
                        // and its object-safe boundary screen rejects even Self.
                        // Record this explicit numeric conversion before the
                        // defaulting phase, without accepting arbitrary scalar
                        // variables or relaxing the boundary screen.
                        Ok(Ty::I64) if i > 0
                            && METHOD_CLASS.with(|m| m.borrow().contains_key(id))
                            && !MACRO_CONTEXT.with(|v| v.get())
                            && !method_arrays::active()
                            && !method_results::active()
                            && !timestamp::object_lifetimes()
                            && matches!(a, Expr::Call(b, _) if super::is_builtin(b, "int")) => Some(Ty::I64),
                        // Ordinary methods can also receive already typed
                        // scalar locals (e.g. combo:Item(nIndex), browse
                        // coordinates) without a literal in that position.
                        // Wait until the caller's signature has converged far
                        // enough to exclude its uninferred I64 placeholders.
                        // Do not change the default constructor forwarding
                        // contract or admit arbitrary tagged values as evidence.
                        Ok(t @ (Ty::I64 | Ty::Bool | Ty::Str)) if i > 0
                            && METHOD_CLASS.with(|m| m.borrow().contains_key(id))
                            && !id.ends_with("__new")
                            && !SYNTH_NEW.with(|m| m.borrow().contains(&CUR_FN.with(|c| c.borrow().clone())))
                            && !MACRO_CONTEXT.with(|v| v.get())
                            && !method_arrays::active()
                            && !method_results::active()
                            && !timestamp::object_lifetimes()
                            && CUR_FN.with(|c| sigs.iter().find(|s| s.name == *c.borrow())
                                .is_some_and(|s| s.inferred.iter().all(|&v| v))) => Some(t),
                        Ok(Ty::Obj(c)) if !(i == 0 && METHOD_CLASS.with(|m| m.borrow().contains_key(id))) => Some(Ty::Obj(c)), // C16 (never Self): object call-site evidence; native GUI methods join related classes below
                        Ok(Ty::Str|Ty::StrOwn) if VALTYPE_SCALAR_COPY.with(|v|v.get()>0) => Some(Ty::StrOwn),
                        // A normal method receiving both a literal string and an
                        // owned string (e.g. TControl:SetText("ready") and
                        // TControl:SetText(AllTrim(Str(n)))) must not remain
                        // pinned to rodata just because the computed call was
                        // ignored as evidence. Feed the owned representation
                        // into the existing monotonic merge: Str + StrOwn -> Dyn.
                        // On the next round the ordinary tagged-string copy ABI
                        // admits both callers without moving the caller's local.
                        // A non-constructor method receiving only an owned
                        // string also needs its exact StrOwn evidence instead
                        // of falling into DEFAULT_DYN beside an object receiver.
                        // Keep constructor-only computed-string behavior and
                        // the Self/byref/other runtime profiles unchanged.
                        Ok(Ty::StrOwn) if i > 0
                            && METHOD_CLASS.with(|m| m.borrow().contains_key(id))
                            && !MACRO_CONTEXT.with(|v| v.get())
                            && !method_arrays::active()
                            && !method_results::active()
                            && !timestamp::object_lifetimes()
                            && (!id.ends_with("__new")
                                || matches!(sigs[si].arg_ev[i], Some(Ty::Str | Ty::StrOwn | Ty::Dyn))) => Some(Ty::StrOwn),
                        _ => None,
                    }
                },
            };
            if let Some(e) = ev {
                // A constructor (e.g. TLabel:New(oParent,...)) or an
                // ordinary method can be called with multiple related GUI
                // classes. Keep their shared ancestor as object evidence,
                // without admitting Dyn -> Obj or changing the object ABI.
                let join_objects = i > 0 && super::gui_native::active()
                    && METHOD_CLASS.with(|m| m.borrow().contains_key(id))
                    && !MACRO_CONTEXT.with(|v| v.get())
                    && !method_arrays::active()
                    && !method_results::active()
                    && !timestamp::object_lifetimes();
                sigs[si].arg_ev[i] = merge_call_evidence(sigs[si].arg_ev[i], e, join_objects);
            }
        }
        if !sig_inferred.get(i).copied().unwrap_or(false) && !sig_aview[i] {
            // Placeholder parameter (order-independent fixpoint,
            // pre-convergence or genuinely uninferable): no
            // per-argument TYPE check is meaningful against it, and
            // flags flipped on a placeholder could persist into
            // the converged table. The callee's pin error is
            // the diagnostic; when the parameter gains evidence
            // in a later round, this call site is re-checked.
            // The argument expression itself must still be VALID:
            // an unknown function nested here otherwise escaped
            // every check and panicked apply_moves' expect (t1369;
            // preexisting since the placeholder skip, verifier
            // results-63f29286/panic-minimized-afc00014). Mid-round
            // errors are dropped like any other; the converged
            // round reports them by name.
            if !matches!(a, Expr::ByRef(_)) {
                let ta=type_expr(a, env, sigs, n)?;
                if VARIADIC_HEADERS.with(|v|v.borrow().contains_key(id)) && !matches!(ta,Ty::I64|Ty::Bool|Ty::Str|Ty::StrOwn|Ty::F64) && !matches!(a,Expr::Nil) {
                    return Err(format!("line {}: variadic calls require typed scalar or literal NIL arguments in this increment",n));
                }
            }
            continue;
        }
        // ains piece 1b (spec v3): an array-view parameter receives a
        // caller-frame header {kind, ptr, len}; the argument LENDS its
        // array for the call, read-only. Sources: an array variable
        // (boundary whole-array view - the owner is FROZEN for the
        // whole call, not moved), an element of an array of arrays
        // (sub-view via the accessor), or another view parameter
        // (pass-through). `@` on a view and every other shape are
        // named rejections - never a silent fallback to the owned
        // move contract.
        if sig_aview[i] {
            if optional_empty::parameter(id,i) {
                if matches!(a,Expr::Nil){continue;}
                if optional_empty::mutable_parameter(id,i) && !matches!(a,Expr::Var(v) if env.iter().any(|x|x.name==*v&&matches!(x.ty,Ty::DArr|Ty::DArrU))){return Err(format!("line {}: mutable optional array needs a local flat tagged array variable or NIL",n));}
                if matches!(a,Expr::Var(v) if module_static::current(v).is_some() || is_sarr(v)){return Err(format!("line {}: persistent array sources for optional empty-array views remain outside this increment",n));}
                if !matches!(a,Expr::Var(v) if env.iter().rev().any(|x|x.name==*v&&matches!(x.ty,Ty::Arr(_)|Ty::DArr|Ty::DArrU|Ty::DArr2|Ty::DArr3|Ty::DArr4|Ty::DArrS|Ty::DArrDyn|Ty::AView))) {
                    return Err(format!("line {}: optional empty-array view takes NIL, an omitted argument or an array variable; dynamic sources, temporaries and by-reference arguments remain outside this increment",n));
                }
            }
            if let Expr::ByRef(vn) = a {
                return Err(format!("line {}: `@{}` on an array-view parameter would alias the view - array views are read-only and non-owning (ains piece 1b)", n, vn));
            }
            let vroot: &String = match a {
                Expr::Var(v) => {
                    match env.iter().find(|x| x.name == *v).map(|x| x.ty) {
                        Some(t) if matches!(t, Ty::Arr(_) | Ty::DArr | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::DArrDyn | Ty::AView | Ty::Dyn) => v,
                        Some(Ty::DArrU) => v,
                        Some(t) => return Err(format!("line {}: argument {} of `{}` must be an array variable or element for the array-view parameter, got {}", n, i + 1, id, ty_name(t))),
                        None => return Err(format!("line {}: undefined variable `{}`", n, v)),
                    }
                }
                Expr::Index(rid, ie) => {
                    let rty = match env.iter().find(|x| x.name == *rid).map(|x| x.ty) {
                        Some(t) if matches!(t, Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::AView) => t,
                        Some(t) => return Err(format!("line {}: argument {} of `{}`: a sub-view element comes from an array of arrays or another view, got {}", n, i + 1, id, ty_name(t))),
                        None => return Err(format!("line {}: undefined variable `{}`", n, rid)),
                    };
                    if type_expr(ie, env, sigs, n)? != Ty::I64 {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    // ains piece 1b guardrail (independent review of
                    // 243209ae): the index evaluates BEFORE the
                    // sub-view header is built, and type_expr does
                    // not apply the index's moves (apply_moves runs
                    // per statement), so an index that mentions the
                    // owner - always through an indirect call, a
                    // direct mention is not an integer - can consume
                    // or mutate the array under the view (verifier
                    // repros index_consume_only / own_index_mutate:
                    // runtime Bound error vs Harbour rc 0). Reject
                    // the mention nominally; the workaround is a
                    // local computed before the call. The AView
                    // exemption is defensive only: a call in the
                    // index of a view root (f(s[count(s)])) is
                    // already rejected by earlier checks in this
                    // increment - NOT an admitted shape (registered
                    // limitation, view_selfidx).
                    if rty != Ty::AView && expr_mentions(ie, rid) {
                        return Err(format!("line {}: the index of a view argument may not mention the viewed array `{}` (an indirect call there could consume or mutate it before the sub-view exists); compute the index into a local first (ains piece 1b)", n, rid));
                    }
                    rid
                }
                _ => return Err(format!("line {}: argument {} of `{}` must be an array variable or element for the array-view parameter (ains piece 1b)", n, i + 1, id)),
            };
            // The owner is frozen for the whole call: not moved (this
            // runs after any index expression of THIS argument), and
            // no other argument may mention the same root (mirrors
            // the borrow clash check).
            if env.iter().find(|x| x.name == *vroot).map(|x| x.moved).unwrap_or(true) {
                return Err(format!("line {}: use of moved value `{}`", n, vroot));
            }
            for (j, b) in args.iter().enumerate() {
                if j != i && aview_mentions(b, vroot) {
                    return Err(format!("line {}: `{}` is viewed by argument {}; no other argument of the same call may mention it", n, vroot, i + 1));
                }
            }
            sigs[si].aview[i] = true;
            continue;
        }
        if let Expr::ByRef(vn) = a {
            if root_position(id,i) && static_dyn(vn) {
                if !matches!(env.iter().find(|v|v.name==*vn),Some(v) if v.ty==Ty::Dyn && !v.moved) {
                    return Err(format!("line {}: persistent root argument `{}` has invalid storage",n,vn));
                }
                continue;
            }
            // `@x` (hk216 family): the callee gets an EXCLUSIVE
            // borrow of the caller's own slot for the duration of
            // the call; writes land in the caller's variable.
            // Scalars and owned strings only in this increment;
            // collections wait on the user's RC decision (analysis
            // not done). Divergence REGISTERED: Harbour allows
            // aliasing `@x, @x` (hk219); here one exclusive borrow
            // per call, so the original program is not compatible.
            let (vty, vmoved) = match env.iter().find(|x| x.name == *vn) {
                Some(v) => (v.ty, v.moved),
                None => return Err(format!("line {}: `@{}` names no visible variable", n, vn)),
            };
            if vmoved {
                return Err(format!("line {}: `@{}` after its value moved out", n, vn));
            }
            if vty == Ty::Str {
                return Err(format!("line {}: `@{}` needs an owned string slot; `{}` holds a borrowed (rodata) string in this increment", n, vn, vn));
            }
            if !matches!(vty, Ty::I64 | Ty::Bool | Ty::StrOwn) {
                return Err(format!("line {}: `@` on arrays, hashes, codeblocks and Dyn is not in this increment (the sharing analysis is pending the user's RC decision)", n));
            }
            if !(sig_params[i] == vty || (vty == Ty::StrOwn && sig_params[i] == Ty::Str)) {
                return Err(format!("line {}: argument {} of `{}` must be {}, got {}",
                    n, i + 1, id, ty_name(sig_params[i]), ty_name(vty)));
            }
            for (j, b) in args.iter().enumerate() {
                if j == i { continue; }
                let clash = match b {
                    Expr::ByRef(w) => w == vn,
                    other => expr_mentions(other, vn),
                };
                if clash {
                    return Err(format!("line {}: cannot borrow `{}` exclusively: another argument uses it in the same call (Harbour allows this alias, hk219 - registered divergence)", n, vn));
                }
            }
            continue;
        }
        // A MIDDLE cell as an argument: f(a[i]) on an array of
        // arrays. Harbour SHARES the child with the callee
        // (oracles hk73 reads, hk78 growth, hk86 element write,
        // hk87 shrink - all visible back in the caller). This
        // increment passes the child cell's ADDRESS: the callee
        // borrows it exclusively for the call, so growth/shrink/
        // writes land in the owner's cell and read back exactly
        // like Harbour, while the single-owner model stays intact
        // (the borrow ends at the return; escapes are rejected by
        // the post-pass). NOT Harbour sharing: no alias survives
        // the call (registered difference family D5/D7).
        if let Expr::Index(rid, ie) = a {
            let root = env.iter().find(|v| v.name == *rid);
            if let Some(v) = root {
                // One level deeper (33k): f(a[i]) on a THREE-level
                // array borrows a middle whose cells are child
                // arrays {ptr, len} - the callee pins DArr2
                // (oracles hk93-hk96). Same walk, same rules.
                if v.ty == Ty::AView {
                    // ains piece 1b: f(a[k]) where `a` is itself a
                    // view parameter - a sub-view. The callee
                    // position joins the view contract (transitive
                    // fixpoint); the owner stays frozen for the call.
                    sigs[si].aview[i] = true;
                    if v.moved {
                        return Err(format!("line {}: use of moved value `{}`", n, rid));
                    }
                    if type_expr(ie, env, sigs, n)? != Ty::I64 {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    for (j, b) in args.iter().enumerate() {
                        if j != i && aview_mentions(b, rid) {
                            return Err(format!("line {}: `{}` is viewed by argument {}; no other argument of the same call may mention it", n, rid, i + 1));
                        }
                    }
                    continue;
                }
                let borrow_match = (v.ty == Ty::DArr2 && sig_params[i] == Ty::DArr)
                    || (v.ty == Ty::DArr3 && sig_params[i] == Ty::DArr2);
                if borrow_match {
                    if v.moved {
                        return Err(format!("line {}: use of moved value `{}`", n, rid));
                    }
                    if sig_arr_moved[i] {
                        return Err(format!("line {}: parameter {} of `{}` already receives an owned array elsewhere; it cannot also borrow `a[i]`", n, i + 1, id));
                    }
                    if type_expr(ie, env, sigs, n)? != Ty::I64 {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    // The index expression itself may have MOVED the
                    // root (f(a[g(a)]): evaluated before the walk):
                    // reject instead of borrowing nulled slots.
                    if env.iter().find(|v| v.name == *rid).map(|v| v.moved).unwrap_or(true) {
                        return Err(format!("line {}: the index expression moves `{}`; compute the index first", n, rid));
                    }
                    // Same class, closed nominally (diag after the
                    // 243209ae independent review): the check above
                    // reads env.moved, but type_expr does not apply
                    // the index's moves (apply_moves runs per
                    // statement), so an index that mentions the root
                    // - only possible through an indirect call, a
                    // direct mention is not an integer - can consume
                    // or mutate it before the borrow is taken
                    // (repros borrowidxmove2 / borrowidxmutate:
                    // runtime Bound error vs Harbour rc 0). Reject
                    // the mention; workaround: compute the index
                    // into a local first. hk86 write-borrow contract
                    // untouched: plain/loop-var indices unchanged.
                    if expr_mentions(ie, rid) {
                        return Err(format!("line {}: the index of a borrowed element may not mention the owner array `{}` (an indirect call there could consume or mutate it before the borrow); compute the index into a local first", n, rid));
                    }
                    // No aliasing inside one call: no other argument
                    // may mention the same root (two live borrows, or
                    // a move while borrowed, are unsound).
                    for (j, b) in args.iter().enumerate() {
                        if j != i && expr_mentions(b, rid) {
                            return Err(format!("line {}: `{}` is borrowed by argument {}; no other argument of the same call may mention it", n, rid, i + 1));
                        }
                    }
                    if !sigs[si].aview[i] {
                        sigs[si].borrowed[i] = true;
                    }
                    continue;
                }
            }
        }
        // A Dyn parameter receives an arithmetic expression with a Dyn
        // operand through the Dyn route (a float payload is combined by kind).
        if sig_params[i] == Ty::Dyn { mark_dynplus(a, env, sigs, n); }
        let ta = type_expr(a, env, sigs, n)?;
        if VARIADIC_HEADERS.with(|v|v.borrow().contains_key(id)) && !matches!(ta,Ty::I64|Ty::Bool|Ty::Str|Ty::StrOwn|Ty::F64) && !matches!(a,Expr::Nil) {
            return Err(format!("line {}: variadic calls require typed scalar or literal NIL arguments in this increment",n));
        }
        if (method_arrays::active()||timestamp::object_lifetimes()) && sig_params[i]==Ty::StrOwn{return Err(format!("line {}: B2 owned-string parameters are outside argument-unwind scope",n));}
        if method_results::active() && ta==Ty::Dyn && sig_params[i]==Ty::I64{return Err(format!("line {}: B1 does not implicitly extract a Dyn call argument as integer; use a typed local",n));}
        if ta==Ty::Dyn && sig_params[i]==Ty::I64 && FD1_FLOATY.with(|v| v.get()) {
            return Err(format!("line {}: a dynamic value passed to the integer parameter {} of `{}` is a covered LIMIT (FD2c): in a program with a float source the value can be a float at run time, Harbour passes it through and this call would extract an integer and fail with a type error; assign it to a LOCAL declared without a value first", n, i + 1, id));
        }
        if ta==Ty::Dyn && sig_params[i]==Ty::I64 && RETYPED_VAL_FUNCTIONS.with(|v|v.borrow().contains(&CUR_FN.with(|c|c.borrow().clone()))) {
            return Err(format!("line {}: retyped VAL parameter to a static integer parameter is not covered in this increment; use a Dyn receiver",n));
        }
        if !method_results::active() && method_valtype::parameter(id,i) {method_valtype::argument(id,a,ta,n)?;}
        if dd_call && !(i==0 && SETGET_SEND.with(|c| c.replace(false))) && !(i==0 && matches!(a, Expr::SelfObj) && SYNTH_NEW.with(|m| m.borrow().contains(&CUR_FN.with(|c| c.borrow().clone())))) && !((method_results::active()||timestamp::scalar_empty()) && i==0 && METHOD_CLASS.with(|m|m.borrow().contains_key(id))) && !method_results::position(id,i) && matches!(ta, Ty::Obj(_)) && !DEFAULT_DYN.with(|m| m.borrow().contains(&(sigs[si].name.clone(), i))) {
            return Err(format!("line {}: an object argument (argument {}) in a call to `{}`, which has a parameter without type evidence, is outside the dynamic increment in this increment (the boundary screen for object values could not release its reference)", n, i + 1, id));
        }
        if ta == Ty::AView && !sig_aview[i] {
            // ains piece 1b (transitive fixpoint): passing a view
            // parameter whole forces the callee position into the
            // view contract too; the owner stays frozen for the call.
            if let Expr::Var(v) = a {
                sigs[si].aview[i] = true;
                if env.iter().find(|x| x.name == *v).map(|x| x.moved).unwrap_or(true) {
                    return Err(format!("line {}: use of moved value `{}`", n, v));
                }
                for (j, b) in args.iter().enumerate() {
                    if j != i && aview_mentions(b, v) {
                        return Err(format!("line {}: `{}` is viewed by argument {}; no other argument of the same call may mention it", n, v, i + 1));
                    }
                }
                continue;
            }
        }
        if let Ty::Arr(_) = ta {
            // A static root array argument is COPIED at the
            // boundary into a flat dynamic array the callee owns
            // and frees (33l). Oracle hk98: Harbour SHARES the
            // array (callee writes and growth are visible in the
            // caller), so the copy is a registered D5/D7-family
            // difference pending the user's contract decision -
            // NOT sharing. Only a variable argument and only a
            // flat dynamic-array parameter pin; anything deeper
            // stays a named rejection.
            if sig_params[i] != Ty::DArr || !matches!(a, Expr::Var(_)) {
                return Err(format!("line {}: a static array argument is copied at the boundary only into a flat dynamic-array parameter, from a variable, in this increment", n));
            }
            continue;
        }

        if ta == Ty::DArrU {
            return Err(format!("line {}: the element type of the argument is unknown until its first `AAdd` (pin it first)", n));
        }
        // Preserve a named string passed by value to a normal GUI method,
        // just as for the existing Dyn/observer copy boundary. Elsewhere
        // a moved string is still rejected on any subsequent use.
        if ta == Ty::Str || ta == Ty::StrOwn {
            if let Expr::Var(v) = a {
                if let Some(_) = env.iter().find(|x| x.name == *v && x.byref && matches!(x.ty, Ty::Str | Ty::StrOwn) && module_static::current(&x.name) != Some(Ty::StrOwn)) {
                    return Err(format!("line {}: passing borrowed parameter `{}` by value moves it out of its owner - not Harbour semantics; derive a value instead (for example a concatenation)", n, v));
                }
                // A Dyn target CLONES at the boundary (the
                // caller keeps its value), so no move is marked.
                if sig_params[i] != Ty::Dyn && !sig_string_copy[i] && !valtype_scalar_copy(id,a,sigs)
                    && !gui_method_string_value(id, i, Some(sig_params[i]), a)
                    && module_static::current(v) != Some(Ty::StrOwn) {
                    if let Some(x) = env.iter_mut().find(|x| x.name == *v && matches!(x.ty, Ty::Str | Ty::StrOwn)) { x.moved = true; }
                }
            }
        }
        // A hash LITERAL argument has no emission path in
        // argument position (33o): only variables move into a
        // hash parameter. Named rejection instead of the cg
        // unreachable.
        if ta == Ty::Hash && !matches!(a, Expr::Var(_)) {
            return Err(format!("line {}: a hash argument is a variable in this increment (assign the literal first)", n));
        }
        // A parameter that only reached the tagged slot because no evidence
        // existed (DEFAULT_DYN) must never receive the shared module array or
        // an alias of it: Harbour would alias the one object (probe p6), and
        // the defaulted slot would accept it silently because the types agree.
        // Checked before the acceptance test so inference converging to Dyn
        // cannot skip it.
        if let Expr::Var(v) = a {
            if !shared_local::active() && module_static::current(v) == Some(Ty::Dyn) && DEFAULT_DYN.with(|m| m.borrow().contains(&(sigs[si].name.clone(), i))) {
                return Err(format!("line {}: passing the shared module array `{}` as argument {} of `{}` is outside the dynamic increment in this increment (Harbour would alias the one object; measured in probe p6, deferred)", n, v, i + 1, id));
            }
        }
        // A defaulted-Dyn parameter (no body evidence of its type) never receives an
        // object: Harbour shares the one object, and every consumer of the returned
        // tagged reference (print, FILE, SET, sequence temporaries, ...) would need its
        // own tag-13 release (probed: print item, LOCAL init in a loop, FILE, SET, multi-item print and a
// discarded call each leaked one reference per turn). Named rejection, not an ownership claim.
        if matches!(ta, Ty::Obj(_)) && !method_results::position(id,i) && DEFAULT_DYN.with(|m| m.borrow().contains(&(sigs[si].name.clone(), i))) {
            return Err(format!("line {}: passing an object as argument {} of `{}` is outside the dynamic increment in this increment (the parameter has no type evidence and defaults to the tagged slot, whose returned object reference would need a per-consumer release)", n, i + 1, id));
        }
        let ok = ta == sig_params[i]
            || (ta == Ty::Dyn && sig_params[i] == Ty::I64)  // runtime extract (nil -> clean type error)
            || (ta == Ty::Dyn && matches!(a, Expr::Var(_)) && matches!(sig_params[i], Ty::Str | Ty::StrOwn) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())) // DYNARG-1: a local Dyn variable to a string parameter, tag checked at run time
            // In the Windows GUI path a proven owned-string method
            // parameter may take a tagged local (e.g. a COM field checked
            // with ValType). Reuse the existing DYNARG-1 codegen: it tests
            // tags 2/4, copies the string for the callee, and rejects other
            // kinds. No dynamic-object screen is disabled; no rodata
            // borrowing, byref, temporary or array conversion is added.
            || (ta == Ty::Dyn && sig_params[i] == Ty::StrOwn
                && i > 0 && matches!(a, Expr::Var(v) if env.iter().rev().any(|l| l.name == *v && l.ty == Ty::Dyn && !l.byref))
                && super::gui_native::active()
                && METHOD_CLASS.with(|m| m.borrow().contains_key(id))
                && !id.ends_with("__new")
                && !MACRO_CONTEXT.with(|v| v.get())
                && !method_arrays::active()
                && !method_results::active()
                && !timestamp::object_lifetimes())
            || (ta == Ty::I64 && sig_params[i] == Ty::F64) // integer converts to a double at the boundary (63zd; oracles hk302/hk303/hk307)
            || (matches!(ta,Ty::I64|Ty::F64) && sig_params[i] == Ty::Dyn) // tagged at the call
            || ((ta == Ty::Str || ta == Ty::StrOwn) && sig_params[i] == Ty::Dyn) // cloned to an owned tag-4 payload at the boundary (hk259)
            || ((method_results::active()||timestamp::scalar_empty()) && ta==Ty::Date && sig_params[i]==Ty::Dyn)
            || (ta == Ty::Bool && sig_params[i] == Ty::Dyn) // tagged 3 at the call (hk264)
            || (matches!(ta, Ty::Obj(_)) && sig_params[i] == Ty::Dyn) // object tags 13 in place (sharing, hk-registered)
            || matches!((ta, sig_params[i]), (Ty::Obj(d), Ty::Obj(b)) if class_is_a(d, b)) // is-a: a descendant object fills a base slot
            || (ta == Ty::StrOwn && sig_params[i] == Ty::Str && valtype_scalar_copy(id,a,sigs))
            || (ta == Ty::Str && sig_params[i] == Ty::StrOwn); // rodata: copied at the call boundary
        if !ok {
            // Two codeblocks of different arity: name both arities so
            // the diagnostic is not "must be a codeblock, got a
            // codeblock" (33q, parent-reported defect on t446).
            if let (Ty::Block(wa, wk), Ty::Block(ga, gk)) = (sig_params[i], ta) {
                if wa != ga {
                    return Err(format!("line {}: argument {} of `{}` must be a codeblock of {} argument(s), got a codeblock of {} argument(s)",
                        n, i + 1, id, wa, ga));
                }
                return Err(format!("line {}: argument {} of `{}` must be an {}-returning codeblock, got a {}-returning one",
                    n, i + 1, id,
                    block_ret::bret_name(wk),
                    block_ret::bret_name(gk)));
            }
            // E: a shared module array (or an alias of it) named
            // as the argument gets the S4 scope diagnostic, not a
            // generic type-mismatch riddle.
            if let Expr::Var(v) = a {
                if module_static::current(v) == Some(Ty::Dyn) {
                    return Err(format!("line {}: passing the shared module array `{}` as argument {} of `{}` is outside the dynamic increment in this increment (Harbour would alias the one object; measured in probe p6, deferred)", n, v, i + 1, id));
                }
            }
            return Err(format!("line {}: argument {} of `{}` must be {}, got {}",
                n, i + 1, id,
                ty_name(sig_params[i]), ty_name(ta)));
        }
        // An owned array variable moves into the parameter (the
        // established contract): exclusive with the borrow mode.
        if matches!(ta, Ty::DArr | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS) {
            if sig_borrowed[i] {
                return Err(format!("line {}: parameter {} of `{}` already borrows `a[i]` elsewhere; it cannot also receive an owned array", n, i + 1, id));
            }
            sigs[si].arr_moved[i] = true;
        }
    }
    match sig_ret {
        Some(t) => Ok(t),
        None if CALL_STMT_CTX.with(|c| c.get()) => Ok(Ty::I64), // statement position: value discarded, nothing to release
        None => Err(format!("line {}: `{}` never returns a value; its result cannot be used in an expression in this PoC", n, id)),
    }
}


#[cfg(test)]
mod object_evidence_tests {
    use super::*;
    use super::super::ClassInfo;

    fn cls(name: &str, parent: Option<u32>) -> ClassInfo {
        ClassInfo {
            name: name.into(), parent, own_start: 0, ndatas: 0,
            datas: vec![], slots: vec![], virtuals: vec![],
            inline_methods: std::collections::HashSet::new(), ctor: None,
            inits: vec![],
        }
    }

    #[test]
    fn arg_evidence_merge_fix06f() {
        let old = CLASSES.with(|c| std::mem::replace(&mut *c.borrow_mut(), vec![
            cls("TControl", None), cls("TForm", Some(0)),
            cls("Menu", Some(1)), cls("Viewer", Some(1)),
            cls("Panel", Some(0)), cls("Unrelated", None),
        ]));
        let join = |a, b| merge_call_evidence(Some(a), b, true);
        assert_eq!(join(Ty::Obj(2), Ty::Obj(3)), Some(Ty::Obj(1)));
        assert_eq!(join(Ty::Obj(3), Ty::Obj(2)), Some(Ty::Obj(1)));
        assert_eq!(join(Ty::Obj(2), Ty::Obj(1)), Some(Ty::Obj(1)));
        assert_eq!(join(Ty::Obj(1), Ty::Obj(2)), Some(Ty::Obj(1)));
        assert_eq!(join(Ty::Obj(1), Ty::Obj(4)), Some(Ty::Obj(0)));
        assert_eq!(join(Ty::Obj(0), Ty::Obj(3)), Some(Ty::Obj(0)));
        assert_eq!(join(Ty::Obj(2), Ty::Obj(5)), Some(Ty::Dyn));
        assert_eq!(join(Ty::Obj(2), Ty::I64), Some(Ty::Dyn));
        assert_eq!(join(Ty::Obj(2), Ty::Dyn), Some(Ty::Dyn));
        assert_eq!(join(Ty::Dyn, Ty::Obj(2)), Some(Ty::Dyn));
        assert_eq!(join(Ty::I64, Ty::F64), Some(Ty::F64));
        assert_eq!(merge_call_evidence(Some(Ty::Obj(2)), Ty::Obj(3), false), Some(Ty::Dyn));
        CLASSES.with(|c| *c.borrow_mut() = old);
    }
}
