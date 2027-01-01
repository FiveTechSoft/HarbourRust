// type_expr_arrlit_index4, extracted from hbc.rs in
// round 223 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-222: the code moved verbatim, with
// NO dedent (the match sits at the same depth in this
// fn as in type_expr, so all 249 arm lines are
// byte-identical, including the 1 blank line; the span
// carries no multiline-string continuations). The
// inverse check in move223.py compares 0 lines
// different, before writing hbc.rs. Third arm
// extraction from type_expr, the expression type
// checker: the ArrLit, IdxCompound, Index, Index2,
// Index3 and Index4 arms (six match arms), the
// contiguous run after the Bin..Cmp replacement arm,
// moved together. No arm carries a guard. A single
// or-pattern replacement arm where ArrLit stood; match
// order and exhaustiveness are preserved exactly (a
// handles guard would break exhaustiveness: the
// type_expr match has no wildcard arm, round-209
// lesson). The span carries 25 return statements, 0
// break and 0 continue. The returns are equivalent
// here because the match is the tail expression of
// type_expr and this fn returns the same Result, so a
// return from either fn delivers the same value to the
// same caller. ArrLit types array literals: the deep
// three-level literal as DArr3 and the nested literal
// as DArr2, both with tagged-scalar innermost elements
// and the mixed integer/array rejection; the
// all-strings literal as DArrS; a mixed scalar literal
// (integer, string, logical, NIL elements) as DArrDyn;
// a logical-carrying literal as DArr; and the plain
// integer literal as a fixed Arr of its length, with
// the named rejections for other element types.
// IdxCompound types a[i] op= e on fixed integer arrays
// only, with the literal-index bounds check and the
// named rejections for dynamic cells, hashes and
// nested dynamic arrays. Index types a[i]: hash reads
// by string key yielding Dyn, dynamic and Dyn-held
// reads yielding Dyn (with the index-mentions-root
// rejection), string-array reads yielding an owned
// StrOwn copy, the subarray-extraction rejections for
// DArr2 and DArr4, the unknown-element rejection for
// DArrU, and fixed-array reads yielding I64 with the
// literal-index bounds check. Index2, Index3 and
// Index4 type the two-, three- and four-level indexed
// reads a[i][j], a[i][j][k] and a[i][j][k][l] as Dyn
// over DArr2, DArr3 and DArr4 (or a Dyn-held module
// array), with the extraction rejections for the
// shallower reads of a DArr4 and the named
// wrong-shape rejections.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// expr_mentions, fd2c_ix, hash_i64_literal, is_sarr,
// static_dyn, type_expr. All resolve via super::.
// 14 closures capture only arm parameters and locals.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    expr_mentions, fd2c_ix, hash_i64_literal, is_sarr,
    static_dyn, type_expr, Expr, Local, Sig, Ty,
};

