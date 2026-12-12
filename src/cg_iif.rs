// The `iif` `Expr::Call` arm of `cg_expr_inner`, extracted from
// hbc.rs in round 120 (2026-12-09). Split of src/hbc.rs, same method
// as rounds 14-119: the code moved verbatim.
// This is the single arm L15720-15807 (88 lines), confirmed by
// ~/workspace/hr-gate120/audit120.py -- the round-119 note gave only
// the start line (L15720); the end was re-measured here (the arm
// closes at L15807 with 8 spaces; L15806 at 12 spaces closes the
// if/else -- the first audit pass ended the span one line early and
// the brace count caught it: body braces are 31/31, span balanced).
// Separability audit (before touching anything; audit120.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner`
// match (74 arms), filtered by the exact guard text
// `Expr::Call(id, args) if is_builtin(id, "iif") => {`. The other
// `is_builtin(id, "iif")` mentions in hbc.rs (L174 allow_mixed_iif,
// L1208 check_iif_out_rawdyn, L5509, L7211, L7578, L14009, L14209 in
// another match, L15136, L16897, L18494, L28428) are in other
// functions, not this match. No previous dispatcher's `handles`
// mentions the name (checked programmatically over every src/*.rs;
// the `iif` mention in cg_asc_dyn.rs is a comment about the arm's
// inner `if`, not a guard). One dispatch arm placed exactly where it
// stood preserves match order exactly (after the `cg_dbf_result`
// dispatcher, before the `cg_hb_isstring` dispatcher).
// TWO `return;` in the body (L15721 optional_empty early path, L15744
// iif_mixed branch); 0 `break` / 0 `continue`. The returns are
// equivalent from the dispatcher because the `cg_expr_inner` match
// closes as the last statement of the function (match L16035, fn
// L16036) -- the round-61 precedent (generic `val` arm), re-verified
// by this script from the function tail before writing anything.
// TWO closures in the body (`f64side`, `scalar_side`) -- the first
// arm with closures in rounds 54-120. Both move verbatim: they
// capture only dispatcher parameters (env, sigs, strs, target) and
// body locals (ta, tb, to_strown); `out` is a closure parameter in
// both, never a capture. Nothing reaches outside the moved body.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-119 -- the
// dispatcher takes NO `id` parameter. The guard inspects ONLY `id`
// (`is_builtin(id, "iif")`), so `handles` is the plain one-parameter
// form: `handles(id: &str) -> bool` (round-115 precedent).
// (b) the body uses `args` 13, `env` 14, `sigs` 11, `strs` 9, `out` 27
// and `target` 7 times -- every parameter is used, so NONE carries
// the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson).
// (c) the body uses bare `e` ONCE (`optional_empty::active(e, env)`),
// so the dispatcher takes an extra `e: &Expr` parameter -- the
// `cg_valtype` precedent (round-77/79/80/84 lesson).
// (d) body indent histogram {12: 20, 16: 24, 20: 30, 24: 9, 28: 2,
// 32: 1}: body lines start with 12 or more spaces, so the dedent
// strips the usual 8 spaces per line. The inverse check below proves
// 0 lines different.
// (e) `cg_cond_jump`, `cg_dyn_clone_if_str`, `cg_expr`, `cg_f64_load`,
// `cg_i64_f64_format`, `cg_iif_tagged`, `dyn_expr_owned`, `expr_ty`,
// `fresh_lbl`, `iif_mixed` and the `optional_empty` MODULE are
// imported by name via `use super::{...}` (precedent: `cg_array_builtins`
// imports the `module_static` module the same way, `cg_asc_dyn`
// imports `cg_data_value` and `expr_ty`); `CgLocal`, `Expr`, `Sig`,
// `Target` and `Ty` likewise.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7211 admits `iif`
// with exactly 3 arguments; the condition must type Bool or Dyn
// (a Dyn NIL condition stays the static rejection, oracle t994);
// branches unify when identical scalars, F64 absorbs an I64 side,
// Str|StrOwn unify to StrOwn (63zf), NIL arms use the Dyn pair, and
// a mixed result is admitted only through `iif_mixed` at a supported
// use site (MIXED_IIF_OK: last item of an output statement,
// assignment/initializer of a dynamic variable, return) -- otherwise
// the named error "branches must share a scalar type". `expr_ty`
// returns the unified type. The `optional_empty::selected` shape
// (`iif(p == NIL, {}, p)`) is admitted as Ty::AView when the
// parameter is registered.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate120/cov-before/, covcheck120.py, both modes):
// bool cond (scalar, no Dyn-cond check), Dyn cond (PRIVATE c := .T.,
// `cmp $3, %al` + `jne hbc_type_error` in the arm segment), Dyn-bad-tag
// (PRIVATE n := 42 -> "Type error" rc 1), mixed (`iif(c, 1, "x")` ->
// tagged cells, `imul $9` in the segment), F64 (`iif(c, 1.5, 2)` ->
// `cvtsi2sd` in the segment), StrOwn temp (`iif(c, "a"+"b", s1)` ->
// `call hbc_strcpy` in the segment), StrOwn var move
// (`LOCAL t := "a"+"b"`, `iif(.T., t, s1)` -> strcpy AND `movq $0,
// -off(%rbp)` move-null in the segment; a second use of `t` is a
// compile error "use of moved value"), Dyn/Dyn vars (mixed via
// `cg_iif_tagged`, `.Liifscalar` in the segment), scalar Dyn/Dyn clone
// (`iif(n != NIL, QOut("not NIL"), NIL)` -> `call hbc_float_clone`
// in the segment -- the nil_arm admission; the checker rejects
// Dyn/Dyn with non-Var sides, "branches must share a scalar type"),
// Nil arm (`iif(c, NIL, 7)` -> mixed, `imul $9`), optional_empty
// (`tests/array-alias-a/exception.prg` and `memory.prg`, the
// `iif(p == NIL,{},p)` shape -> `.Lmutopt` in the .s); negative
// control `iif(42, 1, 2)` rejected with "`iif` condition must be
// logical"; plus the existing fixtures c2-iif, t982 (4 iif sites),
// atsay5/t_m3, atsay5/t_m5. Corrections against the .s: (1) global
// marker counts are useless here -- the `?` output path also emits
// `cvtsi2sd`, `hbc_strcpy` and `movq $0`, so markers are counted
// ONLY inside the arm segment (from the jump to `.Liift{k}` through
// `.Liife{k}:`, round-118 lesson). (2) Dyn-side mixed arms have NO
// `imul $9` -- `cg_iif_tagged`'s Dyn path uses the scalar check
// (`cmpb $5, %al` + `.Liifscalar`), so the Dyn/Dyn mixed marker is
// `.Liifscalar`, not the tagged-cell `imul $9`. (3)
// `tests/fd1/builtins-probe/iif.prg` is NOT coverage: it is rejected
// before reaching iif (`{ 1 => 2 }`, "hash keys are strings in this
// increment"); it stays in the gate, rejected identically.
// The next inline arm after the splice is printed by move120.py.
use super::{cg_cond_jump, cg_dyn_clone_if_str, cg_expr, cg_f64_load, cg_i64_f64_format, cg_iif_tagged, dyn_expr_owned, expr_ty, fresh_lbl, iif_mixed, is_builtin, optional_empty, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is `iif` -- exactly the original guard, verbatim:
/// `is_builtin(id, "iif")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_dbf_result` dispatcher, before the `cg_hb_isstring`
/// dispatcher).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "iif")
}

