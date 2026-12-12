// check_stmt_arrset_memvarset, extracted from hbc.rs
// in round 229 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-228: the code moved verbatim,
// modulo a uniform four-space dedent of all 344 lines
// (the match sits inside the check_stmts for loop, so
// it is one level shallower here, as in the cg_stmts
// and round-225/226/227/228 extractions); the span has
// no blank lines. It carries no multiline-string
// continuations (every line indents at least twelve
// spaces and a string scan finds no literal spanning
// lines), so the dedent cannot touch string content.
// The inverse check in move229.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Fifth arm extraction from check_stmts, the statement
// checker: the ArrSet, ArrSet2, ArrSet3, ArrSet4,
// MemvarUse and MemvarDecl/MemvarSet arms (six match
// arms, seven variants), the clean run before Assign
// (191 lines, one loop continue). No arm carries a
// guard. A single or-pattern replacement arm where
// ArrSet stood; match order and exhaustiveness are
// preserved exactly (a handles guard would break
// exhaustiveness: the check_stmts match has no
// wildcard arm, round-209 lesson). The span carries
// 55 return statements, all of them return Err, 0
// continue and 0 break. The returns are equivalent
// here because the replacement arm propagates this
// fn's Result with the question operator, so the same
// Err leaves check_stmts either way; the vas::observe
// call after the match is skipped on the error path
// in both shapes. The falls flag does not cross (no
// arm mentions it), so this fn returns
// Result<(), String> and the caller leaves falls
// untouched, exactly as the inline arms did.
// ArrSet checks the root is declared and not a for
// loop variable (a read-only DArr borrowed element
// write is allowed), then dispatches on the root
// type: hash (tagged scalar value, string key, with
// narrow literal exceptions), dynamic array (tagged
// scalar element, integer index), string array,
// fixed array (integer element and index, literal
// bounds), array of arrays (child moves in, no
// self-element), named rejections for unpinned,
// four-level and mixed roots, shared module array
// and Dyn-held array cell stores; the parent must
// not move while the indexed borrow exists.
// ArrSet2/3/4 require the matching nested array type
// (or a Dyn root for shared module arrays), integer
// elements and integer indices, value first, and the
// parent must not move. MemvarUse registers the
// runtime memvar slot as Dyn, creating nothing, and
// rejects a same-name non-Dyn local. MemvarDecl/
// MemvarSet type the optional value (scalar M0
// storage only) and register the slot the same way.
// FREE NAMES: types ChkCtx, Expr, Local, Sig, Stmt,
// Ty; fns apply_moves, expr_mentions, fd2c_ix,
// hash_i64_literal, is_sarr, scalar_cell_store_index,
// static_dyn, type_expr; module shared_local;
// thread-locals CURDIR_LINUX_NATIVE,
// DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT, THREADS. All
// resolve via super::. Closures capture only arm
// parameters and locals (the env position/find scans,
// the thread-local reads and the bounds map). Of the
// eight dispatcher parameters only s, env and sigs
// are used, so ret, ctxs, dyn_names, byref_names and
// mixed_finally_line carry underscore prefixes.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    apply_moves, expr_mentions, fd2c_ix,
    hash_i64_literal, is_sarr, scalar_cell_store_index,
    shared_local, static_dyn, type_expr, ChkCtx, Expr,
    Local, Sig, Stmt, Ty, CURDIR_LINUX_NATIVE,
    DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT, THREADS,
};

