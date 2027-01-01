// type_expr_blocklit_hashlit, extracted from hbc.rs in
// round 224 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-223: the code moved verbatim, with
// NO dedent (the match sits at the same depth in this
// fn as in type_expr, so all 301 arm lines are
// byte-identical, including the 1 blank line; the span
// carries no multiline-string continuations). The
// inverse check in move224.py compares 0 lines
// different, before writing hbc.rs. Fourth arm
// extraction from type_expr, the expression type
// checker: the BlockLit, SelfObj, guarded Send, Send,
// SelfGet, DArrNew and HashLit arms (seven match arms),
// the contiguous run after the ArrLit..Index4
// replacement arm, moved together. The guarded Send arm
// keeps its guard verbatim in its own replacement arm
// (round-216 lesson), so a Send that fails the guard
// still falls through to the unguarded Send below it;
// because the guarded arm sits mid-span, three
// replacement arms preserve match order and
// exhaustiveness exactly: BlockLit|SelfObj, the guarded
// Send, then Send|SelfGet|DArrNew|HashLit (a handles
// guard would break exhaustiveness: the type_expr match
// has no wildcard arm, round-209 lesson). The span
// carries 55 return statements, 0 break and 0 continue.
// The returns are equivalent here because the match is
// the tail expression of type_expr and this fn returns
// the same Result, so a return from either fn delivers
// the same value to the same caller. BlockLit checks
// the codeblock body under the IN_BLOCK and
// shared-block-params guards, restoring both on every
// path. SelfObj types Self as the current method class,
// rejecting Self outside a method. The guarded Send
// lowers obj:&name(...) dynamic dispatch through
// lower_dyn_send and records the lowering. Send types
// obj:msg(...): the refeval receiver rejection, the
// FOR EACH enumerator pseudo-messages, the B1
// method-results route, method dispatch with the
// receiver as explicit leading argument (constructors
// typed at the receiver class), the universal
// ClassName, DATA reads, virtual ACCESS members, and
// the no-member rejection. SelfGet types ::name inside
// a method the same way. DArrNew types the empty array
// literal as DArrU. HashLit types hash literals with
// string keys and tagged-scalar values.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// check_block_body, class_name, data_lookup,
// data_obj_get, lower_dyn_send, method_lookup,
// nil_method_arg_nothrow, receiver_pin_class,
// refeval_root, scope_check, ty_name, type_expr,
// virtual_lookup; sibling modules dyn_live_ck,
// method_arrays, method_results, module_static,
// shared_local; thread-locals CAPTURE_MODE, CLASSES,
// CURDIR_LINUX_NATIVE, CUR_METHOD_CLASS,
// DECIMAL_LOCAL_PROFILE, DYN_SEND_LOWER,
// ENUM_ARRBASE_USED, ENUM_INDEX_CHECK, ENUM_KEY_CHECK,
// ENUM_OBJ_CHECK, ENUM_OBJ_DEF, ENUM_VALUE_CHECK,
// IN_BLOCK, MACRO_CONTEXT, SEND_SITES,
// SHARED_BLOCK_PARAMS, STMT_SEND, THREADS. All resolve
// via super::. Closures capture only arm parameters
// and locals.
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    check_block_body, class_name, data_lookup, data_obj_get,
    dyn_live_ck, lower_dyn_send, method_arrays, method_lookup,
    method_results, module_static, nil_method_arg_nothrow,
    receiver_pin_class, refeval_root, scope_check, shared_local,
    ty_name, type_expr, virtual_lookup, Expr, Local, Sig, Ty,
    CAPTURE_MODE, CLASSES, CURDIR_LINUX_NATIVE, CUR_METHOD_CLASS,
    DECIMAL_LOCAL_PROFILE, DYN_SEND_LOWER, ENUM_ARRBASE_USED,
    ENUM_INDEX_CHECK, ENUM_KEY_CHECK, ENUM_OBJ_CHECK,
    ENUM_OBJ_DEF, ENUM_VALUE_CHECK, IN_BLOCK, MACRO_CONTEXT,
    SEND_SITES, SHARED_BLOCK_PARAMS, STMT_SEND, THREADS,
};

