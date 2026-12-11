// byref_names_in, extracted from hbc.rs in round 169
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-168: the code moved verbatim. This is the whole top-level
// function L15637-L15682 (46 lines by brace count) pre-move
// plus its 3-line fn-specific header comment L15634-L15636,
// confirmed by ~/workspace/hr-gate169/audit169.py (AUDIT169 OK,
// 32 checks). The comment moves WITH the fn (it documents this
// fn, not the batch); the next fn, concat_assigned_in, keeps
// its place directly after, separated by one blank line.
// NAME SHARING: none. No module named byref_names_in exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent: the suffix is
// only for a same-named fn elsewhere); the fn keeps its name
// inside src/byref_names_in.rs.
// Separability audit (before touching anything): the fn
// returns a HashSet<String> of the names passed as `@x`
// anywhere in a body (hk218): those locals need owned-capable
// slots from the start, because the callee frees and re-stores
// through the borrowed pointer. It contains ZERO return /
// break / continue -- the fn falls through to its tail `out`,
// so no return-equivalence argument is needed at all
// (round-164/167 shape). ZERO closures: the 7 `|` bars are
// all match-pattern alternation. TWO nested fn items, `ex`
// and `st`, move WITH the body: `ex` recurses on itself and
// is called by `st`; `st` recurses on itself. Free names
// exactly {Expr, Stmt} (the Expr::*/Stmt::* variants, the `_`
// wildcard pattern, the fn's own name, the `r` pattern
// binding, method names after `.` and the `std::collections`
// path segments are not free names, rounds 159/162/163/164
// lessons), so the module needs exactly one `use super`
// statement (see below). Parameter use: stmts 4.
// The fn gains pub(crate): it is called from hbc.rs itself.
// Call sites, both qualified with the module path (round-160
// lesson (2)): TWO bare calls, both in hbc.rs -- L21939
// (layout: `let byref_names_layout = byref_names_in(&f.stmts);`)
// and L22051 (codegen: `let byref_names =
// byref_names_in(&f.stmts);`). No import line exists anywhere
// (the call sites live in hbc.rs itself); `mod
// byref_names_in;` sits at hbc.rs L149, right after
// `mod expr_ty;`.
// Coverage note: probes in ~/workspace/hr-gate169/probes/,
// verified on the before binary (probe169.py, 0 failures):
// 9 new probes -- one per walk arm reachable by the checker
// (Call/ByRef, pass-on, nested Call, If, While, For, Bin,
// Index, numeric) plus a by-value negative control -- exact
// stdout in both modes, with the owned-slot strcpy totals;
// the checker rejects `@` inside a block literal and array
// elements are ints/logicals only, so the BlockLit and
// ArrLit/HashLit arms have no admissible probe (documented,
// round-151 precedent). 10 round-168 controls included.
use super::{Expr, Stmt};

// Names passed as `@x` anywhere in a body: those locals need owned-capable
// slots from the start, because the callee frees and re-stores through the
// borrowed pointer (hk218). Syntactic walk, mirrors the checker's widening.
pub(crate) fn byref_names_in(stmts: &[Stmt]) -> std::collections::HashSet<String> {
    fn ex(e: &Expr, out: &mut std::collections::HashSet<String>) {
        match e {
            Expr::Seq(es) => { for x in es { ex(x, out); } }
            Expr::Call(_, args) => {
                for a in args {
                    match a {
                        Expr::ByRef(vn) => { out.insert(vn.clone()); }
                        other => ex(other, out),
                    }
                }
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
    fn st(stmts: &[Stmt], out: &mut std::collections::HashSet<String>) {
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
    let mut out = std::collections::HashSet::new();
    st(stmts, &mut out);
    out
}
