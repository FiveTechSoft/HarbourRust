# HBC-SPLIT-CG-STR-F64-HELPER-2026-12-10

Round 164 (2026-12-10): the whole top-level function
`cg_str_f64` moved to new `src/cg_str_f64_helper.rs`
(64 lines: 45-line header + `use super::{...}` + blank +
2-line comment + 15-line function). No commit, no push.

Round 163's candidate named exactly this one next:
`cg_str_f64` (L15456-L15470 post-splice, 15 lines by brace
count), 4 call sites, needing the `_helper` name because a
module named `cg_str_f64` already exists. The audit
(audit164.py, AUDIT164 OK) confirms `cg_str_f64` is
separable whole, so it moved in this round. `cg_expr` /
`cg_expr_inner` still offer nothing (re-audited in round
157: `cg_expr` keeps a mid-function `return;`); `cg_stmts`
stays BLOCKED.

## What moved

- `cg_str_f64` L15456-L15470 (15 lines, re-verified
  verbatim by audit164.py and move164.py -- the round-163
  figure was exact) -> `pub(crate) fn cg_str_f64` in
  `src/cg_str_f64_helper.rs`. Signature
  `fn cg_str_f64(args: &[Expr], env: &[CgLocal], sigs: &[Sig],
  strs: &mut Vec<String>, out: &mut String, target: Target)`:
  a float first argument is loaded with `cg_f64_load`, any
  other first argument is evaluated and converted with
  `cvtsi2sd` (`mov $655360, %edi` marks the int path); then
  width and dec are evaluated once left to right into stack
  slots (flags 0/1/3 for 1/2/3+ args) and `hbc_str_f64`
  applies the `Str()` sizing rules. The fn-specific
  comment above it (L15454-L15455) moves WITH the fn: it
  describes only this function (round-159/160 precedent).
  The batch comment above that (L15448-L15453) STAYS in
  hbc.rs: it describes the whole Str batch (round-158
  precedent). Post-splice it sits directly above the
  `// Macro M1 runtime` comment. The fn gains `pub(crate)`:
  it is called from hbc.rs (the crate root) and from three
  dispatcher modules.
- Its FOUR call sites, all qualified with the module path:
  the `str` dispatcher (src/cg_str_f64.rs:124), the
  `hb_cstr` F64 arm (src/cg_hb_cstr.rs:95), the `hb_ntos`
  F64 arm (src/cg_hb_ntos_f64.rs:118) and
  `cg_str_builtin`'s `strzero` branch (hbc.rs:15654 ->
  L15638 post-splice). The three module call sites had
  imported the FUNCTION by name; each import is re-pointed
  to the MODULE (round-160 lesson (2): importing the
  function path would bind the function name and the
  module-qualified call site could not resolve).
- `mod cg_str_f64_helper;` added at hbc.rs L87, right
  after `mod cg_str_f64;` (L86). hbc.rs: 28,778 ->
  28,762 lines (-16 net: 17 lines removed -- 2 comment +
  15 fn -- 1 mod line added).
