# HBC-SPLIT-CG-NTOS-DYN-2026-12-10

Round 159 (2026-12-10): the whole top-level helper function
`cg_ntos_dyn` moved to new `src/cg_ntos_dyn_helper.rs` (61
lines: 37-line header + `use super::{...}` + blank + 4-line
moved header comment + 18-line function), the smallest of the
three Dyn helpers named by round 158. No commit, no push.

Round 158's candidate named exactly these three, each with
exactly ONE call site in its own arm module: `cg_ntos_dyn`
(18 lines, the smallest) <- `src/cg_ntos_dyn.rs:130`,
`cg_cstr_dyn` (24 lines) <- `src/cg_hb_cstr.rs:95`,
`cg_str_dyn` (41 lines) <- `src/cg_str_dyn.rs:120`. The
audit (audit159.py, AUDIT159 OK) confirms `cg_ntos_dyn` is
separable whole, so it moved in this round. `cg_expr` /
`cg_expr_inner` still offer nothing (re-audited: `cg_expr`
keeps a mid-function `return;`); `cg_stmts` stays BLOCKED.

## What moved

- `cg_ntos_dyn` L15504-L15521 (18 lines, re-measured by
  brace count in audit159.py -- the round-158 figure was
  exact) -> `pub(crate) fn cg_ntos_dyn` in
  `src/cg_ntos_dyn_helper.rs`. Signature
  `fn cg_ntos_dyn(a:&Expr,env:&[CgLocal],sigs:&[Sig],
  strs:&mut Vec<String>,out:&mut String,target:Target)`:
  dispatches on the runtime payload tag (tag 0/9 int ->
  `.Lnti`, `hbc_str_int_plain`; tag 5 float -> `.Lntf`,
  `hbc_float_unpack` + `hbc_str_f64` + `hbc_trim` +
  `hbc_freestr`; any other tag -> plain `hbc_type_error`),
  joining at `.Lntd`. The header comment L15500-L15503
  moves WITH the function: it describes only this function
  ("hb_ntos(Dyn)... dispatch on the payload kind"), unlike
  round 158's batch comment, which stayed in hbc.rs because
  it describes the whole Str batch.
- Its single call site, `src/cg_ntos_dyn.rs:130` (the arm
  dispatcher moved in round 127), is now qualified
  `cg_ntos_dyn_helper::cg_ntos_dyn(...)`, and the arm's
  `use super::{...}` (L111) is re-pointed from the helper
  name to the module name `cg_ntos_dyn_helper`. The arm's
  header prose (d)/(e) is updated in the same edit: it
  described the import arrangement being changed (helper
  "stays in hbc.rs", imported "by name"), not history.
  Other modules' historical prose is untouched.
- `mod cg_ntos_dyn_helper;` added at hbc.rs L86, right
  after `mod cg_ntos_dyn;` (L85). hbc.rs: 28,878 -> 28,857
  lines (-21 net: 22 lines removed -- comment + function --
  1 mod line added). `cg_cstr_dyn` now at L15505 (was
  L15526).

## Separability audit (audit159.py, before touching anything)

- No `return` / `break` / `continue` on code lines
  (word-boundary regex, comments stripped first,
  round-119/149 lesson) -- the function only appends to
  `out`, so no return-equivalence argument is needed; the
  call site keeps its shape, only qualified with the module
  path (round-157/158 precedent).
- No closures: 0 `|` bars in the span. Braces 4/4 on code
  lines (fn + 3x `if owned{...}` one-liners), 11/11 raw
  (the extra 7 are `{k}` inside format strings).
- Parameter use on code lines: a 3, env 2, sigs 2, strs 2,
  out 13, target 2 -- every parameter is used.
- Free names exactly {dyn_expr_owned, fresh_lbl, cg_expr,
  cg_dyn_stack_release, CgLocal, Expr, Sig, Target}, so the
  new module needs exactly one `use super::{...}` statement
  with those 8 names (all defined in hbc.rs: L16576, L767,
  L14955, L16598 + the types).
- ONE call site in the whole src/ tree, searched by the
  FULL function name `cg_ntos_dyn(` (round-158 lesson (2):
  never a suffix). The hbc.rs dispatch L15354 calls the ARM
  (`cg_ntos_dyn::cg_ntos_dyn_builtin`), not the helper, and
  is untouched. No other module holds a body chunk (the
  `.Lntd` line is unique to this function -- the plain
  `sub $48, %rsp` chunk is generic, see below).
