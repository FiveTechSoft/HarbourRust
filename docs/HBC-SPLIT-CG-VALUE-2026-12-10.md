# HBC-SPLIT-CG-VALUE-2026-12-10

Round 166 (2026-12-10): the whole top-level function
`cg_value` moved to new `src/cg_value.rs` (84 lines:
55-line header -- 53 comment lines + `use super::{...}`
+ blank -- + 29-line function). No commit, no push.

Round 165's candidate named exactly this one next:
`cg_value` (L15630-L15658 post-splice, 29 lines by brace
count -- measured, not estimated). The audit
(audit166.py, AUDIT166 OK, 86 checks) confirms it is
separable whole, so it moved in this round. `cg_expr` /
`cg_expr_inner` still offer nothing (re-audited in round
157: `cg_expr` keeps a mid-function `return;`);
`cg_stmts` stays BLOCKED; `parse_stmts` / `check_stmts`
stay out of scope.

## What moved

- `cg_value` L15630-L15658 (29 lines, re-verified
  verbatim by audit166.py and move166.py -- the round-165
  figure was exact) -> `pub(crate) fn cg_value` in
  `src/cg_value.rs`. Signature
  `fn cg_value(e: &Expr, env: &[CgLocal], sigs: &[Sig],
  strs: &mut Vec<String>, out: &mut String, target: Target)`:
  the core value emitter -- two `shared_local` early
  exits (`constructor` / `literal`), then the `ArrLit`
  dispatch to the five darr literal helpers (darr3 /
  darr2 / all-strings / darr1 / darrdyn, each as
  `return <helper>(...)`, the round-152 shape), then
  `Str` literals via the string table (`lea` + length),
  else `cg_expr`. No fn-specific header comment moves
  with it: L15629 is the closing `}` of `f64_fmt_helper`
  and L15660 is the `cg_array_value` batch comment,
  which stays behind. The fn gains `pub(crate)`: it is
  called from 40 modules and hbc.rs.
- ALL its call sites, qualified with the module path:
  270 bare `cg_value(` calls in 43 files (hbc.rs 104 +
  40 modules 166), each now `cg_value::cg_value(...)`
  (round-160 lesson (2)). The 39 explicit import lines
  stay textually identical -- they now bind the MODULE
  (`use super::{..., cg_value, ...}`) -- and the three
  `use super::*;` callers (`bin_concat`,
  `method_results`, `timestamp`) need no import change
  at all. No module named `cg_value` exists and no
  same-named fn exists anywhere else, so the `_helper`
  suffix of rounds 159/161 does NOT apply. The fn is
  never taken as a value (no function-pointer use:
  every bare `cg_value` word in code is a call, the
  definition, or a use-line import).
- `mod cg_value;` added at hbc.rs L146, right before
  `mod cg_value_all_strings;` (L147 after the insert).
  hbc.rs: 28,693 -> 28,665 lines (-28 net: 29 fn lines
  removed, 1 mod line added).
- Prose updated in the same edit (round-163/164/165
  precedent: it became false by the move): the two
  "(private fns of hbc.rs, ...)" lines listing `cg_value`
  in `src/cg_hb_jsonencode.rs:35` and
  `src/cg_hb_sha1.rs:40` -- `cg_value` is now the module
  `src/cg_value.rs` there. All other `cg_value` prose
  (free-identifier lists, "the cg_value guard/site",
  "evaluated with `cg_value`") stays true: the fn keeps
  its name inside the module. Historical "old L..."
  pre-move numbers in dated notes are NOT touched.

## Separability audit (audit166.py, before touching anything)

- Span L15630-L15658, 29 lines. Braces 13/13
  strings-kept, 11/11 strings-stripped (the difference
  is exactly the two `{}` / `${}` format placeholders in
  the Str arm -- round-163 lesson (2)); balance ends
  zero, never negative.
- SEVEN `return`, all INTERNAL to the fn (round-163/165
  internal-return shape, NOT the dispatcher case of
  rounds 54-161): 2x `return;` shared_local early exits
  + 5x `return <darr helper>(...)` dispatches. The whole
  fn moves, so each `return` still returns from this fn;
  no return-equivalence argument is needed beyond that,
  and the fn falls through to its end otherwise (last
  statement is the Str / `cg_expr` if-else, no trailing
  return). break/continue 0.
- EIGHT closures (`|x|` x7, `|y|` x1), all inside the
  moved fn, capturing only `es` (a local of this fn) --
  they move verbatim (round-120 lesson). Total bars 23
  = 16 closure bars + 7 `|` alternation bars inside the
  `matches!` patterns (round-157 lesson: bars are match
  alternation, not closures).
- Parameter use (signature + body): e 8 / env 4 /
  sigs 4 / strs 10 / out 11 / target 4.
- Free names exactly {cg_darr1_literal,
  cg_darr2_literal, cg_darr3_literal, cg_darrdyn_literal,
  cg_expr, cg_value_all_strings, shared_local, CgLocal,
  Expr, Sig, Target} (the fn's own name, the Expr::*
  variants, the callee behind its module path,
  keywords, the `str` primitive and the `_` wildcard
  patterns are not free names, round-159/162/163/164
  lessons), so the module needs exactly one `use super`
  statement.
- Call-site map, by the FULL name over ALL of src/
  (round-157/158 lessons): 271 `cg_value(` occurrences
  in total = 270 bare calls + the definition at
  hbc.rs:15630; 0 already-qualified calls; 43 caller
  files; 39 modules import it explicitly, 3 more via
  `use super::*;`, hbc.rs defines it; no caller lacks a
  path to it.
- The fn emits no labels of its own (the only
  label-like text is the string-table reference in the
  Str arm, emitted by the arm itself in unchanged form),
  so the label-collision audit totals cannot move.

