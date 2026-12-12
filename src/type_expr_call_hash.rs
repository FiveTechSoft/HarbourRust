// type_expr_call_hash, extracted from hbc.rs in round 248
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-247: the code moved verbatim, modulo a
// uniform eight-space dedent (the span sat inside the
// Expr::Call arm of the type_expr match, two levels
// shallower here); the span has no blank lines and no
// multiline-string continuations (every line indents at
// least twelve spaces and no line carries an odd number
// of double quotes), so the dedent cannot touch string
// content. The inverse check in move248.py re-indents
// and compares 0 lines different, before writing hbc.rs.
// Re-measured after round 247: type_expr is 3,302 lines
// and almost all of it is the single Expr::Call arm
// (3,266 lines; the prologue guards and the already
// extracted Seq..Var / Bin..Cmp / ArrLit..Index4 /
// BlockLit..HashLit dispatch arms are the rest). Inside
// the Call arm the remaining code is a long ordered run
// of is_builtin if-blocks, each ending in a return, then
// the user-call tail. The contiguous hash-builtin run
// (hb_HKeys, hb_HHasKey, hb_HPos, hb_HKeyAt, hb_HValueAt,
// hb_HScan, hb_HCaseMatch, hb_HGet, hb_HGetDef,
// hb_HSetDef, hb_HClone, hb_HValues; 240 lines between
// the len block and the eval block) is the clean tramo:
// one theme, every block tail an unconditional return.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the twelve verbatim
// is_builtin conditions in their original order, then
// `return type_expr_call_hash::type_expr_call_hash(id,
// args, env, sigs, n);`. If no condition holds, control
// falls to the eval block exactly as before; if one
// holds, this fn re-tests the same conditions in the
// same order and the matching block runs. is_builtin is
// pure for a fixed id (it only reads the USER_FUNC_NAMES
// thread-local and compares names; nothing between the
// guard and the re-test mutates it), so the duplicated
// tests cannot change the outcome or any state. The
// span carries 50 return statements, 0 break and 0
// continue; the returns are equivalent here because
// this fn returns the same Result<Ty, String> and the
// caller returns its value directly, so a return from
// either fn delivers the same value to the same caller.
// The `?` propagations likewise return the same Err.
// Every block ends in an unconditional `return Ok(..)`
// at block level, so whichever guard condition held,
// the matching block returns; the trailing unreachable!
// is therefore dead by construction, not a new failure
// mode. Match/arm order is untouched: the guard sits
// where hb_HKeys stood, after len and before eval.
// The blocks type the hash builtins: HKeys (new owned
// key array, hkeys_result_ty), HHasKey (Bool, string or
// literal-integer key), HPos, HKeyAt (owned key copy),
// HValueAt (Dyn casilla), HScan (optional inclusive
// start), HCaseMatch (logical profile, optional flag
// with apply_moves and the moved-hash check), HGet
// (optional integer default), HGetDef, HSetDef, HClone
// (new Hash) and HValues (new DArr); all require a hash
// variable argument and reject other shapes by name.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// apply_moves, hash_case_logical_profile,
// hash_i64_literal, hkeys_result_ty, is_builtin,
// type_expr. No direct thread-local access in the span
// (HASH_I64_LITERAL is touched only inside
// hash_i64_literal / hkeys_result_ty, unchanged). All
// resolve via super::. One closure (the env position
// scan in hb_HCaseMatch) captures only a pattern
// binding. NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{
    apply_moves, hash_case_logical_profile, hash_i64_literal,
    hkeys_result_ty, is_builtin, type_expr, Expr, Local, Sig, Ty,
};

