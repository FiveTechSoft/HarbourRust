# HBC-SPLIT-CG-ARRAY-VALUE-2026-12-10

Round 167 (2026-12-10): the whole top-level function
`cg_array_value` moved to new `src/cg_array_value.rs`
(73 lines: 49-line header -- 47 comment lines +
`use super::{...}` + blank -- + 24 moved lines: the
5-line fn-specific header comment + the 19-line
function). No commit, no push.

Round 166's candidate named exactly this one next:
`cg_array_value` (L15637-L15655 post-splice, 19 lines by
brace count -- measured, not estimated). The audit
(audit167.py, AUDIT167 OK, 59 checks) confirms it is
separable whole, so it moved in this round. `cg_expr` /
`cg_expr_inner` still offer nothing (re-audited in round
157: `cg_expr` keeps a mid-function `return;`);
`cg_stmts` stays BLOCKED; `parse_stmts` / `check_stmts`
stay out of scope.

## What moved

- `cg_array_value` L15637-L15655 (19 lines, re-verified
  verbatim by audit167.py and move167.py -- the round-166
  figure was exact) -> `pub(crate) fn cg_array_value` in
  `src/cg_array_value.rs`. Signature
  `fn cg_array_value(e: &Expr, off: usize, env: &[CgLocal],
  sigs: &[Sig], strs: &mut Vec<String>, out: &mut String,
  target: Target)`: emit an array-producing expression
  into a frame slot -- `ArrLit` elements via `cg_expr`
  into slots (`mov %rax, -(off-8*k)(%rbp)`), `Var`
  whole-array COPY element by element from the source
  slots, `_ => unreachable!` (the checker guarantees only
  literals and variables produce array values here). Its
  5-line fn-specific header comment L15632-L15636 moves
  WITH it (it documents this fn: literal stores element
  by element, whole-array Var COPIES, element k 8*k bytes
  below the first slot); the trailing blank L15656 is
  removed with the span so exactly one blank remains
  between `f64_fmt_helper`'s close and `expr_ty` (the
  round-166 splice left the same one-blank shape). The fn
  gains `pub(crate)`: it is called from hbc.rs itself.
- BOTH its call sites, qualified with the module path:
  2 bare `cg_array_value(` calls, both in hbc.rs, both
  `Ty::Arr(_)` arms inside `cg_stmts` -- L18834 (LOCAL
  declaration init) and L20448 (reassignment) -- each now
  `cg_array_value::cg_array_value(...)` (round-160 lesson
  (2)). No import line exists for it anywhere (the call
  sites live in hbc.rs itself, which defined the fn), so
  nothing is re-pointed. No module named
  `cg_array_value` exists and no same-named fn exists
  anywhere else, so the `_helper` suffix of rounds
  159/161/166 does NOT apply.
- `mod cg_array_value;` added at hbc.rs L147, right after
  `mod cg_value;` (L146). hbc.rs: 28,665 -> 28,641 lines
  (-24 net: 25 lines removed -- 5 comment + 19 fn +
  1 trailing blank -- 1 mod line added).
- NO prose update in this edit: the only other mentions
  of the name are a comment (`cg_var.rs:133`, no line
  number, still true -- the fn still exists, now in its
  module), two `unreachable!` strings (`cg_var.rs:159`,
  `hbc.rs:15435`) and a historical note
  (`cg_value.rs:8`, describing the round-166 pre-move
  layout). No live line pointer to the fn exists
  anywhere.

## Separability audit (audit167.py, before touching anything)

- Span L15632-L15656 (comment 5 + fn 19 + trailing blank
  1). Braces 10/10 strings-kept, 7/7 strings-stripped
  (the difference is exactly the three `-{}(%rbp)`
  format placeholders -- round-163 lesson (2)); the
  5-line header comment carries NO braces (`[i64; N]` is
  square brackets -- round-153 lesson); balance ends
  zero, never negative.
- ZERO `return` / `break` / `continue` on code lines:
  the fn falls through to its end, so no
  return-equivalence argument is needed at all
  (round-164 shape).
- ONE closure (`|v|`), inside the moved fn, capturing
  only `id` (a match-pattern binding, local to this fn)
  -- it moves verbatim (round-120 lesson). Total bars 2
  = 2 closure bars + 0 alternation bars (no `|` in any
  `matches!` pattern here).
- Parameter use (signature + body): e 2 / off 4 / env 3 /
  sigs 2 / strs 2 / out 5 / target 2.
- Free names exactly {cg_expr, CgLocal, Expr, Sig,
  Target, Ty} (the fn's own name, the Expr::*/Ty::*
  variants, keywords -- `in`, `for`, `match`, `let` --
  the `str` primitive and the `_` wildcard pattern in
  `match v.ty` are not free names, round-159/162/163/164
  lessons), so the module needs exactly one `use super`
  statement.
- Call-site map, by the FULL name over ALL of src/
  (round-157/158 lessons): 3 `cg_array_value(`
  occurrences in total = 2 bare calls + the definition
  at hbc.rs:15637; 0 already-qualified calls; the only
  caller file is hbc.rs. The two string mentions
  (hbc.rs:15435, cg_var.rs:159) and the two comment
  mentions (cg_var.rs:133, cg_value.rs:8) carry no `(` and
  are stripped before the search, so they cannot inflate
  the count; `cg_array_builtins` is a DIFFERENT module
  and never matches `\bcg_array_value\(`.
- The fn emits no labels (no `.L`, no `fresh_lbl`), so
  the label-collision audit totals cannot move.