pub(crate) fn type_expr_blocklit_hashlit(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    match e {
        Expr::BlockLit(id, params, body) => {
            let prev_block = IN_BLOCK.with(|c| c.replace(true));
            let prev_shared=SHARED_BLOCK_PARAMS.with(|v|v.replace(if CAPTURE_MODE.get()==Some(2){params.clone()}else{Vec::new()}));
            let r = check_block_body(*id, params, body, env, sigs, n);
            SHARED_BLOCK_PARAMS.with(|v|*v.borrow_mut()=prev_shared);
            IN_BLOCK.with(|c| c.set(prev_block));
            r
        }
        Expr::SelfObj => match CUR_METHOD_CLASS.with(|c| c.get()) {
            ci if ci >= 0 => Ok(Ty::Obj(ci as u32)),
            _ => Err(format!("line {}: `Self` outside a method", n)),
        },
        Expr::Send(recv, name, args) if name.starts_with("&dyn#") => {
            let disc = STMT_SEND.with(|f| f.replace(false));
            let ci = match type_expr(recv, env, sigs, n)? {
                Ty::Obj(ci) => ci,
                _ => return Err(format!("line {}: `obj:&name(...)` needs a receiver of a declared class (dynamic receiver dispatch is not in this increment)", n)),
            };
            let mut low = lower_dyn_send(recv, name, args, ci, env, sigs, n)?;
            if disc { if let Expr::Call(id, _) = &mut low { *id = "@dynchain_d".to_string(); } }
            DYN_SEND_LOWER.with(|m| { m.borrow_mut().insert((name.clone(), ci), low.clone()); });
            type_expr(&low, env, sigs, n)
        }
        Expr::Send(recv, name, args) => {
            let send_discarded = STMT_SEND.with(|f| f.replace(false));
            if let Some(id) = refeval_root(recv) {
                // `(@x):msg` (S7, chains S8): Harbour compiles the form, and every
                // message through it fails at runtime - oracle re3/a7:
                // BASE/1004 "No exported method" for an existing DATA and
                // an existing exported METHOD alike, while the same sends
                // without `@` print their values (control a13). The subset
                // compiles the send and raises its own runtime type error,
                // matching the measured behavior; argument expressions
                // still type-check. Receivers cover object variables only.
                for a in args { type_expr(a, env, sigs, n)?; }
                return match env.iter().find(|v| v.name == *id) {
                    None => Err(format!("line {}: undefined variable `{}`", n, id)),
                    Some(v) if v.moved => Err(format!(
                        "line {}: use of moved value `{}` (heap values - strings and dynamic arrays - move on assignment, call or return; they do not copy)", n, id)),
                    Some(v) if matches!(v.ty, Ty::Obj(_)) => Ok(Ty::Dyn),
                    _ => Err(format!("line {}: `(@x)` message receivers cover object variables in this increment", n)),
                };
            }
            if (name.eq_ignore_ascii_case("__enumisfirst")||name.eq_ignore_ascii_case("__enumislast")) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())
                && !IN_BLOCK.with(|v|v.get()) && !shared_local::active()
                && matches!(recv.as_ref(),Expr::Var(id) if ENUM_INDEX_CHECK.with(|v|v.borrow().contains(id)) && env.iter().rev().find(|v|v.name==*id).map_or(false,|v|matches!(v.ty,Ty::Dyn|Ty::Str) && v.ro)) {
                if !args.is_empty(){return Err(format!("line {}: __enumIsFirst/__enumIsLast only support active scalar iterator getters without arguments",n));}
                return Ok(Ty::Bool);
            }
            if name.eq_ignore_ascii_case("__enumkey") && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())
                && !IN_BLOCK.with(|v|v.get()) && !shared_local::active()
                && matches!(recv.as_ref(),Expr::Var(id) if ENUM_KEY_CHECK.with(|v|v.borrow().iter().rev().find(|(n,_)|n==id).map_or(false,|(_,hash)|*hash)) && env.iter().rev().find(|v|v.name==*id).map_or(false,|v|v.ty==Ty::Dyn && v.ro)) {
                if !args.is_empty(){return Err(format!("line {}: __enumKey only supports the active hash iterator getter without arguments",n));}
                return Ok(Ty::StrOwn);
            }
            if name.eq_ignore_ascii_case("__enumindex") && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())
                && !IN_BLOCK.with(|v|v.get()) && !shared_local::active()
                && matches!(recv.as_ref(),Expr::Var(id) if ENUM_INDEX_CHECK.with(|v|v.borrow().contains(id)) && env.iter().rev().find(|v|v.name==*id).map_or(false,|v|matches!(v.ty,Ty::Dyn|Ty::Str) && v.ro)) {
                if !args.is_empty(){return Err(format!("line {}: __enumIndex only supports the active iterator getter without arguments",n));}
                return Ok(Ty::I64);
            }
            if (name.eq_ignore_ascii_case("__enumvalue") || name == "@fe_assign") && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())
                && !IN_BLOCK.with(|v|v.get()) && !shared_local::active()
                && matches!(recv.as_ref(),Expr::Var(id) if ENUM_VALUE_CHECK.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map_or(false,|(_,ok,_,_)|*ok)) && env.iter().rev().find(|v|v.name==*id).map_or(false,|v|v.ty==Ty::Dyn && v.ro)) {
                // Oracle hk_ev/hk_evset (pinned 694428e1): read returns the
                // current element; one argument writes back INTO the
                // container. Scalars write into plain arrays and hashes;
                // strings write into string arrays via an ownership clone
                // (own probes s_lit/s_rw/s_cat).
                if args.len()>1 {return Err(format!("line {}: __enumValue takes zero arguments (read) or one (write back)",n));}
                if args.len()==1 {
                    let wid = if let Expr::Var(id) = recv.as_ref() { id } else { unreachable!("checked iterator") };
                    let (writable, skind) = ENUM_VALUE_CHECK.with(|v| v.borrow().iter().rev().find(|(n,_,_,_)| n == wid).map(|(_,_,w,k)| (*w,*k))).unwrap_or((false, 0));
                    if !writable {
                        if name == "@fe_assign" {
                            return Err(format!("line {}: cannot assign to the `for` loop variable `{}` (it advances only via the loop itself)", n, wid));
                        }
                        return Err(format!("line {}: __enumValue write-back iterates only dynamic arrays or hashes in this increment (a borrowed or static one is out)",n));
                    }
                    let at = type_expr(&args[0], env, sigs, n)?;
                    // Kind 2 (DArrS / DArrU string arrays) takes a
                    // statically-known string only: a scalar would break
                    // the all-strings invariant the indexed overwrite of
                    // such an array relies on. Kinds 0/1 stay scalar-only.
                    let arg_bad = if skind == 2 { !matches!(at, Ty::Str | Ty::StrOwn) } else { !matches!(at, Ty::I64 | Ty::Bool) };
                    if arg_bad {
                        if name == "@fe_assign" {
                            return Err(format!("line {}: cannot assign to the `for` loop variable `{}` (it advances only via the loop itself)", n, wid));
                        }
                        if skind == 2 {
                            return Err(format!("line {}: __enumValue write-back into an array of strings takes a string value (scalars keep the all-strings invariant)",n));
                        }
                        return Err(format!("line {}: __enumValue write-back supports integer or logical values in this increment",n));
                    }
                }
                return Ok(Ty::Dyn);
            }
            // S13 (own probes b2/b6/b7/b8/b9/b10 + hk_ebase vs the pinned
            // oracle): __enumbase on an ARRAY enumerator yields the
            // collection as a borrowed Dyn reference (tag 18 for a
            // scalar/Dyn-cell array, tag 19 for a string array): a writable
            // reference (b[1]:=99 mutates the container), it outlives the
            // loop, the holder can be reassigned, and it passes to
            // functions. Hash base is a named rejection this slice (b4:
            // the base is the hash itself, ValType "H", Len = entries).
            if name.eq_ignore_ascii_case("__enumbase") && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())
                && !IN_BLOCK.with(|v|v.get()) && !shared_local::active()
                && matches!(recv.as_ref(),Expr::Var(id) if ENUM_VALUE_CHECK.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map_or(false,|(_,ok,_,_)|*ok)) && env.iter().rev().find(|v|v.name==*id).map_or(false,|v|v.ty==Ty::Dyn && v.ro)) {
                if !args.is_empty(){return Err(format!("line {}: __enumbase only supports the active iterator getter without arguments",n));}
                let wid = if let Expr::Var(id)=recv.as_ref(){id}else{unreachable!("checked iterator")};
                let ek = ENUM_VALUE_CHECK.with(|v| v.borrow().iter().rev().find(|(n,_,_,_)| n == wid).map(|(_,_,_,k)| *k)).unwrap_or(0);
                if ek == 1 { return Err(format!("line {}: __enumbase on a hash enumerator is not in this increment (own probe b4 vs the pinned oracle: the base is the hash itself, ValType \"H\")", n)); }
                ENUM_ARRBASE_USED.with(|v| v.set(true));
                return Ok(Ty::Dyn);
            }
            // Object FOR EACH pseudo-methods (S12a; own probes fe1-fe5):
            // __enumindex is the hidden 0-based counter, __enumvalue()
            // reads the current value (the variable itself). Write-back
            // and the first/last/key/base observers are named rejections
            // (the (@enum):__enumvalue mutation channel is the
            // Dyn-dispatch item; fe5 shows Harbour's object-enum
            // first/last state does not track the class protocol).
            if matches!(recv.as_ref(), Expr::Var(id) if ENUM_OBJ_CHECK.with(|v| v.borrow().iter().any(|n| n == id))) {
                if name.eq_ignore_ascii_case("__enumindex") && args.is_empty() { return Ok(Ty::I64); }
                if name.eq_ignore_ascii_case("__enumvalue") || name == "@fe_assign" {
                    if args.is_empty() && name != "@fe_assign" { return Ok(Ty::Dyn); }
                    if args.len() > 1 { return Err(format!("line {}: __enumValue takes zero arguments (read) or one (write back)", n)); }
                    // S12b (own probe p5b vs oracle): on an object
                    // enumerator, x:__enumvalue(v) is a plain assignment
                    // to the loop variable - the collection is untouched.
                    // Accept the shapes a Dyn local's assignment accepts
                    // in this increment; anything else is a named
                    // rejection, never a silent store.
                    let at = type_expr(&args[0], env, sigs, n)?;
                    let lit_arr = matches!(&args[0], Expr::ArrLit(es) if !es.is_empty() && es.iter().all(|x| matches!(x, Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_))));
                    // S12c amendment (C2 gap 1; own probe f2c): on the
                    // DEFAULT enumerator the write-back lands in the
                    // object's DATA member, whose cells hold scalars only
                    // in this increment (array/object construction into
                    // DATA is rejected by name at New()); a tag-8 cell
                    // would escape the DATA release machinery. The custom
                    // protocol never touches the collection, so the array
                    // form stays accepted there (obj_array).
                    if lit_arr && matches!(recv.as_ref(), Expr::Var(id) if ENUM_OBJ_DEF.with(|v| v.borrow().iter().any(|n| n == id))) {
                        return Err(format!("line {}: __enumValue write-back of an array on the DEFAULT object enumerator is not in this increment (the value lands in a DATA member, whose cells hold scalars only; own probe f2c: the oracle stores it)", n));
                    }
                    if !matches!(at, Ty::I64 | Ty::Bool | Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::F64) && !lit_arr {
                        return Err(format!("line {}: __enumValue write-back on an object enumerator takes a scalar, string, float or all-scalar-literal array value in this increment", n));
                    }
                    return Ok(Ty::Dyn);
                }
                // S12d (own probes e1-e4/e10/g1-g5): first/last are
                // positional on the DEFAULT enumerator (isfirst idx==1,
                // islast idx==nData, direction-independent; a custom
                // start alone does not change them) and track the hidden
                // 0-based counter on the custom protocol (isfirst
                // idx<=iif(descend,0,1), islast idx>=1). __enumbase
                // yields the object as a tag-16 Dyn pair (prints blank,
                // probe g5); member sends on it stay Dyn-dispatch
                // rejections (registered divergence vs e3/e6).
                if (name.eq_ignore_ascii_case("__enumisfirst") || name.eq_ignore_ascii_case("__enumislast")) && args.is_empty() { return Ok(Ty::Bool); }
                if name.eq_ignore_ascii_case("__enumbase") && args.is_empty() { return Ok(Ty::Dyn); }
                if name.eq_ignore_ascii_case("__enumkey") && args.is_empty() {
                    return Err(format!("line {}: `:{}` on an object enumerator is not in this increment (own probe fe5: Harbour's object-enum first/last state does not track the class protocol)", n, name));
                }
            }
            if name == "@fe_assign" {
                // Parser-lowered `x := v` on a `for each` variable: any
                // shape the write-back intercept did not accept (other
                // targets, borrowed or unsupported collections) keeps the
                // original loop-variable diagnostic, so existing
                // negatives keep their exact message (t483 family).
                if let Expr::Var(id) = recv.as_ref() {
                    if env.iter().rev().find(|v| v.name == *id).map_or(false, |v| v.ro) {
                        return Err(format!("line {}: cannot assign to the `for` loop variable `{}` (it advances only via the loop itself)", n, id));
                    }
                }
            }

            if method_results::send(e) && dyn_live_ck::dyn_live_ck(e, env){return method_results::check(e,env,sigs,n);}
            let rt = type_expr(recv, env, sigs, n)?;
            if method_results::active() && !method_arrays::active() && !args.iter().all(|a|matches!(a,Expr::Int(_)|Expr::Log(_)|Expr::Str(_)|Expr::Nil|Expr::Var(_))){return Err(format!("line {}: B1 typed message arguments must be plain variables or literals",n));}
            let ci = match rt {
                Ty::Obj(ci) => ci,
                Ty::Dyn => return Err(format!("line {}: `:{}` on a Dyn value (its class is not known at compile time) is not in this increment", n, name)),
                _ => {
                    if let Expr::Var(_) = recv.as_ref() {
                        if let Err(m) = receiver_pin_class(name) {
                            return Err(format!("line {}: {}", n, m));
                        }
                    }
                    return Err(format!("line {}: `:{}` on a non-object value ({})", n, name, ty_name(rt)));
                }
            };
            if module_static::has_objects() {
                let mut strings = false;
                for arg in args {
                    let t = type_expr(arg,env,sigs,n)?;
                    strings |= matches!(t,Ty::Str|Ty::StrOwn);
                    if !matches!(t,Ty::I64|Ty::Bool|Ty::Date|Ty::Str|Ty::StrOwn) {
                        return Err(format!("line {}: NIL-aware module STATIC object methods support only typed integer/logical/date arguments or measured strings; Dyn, float and container argument unwind is outside this increment",n));
                    }
                }
                if strings && !matches!(recv.as_ref(),Expr::Var(_)|Expr::SelfObj) {
                    return Err(format!("line {}: NIL-aware string method receiver must be a variable or Self; nested receiver dispatch is not in this increment",n));
                }
                if strings && !args.iter().all(|e|nil_method_arg_nothrow(e,env)) {
                    return Err(format!("line {}: NIL-aware string method arguments require non-throwing expressions; user calls (including fresh), nested dispatch, indexing, division and inline effects are not in this increment",n));
                }
            }
            if method_results::active() && matches!(recv.as_ref(),Expr::Call(..)|Expr::Send(..)) && method_lookup(ci,&name.to_lowercase()).is_none() && name.to_lowercase()!="classname"{return Err(format!("line {}: B1 temporary DATA receivers must first be stored in a local",n));}
            let lname = name.to_lowercase();
            scope_check(ci, &lname, false, n)?;
            if let Some((_, fname)) = method_lookup(ci, &lname) {
                let is_ctor = CLASSES.with(|c| c.borrow()[ci as usize].ctor.as_deref() == Some(fname.as_str()));
                // An explicit native GUI C():New(...) has an *exact* receiver.
                // C() creates a fresh instance with C's descriptor, not an
                // arbitrary child. The existing indirect call therefore can
                // reach only the constructor looked up on that descriptor
                // (possibly inherited). Check that constructor normally below,
                // but do not charge this site to polymorphic override checks.
                // Every variable, Self, DATA, user function result and other
                // message keeps the existing conservative dispatch check.
                let exact_ctor = is_ctor && lname == "new" && super::gui_native::active()
                    && !MACRO_CONTEXT.with(|v| v.get())
                    && !method_arrays::active() && !method_results::active()
                    && !super::timestamp::object_lifetimes()
                    && matches!(recv.as_ref(), Expr::Call(id, argv)
                        if argv.is_empty()
                            && super::class_find(id) == Some(ci)
                            && !sigs.iter().any(|sg| sg.name == *id)
                            && !super::EXTERNS.with(|v| v.borrow().contains(id)));
                if !exact_ctor {
                    SEND_SITES.with(|ss| { ss.borrow_mut().insert((lname.clone(), ci, !send_discarded)); });
                }
                if args.iter().any(|a| matches!(a, Expr::ByRef(_))) {
                    return Err(format!("line {}: by-reference `@` message arguments are not in this increment", n));
                }
                // Method-first (cl10: a method wins over a same-name DATA).
                // The receiver crosses as an explicit leading argument
                // bound to the method's implicit `Self` parameter, so
                // arity/NIL-padding/borrow machinery works unchanged.
                let mut cargs = Vec::with_capacity(args.len() + 1);
                cargs.push((**recv).clone());
                cargs.extend(args.iter().cloned());
                let rt2 = type_expr(&Expr::Call(fname.clone(), cargs), env, sigs, n)?;
                // A constructor returns the instance it ran on: typed at
                // the RECEIVER's class even when the method is inherited
                // (the `local d := Dog():New()` idiom).
                return Ok(if is_ctor { Ty::Obj(ci) } else { rt2 });
            }
            // User methods retain priority over the universal ClassName.
            if lname == "classname" && data_lookup(ci, &lname).is_none() {
                if !args.is_empty() { return Err(format!("line {}: ClassName expects no arguments", n)); }
                return Ok(Ty::StrOwn);
            }
            if data_lookup(ci, &lname).is_some() {
                if !args.is_empty() {
                    return Err(format!("line {}: `{}` is a DATA of class `{}`, not a method (codeblock DATA is not in this increment)", n, name, class_name(ci)));
                }
                if let Some(cj) = data_obj_get(ci, &lname) { return Ok(Ty::Obj(cj)); }
                return Ok(Ty::Dyn); // DATA casilla read (tag-13 object)
            }
            if let Some((g, _)) = virtual_lookup(ci, &lname) {
                match g {
                    Some(g) => {
                        if !args.is_empty() {
                            return Err(format!("line {}: `{}` is a virtual member (ACCESS) of class `{}`, not a method", n, name, class_name(ci)));
                        }
                        let (_, fname) = method_lookup(ci, &g).expect("validated at class build");
                        let cargs = vec![(**recv).clone()];
                        return type_expr(&Expr::Call(fname, cargs), env, sigs, n);
                    }
                    None => return Err(format!("line {}: virtual member `{}` of class `{}` has only an ASSIGN route; reading it raises BASE/1004 in Harbour (oracle sg_wo) - not compiled", n, name, class_name(ci))),
                }
            }
            Err(format!("line {}: class `{}` has no member `{}`", n, class_name(ci), name))
        }
        Expr::SelfGet(name) => {
            let ci = match CUR_METHOD_CLASS.with(|c| c.get()) {
                ci if ci >= 0 => ci as u32,
                _ => return Err(format!("line {}: `Self:{}` outside a method", n, name)),
            };
            let lname = name.to_lowercase();
            scope_check(ci, &lname, false, n)?;
            if let Some((g, _)) = virtual_lookup(ci, &lname) {
                match g {
                    Some(g) => {
                        let (_, fname) = method_lookup(ci, &g).expect("validated at class build");
                        return type_expr(&Expr::Call(fname, vec![Expr::SelfObj]), env, sigs, n);
                    }
                    None => return Err(format!("line {}: virtual member `{}` of class `{}` has only an ASSIGN route; reading it raises BASE/1004 in Harbour (oracle sg_wo) - not compiled", n, name, class_name(ci))),
                }
            }
            if method_lookup(ci, &lname).is_some() {
                return Err(format!("line {}: `Self:{}` names a method - call it with `Self:{}(...)`", n, name, name));
            }
            if data_lookup(ci, &lname).is_some() {
                if let Some(cj) = data_obj_get(ci, &lname) { return Ok(Ty::Obj(cj)); }
                return Ok(Ty::Dyn);
            }
            Err(format!("line {}: class `{}` has no member `{}`", n, class_name(ci), name))
        }
        Expr::DArrNew => Ok(Ty::DArrU),
        // Hash literal (probes h1/h2/h8/h9): string keys, tagged-scalar
        // values in v1. Duplicate keys in one literal overwrite in place
        // (h8: len stays 1, last value wins); each pair evaluates its key
        // first, then its value (h9) - the opposite of `h[k] := v` (h4).
        Expr::HashLit(ps) => {
            for (k, v) in ps {
                if type_expr(k, env, sigs, n)? != Ty::Str {
                    return Err(format!("line {}: hash keys are strings in this increment", n));
                }
                let vt = type_expr(v, env, sigs, n)?;
                if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Dyn) && !(matches!(v,Expr::Str(_)) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !THREADS.with(|v|v.get())) {
                    return Err(format!("line {}: hash values are tagged scalars (integer, logical or NIL) in this increment", n));
                }
            }
            Ok(Ty::Hash)
        }
        _ => unreachable!("type_expr_blocklit_hashlit: only BlockLit..HashLit arms reach here"),
    }
}
