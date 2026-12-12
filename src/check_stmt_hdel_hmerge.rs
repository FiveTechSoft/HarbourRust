// check_stmt_hdel_hmerge, extracted from hbc.rs
// in round 228 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-227: the code moved verbatim,
// modulo a uniform four-space dedent of all 171 lines
// (the match sits inside the check_stmts for loop, so
// it is one level shallower here, as in the cg_stmts
// and round-225/226/227 extractions); the span has no
// blank lines. It carries no multiline-string
// continuations (every line indents at least twelve
// spaces and a string scan finds no literal spanning
// lines), so the dedent cannot touch string content.
// The inverse check in move228.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Fourth arm extraction from check_stmts, the statement
// checker: the HDel, HDelAt, HClear, HFill,
// HSetCaseMatch, HSet, HCopy and HMerge arms (eight
// match arms, eight variants), the second half of the
// AAddSub..HMerge run whose first half moved in round
// 227. No arm carries a guard. A single or-pattern
// replacement arm where HDel stood; match order and
// exhaustiveness are preserved exactly (a handles
// guard would break exhaustiveness: the check_stmts
// match has no wildcard arm, round-209 lesson). The
// span carries 31 return statements, all of them
// return Err, 0 continue and 0 break. The returns are
// equivalent here because the replacement arm
// propagates this fn's Result with the question
// operator, so the same Err leaves check_stmts either
// way; the vas::observe call after the match is
// skipped on the error path in both shapes. The falls
// flag does not cross (no arm mentions it), so this
// fn returns Result<(), String> and the caller leaves
// falls untouched, exactly as the inline arms did.
// Every arm first checks its hash variable is declared,
// hash-typed and not moved. HDel then requires a string
// key, only borrowed. HDelAt requires an integer
// position. HClear needs nothing more. HFill requires
// an integer, logical or NIL value, only read.
// HSetCaseMatch accepts a logical flag, and also an
// integer, a string literal or NIL (accepted and
// ignored); other flag expressions are a named
// rejection. HSet requires a string key (borrowed) and
// a tagged scalar value, integer or NIL, with a narrow
// string-literal exception on the Linux-native
// non-threaded path; the value moves. HCopy checks
// both hash variables, borrowed, and optional integer
// start/count. HMerge checks both hash variables,
// borrowed.
// FREE NAMES: types ChkCtx, Expr, Local, Sig, Stmt,
// Ty; fns apply_moves, type_expr; thread-locals
// CURDIR_LINUX_NATIVE, THREADS. All resolve via
// super::. Closures capture only arm parameters and
// locals (the env position scans). Of the eight
// dispatcher parameters only s, env and sigs are used,
// so ret, ctxs, dyn_names, byref_names and
// mixed_finally_line carry underscore prefixes.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    apply_moves, type_expr, ChkCtx, Expr, Local, Sig,
    Stmt, Ty, CURDIR_LINUX_NATIVE, THREADS,
};

