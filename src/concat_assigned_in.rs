// concat_assigned_in, extracted from hbc.rs in round 170
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-169: the code moved verbatim. This is the whole top-level
// function L15723-L15752 (30 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate170/audit170.py (AUDIT170 OK,
// 40 checks). The fn has NO header comment of its own: the
// DYNSEND2b comment in src/dyn_live_ck.rs documents dyn_live_ck/cg,
// not this fn; the splice removes exactly the 30 fn lines
// and keeps the trailing blank L15753, so exactly one blank
// remains between dyn_live_cg's close and the
// collect_byref_variants comment (the splice shape differs
// from rounds 166/167/169: no blank before the fn, blank
// after it).
// NAME SHARING: none. No module named concat_assigned_in exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent: the suffix is
// only for a same-named fn elsewhere); the fn keeps its name
// inside src/concat_assigned_in.rs.
// Separability audit (before touching anything): the fn
// returns a HashSet<String> of the string locals later
// assigned a `+`/`-` concat or `freadstr(...)` result
// (issue #1 3.3): those locals need owned slots from the
// declaration on, because the reassignment frees the old
// buffer -- a borrowed rodata slot would be freed. It
// contains ZERO return / break / continue -- the fn falls
// through to its tail `out`, so no return-equivalence
// argument is needed at all (round-164/167 shape). ZERO
// closures: the 3 `|` bars are all match-pattern
// alternation (While|For|ForEach|ForEachMulti). TWO nested
// fn items, `owned_assign` and `st`, move WITH the body:
// `owned_assign` recurses on itself (Seq arm, passed as a
// fn reference to map_or) and is called by `st`'s Assign
// guard; `st` recurses on itself. Free names exactly
// {Expr, Stmt, is_builtin} (the Expr::*/Stmt::* variants,
// the `_` wildcard pattern, the fn's own name, the pattern
// bindings, method names after `.`, the `::new` method and
// the `std::collections` path segments are not free names,
// rounds 159/162/163/164/169 lessons), so the module needs
// exactly one `use super` statement (see below).
// Parameter use: stmts 4.
// The fn gains pub(crate): it is called from hbc.rs itself.
// Call sites, all qualified with the module path (round-160
// lesson (2)): FIVE bare calls, all in hbc.rs -- L11534
// (check_stmts: the checker-side StrOwn widening), L16199
// (layout_locals: the layout-side widening), L18349
// (cg_stmts: the codegen-side widening), L27959 and L27961
// (seq_owned_tests: the Seq unit test, whose module has
// `use super::*;`, so the module name is in scope there
// too). No import line exists anywhere (the call sites live
// in hbc.rs itself); `mod concat_assigned_in;` sits at
// hbc.rs L150, right after `mod byref_names_in;`.
// Coverage note: probes in ~/workspace/hr-gate170/probes/,
// verified on the before binary (probe170.py, 0 failures):
// 12 new probes -- one per walk arm reachable by the
// checker (plus, minus, if, while, for, foreach, switch,
// try, seq-final, seq-prefix negative, plain-literal
// negative, freadstr) plus the 9 round-169 controls --
// exact stdout in both modes, with the owned-slot strcpy
// totals (1 in every widened probe, 0 in both negatives).
// The `-` probe's value is "abcd  " (Len 6); `?` trims
// trailing spaces, so its stdout is "abcd". The switch
// probe falls through (t1541 precedent): case 2 runs, then
// otherwise runs, so "ab20".
use super::{Expr, Stmt, is_builtin};

pub(crate) fn concat_assigned_in(stmts: &[Stmt]) -> std::collections::HashSet<String> {
    fn owned_assign(e: &Expr) -> bool {
        match e {
            // A comma list carries its final expression's allocation kind;
            // prefixes cannot decide the destination's storage.
            Expr::Seq(es) => es.last().map_or(false, owned_assign),
            Expr::Bin('+', _, _) => true,
            // The string `-` (rtrim-shift concat) produces an owned buffer
            // too: a string local later `-=` assigned needs the owned slot.
            Expr::Bin('-', _, _) => true,
            Expr::Call(f, _) if is_builtin(f,"freadstr") => true,
            _ => false,
        }
    }
    fn st(stmts: &[Stmt], out: &mut std::collections::HashSet<String>) {
        for s in stmts {
            match s {
                Stmt::Assign(_, id, e) if owned_assign(e) => { out.insert(id.clone()); }
                Stmt::If(_, _, t, el) => { st(t, out); st(el, out); }
                Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => st(b, out),
                Stmt::Switch(_, _, arms, otherwise) => { for (_, _, b) in arms { st(b, out); } if let Some((_, ob)) = otherwise { st(ob, out); } }
                Stmt::Try(_, b, c, f) => { st(b, out); if let Some((_, cb)) = c { st(cb, out); } if let Some(fb) = f { st(fb, out); } }
                _ => {}
            }
        }
    }
    let mut out = std::collections::HashSet::new();
    st(stmts, &mut out);
    out
}