pub(crate) fn type_expr_arrlit_index4(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    match e {
        Expr::ArrLit(es) => {
            let deep3 = es.iter().any(|e| matches!(e, Expr::ArrLit(inner) if inner.iter().any(|x| matches!(x, Expr::ArrLit(_) | Expr::DArrNew))));
            if deep3 {
                // {{{1,2}},{{3}}}: a DArr3 (oracle pr4). Elements of the
                // innermost arrays are tagged scalars (integer or NIL).
                for e in es {
                    match e {
                        Expr::ArrLit(inner) => {
                            for ie in inner {
                                match ie {
                                    Expr::ArrLit(innermost) => {
                                        for xe in innermost {
                                            if !matches!(type_expr(xe, env, sigs, n)?, Ty::I64 | Ty::Dyn) {
                                                return Err(format!("line {}: nested array elements are tagged scalars (integer or NIL)", n));
                                            }
                                        }
                                    }
                                    Expr::DArrNew => {}
                                    _ => return Err(format!("line {}: array elements cannot mix integers and arrays in this increment", n)),
                                }
                            }
                        }
                        Expr::DArrNew => {}
                        _ => return Err(format!("line {}: array elements cannot mix integers and arrays in this increment", n)),
                    }
                }
                return Ok(Ty::DArr3);
            }
            let nested = es.iter().any(|e| matches!(e, Expr::ArrLit(_) | Expr::DArrNew));
            if nested {
                let mut descriptors=true;
                for row in es {
                    if !super::mixed_row_checked(row,env,sigs,n)? { descriptors=false;break; }
                }
                if descriptors { return Ok(Ty::DArr2); }
                // {{1,2},{3,4}}: a DArr2 - dynamic array of dynamic arrays
                // of i64 (probe m1). Two levels in this increment.
                for e in es {
                    match e {
                        Expr::ArrLit(inner) => {
                            for ie in inner {
                                if !matches!(type_expr(ie, env, sigs, n)?, Ty::I64 | Ty::Dyn) {
                                    return Err(format!("line {}: nested array elements are tagged scalars (integer or NIL)", n));
                                }
                            }
                        }
                        Expr::DArrNew => {}
                        _ => return Err(format!("line {}: array elements cannot mix integers and arrays in this increment", n)),
                    }
                }
                return Ok(Ty::DArr2);
            }
            // All-strings literal: a dynamic string array, the same shape as an
        // AAdd-grown string array (33n; oracle hk254). Pure string elements
        // only; a string/integer mix keeps the named rejection below (a
        // mixed Dyn-leaf array is parked new storage).
        if !es.is_empty() && es.iter().all(|e| matches!(e, Expr::Str(_))) {                 return Ok(Ty::DArrS);
            }

        if super::cg_value_all_strings::measured_repetitions(es) {
                for e in es {
                    if !matches!(type_expr(e, env, sigs, n)?, Ty::Str | Ty::StrOwn) {
                        return Err(format!("line {}: a repeated string cell must produce a typed string", n));
                    }
                }
                return Ok(Ty::DArrS);
            }
            let mut has_log = false;
            for e in es {
                let t = type_expr(e, env, sigs, n)?;
                if !matches!(t, Ty::I64 | Ty::Bool) {
                    // Mixed scalar literal (ains piece 1a): every element a
                    // scalar literal (integer, string, logical, NIL) -> a
                    // Dyn-cell dynamic array. Nested arrays stay on their
                    // own paths; anything else keeps the named rejection.
                    if !es.is_empty() && es.iter().all(|x| matches!(x, Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_))) {
                        return Ok(Ty::DArrDyn);
                    }
                    return Err(format!("line {}: array elements must be integers or logicals in this increment", n));
                }
                if t == Ty::Bool { has_log = true; }
            }
            if has_log && !es.iter().all(|e| matches!(e, Expr::Int(_) | Expr::Log(_))) {
                return Err(format!("line {}: a literal mixing logicals is all literal elements in this increment", n));
            }
            if has_log { Ok(Ty::DArr) } else { Ok(Ty::Arr(es.len())) }
        }
        Expr::IdxCompound(id, ie, _, re) => {
            // a[i] op= e: fixed integer arrays only in this increment
            // (arrayidx contract). The index types as i64; the right
            // side as i64 or Dyn (runtime tag check, like Bin); a float
            // right side cannot be stored in an integer cell until the
            // numeric-cell decision (proposal recorded, not approved).
            let it = type_expr(ie, env, sigs, n)?;
            if it != Ty::I64 {
                return Err(format!("line {}: array index must be an integer", n));
            }
            let rt = type_expr(re, env, sigs, n)?;
            if rt != Ty::I64 && rt != Ty::Dyn {
                return Err(format!("line {}: `a[i] op= e` on an integer array cell takes an integer right side in this increment; a float result cannot be stored until the numeric-cell decision (proposal recorded, not approved)", n));
            }
            match env.iter().find(|v| v.name == *id) {
                None => Err(format!("line {}: undefined variable `{}`", n, id)),
                Some(v) if v.ty == Ty::DArr || v.ty == Ty::DArrU || v.ty == Ty::DArrS || v.ty == Ty::Hash => {
                    Err(format!("line {}: `a[i] op= e` covers fixed integer arrays in this increment; dynamic cells and hashes keep their own update paths", n))
                }
                Some(v) if v.ty == Ty::DArr2 || v.ty == Ty::DArr3 || v.ty == Ty::DArr4 => {
                    Err(format!("line {}: `a[i] op= e` covers fixed integer arrays in this increment; nested dynamic arrays stay a named limit", n))
                }
                Some(v) => match v.ty {
                    Ty::Arr(k) => {
                        if let Expr::Int(lit) = ie.as_ref() {
                            let bad = lit.parse::<i64>().map(|x| x < 1 || x > k as i64).unwrap_or(true);
                            if bad {
                                return Err(format!("line {}: array index {} out of bounds (`{}` has {} element(s), base 1)", n, lit, id, k));
                            }
                        }
                        Ok(Ty::I64)
                    }
                    _ => Err(format!("line {}: `a[i] op= e` applies to fixed integer arrays in this increment; `{}` is not one", n, id)),
                },
            }
        }
        Expr::Index(id, ie) => {
            // Arrays are [i64; N] in the Rust model: Copy elements, no
            // moves, no ownership involvement (rustc-verified semantics).
            let it = type_expr(ie, env, sigs, n)?;
            match env.iter().find(|v| v.name == *id) {
                Some(v) if v.ty == Ty::Hash => {
                    // h["k"]: string keys (probes h3b case-sensitive, h12
                    // prefix-distinct); a read borrows and yields the
                    // stored Dyn scalar.
                    if v.moved {
                        return Err(format!("line {}: use of moved value `{}`", n, id));
                    }
                    if it != Ty::Str && it != Ty::StrOwn && !hash_i64_literal(ie) {
                        return Err(format!("line {}: hash keys are strings in this increment", n));
                    }
                    Ok(Ty::Dyn)
                }
                None => Err(format!("line {}: undefined variable `{}`", n, id)),
                _ => {
            if fd2c_ix(it, ie, n)? != Ty::I64 && it != Ty::Dyn {
                return Err(format!("line {}: array index must be an integer", n));
            }
            match env.iter().find(|v| v.name == *id) {
                None => Err(format!("line {}: undefined variable `{}`", n, id)),
                Some(v) if v.ty == Ty::DArr || v.ty == Ty::DArrDyn || v.ty == Ty::AView || v.ty == Ty::Dyn => {
                    if v.moved {
                        return Err(format!("line {}: use of moved value `{}`", n, id));
                    }
                    // Ordinary Dyn reads still reload the root after the
                    // index. Persistent STATIC reads retain the captured
                    // payload before evaluating it; their structural precheck
                    // rejects root mutation, borrowing and escapes.
                    // S4: a shared module array root survives cell
                    // writes and the read reloads it after the index,
                    // so a[i[...]] reads are admitted (oracle
                    // index_expr).
                    if v.ty == Ty::Dyn && !static_dyn(id) && !is_sarr(id) && expr_mentions(ie, id) {
                        return Err(format!("line {}: the index of a cell read on the dynamic array `{}` may not mention it (an assignment there frees the array before the read); compute the index into a local first (ains P2 stage 1)", n, id));
                    }
                    // Elements are {tag, payload}: a read is a Dyn value
                    // (probes n1/n2: a grown or NIL-stored slot reads NIL).
                    // ains P2 stage 1: a Dyn root is admitted - codegen
                    // guards tag 8 at runtime before dereferencing.
                    Ok(Ty::Dyn)
                }
                Some(v) if matches!(v.ty, Ty::DArrObj(_)) => {
                    if v.moved { return Err(format!("line {}: use of moved object array {}", n, id)); }
                    if it != Ty::I64 {
                        return Err(format!("line {}: object array A1 index must be a typed integer", n));
                    }
                    let Ty::DArrObj(ci) = v.ty else { unreachable!() };
                    Ok(Ty::Obj(ci))
                }
                Some(v) if v.ty == Ty::DArrU => {
                    Err(format!("line {}: the element type of `{}` is unknown until its first `AAdd` (pin it first)", n, id))
                }
                Some(v) if v.ty == Ty::DArrS => {
                    if v.moved {
                        return Err(format!("line {}: use of moved value `{}`", n, id));
                    }
                    // Reading a key out of an hb_HKeys result COPIES the
                    // string: the reader owns the copy (Ty::StrOwn), so a
                    // later free/move of the array cannot dangle it.
                    Ok(Ty::StrOwn)
                }
                Some(v) if v.ty == Ty::DArr2 => {
                    // a[i] on an array of arrays would EXTRACT the child by
                    // value: rejected in this increment (indexed borrows
                    // only: a[i][j], len(a[i]), AAdd/ASize(a[i], ...)).
                    Err(format!("line {}: cannot extract the subarray `{}[i]` by value in this increment (use a[i][j], len(a[i]) or AAdd/ASize on a[i])", n, id))
                }
                Some(v) if v.ty == Ty::DArr4 => {
                    // Same extraction rejection one level down (hk103).
                    Err(format!("line {}: cannot extract the subarray `{}[i]` by value in this increment (use a[i][j][k][l], len(a[i]) or ValType on it)", n, id))
                }
                Some(v) => match v.ty {
                    Ty::Arr(k) => {
                        if it != Ty::I64 {
                            return Err(format!("line {}: array index must be an integer", n));
                        }
                        if let Expr::Int(lit) = ie.as_ref() {
                            let bad = lit.parse::<i64>().map(|x| x < 1 || x > k as i64).unwrap_or(true);
                            if bad {
                                return Err(format!("line {}: array index {} out of bounds (`{}` has {} element(s), base 1)", n, lit, id, k));
                            }
                        }
                        Ok(Ty::I64)
                    }
                    _ => Err(format!("line {}: indexing applies to arrays in this increment; `{}` is not an array", n, id)),
                },
            }
                }
            }
        }
        Expr::Index2(id, ie, ie2) => {
            // a[i][j]: a transient indexed BORROW of the subarray (probe
            // m1). Both indices are integers; the child is never moved out.
            if !matches!(fd2c_ix(type_expr(ie, env, sigs, n)?, ie, n)?, Ty::I64 | Ty::Dyn)
                || !matches!(fd2c_ix(type_expr(ie2, env, sigs, n)?, ie2, n)?, Ty::I64 | Ty::Dyn) {
                return Err(format!("line {}: array indices must be integers", n));
            }
            match env.iter().find(|v| v.name == *id) {
                None => Err(format!("line {}: undefined variable `{}`", n, id)),
                Some(v) if v.moved => Err(format!("line {}: use of moved value `{}`", n, id)),
                Some(v) if v.ty == Ty::DArr2 => Ok(Ty::Dyn),
                // S4: a[i][j] on a module dynamic array walks two object
                // levels at runtime; the cell pair is borrowed (Dyn).
                Some(v) if v.ty == Ty::Dyn && is_sarr(id) => Ok(Ty::Dyn),
                Some(v) if v.ty == Ty::DArrU => Err(format!("line {}: the element type of `{}` is unknown until its first `AAdd` (pin it first)", n, id)),
                Some(v) if v.ty == Ty::DArr4 => Err(format!("line {}: cannot extract the subarray `{}[i][j]` by value in this increment (use a[i][j][k][l], len(a[i][j]) or ValType on it)", n, id)),
                Some(_) => Err(format!("line {}: two-level indexing needs an array of arrays; `{}` is not one", n, id)),
            }
        }
        Expr::Index3(id, ie, ie2, ie3) => {
            // a[i][j][k]: three transient indexed borrows then a tagged
            // scalar read (oracle pr4). Child blocks are never moved out.
            if !matches!(fd2c_ix(type_expr(ie, env, sigs, n)?, ie, n)?, Ty::I64 | Ty::Dyn)
                || !matches!(fd2c_ix(type_expr(ie2, env, sigs, n)?, ie2, n)?, Ty::I64 | Ty::Dyn)
                || !matches!(fd2c_ix(type_expr(ie3, env, sigs, n)?, ie3, n)?, Ty::I64 | Ty::Dyn) {
                return Err(format!("line {}: array indices must be integers", n));
            }
            match env.iter().find(|v| v.name == *id) {
                None => Err(format!("line {}: undefined variable `{}`", n, id)),
                Some(v) if v.moved => Err(format!("line {}: use of moved value `{}`", n, id)),
                Some(v) if v.ty == Ty::DArr3 => Ok(Ty::Dyn),
                Some(v) if v.ty == Ty::Dyn && is_sarr(id) => Ok(Ty::Dyn),
                Some(v) if v.ty == Ty::DArr4 => Err(format!("line {}: cannot extract the subarray `{}[i][j][k]` by value in this increment (use a[i][j][k][l], len(a[i][j][k]) or ValType on it)", n, id)),
                Some(_) => Err(format!("line {}: three-level indexing needs an array of arrays of arrays; `{}` is not one", n, id)),
            }
        }
        Expr::Index4(id, ie, ie2, ie3, ie4) => {
            // a[i][j][k][l]: four transient indexed borrows then a tagged
            // scalar read (hk103). Child blocks are never moved out.
            if !matches!(fd2c_ix(type_expr(ie, env, sigs, n)?, ie, n)?, Ty::I64 | Ty::Dyn)
                || !matches!(fd2c_ix(type_expr(ie2, env, sigs, n)?, ie2, n)?, Ty::I64 | Ty::Dyn)
                || !matches!(fd2c_ix(type_expr(ie3, env, sigs, n)?, ie3, n)?, Ty::I64 | Ty::Dyn)
                || !matches!(fd2c_ix(type_expr(ie4, env, sigs, n)?, ie4, n)?, Ty::I64 | Ty::Dyn) {
                return Err(format!("line {}: array indices must be integers", n));
            }
            match env.iter().find(|v| v.name == *id) {
                None => Err(format!("line {}: undefined variable `{}`", n, id)),
                Some(v) if v.moved => Err(format!("line {}: use of moved value `{}`", n, id)),
                Some(v) if v.ty == Ty::DArr4 => Ok(Ty::Dyn),
                Some(v) if v.ty == Ty::Dyn && is_sarr(id) => Ok(Ty::Dyn),
                Some(_) => Err(format!("line {}: four-level indexing needs an array of arrays of arrays of arrays; `{}` is not one", n, id)),
            }
        }
        _ => unreachable!("type_expr_arrlit_index4: only ArrLit..Index4 arms reach here"),
    }
}
