// collect_byref_variants, extracted from hbc.rs in round 171
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-170: the code moved verbatim. This is the whole top-level
// function L15726-L15773 (48 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate171/audit171.py (AUDIT171 OK,
// 49 checks), plus its own 1-line header comment L15725, which
// moves WITH the fn (round-167/169 precedent: it documents this
// fn, not the batch). The splice removes comment + fn + trailing
// blank L15774 (50 lines), so exactly one blank (L15724) remains
// between dyn_live_cg's close and the Layout-pass comment
// (round-169 splice shape: comment + fn + trailing blank).
// NAME SHARING: none. No module named collect_byref_variants exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent: the suffix is
// only for a same-named fn elsewhere); the fn keeps its name
// inside src/collect_byref_variants.rs.
// Separability audit (before touching anything): the fn returns
// the (callee, mask) BTreeSet of `@`-receiving variants actually
// used (hk216 family): the codegen driver emits one `@`-variant
// body per set entry (cg_func with Some(mask) ->
// `hbc_fn_<name>__br<mask>:`). It contains ZERO return / break /
// continue -- the fn falls through to its tail `out`, so no
// return-equivalence argument is needed at all (round-164/167
// shape). FOUR closures, all moving verbatim with the body
// (round-120): `|a|` (map, captures nothing), `|b|` (any,
// captures nothing), `|c|` (EXTERNS.with, captures `id`, bound
// by the Call pattern in this same fn), `|m|`
// (ROOT_VARIANTS.with, captures `out`, the fn's own local); no
// closure captures anything outside the moved fn. TWO nested
// fn items, `ex` and `st`, move WITH the body: `ex` recurses on
// itself and is called by `st`; `st` recurses on itself. Free
// names exactly {Expr, Stmt, Func, EXTERNS, ROOT_VARIANTS,
// is_builtin} (the Expr::*/Stmt::* variants, the `_` wildcard
// pattern, the fn's own name, the pattern bindings, method names
// after `.`, the `::new` method, the `matches!` macro and the
// `std::collections` path segments are not free names, rounds
// 159/162/163/164/169 lessons), so the module needs exactly one
// `use super` statement (see below). `is_builtin` is re-exported
// at hbc.rs L179; EXTERNS is a thread_local already imported by
// expr_ty.rs via super, and ROOT_VARIANTS is a thread_local of
// the same kind.
// Parameter use: funcs 2.
// The fn gains pub(crate): it is called from hbc.rs itself.
// Call sites, qualified with the module path (round-160
// lesson (2)): ONE bare call, in hbc.rs itself -- L22430
// (codegen driver: `let mut byref_emit =
// collect_byref_variants(funcs);`). No import line exists
// anywhere (the call site lives in hbc.rs itself);
// `mod collect_byref_variants;` sits at hbc.rs L151, right after
// `mod concat_assigned_in;`.
// Coverage note: probes in ~/workspace/hr-gate171/probes/,
// verified on the before binary (probe171.py, 0 failures):
// 19 run probes -- one per walk arm reachable by the checker
// (call, seq, cmp, land, lor, lnot, idxcompound, set, index2/3/4,
// local, assign, ret, print, foreach, foreachmulti, switch,
// fnamesplit negative) -- plus 21 round-169/170 controls, all
// with exact stdout and the `hbc_fn_<callee>__br<mask>:` variant
// label totals (1 per collected variant, 0 for fnamesplit).
// The try probe is a LINK-FAIL probe, not a pass: the walk has
// no Stmt::Try arm (pre-existing bug, see the round-171 note),
// so `@`-calls in try/catch/finally bodies emit a call to a
// variant that is never defined and the link fails with
// "simbolo no definido: hbc_fn_sett__br1" -- asserted identically
// before/after. The send/static probes are compile rejections
// (parser: `@` in a method-call argument list; checker: static
// initializers must be literals).
use super::{Expr, Stmt, Func, EXTERNS, ROOT_VARIANTS, is_builtin};

// The (callee, mask) set of `@`-receiving variants actually used, syntactic.
pub(crate) fn collect_byref_variants(funcs: &[Func]) -> std::collections::BTreeSet<(String, Vec<bool>)> {
    fn ex(e: &Expr, out: &mut std::collections::BTreeSet<(String, Vec<bool>)>) {
        match e {
            Expr::Seq(es) => { for x in es { ex(x, out); } }
            Expr::Call(id, args) => {
                let mask: Vec<bool> = args.iter().map(|a| matches!(a, Expr::ByRef(_))).collect();
                // Extern C calls emit their `@` casillas inline at the
                // call site (milestone 2.2); no callee variant exists.
                if mask.iter().any(|b| *b) && !EXTERNS.with(|c| c.borrow().contains(id)) && !is_builtin(id,"__defaultnil") && !is_builtin(id,"hb_default") && !is_builtin(id, "fread") && !is_builtin(id, "hb_threadjoin") && !is_builtin(id, "hb_mutexsubscribe") && !is_builtin(id, "hb_mutexsubscribenow") && !is_builtin(id, "hb_mutexqueueinfo") && !is_builtin(id, "hb_threadonce") && !is_builtin(id, "hb_fnamesplit") {
                    out.insert((id.clone(), mask));
                }
                for a in args { if !matches!(a, Expr::ByRef(_)) { ex(a, out); } }
            }
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { ex(a, out); ex(b, out); }
            Expr::LNot(a) => ex(a, out),
            Expr::Index(_, a) => ex(a, out),
            Expr::IdxCompound(_, a, _, b) => { ex(a, out); ex(b, out); }
            Expr::Set(_, r) => ex(r, out),
            Expr::Index2(_, a, b) => { ex(a, out); ex(b, out); }
            Expr::Index3(_, a, b, c) => { ex(a, out); ex(b, out); ex(c, out); }
            Expr::Index4(_, a, b, c, d) => { ex(a, out); ex(b, out); ex(c, out); ex(d, out); }
            Expr::ArrLit(es) => { for x in es { ex(x, out); } }
            Expr::HashLit(ps) => { for (k, v) in ps { ex(k, out); ex(v, out); } }
            Expr::BlockLit(_, _, body) => { for x in body { ex(x, out); } }
            Expr::Send(o, _, args) => { ex(o, out); for a in args { ex(a, out); } }
            _ => {}
        }
    }
    fn st(stmts: &[Stmt], out: &mut std::collections::BTreeSet<(String, Vec<bool>)>) {
        for s in stmts {
            match s {
                Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::Ret(_, Some(e)) | Stmt::CallStmt(_, e) => ex(e, out),
                Stmt::Print(_, es, _) => { for e in es { ex(e, out); } }
                Stmt::If(_, c, t, el) => { ex(c, out); st(t, out); st(el, out); }
                Stmt::While(_, c, b) => { ex(c, out); st(b, out); }
                Stmt::For(_, _, a, b, c, body) => { ex(a, out); ex(b, out); ex(c,out); st(body, out); }
                Stmt::ForEach(_, _, c, body, _) => { ex(c, out); st(body, out); }
                Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { ex(c, out); } st(body, out); }
                Stmt::Switch(_, sel, arms, otherwise) => { ex(sel, out); for (_, _, b) in arms { st(b, out); } if let Some((_, ob)) = otherwise { st(ob, out); } }
                _ => {}
            }
        }
    }
    let mut out = std::collections::BTreeSet::new();
    for f in funcs { st(&f.stmts, &mut out); }
    ROOT_VARIANTS.with(|m|out.extend(m.borrow().iter().cloned()));
    out
}