pub(crate) fn type_expr_call_hash(id: &str, args: &[Expr], env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id, "hb_hkeys") {
        // hb_HKeys(h): NEW array of owned key strings in insertion
        // order (oracles hk4/hk5/hk6, core hb_HKeys). The hash is
        // borrowed; the result is a DArrS the caller owns.
        if args.len() != 1 {
            return Err(format!("line {}: `hb_HKeys` takes exactly one argument", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HKeys` expects a hash variable (its slot is passed by address)", n));
        }
        return Ok(hkeys_result_ty());
    }
    if is_builtin(id, "hb_hhaskey") {
        // hb_HHasKey(h, key): .T./.F. by a byte-exact,
        // case-sensitive key (oracle hk157, core hb_HHasKey).
        // The hash and the key are borrowed. The result is the
        // logical type: `?` renders .T./.F. like Harbour's
        // boolean family (hk197/hk198) and an `if` takes it
        // directly (the 1/0 numeric result was the pre-logical
        // PoC surface; the ERP evaluation flagged the numeric
        // render as a real difference, FiveTechSoft/
        // HarbourRust#1).
        if args.len() != 2 {
            return Err(format!("line {}: `hb_HHasKey` takes exactly two arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HHasKey` expects a hash variable (its slot is passed by address)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::Str | Ty::StrOwn) && !hash_i64_literal(&args[1]) {
            return Err(format!("line {}: hash keys are strings in this increment", n));
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_hpos") {
        // hb_HPos(h, key): the entry's 1-based position among
        // the LIVE entries in insertion order, 0 when absent
        // (hk162: present keys answer 1..n, missing and ""
        // answer 0; hk163: positions COMPACT after a delete).
        // Hash and key borrowed.
        if args.len() != 2 {
            return Err(format!("line {}: `hb_HPos` takes exactly two arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HPos` expects a hash variable (its slot is passed by address)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::Str | Ty::StrOwn) {
            return Err(format!("line {}: hash keys are strings in this increment", n));
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id, "hb_hkeyat") {
        // hb_HKeyAt(h, n): the key at the 1-based
        // insertion-order position n (hk184: bb/ccc by
        // position; positions COMPACT after a delete - hk186).
        // EVERY out-of-range position (0, past the end,
        // negative) is Harbour's BASE/1187 dialog, which hangs
        // headless (hk184, separate binaries): the registered
        // dialogo-sin-oraculo family - the PoC takes the clean
        // bound-error exit, never a compat success. Float
        // indices truncate in the oracle (hk186) and stay
        // outside this dialect's numeric syntax. Hash borrowed;
        // the returned key is an OWNED copy.
        if args.len() != 2 {
            return Err(format!("line {}: `hb_HKeyAt` takes exactly two arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HKeyAt` expects a hash variable (its slot is passed by address)", n));
        }
        if type_expr(&args[1], env, sigs, n)? != Ty::I64 {
            return Err(format!("line {}: the hb_HKeyAt position is an integer in this increment", n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id, "hb_hvalueat") {
        // hb_HValueAt(h, n): the value casilla at the 1-based
        // insertion-order position n (hk185: 10/NIL/30 by
        // position; a stored NIL comes back as NIL). Same
        // out-of-range family as hb_HKeyAt (hk185: BASE/1187
        // dialog, clean bound-error exit here). Hash borrowed.
        if args.len() != 2 {
            return Err(format!("line {}: `hb_HValueAt` takes exactly two arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HValueAt` expects a hash variable (its slot is passed by address)", n));
        }
        if type_expr(&args[1], env, sigs, n)? != Ty::I64 {
            return Err(format!("line {}: the hb_HValueAt position is an integer in this increment", n));
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_hscan") {
        // hb_HScan(h, value [, start]): the 1-based position in
        // insertion order of the first entry whose VALUE equals
        // the argument, 0 when absent (hk178-hk180). The scan
        // starts at `start` inclusive (hk178: hb_HScan(h,10,2)
        // skips the 10 at position 1 and answers 3); start
        // omitted/NIL/0 scans from the first entry, a negative
        // start or one past the last entry finds nothing
        // (hk179), and a float start truncates (hk183 - floats
        // stay outside this increment's syntax). Values are the
        // tagged int/NIL scalars of this increment: a stored NIL
        // matches a NIL argument (hk180); an int argument never
        // matches a stored NIL. Hash and value borrowed. A
        // missing value argument is Harbour's BASE/1123 dialog
        // (hk182): the registered dialogo-sin-oraculo family,
        // never a compat target.
        if args.len() != 2 && args.len() != 3 {
            return Err(format!("line {}: `hb_HScan` takes two or three arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HScan` expects a hash variable (its slot is passed by address)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::I64 | Ty::Bool | Ty::Dyn) {
            return Err(format!("line {}: hash values are integers or NIL in this increment", n));
        }
        if args.len() == 3 && !matches!(&args[2], Expr::Nil) && type_expr(&args[2], env, sigs, n)? != Ty::I64 {
            return Err(format!("line {}: the hb_HScan start is an integer in this increment (NIL scans from the first entry)", n));
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id, "hb_hcasematch") {
        let logical=hash_case_logical_profile();
        if args.len()!=1 && !(logical && args.len()==2) {
            return Err(format!("line {}: `hb_HCaseMatch` takes a hash argument and an optional logical flag",n));
        }
        let idx=match &args[0] {
            Expr::Var(v) => env.iter().position(|x|x.name==*v),
            _ => None,
        };
        if idx.is_none() || type_expr(&args[0],env,sigs,n)?!=Ty::Hash {
            return Err(format!("line {}: `hb_HCaseMatch` expects a hash variable (its slot is passed by address)",n));
        }
        if args.len()==2 {
            if type_expr(&args[1],env,sigs,n)?!=Ty::Bool {
                return Err(format!("line {}: `hb_HCaseMatch` flag must be a typed logical in this increment",n));
            }
            apply_moves(&args[1],env,sigs,false);
            if env[idx.unwrap()].moved { return Err(format!("line {}: hash moved while evaluating `hb_HCaseMatch` flag",n)); }
        }
        return Ok(if logical {Ty::Bool}else{Ty::I64});
    }
    if is_builtin(id, "hb_hget") {
        // hb_HGet(h, key [, default]): the value casilla of an
        // existing key (hk158a/e, with or without the default).
        // A MISSING key is the same BASE/1132 condition as an
        // h[k] read miss: Harbour shows its dialog and hangs
        // headless even WITH a default (hk158a/b/d), so the PoC
        // takes the registered clean bound-error exit - a
        // failure-mode registration, never a compat success. The
        // default IS evaluated - its effects fire on present,
        // NIL and even missing keys, before the error
        // (hk158f1/f2/f3) - but its value is discarded: it never
        // rescues a miss and never overrides an existing NIL
        // (hk158b/c). Hash and key borrowed.
        if args.len() != 2 && args.len() != 3 {
            return Err(format!("line {}: `hb_HGet` takes two or three arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HGet` expects a hash variable (its slot is passed by address)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::Str | Ty::StrOwn) {
            return Err(format!("line {}: hash keys are strings in this increment", n));
        }
        if args.len() == 3 && type_expr(&args[2], env, sigs, n)? != Ty::I64 {
            return Err(format!("line {}: the hb_HGet default is an integer in this increment", n));
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_hgetdef") {
        // hb_HGetDef(h, key [, default]): on a HIT it returns the
        // entry's value; on a MISS it returns the default WITHOUT
        // adding the key - or NIL when no default is given (hk194).
        // Unlike hb_HGet, a miss is not an error here. The default
        // is an integer or NIL in this increment. Hash and key
        // borrowed.
        if args.len() != 2 && args.len() != 3 {
            return Err(format!("line {}: `hb_HGetDef` takes two or three arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HGetDef` expects a hash variable (its slot is passed by address)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::Str | Ty::StrOwn) {
            return Err(format!("line {}: hash keys are strings in this increment", n));
        }
        if args.len() == 3 && !matches!(type_expr(&args[2], env, sigs, n)?, Ty::I64 | Ty::Bool | Ty::Dyn) {
            return Err(format!("line {}: the hb_HGetDef default is an integer or NIL in this increment", n));
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_hsetdef") {
        // hb_HSetDef(h, key [, default]): an expression WITH an
        // effect - an absent key is ADDED (default, or NIL with
        // no default) and returned; a present key returns its
        // stored value, overwritten only when the stored Dyn tag
        // differs from the default's (hk196/hk196b/hk196d). The
        // default is an integer or NIL in this increment. The
        // hash is borrowed for the mutation (hbc_hsetdef copies
        // the key and the default cell), the key is borrowed.
        if args.len() != 2 && args.len() != 3 {
            return Err(format!("line {}: `hb_HSetDef` takes two or three arguments", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HSetDef` expects a hash variable (its slot is passed by address)", n));
        }
        if !matches!(type_expr(&args[1], env, sigs, n)?, Ty::Str | Ty::StrOwn) {
            return Err(format!("line {}: hash keys are strings in this increment", n));
        }
        if args.len() == 3 && !matches!(type_expr(&args[2], env, sigs, n)?, Ty::I64 | Ty::Bool | Ty::Dyn) {
            return Err(format!("line {}: the hb_HSetDef default is an integer or NIL in this increment", n));
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "hb_hclone") {
        // hb_HClone(h): a NEW hash whose entries are DEEP copies
        // (hk166: fully independent - later writes on either side
        // do not cross) in the SAME insertion order, NILs
        // preserved (hk167); cloning an empty hash gives an
        // empty one. The source is BORROWED (only read).
        if args.len() != 1 {
            return Err(format!("line {}: `hb_HClone` takes exactly one argument", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HClone` expects a hash variable (its slot is passed by address)", n));
        }
        return Ok(Ty::Hash);
    }
    if is_builtin(id, "hb_hvalues") {
        // hb_HValues(h): NEW array of the hash's value casillas
        // (tagged int/NIL scalars) in insertion order (oracles
        // hk153/hk154, core hb_HValues). The hash is borrowed;
        // the result is a DArr the caller owns, independent of
        // the hash (hk153: writing it does not touch the hash).
        if args.len() != 1 {
            return Err(format!("line {}: `hb_HValues` takes exactly one argument", n));
        }
        if !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0], env, sigs, n)? != Ty::Hash {
            return Err(format!("line {}: `hb_HValues` expects a hash variable (its slot is passed by address)", n));
        }
        return Ok(Ty::DArr);
    }
    unreachable!("hash builtin dispatcher guard")
}