- Labels: the three branch labels are emitted ONLY by this
  function (code-line grep over src/*.rs); they are the asm
  marker (round-127 probes). The new module's header does
  not name the labels literally (round-149 lesson: a
  literal mention in a comment would inflate the
  label-occurrence counts).

## Harness slips (audit-script miscounts, fixed before the move)

1. The audit's first run failed three of its own checks
   (round-156 lesson (4) -- the audit's counts are also
   verified before the move): (a) the exact-spacing spot
   check indexed BODY[13] as the `.Lnti` line -- it is the
   `.Lntf` line (BODY[7] is `.Lnti`; the three comment lines
   inside the body shift the indices); (b) the free-name
   set missed the fn's own name plus the std types `String`
   / `Vec` in the signature; (c) the "no other module holds
   a body chunk" check used `sub $48, %rsp`, which twelve
   other modules also emit -- re-keyed to the `.Lntd` line,
   unique to this function. (d) the label regex
   `\.Lnt[i-fd]` is a bad character range (`i-f`); fixed to
   `\.Lnt[ifd]`.
2. move159.py's own post-splice assert indexed the
   `cg_cstr_dyn` comment one line up (round-156 lesson (1)
   in reverse): the comment is FOUR lines, not one, so the
   line directly above `fn cg_cstr_dyn(` is its last line
   ("// catchable type error."), and `cg_str_dyn`'s closing
   `}` sits five lines above the fn. The splice itself was
   already correct (hbc.rs 28,878 -> 28,857, -21 net as
   computed); the assert was fixed and re-run standalone
   as verify159.py (VERIFY159 OK).

## Verification (all logs in ~/workspace/hr-gate159/)

- Build OK release, full rebuild (touch + rebuild 1m27s,
  build159-after.log), 9 warnings identical to before
  (build159-before.log 1m28s; before binary sha 510f1356...,
  identical to round 158's after binary, confirming the tree
  is exactly the round-158 end state; after binary sha
  7342703b...).
- cargo test 142/142 (cargotest159.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck159.log).
- Coverage: PASS in both modes, before and after
  (probe159.py, FAILURES: 0): the 7 round-127 probes --
  Dyn int (`hb_ntos(n)` -> "42", 1 `.Lnt*` label each),
  Dyn float (-> "1.5"), Dyn bad tag (-> "Type error: NIL
  used as a number" + Callstack, rc 1), Dyn via function
  return (int + float), negative controls (typed int: 0
  labels; F64: trim/str_f64 present, 0 `.Lnt*` labels) --
  plus the 2 compile rejections and the 4 fixtures
  (c2-hbntos.prg 0 trim / 0 `.Lnt*`, round_probes_owned.prg
  3 trim / 6 str_f64 / 0 `.Lnt*`, round_probes_fixes.prg
  2 trim / 6 str_f64 / 2 `.Lnt*` each, val_spec_adapted.prg
  15 trim / 198 str_f64 / 1 `.Lnt*` each, rc 1 by design).
  Probe directories byte-identical before vs after
  (diff -r probe-before probe-after: no differences).
- Assembler gate 496/496 PASS in both modes (list159.txt =
  list158.txt 489 + 7 ntos probes; gate159-instrument.log:
  496 programs, 365 with .s, 0 differences;
  gate159-normal.log: 496 programs, 366 with .s,
  0 differences).
- Full manifest --instrument: 1993/1993 (header instrument
  true; results.tsv 1998 lines = 5 header + 1993 rows, all
  pass true). Full manifest normal: 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard, the instrument-only guard -- the
  known ceiling, not a regression).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to round 158; the moved helper emits no new
  labels.
- Remote verified at start and end: 920a742, no changes;
  no rebase or merge.

## Accumulated patch

10 modified files + 149 new notes + 135 new modules; real
figure hbc.rs 52,081 (HEAD) -> 28,857 lines.

## Next candidate

`cg_cstr_dyn` (L15505-L15528 post-splice, 24 lines, measured
in round 158) <- `src/cg_hb_cstr.rs:95` (import L60), then
`cg_str_dyn` (41 lines) <- `src/cg_str_dyn.rs:120` (import
L100). Same shape as this round: whole top-level helper,
one call site in its own arm module, re-point that module's
`use super::{...}`. Note for `cg_cstr_dyn`: its body uses
`STR_ORIGIN_USED` and `lit_origin` in addition to the
`cg_ntos_dyn` free names, and its `.Lcss` string branch has
an `if owned{...}` block spanning several lines (not a
one-liner) -- measure the span by brace count before
estimating, and check the string-branch release ordering
(the snapshot is stashed across the release) when writing
the audit.
