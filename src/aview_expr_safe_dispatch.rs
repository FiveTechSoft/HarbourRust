// aview_expr_safe_dispatch, extracted from
// hbc.rs in round 278 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-277: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of aview_expr_safe, one level shallower here).
// No exempt lines: no blank lines, no column-0
// lines, no line ending with a backslash (so no
// backslash continuation can be touched), no
// odd-quote lines and no raw or multiline string
// literals. The inverse check in move278.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 277 (first round of
// the new batch on the pushed tree):
// aview_expr_safe is 65 lines (body 63 under a
// one-line signature) with eleven recursive call
// lines (twelve calls) in its Set/Call/Bin/Cmp/
// LAnd/LOr/LNot/Seq arms and seven external call
// lines, all in aview_stmts_safe; the wrapper
// keeps the name and type all eighteen call lines
// use, and the recursion resolves through the
// wrapper via super::, one extra delegating frame
// per nesting level, same arguments, same result.
// The span is the read-only array-view safety
// check for one expression: it decides whether
// parameter p may be received as an
// ArrayViewReadOnly given how e uses it. The
// whole view is admitted only where whole holds
// (Len, or forwarding to a parameter already
// marked aview in sigs); a cell p[i] only where
// cell holds (Print, cell classification
// ValType/HB_IsArray/HB_IsNumeric in strict mode,
// HB_NToS, bounded IIf, immediate-output calls);
// ByRef/Inc on p, multi-index and compound-index
// on p, array/hash/block literals and sends
// mentioning p, and calls to unknown functions
// mentioning p are all rejected; a call that does
// not mention p is admitted at once. strict
// separates the measured contract (strict) from
// intent mode, where whole-view classification
// still counts as a read, not an escape.
// Alternatives studied and left: real_main
// (393) still needs a non-self-referential span
// (pos borrows args / default_output);
// check_stmts (935) still needs the
// enum-observe design for its post-match
// observe; emit_asm_inner is the large
// remaining span and would need a separable
// contiguous sub-span study.
// DESIGN (whole body as one helper): the check
// is one match over expression kinds sharing p,
// sigs and the strict/whole/cell context flags;
// splitting any arm out would thread those
// through a new signature for no gain. The
// whole body inputs are already exactly the
// caller's: e, p, sigs and the three flags in,
// the safety verdict out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references and flags. The six fn-level
// early returns, all in the Call arm, leave the
// helper with the same value they left the
// original fn; the seventh return sits inside
// the sig-forwarding closure and still leaves
// only that closure, which moved verbatim with
// the body and captures only dispatcher
// parameters and body locals. There is no break
// or continue. No side effects and no
// thread-locals: the span only reads the
// expression tree and the signature table and
// calls aview_mentions, expr_mentions,
// is_builtin, is_output_call and the wrapper, in
// the same short-circuit order as before.
// Free names via super::: types Expr, Sig;
// fns aview_expr_safe (the wrapper, for the
// recursion), aview_mentions, expr_mentions,
// is_builtin, is_output_call.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{aview_expr_safe, aview_mentions, expr_mentions, is_builtin, is_output_call, Expr, Sig};

pub(crate) fn aview_expr_safe_dispatch(e: &Expr, p: &str, sigs: &[Sig], strict: bool, whole: bool, cell: bool) -> bool {
match e {
    Expr::Var(v) if v == p => whole,
    Expr::ByRef(v) | Expr::Inc(v, ..) if v == p => false,
    Expr::Index(v, i) if v == p => cell && !expr_mentions(i, p),
    Expr::Index2(v, ..) | Expr::Index3(v, ..) | Expr::Index4(v, ..) | Expr::IdxCompound(v, ..) if v == p => false,
    Expr::Set(v, r) => v != p && aview_expr_safe(r, p, sigs, strict, false, false),
    Expr::Call(id, args) => {
        if !args.iter().any(|a| aview_mentions(a, p)) { return true; }
        if is_builtin(id, "len") {
            // Len(view) is implemented in this increment.
            return args.len() == 1 && aview_expr_safe(&args[0], p, sigs, strict, true, false);
        }
        if ["valtype", "hb_isarray", "hb_isnumeric"].iter().any(|b| is_builtin(id, b)) {
            // Cell classification ONLY in strict mode: whole-view
            // ValType/HB_IS* is not implemented, so a body that reads
            // the whole param keeps its old measured contract
            // (borrow/owned) instead of pinning a view (t412
            // regression; t271/t273 rule: positive measured contracts
            // take precedence - the old path's own checks then guard
            // escape/mutation, this never becomes an unsafe fallback).
            // Intent mode (strict=false) still admits the whole read
            // so it is not confused with an escape/mutation intent.
            return args.len() == 1 && aview_expr_safe(&args[0], p, sigs, strict, !strict, true);
        }
        if is_builtin(id, "hb_ntos") {
            return args.len() == 1 && aview_expr_safe(&args[0], p, sigs, strict, false, true);
        }
        if is_builtin(id, "iif") {
            return cell && args.len() == 3 && args.iter().all(|a| aview_expr_safe(a, p, sigs, strict, false, true));
        }
        if is_output_call(id) {
            // The immediate-output union consumer now HAS its own
            // cleanup rule (ains 1b step (c)-next: owned arm freed
            // after print, raw borrowed cell never freed, tag 6 the
            // registered error - see check_iif_out_rawdyn), so the
            // bounded iif shape is admitted in cell context. Any
            // other arg keeps the old cell=false rule.
            return args.iter().all(|a| {
                let bounded_iif = matches!(a, Expr::Call(iid, ia) if is_builtin(iid, "iif") && ia.len() == 3
                    && ia.iter().any(|x| matches!(x, Expr::Index(v, _) if v == p)));
                aview_expr_safe(a, p, sigs, strict, false, bounded_iif)
            });
        }
        match sigs.iter().find(|s| s.name == *id) {
            Some(s) => args.iter().enumerate().all(|(i,a)| {
                if !aview_mentions(a,p) { return true; }
                let value_is_view=matches!(a,Expr::Var(v)|Expr::Index(v,_) if v==p);
                if value_is_view { s.aview.get(i).copied().unwrap_or(false) && aview_expr_safe(a,p,sigs,strict,true,true) }
                else { aview_expr_safe(a,p,sigs,strict,false,false) }
            }),
            None => false, // unknown routes cannot consume a view
        }
    }
    Expr::Bin(_, a,b) | Expr::Cmp(_,a,b) | Expr::LAnd(a,b) | Expr::LOr(a,b) =>
        aview_expr_safe(a,p,sigs,strict,false,false) && aview_expr_safe(b,p,sigs,strict,false,false),
    Expr::LNot(a) => aview_expr_safe(a,p,sigs,strict,false,false),
    Expr::Seq(es) => es.iter().all(|a| aview_expr_safe(a,p,sigs,strict,false,false)),
    Expr::ArrLit(es) => !es.iter().any(|a| aview_mentions(a,p)),
    Expr::HashLit(es) => !es.iter().any(|(a,b)| aview_mentions(a,p) || aview_mentions(b,p)),
    Expr::BlockLit(_,_,es) => !es.iter().any(|a| aview_mentions(a,p)),
    Expr::Send(a,_,es) => !aview_mentions(a,p) && !es.iter().any(|a| aview_mentions(a,p)),
    _ => !aview_mentions(e,p),
}
}