pub(crate) fn check_stmt_arrset_memvarset(s: &Stmt, env: &mut Vec<Local>, sigs: &mut Vec<Sig>, _ret: &mut Option<Ty>, _ctxs: &mut Vec<ChkCtx>, _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>, _mixed_finally_line: Option<usize>) -> Result<(), String> {
    match s {
        Stmt::ArrSet(n, id, ie, e) => {
            // Value first, then the index: the runtime order (probe
            // adv2, shared by Harbour and Rust) decides which of two
            // consuming expressions is the use-after-move.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: assignment to undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            // A read-only DArr local arises only as the `for each`
            // borrowed-array loop variable (hk118/hk119): element
            // writes go THROUGH to the shared casilla and are
            // allowed; plain assignment to it stays rejected by the
            // Assign check.
            if env[kp].ro && env[kp].ty != Ty::DArr {
                return Err(format!("line {}: cannot assign through the `for` loop variable `{}`", n, id));
            }
            let root_ty = env[kp].ty;
            match root_ty {
                Ty::Hash => {
                    if env[kp].moved {
                        return Err(format!("line {}: use of moved value `{}`", n, id));
                    }
                    // Value first, then the key (probe h4).
                    let vt = type_expr(e, env, sigs, *n)?;
                    if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Dyn) && !(matches!(e,Expr::Str(_)) && (matches!(ie,Expr::Str(_)|Expr::Var(_)) || matches!(ie,Expr::Int(_)) && DECIMAL_LOCAL_PROFILE.with(|v|v.get())) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !THREADS.with(|v|v.get())) {
                        return Err(format!("line {}: hash values are tagged scalars (integer, logical or NIL) in this increment", n));
                    }
                    if !matches!(type_expr(ie, env, sigs, *n)?, Ty::Str | Ty::StrOwn) && !hash_i64_literal(ie) {
                        return Err(format!("line {}: hash keys are strings in this increment", n));
                    }
                    apply_moves(e, env, sigs, true);
                    apply_moves(ie, env, sigs, false);
                }
                Ty::DArr => {
                    if let Expr::Index(src,_)=ie {
                        if expr_mentions(e,src) {return Err(format!("line {}: cell-derived array index must not share its source with the RHS in this increment",n));}
                    }
                    let vt = type_expr(e, env, sigs, *n)?;
                    if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Dyn) {
                        return Err(format!("line {}: dynamic-array elements are tagged scalars (integer, logical or NIL)", n));
                    }
                    let it=type_expr(ie,env,sigs,*n)?;
                    if it!=Ty::I64 && !(it==Ty::Dyn && (matches!(ie,Expr::Var(_))||scalar_cell_store_index(ie,env)) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) && !shared_local::active()) {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    apply_moves(e, env, sigs, true);
                    apply_moves(ie, env, sigs, false);
                }
                Ty::DArrS => {
                    // Element overwrite on an array of strings: an
                    // owned string moves in, a rodata one is copied;
                    // the old owned copy is freed in codegen.
                    let vt = type_expr(e, env, sigs, *n)?;
                    if !matches!(vt, Ty::Str | Ty::StrOwn) {
                        return Err(format!("line {}: the elements of `{}` are strings", n, id));
                    }
                    if type_expr(ie, env, sigs, *n)? != Ty::I64 {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    apply_moves(e, env, sigs, true);
                    apply_moves(ie, env, sigs, false);
                }
                Ty::Arr(_) => {
                    if type_expr(e, env, sigs, *n)? != Ty::I64 {
                        return Err(format!("line {}: array elements must be integers in this increment", n));
                    }
                    if type_expr(ie, env, sigs, *n)? != Ty::I64 {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    apply_moves(e, env, sigs, true);
                    apply_moves(ie, env, sigs, false);
                }
                Ty::DArr2 => {
                    // Child overwrite: the RHS is a dynamic array and
                    // MOVES in; the old child is freed once, AFTER the
                    // new value exists (parent rule).
                    let t = type_expr(e, env, sigs, *n)?;
                    // An i64 literal converts to a Dyn-element child
                    // (oracle n3: a[3] := {9, 9} works in Harbour).
                    if !matches!(t, Ty::DArr | Ty::DArrU | Ty::Arr(_)) {
                        return Err(format!("line {}: the elements of `{}` are dynamic arrays; assign one (or `{{}}`)", n, id));
                    }
                    if let Expr::Var(v) = e {
                        if v == id {
                            return Err(format!("line {}: cannot assign `{}` into its own element", n, id));
                        }
                    }
                    if type_expr(ie, env, sigs, *n)? != Ty::I64 {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    apply_moves(e, env, sigs, true);
                    apply_moves(ie, env, sigs, false);
                }
                Ty::DArrU => {
                    return Err(format!("line {}: the element type of `{}` is unknown until its first `AAdd` (pin it first)", n, id));
                }
                Ty::DArr4 => {
                    return Err(format!("line {}: assigning into an element of a four-level array is not in this increment", n));
                }
                Ty::DArrDyn => {
                    // ains piece 1a: a store must free the old cell
                    // payload first; that overwrite path lands in the
                    // next piece. Named rejection, never a silent copy.
                    return Err(format!("line {}: storing into a cell of the mixed array `{}` is not in this increment", n, id));
                }
                Ty::Dyn if is_sarr(id) => {
                    // S4 shared module array cell store. RHS: integer,
                    // logical, string, NIL or Dyn (NIL types as Dyn; a
                    // Dyn RHS carries scalars, strings cloned at the
                    // boundary, or a tag-16 shared array reference -
                    // `a[i] := a` is ADMITTED: the cell stores the
                    // reference, never a copy (oracle p4/p17)). The
                    // index is an integer or Dyn. No moved-nulling:
                    // nothing here is consumed.
                    let vt = type_expr(e, env, sigs, *n)?;
                    if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Str | Ty::Dyn) && !(shared_local::active() && matches!(vt,Ty::StrOwn|Ty::F64|Ty::Date)) {
                        return Err(format!("line {}: storing into a cell of the shared module array `{}` takes an integer, logical, string, NIL or dynamic value in this increment", n, id));
                    }
                    let index_ty = type_expr(ie, env, sigs, *n)?;
                    if !matches!(fd2c_ix(index_ty, ie, n)?, Ty::I64 | Ty::Dyn) {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    apply_moves(e, env, sigs, false);
                    apply_moves(ie, env, sigs, false);
                }
                Ty::Dyn => {
                    // ains P2 stage 1: a[i] := scalar on a Dyn-held
                    // array. RHS is an integer, logical, string or
                    // NIL (strings are CLONED at the boundary; an
                    // owned temporary has no free point here - named
                    // rejection). Array-ness of the slot is a runtime
                    // tag-8 guard in codegen; RHS before the free of
                    // the old cell payload (parent rule).
                    let vt = type_expr(e, env, sigs, *n)?;
                    if static_dyn(id) && super::module_static::has_string_slots()
                        && !super::module_static::closed_scalar(e) {
                        return Err(format!("line {}: {}", n, super::module_static::CLOSED_STORE));
                    }
                    let persistent_cell = static_dyn(id) && vt == Ty::Dyn;
                    if static_dyn(id) && !matches!(vt,Ty::I64|Ty::Bool) && !matches!(e,Expr::Nil) && !persistent_cell {
                        return Err(format!("line {}: persistent tagged STATIC array cell stores currently take integer/logical/NIL only",n));
                    }
                    if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Str) && !matches!(e, Expr::Nil) && !persistent_cell {
                        return Err(format!("line {}: storing into a cell of a dynamic array takes an integer, logical, string or NIL value in this stage", n));
                    }
                    if let Expr::Var(vv) = e {
                        if vv == id {
                            return Err(format!("line {}: cannot assign `{}` into its own element", n, id));
                        }
                    }
                    let index_ty = type_expr(ie, env, sigs, *n)?;
                    // Persistent stores already convert a Dyn scalar index
                    // with hbc_dyn_to_i64 after retaining the captured base.
                    // Ordinary Dyn roots keep their previous I64 boundary.
                    if index_ty != Ty::I64 && !(static_dyn(id) && index_ty == Ty::Dyn) {
                        return Err(format!("line {}: array index must be an integer", n));
                    }
                    // Ordinary Dyn arrays still reload the root after the
                    // index. Persistent STATIC arrays capture and retain
                    // their payload before the index, so safe scalar uses
                    // of that root do not invalidate the captured base.
                    if !static_dyn(id) && expr_mentions(ie, id) {
                        return Err(format!("line {}: the index of a cell store on the dynamic array `{}` may not mention it (an assignment there frees the array before the store); compute the index into a local first (ains P2 stage 1)", n, id));
                    }
                    apply_moves(e, env, sigs, false);
                    apply_moves(ie, env, sigs, false);
                }
                _ => return Err(format!("line {}: indexed assignment applies to arrays; `{}` is not an array", n, id)),
            }
            // The parent must not move while the indexed borrow exists
            // (e.g. a[give(a)] := 1 moves `a` inside the index).
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if let Ty::Arr(k) = root_ty {
                if let Expr::Int(lit) = ie {
                    let bad = lit.parse::<i64>().map(|x| x < 1 || x > k as i64).unwrap_or(true);
                    if bad {
                        return Err(format!("line {}: array index {} out of bounds (`{}` has {} element(s), base 1)", n, lit, id, k));
                    }
                }
            }
        }
        Stmt::ArrSet2(n, id, ie, ie2, e) => {
            // a[i][j] := v: value first, then outer index, then inner
            // index (probe m7). Transient indexed borrows only; the
            // parent must not move while any borrow exists.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: assignment to undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ro {
                return Err(format!("line {}: cannot assign through the `for` loop variable `{}`", n, id));
            }
            if env[kp].ty == Ty::Dyn {
                // S4 shared module array nested store (also a local
                // Dyn alias of one): the root's tag-16 guard in
                // codegen is the array check (a Dyn holding anything
                // else is a runtime type error, as Harbour). Same
                // value family as the one-level store; each level's
                // child cell must hold a tag-16 array at runtime.
                // Indices are integers or Dyn.
                let vt = type_expr(e, env, sigs, *n)?;
                if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Str | Ty::Dyn) && !(shared_local::active() && matches!(vt,Ty::StrOwn|Ty::F64|Ty::Date)) {
                    return Err(format!("line {}: storing into a cell of the shared module array `{}` takes an integer, logical, string, NIL or dynamic value in this increment", n, id));
                }
                if !matches!(type_expr(ie, env, sigs, *n)?, Ty::I64 | Ty::Dyn) || !matches!(type_expr(ie2, env, sigs, *n)?, Ty::I64 | Ty::Dyn) {
                    return Err(format!("line {}: array indices must be integers", n));
                }
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            apply_moves(e, env, sigs, false);
            } else {
            if env[kp].ty != Ty::DArr2 {
                return Err(format!("line {}: two-level assignment needs an array of arrays; `{}` is not one", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: nested array elements must be integers in this increment", n));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 || type_expr(ie2, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array indices must be integers", n));
            }
            apply_moves(e, env, sigs, true);
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            }
        }
        Stmt::ArrSet3(n, id, ie, ie2, ie3, e) => {
            // a[i][j][k] := v: value first, then the indices (probe
            // m7 order); three transient indexed borrows (oracle pr6).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: assignment to undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ro {
                return Err(format!("line {}: cannot assign through the `for` loop variable `{}`", n, id));
            }
            if env[kp].ty == Ty::Dyn {
                // S4 shared module array nested store (also a local
                // Dyn alias of one): the root's tag-16 guard in
                // codegen is the array check (a Dyn holding anything
                // else is a runtime type error, as Harbour). Same
                // value family as the one-level store; each level's
                // child cell must hold a tag-16 array at runtime.
                // Indices are integers or Dyn.
                let vt = type_expr(e, env, sigs, *n)?;
                if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Str | Ty::Dyn) && !(shared_local::active() && matches!(vt,Ty::StrOwn|Ty::F64|Ty::Date)) {
                    return Err(format!("line {}: storing into a cell of the shared module array `{}` takes an integer, logical, string, NIL or dynamic value in this increment", n, id));
                }
                if !matches!(type_expr(ie, env, sigs, *n)?, Ty::I64 | Ty::Dyn) || !matches!(type_expr(ie2, env, sigs, *n)?, Ty::I64 | Ty::Dyn) || !matches!(type_expr(ie3, env, sigs, *n)?, Ty::I64 | Ty::Dyn) {
                    return Err(format!("line {}: array indices must be integers", n));
                }
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            apply_moves(ie3, env, sigs, false);
            apply_moves(e, env, sigs, false);
            } else {
            if env[kp].ty != Ty::DArr3 {
                return Err(format!("line {}: three-level assignment needs an array of arrays of arrays; `{}` is not one", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: nested array elements must be integers in this increment", n));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 || type_expr(ie2, env, sigs, *n)? != Ty::I64 || type_expr(ie3, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array indices must be integers", n));
            }
            apply_moves(e, env, sigs, true);
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            apply_moves(ie3, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            }
        }
        Stmt::ArrSet4(n, id, ie, ie2, ie3, ie4, e) => {
            // a[i][j][k][l] := v: value first, then the indices left to
            // right (hk104); four transient indexed borrows (hk103).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: assignment to undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ro {
                return Err(format!("line {}: cannot assign through the `for` loop variable `{}`", n, id));
            }
            if env[kp].ty == Ty::Dyn {
                // S4 shared module array nested store (also a local
                // Dyn alias of one): the root's tag-16 guard in
                // codegen is the array check (a Dyn holding anything
                // else is a runtime type error, as Harbour). Same
                // value family as the one-level store; each level's
                // child cell must hold a tag-16 array at runtime.
                // Indices are integers or Dyn.
                let vt = type_expr(e, env, sigs, *n)?;
                if !matches!(vt, Ty::I64 | Ty::Bool | Ty::Str | Ty::Dyn) && !(shared_local::active() && matches!(vt,Ty::StrOwn|Ty::F64|Ty::Date)) {
                    return Err(format!("line {}: storing into a cell of the shared module array `{}` takes an integer, logical, string, NIL or dynamic value in this increment", n, id));
                }
                if !matches!(type_expr(ie, env, sigs, *n)?, Ty::I64 | Ty::Dyn) || !matches!(type_expr(ie2, env, sigs, *n)?, Ty::I64 | Ty::Dyn) || !matches!(type_expr(ie3, env, sigs, *n)?, Ty::I64 | Ty::Dyn) || !matches!(type_expr(ie4, env, sigs, *n)?, Ty::I64 | Ty::Dyn) {
                    return Err(format!("line {}: array indices must be integers", n));
                }
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            apply_moves(ie3, env, sigs, false);
            apply_moves(ie4, env, sigs, false);
            apply_moves(e, env, sigs, false);
            } else {
            if env[kp].ty != Ty::DArr4 {
                return Err(format!("line {}: four-level assignment needs an array of arrays of arrays of arrays; `{}` is not one", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: nested array elements must be integers in this increment", n));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 || type_expr(ie2, env, sigs, *n)? != Ty::I64 || type_expr(ie3, env, sigs, *n)? != Ty::I64 || type_expr(ie4, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array indices must be integers", n));
            }
            apply_moves(e, env, sigs, true);
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            apply_moves(ie3, env, sigs, false);
            apply_moves(ie4, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            }
        }
        Stmt::MemvarUse(n,id) => {
            // Bare MEMVAR: the name resolves through the runtime
            // memvar scope (Dyn, off==0 slot; reads hrmacro_lookup,
            // writes cg_memvar_put). Nothing is created here - a
            // caller's PRIVATE/PUBLIC supplies the value (oracle
            // ma1/ma2); if none exists the read is Harbour's
            // BASE/1003 at runtime (oracle mm6).
            MACRO_CONTEXT.with(|c|c.set(true));
            if let Some(old)=env.iter().find(|v|v.name==*id){if old.ty!=Ty::Dyn{return Err(format!("line {}: LOCAL/MEMVAR same-name direct access is outside this stage",n));}}
            else {env.push(Local{name:id.clone(),ty:Ty::Dyn,moved:false,ro:false,byref:false,kd:false});}
        }
        Stmt::MemvarDecl(n,_,id) | Stmt::MemvarSet(n,_,id,_) => {
            if let Stmt::MemvarSet(_,_,_,e)=s {
                let t=type_expr(e,env,sigs,*n)?;
                if !matches!(t,Ty::I64|Ty::F64|Ty::Bool|Ty::Str|Ty::StrOwn|Ty::Dyn){return Err(format!("line {}: MEMVAR value type is outside scalar M0 storage",n));}
                apply_moves(e,env,sigs,false);
            }
            if let Some(old)=env.iter().find(|v|v.name==*id){if old.ty!=Ty::Dyn{return Err(format!("line {}: LOCAL/MEMVAR same-name direct access is outside this stage",n));}}
            else {env.push(Local{name:id.clone(),ty:Ty::Dyn,moved:false,ro:false,byref:false,kd:false});}
        }
        _ => unreachable!("check_stmt_arrset_memvarset: only ArrSet/ArrSet2/ArrSet3/ArrSet4/MemvarUse/MemvarDecl/MemvarSet arms reach here"),
    }
    Ok(())
}