- Three prose blocks updated in the same edit
  (round-163 precedent: they became false by the move):
  (d)/(e) in `src/cg_str_f64.rs` and
  `src/cg_hb_ntos_f64.rs` ("the helper stays in hbc.rs
  and is called via `super::`" / "imported by name"),
  and the free-identifiers paragraph in
  `src/cg_hb_cstr.rs` ("private fns of hbc.rs"). All other
  prose mentions of `cg_str_f64` (dispatcher order,
  "calls `cg_str_f64` via `cg_str_builtin`") stay true
  and are left untouched.

## Separability audit (audit164.py, before touching anything)

- ZERO `return` / `break` / `continue` on code lines
  (word-boundary regex, comments stripped first,
  round-119/149 lessons): no return-equivalence argument
  is needed at all -- the fn returns nothing and no
  `return;` hides inside the moved span. This is the
  cleanest separability case since round 157.
- Closures: none; zero `|` bars in the whole span.
  Braces 7/7 on code lines with strings KEPT, 5/5 with
  strings STRIPPED (round-163 lesson: the counts must
  include the `{}` / `${}` pairs of the format
  literals); the 2-pair difference is exactly those two
  placeholders. Running balance ends 0, never negative.
- Parameter use (signature + body): args 7, env 5, sigs
  5, strs 4, out 8, target 4 -- every parameter is used.
  env is 5, not 4: the if-condition also uses it
  (`expr_ty(&args[0],env,sigs)`) -- caught by the
  script count, not by hand (round-161 lesson (3)).
- Free names exactly {cg_expr, cg_f64_load, expr_ty,
  CgLocal, Expr, Sig, Target, Ty} -- so the new module
  needs exactly one `use super::{...}` statement with
  those 8 names (all visible to a child module:
  cg_f64_load L579, cg_expr L14960 and expr_ty L15770
  are private fns of hbc.rs; Ty/Expr/CgLocal/Sig/Target
  are types of hbc.rs). The free-name set needs the fn's
  own name, the `F64` variant and the wildcard `_` in
  KNOWN (`_=>3` in the flags match is a pattern, not a
  name) -- caught by the audit's own exact-set check
  before the move (see Harness slips).
- FOUR call sites in the whole src/ tree, searched by
  the FULL function name `cg_str_f64(` (round-158
  lesson (2): never a suffix; round-157 lesson (1):
  search ALL of src/). `cg_str_f64_builtin` and
  `cg_str_f64::cg_str_f64_builtin` do not match. The
  prose mentions in cg_str_dyn.rs / cg_hb_cstr.rs /
  cg_hb_ntos_f64.rs / cg_str_f64.rs are comments, not
  call sites. No other module holds a body chunk. No
  labels emitted: no `.L` template in the span -- the
  helper emits only calls, and `call hbc_str_f64` is
  the marker.
- Module name `cg_str_f64_helper` required: a module
  named `cg_str_f64` already exists (the dispatcher,
  mod at hbc.rs L86), so the `_helper` name applies
  (round-159/161 precedent) -- checked before naming,
  round-161 lesson (1).

## Harness slips (audit / move-script miscounts, fixed before or at the move)

1. The audit's first run failed its own free-names check
   -- audit-script miscount, fixed before the move
   (round-159/162/163 lesson): the set came out with an
   extra `_`, the wildcard pattern in
   `match args.len() { 1=>0, 2=>1, _=>3 }`, which the
   identifier regex catches but which is not a name.
   Added `_` to KNOWN; AUDIT164 OK on the re-run
   (55 checks).
2. The first bytecheck run reported DIFF on all four
   checks because it was run from the home directory
   instead of the repo root -- the script uses relative
   tests/... paths (round-157 lesson (3)); re-run from
   the repo root, all four byte-exact.
3. The gate script copied from round 163 still pointed
   at `list163.txt` (the sed that re-pointed the gate
   directory did not cover the LIST default) -- caught
   by diffing the copy against the original before
   running it (round-153 lesson: check the copied
   script points at the new list); fixed with sed to
   `list164.txt`. No gate run was wasted on the stale
   list.
4. The before-build command ran `touch src/hbc.rs`
   only (round-163 lesson (3): never touch a
   possibly-nonexistent path); no stray `src/lib.rs`
   this round.

## Verification (all logs in ~/workspace/hr-gate164/)

- Build OK release, full rebuild (touch + rebuild 1m26s,
  build164-before.log), 9 warnings; before binary sha
  48cf1096... (identical to the round-163 after binary:
  the tree was unchanged since round 163). After binary
  sha b1c278a4... (build164-after.log 1m26s, 9 warnings
  identical).
- cargo test 142/142 (cargotest164.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck164b.log; first run bytecheck164.log
  was the wrong-cwd slip, see Harness slips).
- Coverage: PASS in both modes, before and after
  (probe164.py, FAILURES: 0): 3 new probes -- `hb_cstr(1.5)`
  -> "\n         1.5", 1 `call hbc_str_f64` (the
  cg_hb_cstr F64 arm, cg_hb_cstr.rs:95); `hb_ntos(1.5)`
  -> "\n1.5", 1 `call hbc_str_f64` (cg_hb_ntos_f64,
  cg_hb_ntos_f64.rs:118; the Str() image trimmed);
  `hb_ntos(5)` -> "\n5", 0 `call hbc_str_f64` (negative
  control: a typed int goes to the generic arm); 6
  round-162 int/f64 controls through the other two call
  sites (sz3int/szf64/szint, str3int/strf64/strint, same
  (f64, intfield) pair -- str3int/sz3int exercise the
  int-first-arg path INSIDE the helper, cvtsi2sd);
  plus 2 fixtures (strfmt.prg 86 `call hbc_str_f64`;
  the round-157 kinds_batch probe, exact stdout). Probe
  directories byte-identical before vs after (diff -r
  --exclude='*.bin' probe-before probe-after: no
  differences).
- Assembler gate 527/527 PASS in both modes
  (list164.txt = list163.txt 524 + 3 probe164 probes;
  gate164-instrument.log: 527 programs, 396 with .s,
  0 differences; gate164-normal.log: 527 programs,
  397 with .s, 0 differences).
- Full manifest --instrument: 1993/1993 before and
  after (header instrument true; results.tsv 1998 lines
  = 5 header + 1993 rows). Full manifest normal:
  1992/1993 before and after (header instrument false;
  results.tsv 1998 lines; only FAIL t230_registry_guard,
  the instrument-only guard -- the known ceiling, not a
  regression). results.tsv rows identical before vs
  after in both modes (diff ignoring the compiler header
  line). Runner rebuilt into
  ~/workspace/hr-gate164/run-manifest164 (persistent,
  round-162 lesson (1)).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to rounds 160-163; the moved helper emits
  no labels.
- Remote verified at start and end: 920a742, no changes;
  no rebase or merge.

## Accumulated patch

10 modified files + 154 new notes + 140 new modules; real
figure hbc.rs 52,081 (HEAD) -> 28,762 lines.

## Next candidate

`cg_str_builtin` (L15635-L15698 post-splice, 64 lines by
brace count -- measured, not estimated). ONE call site in
hbc.rs:15398 via the dispatcher module (the
`Expr::Call` arm calls `cg_str_builtins::cg_str_builtin`);
the dispatcher module itself defines a `pub(crate) fn
cg_str_builtin` with the same name at
cg_str_builtins.rs:66, so the round-165 audit must map
that name sharing first (a module named `cg_str_builtin`
already exists, so the `_helper` name applies by the
round-161 precedent). Measured heads-up for its audit:
TWO `return;` on code lines (L15640, L15653), both
early exits of the `strzero` branches INTERNAL to the fn
-- the round-163 internal-return shape, NOT the
round-54-161 dispatcher case -- but the audit must
confirm that by reading the body; 0 closures; 2 bars,
both the `||` in `release[i]=owned||snapshot`
(L15666). After that, `cg_expr` / `cg_stmts` remain
the known blocked cases.
