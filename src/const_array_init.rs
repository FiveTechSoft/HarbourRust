// const_array_init, extracted from hbc.rs in round 189
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-188: the code moved verbatim. This is the whole top-level
// function L15740-L15747 (8 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate189/audit189.py (AUDIT189
// OK, 39 checks). Its own 1-line comment "// Module STATIC
// array cells: folded constants only, nested arrays admitted."
// moves WITH the fn (round-186 precedent: the comment
// belongs to the fn; left in hbc.rs it would dangle above
// `fn layout_locals`, which it does not document -- caught
// by move189.py's post-checks, fixed by repair189.py).
// The trailing blank L15748 is SPLICED with the fn (9 lines
// total), so exactly one blank remains between the Layout
// comment and `fn layout_locals`. One `mod` line is added after
// `mod hash_cell_borrow;` (hbc.rs L164):
// `mod const_array_init;`.
// NAME SHARING: the module is named the same as the fn, so
// the five call sites qualify to the module path
// (round-160 lesson (2)):
// `const_array_init::const_array_init(...)`, and no file
// imports anything new -- the name now denotes the MODULE.
// The fn keeps its name inside src/const_array_init.rs (no
// `_helper` suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): a single
// `match` expression returned as the fn value; 4 arms (Int /
// Str|Log|Nil / ArrLit / `_`). ZERO `return` / ZERO `break` /
// ZERO `continue`, so no return-equivalence argument is
// needed at all (round-164/167 shape). ONE self-reference:
// the ArrLit arm passes the fn itself as the predicate
// (`es.iter().all(const_array_init)`); inside this module
// that bare name resolves to the fn itself. ZERO closures
// (`all(...)` takes a fn pointer, not a closure; the `|`
// in the Str|Log|Nil arm is an or-pattern, lesson 187).
// ZERO nested fn items. Free names exactly {Expr}, so the
// module needs exactly one `use super` statement (see
// below). Labels: ZERO (the fn emits nothing).
// Call sites, qualified with the module path: hbc.rs:1160
// and :3314 (function-scope STATIC validation), hbc.rs:13418
// (S4 rebuild guard), shared_local.rs:155 (`leaf` fallback
// inside `literal`; file has `use super::*;`), static_decl.rs
// :84 (`parse_module_static`; the `use super::{const_array_init,
// ...}` line at :43 stays as-is and now imports the module).
// LIVE POINTERS (round-165 lesson (2)): four module headers
// named this fn's lines and went stale on the move --
// cg_concat_snapshot_ex.rs, cg_mul_snapshot.rs,
// cg_string_dyn_concat.rs, hash_cell_borrow.rs -- all
// rewritten here to name src/const_array_init.rs with NO
// line number (lesson 187); static_decl.rs:25 reworded to
// the qualified module path.
// Coverage note: probes in ~/workspace/hr-gate189/probes/,
// verified on the before binary (probe189.py, PROBE189 OK,
// 163 probes x 2 modes): p189-intarr (Int arm, stdout 2),
// p189-strarr (Str arm, 'bb'), p189-logarr (Log arm, '.T.'),
// p189-nilarr (Nil arm, 5), p189-nested (ArrLit recursion,
// 3), p189-empty (empty ArrLit, len 0), p189-mixed (mixed
// cells, 'x'), p189-rebuild (rebuild guard accepts, 9;
// sarr_build 3), p189-localstatic (function-scope STATIC
// route, 6), p189-reject-float / p189-reject-var (compile
// reject rc 1, "module STATIC requires a folded i64..."),
// p189-rebuild-reject (compile reject rc 1, "rebuilding the
// shared module array `a` takes a literal of constants...").
// Plus the 151 round-188/187/186/185/184/183/182/181/180/
// 179/178/177/176/175/174/173/172/171/170/169 probes as
// controls. Marker signature (whole .s, both modes): sarr_build
// 2 (3 rebuild), alloc 5, strcpy 2 (1 empty), freestr 5
// (3 empty), print_dyn 1 (0 empty), pstrt 2 (0 empty),
// float_new 1.
use super::Expr;

// Module STATIC array cells: folded constants only, nested arrays admitted.
pub(crate) fn const_array_init(e: &Expr) -> bool {
    match e {
        Expr::Int(v) => v.parse::<i64>().is_ok(),
        Expr::Str(_) | Expr::Log(_) | Expr::Nil => true,
        Expr::ArrLit(es) => es.iter().all(const_array_init),
        _ => false,
    }
}
