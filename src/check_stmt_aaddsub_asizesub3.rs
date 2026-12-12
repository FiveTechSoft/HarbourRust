// check_stmt_aaddsub_asizesub3, extracted from hbc.rs
// in round 227 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-226: the code moved verbatim,
// modulo a uniform four-space dedent of all 277 lines
// (the match sits inside the check_stmts for loop, so
// it is one level shallower here, as in the cg_stmts
// and round-225/226 extractions); the span has no
// blank lines. It carries no multiline-string
// continuations (every line indents at least twelve
// spaces and a string scan finds no literal spanning
// lines), so the dedent cannot touch string content.
// The inverse check in move227.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Third arm extraction from check_stmts, the statement
// checker: the AAddSub, ASize, AIns/ADel, AFill,
// ASizeSub, AAddSub2, ASizeSub2, AAddSub3 and
// ASizeSub3 arms (nine match arms, ten variants), the
// smaller first half of the AAddSub..HMerge run, once
// the single AAdd arm before it (which carries a
// continue to the check_stmts loop) is skipped. No arm
// carries a guard. A single or-pattern replacement arm
// where AAddSub stood; match order and exhaustiveness
// are preserved exactly (a handles guard would break
// exhaustiveness: the check_stmts match has no
// wildcard arm, round-209 lesson). The span carries
// 58 return statements, all of them return Err, 0
// continue and 0 break. The returns are equivalent
// here because the replacement arm propagates this
// fn's Result with the question operator, so the same
// Err leaves check_stmts either way; the vas::observe
// call after the match is skipped on the error path
// in both shapes. The falls flag does not cross (no
// arm mentions it), so this fn returns Result<(),
// String> and the caller leaves falls untouched,
// exactly as the inline arms did. AAddSub grows the
// subarray a[i] in place: two-level roots take integer
// elements, three-level roots take flat dynamic arrays
// (a literal materializes, a variable moves in, self
// insertion rejected), four-level roots are a named
// rejection. ASize resizes a dynamic root (flat,
// array-of-arrays, string-array, three-level or Dyn;
// an unpinned or four-level root and a non-integer
// size are named rejections). AIns/ADel insert and
// delete in place on a Dyn-held array only, with an
// integer-or-Dyn index. AFill fills a Dyn-held array
// with a scalar value (float and array values are
// named rejections) over an optional integer start
// and count. ASizeSub resizes a[i] on two- and
// three-level roots. AAddSub2 and ASizeSub2 grow and
// resize the innermost a[i][j] of a three-level root,
// integer elements only. AAddSub3 and ASizeSub3 grow
// and resize the level-4 a[i][j][k] of a four-level
// root, integer elements only. Every arm checks the
// root is declared and not moved after the index and
// value expressions are typed, so the parent cannot
// move inside either.
// FREE NAMES: types ChkCtx, Expr, Local, Sig, Stmt,
// Ty; fns apply_moves, fd2c_ix, type_expr. All resolve
// via super::. Closures capture only arm parameters
// and locals (the env position scans). Of the eight
// dispatcher parameters only s, env and sigs are used,
// so ret, ctxs, dyn_names, byref_names and
// mixed_finally_line carry underscore prefixes.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    apply_moves, fd2c_ix, type_expr, ChkCtx, Expr, Local,
    Sig, Stmt, Ty,
};