/// Codegen for `iif(cond, a, b)` (oracle hk321): LAZY branch selection.
/// The false side falls through, the true side sits behind the
/// conditional jump; both leave the result on the same channel
/// (rax/rdx, or xmm0/rdi when a side is F64). A Dyn condition reads
/// its logical payload (tag 3); any other tag is the catchable type
/// error. Mixed scalar branches go through `cg_iif_tagged` (owned
/// tagged cells); an F64 side converts the other side like the 63zd
/// call boundary; owned-string sides unify to StrOwn (63zf), cloning
/// a borrowed side on its own taken path and moving an owned-variable
/// side. A NIL/empty-array selection for an AView parameter takes the
/// `optional_empty` early path.
pub(crate) fn cg_iif_builtin(e: &Expr, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if let Some(off)=optional_empty::active(e,env){optional_empty::emit_select(off,out);return;}
    // iif(cond, a, b) (oracle hk321): LAZY branch selection.
    // The false side falls through, the true side sits behind
    // the conditional jump; both leave the result on the same
    // channel (rax/rdx, or xmm0/rdi when a side is F64 - an I64
    // side converts like the 63zd call boundary: cvtsi2sd,
    // dec 0, provenance length).
    let ta = expr_ty::expr_ty(&args[1], env, sigs);
    let tb = expr_ty::expr_ty(&args[2], env, sigs);
    let k = fresh_lbl();
    if expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn {
        // Dyn condition (clean-room Round increment): tag 3 is the
        // logical payload; anything else is the catchable type error.
        cg_expr(&args[0], env, sigs, strs, out, target);
        out.push_str(&format!("    cmp $3, %al\n    jne hbc_type_error\n    test %rdx, %rdx\n    jnz .Liift{}\n", k));
    } else {
        cg_cond_jump::cg_cond_jump(&args[0], env, sigs, strs, out, target, &format!(".Liift{}", k));
    }
    if iif_mixed::iif_mixed(&args[1], &args[2], ta, tb) {
        cg_iif_tagged::cg_iif_tagged(&args[2], env, sigs, strs, out, target);
        out.push_str(&format!("    jmp .Liife{}\n.Liift{}:\n", k, k));
        cg_iif_tagged::cg_iif_tagged(&args[1], env, sigs, strs, out, target);
        out.push_str(&format!(".Liife{}:\n", k));
        return;
    }
    let mut f64side = |t: Ty, a: &Expr, out: &mut String| {
        if t == Ty::F64 {
            cg_f64_load(a, env, sigs, strs, out, target);
        } else {
            cg_expr(a, env, sigs, strs, out, target);
            cg_i64_f64_format(out);
        }
    };
    if ta == Ty::F64 || tb == Ty::F64 {
        f64side(tb, &args[2], out);
        out.push_str(&format!("    jmp .Liife{}\n.Liift{}:\n", k, k));
        f64side(ta, &args[1], out);
        out.push_str(&format!(".Liife{}:\n", k));
    } else {
        let to_strown = matches!(ta, Ty::StrOwn) || matches!(tb, Ty::StrOwn);
        let mut scalar_side = |a: &Expr, out: &mut String| {
            // String literals intern like every other emitter
            // (cg_expr's Str arm is unreachable by design).
            if let Expr::Str(s) = a {
                let idx = strs.len();
                strs.push(s.clone());
                out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n", idx));
                out.push_str(&format!("    mov ${}, %edx\n", s.as_bytes().len()));
            } else {
                cg_expr(a, env, sigs, strs, out, target);
            }
            if ta == Ty::Dyn && tb == Ty::Dyn && !dyn_expr_owned::dyn_expr_owned(a) {
                cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
            }
            // Owned-string unification (63zf): a borrowed side is
            // cloned here, on its own (taken) path only, so the
            // unified result is a valid owned string.
            // A by-reference string parameter side TYPES as StrOwn
            // (expr_ty maps RefStrOwn to it, hk216) but READS as a
            // borrow of the caller's buffer (the Var arm loads the
            // pointee pair without copying and the move-null below
            // only matches plain StrOwn slots): clone it too, or the
            // unified result aliases the caller's buffer and a
            // consumer that frees it (any StrOwn store, the for-each
            // string write-back) frees the caller's value - a double
            // free (found in the C2 write-back audit).
            let ref_borrow = matches!(a, Expr::Var(v) if env.iter().rev().any(|x| x.name == *v && x.ty == Ty::RefStrOwn));
            if to_strown && (expr_ty::expr_ty(a, env, sigs) != Ty::StrOwn || ref_borrow) {
                out.push_str("    sub $16, %rsp\n    mov %rdx, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov (%rsp), %rdx\n    add $16, %rsp\n");
            }
            // An owned-variable side MOVES on this (taken) path:
            // null the source slot so the epilogue does not free
            // the buffer the result consumer already owns.
            if to_strown {
                if let Expr::Var(v) = a {
                    if let Some(lv) = env.iter().find(|x| x.name == *v && x.ty == Ty::StrOwn) {
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n", lv.off));
                    }
                }
            }
        };
        scalar_side(&args[2], out);
        out.push_str(&format!("    jmp .Liife{}\n.Liift{}:\n", k, k));
        scalar_side(&args[1], out);
        out.push_str(&format!(".Liife{}:\n", k));
    }
}
