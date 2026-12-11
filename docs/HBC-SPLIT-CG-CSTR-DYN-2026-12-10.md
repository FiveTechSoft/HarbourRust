# HBC-SPLIT-CG-CSTR-DYN-2026-12-10

Round 160 (2026-12-10): the whole top-level helper function
`cg_cstr_dyn` moved to new `src/cg_cstr_dyn.rs` (68 lines:
38-line header + `use super::{...}` + blank + 4-line moved
header comment + 24-line function), the second of the three
Dyn helpers named by round 158. No commit, no push.

Round 159's candidate named exactly this one next:
`cg_cstr_dyn` (24 lines) <- `src/cg_hb_cstr.rs:95`
(import L60). The audit (audit160.py, AUDIT160 OK)
confirms `cg_cstr_dyn` is separable whole, so it moved in
this round. `cg_expr` / `cg_expr_inner` still offer nothing
(re-audited: `cg_expr` keeps a mid-function `return;`);
`cg_stmts` stays BLOCKED.

## What moved

- `cg_cstr_dyn` L15505-L15528 (24 lines, re-measured by
  brace count in audit160.py -- the round-158 figure was
  exact) -> `pub(crate) fn cg_cstr_dyn` in
  `src/cg_cstr_dyn.rs`. Signature
  `fn cg_cstr_dyn(a:&Expr,env:&[CgLocal],sigs:&[Sig],
  strs:&mut Vec<String>,out:&mut String,target:Target)`:
  dispatches on the runtime payload tag (tag 0/9 int ->
  `.Lcsi`, `hbc_str_int_field` with the `lit_origin` origin
  check; tag 5 float -> `.Lcsf`, `hbc_float_unpack` +
  `hbc_str_f64`; tag 2/4 string -> `.Lcss`, `hbc_strcpy`
  with the owned snapshot stashed across the release; any
  other tag -> `jmp hbc_type_error`), joining at `.Lcsd`.
  The header comment L15501-L15504 moves WITH the
  function: it describes only this function ("hb_CStr(Dyn)
  ... string payloads pass through as an owned copy of
  themselves..."), round-159 precedent. The string branch's
  multiline `if owned{...}` block (L15522-L15526) moved
  verbatim, as predicted by the round-159 note.
- Its single call site, `src/cg_hb_cstr.rs:95` (the arm
  dispatcher moved in round 83), is now qualified
  `cg_cstr_dyn::cg_cstr_dyn(...)`. The arm's
  `use super::{...}` (L60) is textually UNCHANGED -- see the
  harness slip below: it must import the MODULE, and the
  module name equals the function name here, so the same
  line now imports the module instead of the function. The
  arm's header prose (free identifiers, L33-34) is updated
  in the same edit: it said `cg_cstr_dyn` was a "private fn
  of hbc.rs" and now says it is its own module since round
  160, imported by its module path. Other modules'
  historical prose is untouched.
- `mod cg_cstr_dyn;` added at hbc.rs L93, right after
  `mod cg_hb_cstr;` (L92). hbc.rs: 28,857 -> 28,830 lines
  (-27 net: 28 lines removed -- comment + function -- 1 mod
  line added). `str_needs_f64` now at L15503 (was L15530).

## Separability audit (audit160.py, before touching anything)

- No `return` / `break` / `continue` on code lines
  (word-boundary regex, comments stripped first,
  round-119/149 lesson) -- the function only appends to
  `out`, so no return-equivalence argument is needed; the
  call site keeps its shape, only qualified with the module
  path (round-157/158 precedent).
- Closures: exactly 2 `|` bars on code lines, both the
  single `|v|` in `STR_ORIGIN_USED.with(|v| v.set(true))`;
  it captures nothing (parameter v only, round-120 lesson),
  so it moves verbatim. Braces 7/7 on code lines, 19/19 raw
  (the extra 12 are `{k}`/`{chk}` inside format strings).
- Parameter use on code lines: a 4, env 2, sigs 2, strs 2,
  out 16, target 2 -- every parameter is used.
- Free names exactly {dyn_expr_owned, fresh_lbl, cg_expr,
  cg_dyn_stack_release, lit_origin, STR_ORIGIN_USED,
  CgLocal, Expr, Sig, Target}, so the new module needs
  exactly one `use super::{...}` statement with those 10
  names (all defined in hbc.rs: dyn_expr_owned L16555,
  fresh_lbl L768, cg_expr, cg_dyn_stack_release L16577,
  lit_origin L18420, STR_ORIGIN_USED thread_local L228 +
  the types). `STR_ORIGIN_USED` / `lit_origin` have no
  other-module user yet; a thread_local static and a
  private fn of hbc.rs are both visible to child modules
  via `super::` -- proven by the build.
- ONE call site in the whole src/ tree, searched by the
  FULL function name `cg_cstr_dyn(` (round-158 lesson (2):
  never a suffix). No other module holds a body chunk (the
  `.Lcsd` line is unique to this function).
- Labels: the EXACT templates `.Lcsi{k}` / `.Lcsf{k}` /
  `.Lcss{k}` / `.Lcsd{k}` are emitted ONLY by this function
  (6 source lines). The `.Lcs` PREFIX is shared, so a bare
  `\.Lcs[ifd]` regex is too broad (see harness slips):
  cg_concat_snapshot_ex emits `.Lcsdone` / `.Lcsdrop` /
  `.Lcscopy` / `.Lcsnf` (hbc.rs L16626+) and cg_dyn_dyn_plus
  / mul emit `.Lcsi1` / `.Lcsi2`. The exact `{k}` suffix
  separates them. The labels are the asm marker
  (round-83/127 probes). The new module's header does not
  name the labels literally (round-149 lesson).

## Harness slips (audit / move-script miscounts, fixed before or at the move)

1. The audit's first run failed one of its own checks
   (round-156 lesson (4) -- the audit's counts are also
   verified before the move): the label check stripped
   string contents before grepping, which made it vacuous
   (labels live INSIDE format strings, so zero hits and
   `all()` over an empty list passed). The audit's own
   count check caught it. Fixed: strip `//` comments only,
   and use the exact regex `\.Lcs[ifd]\{k\}` -- the bare
   `\.Lcs[ifd]` regex also matches `.Lcsdone` /
   `.Lcsdrop` of cg_concat_snapshot_ex (round-160 lesson:
   the `.Lcs` prefix is shared; the exact template needs
   the `{k}` suffix). After the fix the check passes with
   exactly the 6 body lines. Note the round-159 label check
   had the same vacuous-string-strip shape (it passed with
   zero hits) -- its conclusion was still right, because
   the `.Lnt*` labels genuinely occur nowhere else, but the
   check itself proved nothing.
2. move160.py's first after-build failed E0433: its import
   re-pointed to `cg_cstr_dyn::cg_cstr_dyn` inside
   `use super::{...}`, which binds the FUNCTION name, so
   the module-qualified call site `cg_cstr_dyn::
   cg_cstr_dyn(...)` could not resolve ("function
   `cg_cstr_dyn` is not a crate or module"). The round-157
   pin_params precedent called the imported function BARE,
   which is why its `mod::fn` import worked there. Fix:
   import the MODULE (`use super::{cg_cstr_dyn, ...}` --
   textually identical to the pre-move line, now importing
   the module instead of the function) and keep the call
   site module-qualified. The splice itself was already
   correct; the import was fixed in place and move160.py
   corrected for the record (its IMP_NEW is now IMP_OLD,
   with the explanation). Lesson: when module name ==
   function name, the import line does not change text --
   only the call site is qualified.
3. The first bytecheck run reported DIFF on all four checks
   because it was run from ~/workspace/hr-gate160 instead
   of the repo root -- the script uses relative tests/...
   paths (round-157 lesson (3), same slip as rounds
   157-159); re-run from the repo root, all four byte-exact.

## Verification (all logs in ~/workspace/hr-gate160/)

- Build OK release, full rebuild (touch + rebuild 1m25s,
  build160-after.log), 9 warnings identical to before
  (build160-before.log 1m25s; before binary sha 7342703b...,
  identical to round 159's after binary, confirming the tree
  is exactly the round-159 end state; after binary sha
  3c3723b7...).
- cargo test 142/142 (cargotest160.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck160.log).
- Coverage: PASS in both modes, before and after
  (probe160.py, FAILURES: 0): 9 new probes -- Dyn int
  (`hb_CStr(n)` -> "        42", 1 label each), Dyn float
  (-> "         1.5"), Dyn string (-> "hi"), Dyn bad tag
  (NIL -> "Type error: NIL used as a number" + Callstack,
  rc 1), Dyn via a function result (int + float), negative
  controls (typed int: 0 labels, intfield 1; F64: 0 labels,
  str_f64 1; Str: 0 labels, strcpy 1) -- plus the 2 compile
  rejections and the 4 fixtures (round_probes_fixes.prg
  4 intfield / 6 str_f64 / 4 labels each, round_probes_
  owned.prg 0 intfield / 6 str_f64 / 0 labels, val_spec_
  adapted.prg 7 intfield / 198 str_f64 / 3 labels each,
  rc 1 by design, t1711_dyn_cstr_collision_pos.prg
  2 intfield / 2 str_f64 / 2 labels each -- t1711's two
  hb_CStr calls ARE Dyn sites: its LOCALs are declared
  untyped, then assigned, unlike probe160-negf64's one-line
  `LOCAL f := 1.5`). Contaminated markers, asserted nowhere
  (round-156 lesson (3)): `call hbc_strcpy` (7-8 per Dyn
  probe), `hbc_str_origin_limit` (2), `jmp hbc_type_error`
  (3). Probe directories byte-identical before vs after
  (diff -r --exclude='*.bin' probe-before probe-after: no
  differences).
- Assembler gate 505/505 PASS in both modes (list160.txt =
  list159.txt 496 + 9 cstr probes; gate160-instrument.log:
  505 programs, 374 with .s, 0 differences;
  gate160-normal.log: 505 programs, 375 with .s,
  0 differences).
- Full manifest --instrument: 1993/1993 (header instrument
  true; results.tsv 1998 lines = 5 header + 1993 rows, all
  pass true). Full manifest normal: 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard, the instrument-only guard -- the
  known ceiling, not a regression).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to round 159; the moved helper emits no new
  labels.
- Remote verified at start and end: 920a742, no changes;
  no rebase or merge.

## Accumulated patch

10 modified files + 150 new notes + 136 new modules; real
figure hbc.rs 52,081 (HEAD) -> 28,830 lines.

## Next candidate

`cg_str_dyn` (L15461-L15501 post-splice, 41 lines, measured
by brace count in round 158) <- `src/cg_str_dyn.rs:120`
(import L100). Same shape as this round: whole top-level
helper, one call site in its own arm module, re-point that
module's `use super::{...}`. Note for `cg_str_dyn`: its
caller module is named `cg_str_dyn` too, so the same
module-name == function-name case applies -- import the
MODULE (line textually unchanged) and qualify the call site
(round-160 lesson (2)); do NOT re-point the import to a
`mod::fn` path. `cg_str_dyn` is the last of the three Dyn
helpers named by round 158.