pub(crate) fn check_stmt_aaddsub_asizesub3(s: &Stmt, env: &mut Vec<Local>, sigs: &mut Vec<Sig>, _ret: &mut Option<Ty>, _ctxs: &mut Vec<ChkCtx>, _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>, _mixed_finally_line: Option<usize>) -> Result<(), String> {
    match s {
        Stmt::AAddSub(n, id, ie, e) => {
            // AAdd(a[i], x): grows the SUBARRAY a[i] in place (probe
            // m5). Runtime order: the target index first, then the
            // value (probe m7). The parent must not move inside either.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].ty == Ty::DArr4 {
                return Err(format!("line {}: `AAdd` on a[i] of a four-level array is not in this increment", n));
            }
            if !matches!(env[kp].ty, Ty::DArr2 | Ty::DArr3) {
                return Err(format!("line {}: `AAdd` on a[i] needs an array of arrays; `{}` is not one", n, id));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array index must be an integer", n));
            }
            apply_moves(ie, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if env[kp].ty == Ty::DArr3 {
                // Middle level of three levels (hk66/hk67/hk69): the
                // element is a FLAT dynamic array - a static literal
                // materializes as a dynamic child, a call result or a
                // variable MOVES in (the source is nulled; the move
                // contract of root AAdd extends here - Harbour would
                // SHARE a variable element, registered difference
                // D5/D7 pending the user's contract decision; this
                // does NOT implement sharing). Nested literals or
                // array-of-arrays elements would make a fourth level:
                // rejected.
                let t = type_expr(e, env, sigs, *n)?;
                if !matches!(t, Ty::Arr(_) | Ty::DArr | Ty::DArrU) {
                    return Err(format!("line {}: the elements of the middle level of `{}` are flat dynamic arrays in this increment", n, id));
                }
                if let Expr::Var(v) = e {
                    if v == id {
                        return Err(format!("line {}: cannot insert `{}` into itself", n, id));
                    }
                }
                apply_moves(e, env, sigs, true);
                if env[kp].moved {
                    return Err(format!("line {}: use of moved value `{}`", n, id));
                }
            } else {
                if type_expr(e, env, sigs, *n)? != Ty::I64 {
                    return Err(format!("line {}: nested array elements must be integers in this increment", n));
                }
                apply_moves(e, env, sigs, false);
                if env[kp].moved {
                    return Err(format!("line {}: use of moved value `{}`", n, id));
                }
            }
        }
        Stmt::ASize(n, id, e) => {
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            match env[kp].ty {
                // DArr2 shrink frees the removed children recursively
                // (they are owned by the parent); grow zero-fills, so
                // fresh children are the empty (null, 0) array. DArrS
                // shrink frees the removed string copies; GROWING an
                // array of strings is a clean runtime error in this
                // increment (Harbour grows with NIL casillas, hk13).
                Ty::DArr | Ty::DArr2 | Ty::DArrS | Ty::DArr3 => {}
                // ains P2 stage 2: a Dyn root resizes through the
                // tag-8 guard at runtime (a NIL payload is a clean
                // rc1 - registered differential vs Harbour's headless
                // dialog hang, probe g4).
                Ty::Dyn => {}
                Ty::DArrU => return Err(format!("line {}: the element type of `{}` is unknown until its first `AAdd` (pin it first)", n, id)),
                Ty::DArr4 => return Err(format!("line {}: `ASize` on the root of a four-level array is not in this increment", n)),
                _ => return Err(format!("line {}: `ASize` applies to dynamic arrays (`{{}}`); `{}` is not one", n, id)),
            }
            let t = type_expr(e, env, sigs, *n)?;
            if t != Ty::I64 {
                return Err(format!("line {}: `ASize` takes an integer size", n));
            }
            apply_moves(e, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
        }
        Stmt::AIns(n, id, ie) | Stmt::ADel(n, id, ie) => {
            // ains P2 stage 2: insert/delete in place on a Dyn-held
            // scalar array. Statically-typed arrays are a named
            // rejection in this increment.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if env[kp].ty != Ty::Dyn {
                return Err(format!("line {}: `AIns`/`ADel` apply to Dyn-held arrays (`x := {{...}}`); `{}` has another type (statically-typed arrays are not in this increment)", n, id));
            }
            let t = fd2c_ix(type_expr(ie, env, sigs, *n)?, ie, n)?;
            if !matches!(t, Ty::I64 | Ty::Dyn) {
                return Err(format!("line {}: array index must be an integer", n));
            }
            apply_moves(ie, env, sigs, false);
        }
        Stmt::AFill(n, id, e, se, ce) => {
            // ains P2 stage 2: fill in place on a Dyn-held scalar
            // array. Scalar values only: an ARRAY value aliases the
            // child in Harbour (probe g3) and is rejected; a float
            // waits on the Dyn-float decision.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if env[kp].ty != Ty::Dyn {
                return Err(format!("line {}: `AFill` applies to Dyn-held arrays (`x := {{...}}`); `{}` has another type (statically-typed arrays are not in this increment)", n, id));
            }
            let t = type_expr(e, env, sigs, *n)?;
            match t {
                Ty::I64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::Dyn => {}
                Ty::F64 => return Err(format!("line {}: `AFill` with a float value is not in this increment (the Dyn float tag is still undecided)", n)),
                _ => return Err(format!("line {}: `AFill` with an array value aliases the child in Harbour (probe g3); scalar values only in this increment", n)),
            }
            apply_moves(e, env, sigs, false);
            for oe in se.iter().chain(ce.iter()) {
                if type_expr(oe, env, sigs, *n)? != Ty::I64 {
                    return Err(format!("line {}: `AFill` start and count must be integers", n));
                }
                apply_moves(oe, env, sigs, false);
            }
        }
        Stmt::ASizeSub(n, id, ie, e) => {
            // ASize(a[i], n): resize the subarray in place. Runtime
            // order: the target index first, then the size (probe m7).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            // DArr3 root: the middle child resizes in place (hk65:
            // grow with NIL casillas; shrink frees removed innermost
            // children).
            if env[kp].ty == Ty::DArr4 {
                return Err(format!("line {}: `ASize` on a[i] of a four-level array is not in this increment", n));
            }
            if !matches!(env[kp].ty, Ty::DArr2 | Ty::DArr3) {
                return Err(format!("line {}: `ASize` on a[i] needs an array of arrays; `{}` is not one", n, id));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array index must be an integer", n));
            }
            apply_moves(ie, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: `ASize` takes an integer size", n));
            }
            apply_moves(e, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
        }
        Stmt::AAddSub2(n, id, ie, ie2, e) => {
            // AAdd(a[i][j], x): grows the INNERMOST subarray in place
            // (oracle pr8). Runtime order: i, then j, then the value
            // (pr8 measured; NOT inferred from the two-level m7).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].ty != Ty::DArr3 {
                return Err(format!("line {}: `AAdd` on a[i][j] needs an array of arrays of arrays; `{}` is not one", n, id));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 || type_expr(ie2, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array indices must be integers", n));
            }
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: nested array elements must be integers in this increment", n));
            }
            apply_moves(e, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
        }
        Stmt::ASizeSub2(n, id, ie, ie2, e) => {
            // ASize(a[i][j], n): resize the innermost subarray in
            // place (oracle pr8: grow leaves fresh slots NIL).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].ty != Ty::DArr3 {
                return Err(format!("line {}: `ASize` on a[i][j] needs an array of arrays of arrays; `{}` is not one", n, id));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 || type_expr(ie2, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array indices must be integers", n));
            }
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: `ASize` takes an integer size", n));
            }
            apply_moves(e, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
        }
        Stmt::AAddSub3(n, id, ie, ie2, ie3, e) => {
            // AAdd(a[i][j][k], x) on a four-level array: grows the
            // level-4 subarray in place (hk105). Runtime order: i, j,
            // k, then the value (hk108 measured; NOT inferred).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].ty != Ty::DArr4 {
                return Err(format!("line {}: `AAdd` on a[i][j][k] needs an array of arrays of arrays of arrays; `{}` is not one", n, id));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 || type_expr(ie2, env, sigs, *n)? != Ty::I64 || type_expr(ie3, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array indices must be integers", n));
            }
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            apply_moves(ie3, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: nested array elements must be integers in this increment", n));
            }
            apply_moves(e, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
        }
        Stmt::ASizeSub3(n, id, ie, ie2, ie3, e) => {
            // ASize(a[i][j][k], n) on a four-level array (hk105: grow
            // leaves fresh slots NIL; shrink frees).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
            };
            if env[kp].ty != Ty::DArr4 {
                return Err(format!("line {}: `ASize` on a[i][j][k] needs an array of arrays of arrays of arrays; `{}` is not one", n, id));
            }
            if type_expr(ie, env, sigs, *n)? != Ty::I64 || type_expr(ie2, env, sigs, *n)? != Ty::I64 || type_expr(ie3, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: array indices must be integers", n));
            }
            apply_moves(ie, env, sigs, false);
            apply_moves(ie2, env, sigs, false);
            apply_moves(ie3, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: `ASize` takes an integer size", n));
            }
            apply_moves(e, env, sigs, false);
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
        }
        _ => unreachable!("check_stmt_aaddsub_asizesub3: only AAddSub/ASize/AIns/ADel/AFill/ASizeSub/AAddSub2/ASizeSub2/AAddSub3/ASizeSub3 arms reach here"),
    }
    Ok(())
}