pub(crate) fn check_stmt_hdel_hmerge(s: &Stmt, env: &mut Vec<Local>, sigs: &mut Vec<Sig>, _ret: &mut Option<Ty>, _ctxs: &mut Vec<ChkCtx>, _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>, _mixed_finally_line: Option<usize>) -> Result<(), String> {
    match s {
        Stmt::HDel(n, id, e) => {
            // hb_HDel(h, key): the hash must be live and the key a
            // string; the key is only borrowed (hbc_hdel reads it).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: hb_HDel on undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ty != Ty::Hash {
                return Err(format!("line {}: hb_HDel expects a hash variable in this increment", n));
            }
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if !matches!(type_expr(e, env, sigs, *n)?, Ty::Str | Ty::StrOwn) {
                return Err(format!("line {}: hash keys are strings in this increment", n));
            }
            apply_moves(e, env, sigs, false);
        }
        Stmt::HDelAt(n, id, e) => {
            // hb_HDelAt(h, pos): the hash must be live (its slot
            // goes by address; the helper frees the deleted
            // entry's key copy and compacts); the position is an
            // integer (hk187) and moves nothing. An out-of-range
            // position is Harbour's BASE/1187 dialog family
            // (hk189) - the clean bound-error exit at runtime,
            // checked in codegen.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: hb_HDelAt on undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ty != Ty::Hash {
                return Err(format!("line {}: hb_HDelAt expects a hash variable in this increment", n));
            }
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if type_expr(e, env, sigs, *n)? != Ty::I64 {
                return Err(format!("line {}: the hb_HDelAt position is an integer in this increment", n));
            }
            apply_moves(e, env, sigs, false);
        }
        Stmt::HClear(n, id) => {
            // hb_HClear(h): the hash must be live; the helper
            // frees every key copy and the whole data block, so
            // the CaseMatch flag resets to the default (hk191/
            // hk193: sensitive after a clear).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: hb_HClear on undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ty != Ty::Hash {
                return Err(format!("line {}: hb_HClear expects a hash variable in this increment", n));
            }
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
        }
        Stmt::HFill(n, id, e) => {
            // hb_HFill(h, value): the hash must be live; the value
            // is a tagged int/NIL scalar (hk192: 7 over everything
            // including a stored NIL, NIL over everything), only
            // read - it moves nothing.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: hb_HFill on undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ty != Ty::Hash {
                return Err(format!("line {}: hb_HFill expects a hash variable in this increment", n));
            }
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if !matches!(type_expr(e, env, sigs, *n)?, Ty::I64 | Ty::Bool | Ty::Dyn) {
                return Err(format!("line {}: hash values are integers, logicals or NIL in this increment", n));
            }
            apply_moves(e, env, sigs, false);
        }
        Stmt::HSetCaseMatch(n, id, e) => {
            // hb_HSetCaseMatch(h, flag): the hash must be live
            // (its slot goes by address; the helper only writes the
            // header flag or grows a header-only block); the flag is
            // an integer (1 sensitive, 0 insensitive - hk169) and
            // moves nothing.
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: hb_HSetCaseMatch on undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ty != Ty::Hash {
                return Err(format!("line {}: hb_HSetCaseMatch expects a hash variable in this increment", n));
            }
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            let flag=type_expr(e, env, sigs, *n)?;
            // HCASE1 (oracle hcm_*): a logical flag acts; integers, strings
            // and NIL are accepted and ignored. Other flag expressions
            // (Dyn values, owned strings, floats) are not typed here.
            let ignored_ok = flag==Ty::I64 || (flag==Ty::Str && matches!(e,Expr::Str(_))) || (flag==Ty::Dyn && matches!(e,Expr::Nil));
            if flag != Ty::Bool && !ignored_ok {
                return Err(format!("line {}: the hb_HSetCaseMatch flag must be a logical, an integer, a string literal or NIL in this increment", n));
            }
            apply_moves(e, env, sigs, true);
        }
        Stmt::HSet(n, id, ke, ve) => {
            // hb_HSet(h, key, value): the hash must be live, the key
            // a string, the value a tagged scalar (integer or NIL) -
            // same contract as h[k] := v; the value moves, the key
            // is borrowed (hbc_hput copies it).
            let kp = match env.iter().position(|v| v.name == *id) {
                Some(k) => k,
                None => return Err(format!("line {}: hb_HSet on undeclared variable `{}` (declare it with `local` first)", n, id)),
            };
            if env[kp].ty != Ty::Hash {
                return Err(format!("line {}: hb_HSet expects a hash variable in this increment", n));
            }
            if env[kp].moved {
                return Err(format!("line {}: use of moved value `{}`", n, id));
            }
            if !matches!(type_expr(ke, env, sigs, *n)?, Ty::Str | Ty::StrOwn) {
                return Err(format!("line {}: hash keys are strings in this increment", n));
            }
            let vt=type_expr(ve, env, sigs, *n)?;
            if !matches!(vt, Ty::I64 | Ty::Dyn) && !(matches!(ve,Expr::Str(_)) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !THREADS.with(|v|v.get())) {
                return Err(format!("line {}: hash values are tagged scalars (integer or NIL) in this increment", n));
            }
            apply_moves(ve, env, sigs, true);
            apply_moves(ke, env, sigs, false);
        }
        Stmt::HCopy(n, id, s2, se, ce) => {
            // hb_HCopy(src, dst): both must be live hash variables;
            // both are only BORROWED (hbc_hcopy copies every key
            // and value through hbc_hput). start/count are integers
            // and move nothing. src == dst is rejected at parse
            // time (hk195b self-copy family).
            for nm in [&*id, &*s2] {
                let kp = match env.iter().position(|v| v.name == *nm) {
                    Some(k) => k,
                    None => return Err(format!("line {}: hb_HCopy on undeclared variable `{}` (declare it with `local` first)", n, nm)),
                };
                if env[kp].ty != Ty::Hash {
                    return Err(format!("line {}: hb_HCopy expects hash variables in this increment", n));
                }
                if env[kp].moved {
                    return Err(format!("line {}: use of moved value `{}`", n, nm));
                }
            }
            for oe in [se.as_ref(), ce.as_ref()].into_iter().flatten() {
                if type_expr(oe, env, sigs, *n)? != Ty::I64 {
                    return Err(format!("line {}: hb_HCopy start/count are integers in this increment", n));
                }
                apply_moves(oe, env, sigs, false);
            }
        }
        Stmt::HMerge(n, id, s) => {
            // hb_HMerge(dst, src): both must be live hash variables;
            // both are only BORROWED (hbc_hmerge copies every key
            // and value it upserts; the source is only read and
            // keeps owning its copies - hk165).
            for nm in [id, s] {
                let kp = match env.iter().position(|v| v.name == *nm) {
                    Some(k) => k,
                    None => return Err(format!("line {}: hb_HMerge on undeclared variable `{}` (declare it with `local` first)", n, nm)),
                };
                if env[kp].ty != Ty::Hash {
                    return Err(format!("line {}: hb_HMerge expects hash variables in this increment", n));
                }
                if env[kp].moved {
                    return Err(format!("line {}: use of moved value `{}`", n, nm));
                }
            }
        }
        _ => unreachable!("check_stmt_hdel_hmerge: only HDel/HDelAt/HClear/HFill/HSetCaseMatch/HSet/HCopy/HMerge arms reach here"),
    }
    Ok(())
}