## Harness slips (audit / move-script miscounts, fixed before the move)

1. The normal-mode manifest was first invoked with
   `--no-instrument`, which the runner rejects (rc 2,
   usage error); the correct flag is `--normal`
   (docs/INSTRUMENT-MANIFEST-2026-12-08.md). No manifest
   output was produced by the failed invocation, so no
   partial results were mistaken for a run.
2. `move167.py`'s `new-lines` check first double-counted
   the header's trailing blank line (the HEADER literal
   ends with `use super...;\n\n`, so `splitlines()`
   already includes the blank). Fixed before running:
   module lines = header splitlines + 24 moved lines
   (73 = 49 + 24).
3. The first probe design for the Var COPY arm
   (copy-then-write: `LOCAL b := a` followed by
   `b[1] := 5`) was rejected by the checker at compile
   time: the Copy-vs-share MODEL difference is guarded
   -- a copy that is later written is not in this
   increment ("read-only use of the copy compiles").
   The probes were made read-only after the copy
   (verified while measuring). This is a checker finding,
   not a code problem: the Var arm itself is exercised
   by the read-only copies.

## Verification (all logs in ~/workspace/hr-gate167/)

- Build OK release, before (touch src/hbc.rs only,
  build167-before.log 1m28s) and after
  (build167-after.log 1m25s), 9 warnings identical in
  both (same dead-code / unreachable-pattern set as
  rounds 8-166). Before binary sha b17ce778...,
  identical to the round-166 after binary since the tree
  was unchanged; after binary sha e6ae491c....
- `cargo test --release` 142/142 after (cargotest167.log);
  the before tree is byte-identical to the round-166
  after tree (same binary sha), whose cargo test passed
  142/142 in round 166.
- Probes (probe167.py, 0 failures): 4 new probes in
  ~/workspace/hr-gate167/probes/, one per branch x call
  site -- lit (`LOCAL a := {1,2,3}`,
  `\n         1\n         2\n         3\n         3`),
  var (`LOCAL b := a`, read-only after the copy,
  `\n        10\n        10\n        20\n         3`),
  reassign-lit (`a := {4,5,6}`,
  `\n         4\n         5\n         6`), reassign-var
  (`a := b`, read-only after the copy,
  `\n         7\n         8\n         7`) -- exact stdout in
  both modes, before and after (probe167-before.log,
  probe167-after.log). The stores/loads totals asserted
  (lit 3/0, var 6/3, reassign-lit 6/0, reassign-var 9/3)
  are FLAT program totals, not arm-exclusive markers
  (round-156 lesson (3)). Probe directories byte-identical
  before vs after (excl .bin).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  its Linux expectation in both modes
  (bytecheck167.log).
- Assembler gate 530/530 PASS in both modes
  (list167.txt = list166.txt, 530 programs; 399 .s
  instrument, 400 .s normal, 0 differences;
  gate167-instrument.log, gate167-normal.log).
- Full manifest in --instrument: 1993/1993 before and
  after (header instrument true; results.tsv 1998 lines
  = 5 header + 1993 rows; before/after results.tsv
  byte-identical). Full manifest in normal mode:
  1992/1993 before and after (header instrument false;
  results.tsv 1998 lines; only FAIL t230_registry_guard,
  the known instrument-only guard -- the normal-mode
  ceiling, not a regression; before/after results.tsv
  byte-identical).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to rounds 160-166; the moved fn emits no
  labels.
- Remote verified at end: 920a742, no changes; no
  rebase or merge. No commit, no push.

## Accumulated patch

13 modified files + 157 new notes + 143 new modules;
real figure hbc.rs 52,081 (HEAD) -> 28,641 lines.

## Next candidate

`expr_ty` (L15633-L15956 post-splice, 324 lines by brace
count -- measured, not estimated), the fn immediately
after the moved one: the type-inference match over the
whole `Expr` (Seq/Set/Float/Int/... arms, recursive
calls to itself, `shared_local` early exits returning
`Ty::Dyn`). Measured heads-up: 140 `return` on code
lines -- all INTERNAL to the fn (every arm returns a
`Ty`, the round-163/165 internal-return shape, NOT the
dispatcher case), 0 break / 0 continue, 41 closures,
484 call sites repo-wide (excl. the definition). The
scale dwarfs rounds 159-167 (the largest whole-fn move
so far is 64 lines), so the round-168 audit must decide
whether it moves whole or is left for a finer split;
`cg_expr` / `cg_stmts` remain the known blocked cases.
Measured smaller fallbacks right after it, if `expr_ty`
does not move whole: `dyn_live_ck` (L16090-L16092,
3 lines, 0 return/break/continue, 2 `|v|` closures,
2 bare call sites in hbc.rs) and its twin `dyn_live_cg`
(L16093-L16095, 3 lines, same shape, 3 call sites:
`cg_send.rs`, `cg_valtype.rs`, hbc.rs) -- near-identical
one-line `matches!` predicates differing only in the
env element type (`Local` vs `CgLocal`); then
`concat_assigned_in` (L16096-L16125, 30 lines, 0
return/break/continue, no closures, 5 call sites in
hbc.rs, but it carries TWO nested `fn` items
`owned_assign` / `st` that move with the body);
`byref_names_in` (L15961-L16006, 46 lines, 0/0/0, no
closures, 2 call sites); `collect_byref_variants`
(L16128-L16175, 48 lines, 0/0/0, 4 closures, 1 call
site).