## Harness slips (audit / move-script miscounts, fixed before or at the move)

1. The first `audit166.py` run failed its own
   `bare-callsites-271` check with 270: the raw regex
   counts the definition line `fn cg_value(` as a call,
   so 271 total occurrences = 270 calls + 1 definition.
   The audit was corrected (bare 270; hbc.rs 104, not
   105; modules 166) and then passed 86/86 -- audit
   counts are verified against the real body before the
   move (round-165 lesson (3)).
2. `move166.py` read `cg_hb_jsonencode.rs` /
   `cg_hb_sha1.rs` into memory BEFORE the call-site
   substitution loop, then wrote the prose update back
   AFTER the loop -- reverting the loop's qualification
   in exactly those two files (4 bare calls:
   jsonencode :93/:105/:111, sha1 :98). Everything else
   the move did was intact (202 PASS in move166.log;
   hbc.rs 28,665 lines, 104 qualified calls; the new
   module in place). Fixed by `repair166.py`: it
   re-applies the same regex substitution to those two
   files only, then re-runs the FULL post-splice
   verification -- REPAIR166 OK, 30 checks. Lesson:
   a move script must not hold stale copies of files
   the substitution loop also writes; read prose files
   fresh, or apply prose edits before the loop.
3. `move166.py`'s own post-checks had two bugs of their
   own: the def line was expected at 56 in one draft
   and 57 in another (the HEADER ends with two newlines,
   so the fn lands on line 56 -- verified with sed, not
   arithmetic), and an f-string detail double-escaped
   its regex (`\\(` inside a raw string in an f-string
   expression). Both fixed in the repair script; the
   repair's `new-returns-7` detail display still shows
   0 for the same double-escape reason, but the check
   itself is correct -- 7 returns on code lines,
   verified independently with grep.
4. The first bytecheck run reported DIFF on all four
   checks because it was run from the gate directory
   instead of the repo root (round-157 lesson (3)):
   the relative `tests/...` paths did not resolve and
   the `.out` files held the shell's "No such file"
   text. Re-run from the repo root, all four byte-exact.

## Verification (all logs in ~/workspace/hr-gate166/)

- Build OK release, before (touch src/hbc.rs only,
  build166-before.log 1m25s) and after
  (build166-after.log 1m30s), 9 warnings identical in
  both (same dead-code / unreachable-pattern set as
  rounds 8-165). Before binary sha 009d92d3...,
  identical to the round-164/165 after binary since the
  tree was unchanged; after binary sha b17ce778....
  rustc/cargo 1.100.1.
- `cargo test --release` 142/142 before
  (cargotest166-before.log) and after (cargotest166.log).
- Probes (probe166.py, 0 failures): 7 new probes in
  ~/workspace/hr-gate166/probes/, one per `cg_value`
  branch -- str (`? "hello"` + `LOCAL s := "ab"`,
  stdout `\nhello\nab`), all-strings (`{"a","b","c"}`,
  `\na\nb\nc\n         3`), darr1 (`{1, .T., 2}`,
  `\n         1\n.T.\n         2\n         3`),
  darr2 (`{{1,2},{3,4}}`,
  `\n         1\n         2\n         3\n         4\n         2`),
  darr3 (`{{{1,2},{3,4}},{{5,6},{7,8}}}`,
  `\n         1\n         8\n         2`), darrdyn
  (`{1, "a", NIL}`, `\n         1\na\nNIL\n         3`),
  expr fall-through (`? 1+2`, `? n*2`,
  `\n         3\n        10`) -- exact stdout in both
  modes, before and after (probe166-before.log,
  probe166-after.log). The `.Lstr` / `hbc_alloc` /
  `hbc_valloc` totals asserted are FLAT program totals,
  not arm-exclusive markers (round-156 lesson (3)):
  every `?` of a string prints through a string-table
  reference, and the darr helpers allocate per literal.
  Probe directories byte-identical before vs after
  (excl .bin).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  its Linux expectation in both modes
  (bytecheck166.log).
- Assembler gate 530/530 PASS in both modes
  (list166.txt = list165.txt, 530 programs; 399 .s
  instrument, 400 .s normal, 0 differences;
  gate166-instrument.log, gate166-normal.log).
- Full manifest in --instrument: 1993/1993 before and
  after (header instrument true; results.tsv 1998 lines
  = 5 header + 1993 rows). Full manifest in normal mode:
  1992/1993 before and after (header instrument false;
  results.tsv 1998 lines; only FAIL t230_registry_guard,
  the known instrument-only guard -- the normal-mode
  ceiling, not a regression).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to rounds 160-165; the moved fn emits no
  labels.
- Remote verified at end: 920a742, no changes; no
  rebase or merge. No commit, no push.

## Accumulated patch

13 modified files + 156 new notes + 142 new modules;
real figure hbc.rs 52,081 (HEAD) -> 28,665 lines.

## Next candidate

`cg_array_value` (L15637-L15655 post-splice, 19 lines by brace
count -- measured, not estimated), the fn
immediately after the moved one: a `match` on the
expression -- `ArrLit` elements via `cg_expr` into
frame slots, `Var` whole-array COPY, `_ => unreachable!`
otherwise. Measured heads-up: 0 return / 0 break /
0 continue on code lines; ONE closure `|v|` capturing
only `id` (a match binding, moves with the body);
braces 10/10 strings-kept, 7/7 strings-stripped (3
format `{}` pairs); free names {cg_expr, CgLocal, Expr,
Sig, Target, Ty}; TWO call sites, both in hbc.rs
(L18834 and L20448, both `Ty::Arr(_) =>` arms -- the
round-167 audit must confirm their arm shape before
any move); no module named `cg_array_value` exists.
After that, `cg_expr` / `cg_stmts` remain the known
blocked cases.
