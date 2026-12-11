# HBC-SPLIT-STR-NEEDS-F64-2026-12-10

Round 162 (2026-12-10): the whole top-level predicate
`str_needs_f64` moved to new `src/str_needs_f64.rs` (40 lines:
34-line header + `use super::{...}` + blank + 1-line moved
header comment + 3-line function). No commit, no push.

Round 161's candidate named exactly this one next:
`str_needs_f64` (L15462-L15464 post-splice, 3 lines + its
1-line header comment L15461). The audit (audit162.py,
AUDIT162 OK) confirms `str_needs_f64` is separable whole, so
it moved in this round. `cg_expr` / `cg_expr_inner` still
offer nothing (re-audited in round 157: `cg_expr` keeps a
mid-function `return;`); `cg_stmts` stays BLOCKED.

## What moved

- `str_needs_f64` L15462-L15464 (3 lines, re-verified
  verbatim by audit162.py and move162.py -- the round-161
  figure was exact) -> `pub(crate) fn str_needs_f64` in
  `src/str_needs_f64.rs`. Signature
  `fn str_needs_f64(args: &[Expr], env: &[CgLocal],
  sigs: &[Sig]) -> bool`: `args.len()==3 ||
  expr_ty(&args[0],env,sigs)==Ty::F64` -- a float first
  argument, or any explicit dec argument. The header comment
  L15461 moves WITH the function: it describes only this
  function ("The float path: a float value, or any explicit
  dec argument."), round-159/160 precedent. The fn gains
  `pub(crate)`: it is called from other modules. No
  return-equivalence argument is needed: the fn returns a
  value and contains no return / break / continue.
- Its TWO call sites, both qualified with the module path:
  `src/cg_str_f64.rs:111` (the `str` f64 arm guard,
  `handles`) and `src/hbc.rs:15664` (`cg_str_builtin`'s
  `strzero` branch). The `cg_str_f64.rs` import line is
  textually unchanged: it now imports the MODULE
  (round-160 lesson (2)). The arm's header prose (d)/(e)
  is updated in the same edit: (d) said the predicate
  "stays in hbc.rs" and now says it is its own module
  since round 162, called module-qualified; (e) now says
  the import line imports `str_needs_f64` as a module and
  only the call site in `handles` is qualified. Other
  modules' historical prose is untouched (cg_str_f64.rs
  still cites the round-125 line numbers L16146/L16348 in
  its audit-context paragraph; cg_str_dyn.rs:21 and
  cg_str_hbntos.rs:12 likewise -- stale but historical,
  not arrangement claims).
- `mod str_needs_f64;` added at hbc.rs L49, right after
  `mod str_builtin_ty;` (L48). hbc.rs: 28,789 -> 28,786
  lines (-3 net: 4 lines removed -- comment + function --
  1 mod line added). Post-splice, the call sites are at
  hbc.rs L15661 and cg_str_f64.rs L115 (import L105).

## Separability audit (audit162.py, before touching anything)

- No `return` / `break` / `continue` on code lines
  (word-boundary regex, comments stripped first,
  round-119/149 lesson).
- Closures: 0 closure forms `|name|` -- the only bars are
  the `||` or-operator (round-120 lesson: counted with a
  script, 2 bars total). Braces 1/1 on code lines.
- Parameter use (signature + body): args 3, env 2, sigs 2
  -- body uses args 2, env 1, sigs 1; every parameter is
  used.
- Free names exactly {expr_ty, Ty, Expr, CgLocal, Sig} --
  so the new module needs exactly one `use super::{...}`
  statement with those 5 names (all defined in hbc.rs).
  The free-name set needs the fn's own name and the `F64`
  variant in KNOWN (`Ty::F64` is covered by importing
  `Ty`) -- caught by the audit's own exact-set check
  before the move (see Harness slips).
- TWO call sites in the whole src/ tree, searched by the
  FULL function name `str_needs_f64(` (round-158 lesson
  (2): never a suffix; round-157 lesson (1): search ALL of
  src/). No other module holds a body chunk. No labels
  emitted: no `.L` template in the span.
- Module name `str_needs_f64` free (no such file, no such
  `mod` line yet) -- checked before naming, round-161
  lesson (1). Module name == function name here, so the
  cg_str_f64.rs import line is textually unchanged and
  both call sites are qualified (round-160 lesson (2)).

## Harness slips (audit / move-script miscounts, fixed before or at the move)

1. The runtime restarted mid-instrument-manifest (results.tsv
   stopped at 946 lines = 5 header + 941 rows). The tree was
   verified intact and the before binary untouched; the
   partial output directory was deleted and the manifest
   re-executed whole into a fresh directory (round-115
   lesson: a truncated manifest must be re-run entire, and
   the row count checked before asserting the figure).
   The restart also wiped /tmp, including the compiled
   manifest runner (round-64 lesson): the runner was
   rebuilt into ~/workspace/hr-gate162/run-manifest162
   (persistent) and the re-run used that path.
2. The first bytecheck run reported DIFF on all four checks
   because it was run from the home directory instead of
   the repo root -- the script uses relative tests/...
   paths (round-157 lesson (3)); re-run from the repo
   root, all four byte-exact.
3. The audit's first run failed its own free-name check:
   it missed the fn's own name (`str_needs_f64`, from the
   signature binding) and the `F64` variant of `Ty::F64`
   (round-159 lesson (1) shape) -- audit-script miscount,
   fixed before the move; AUDIT162 OK on the re-run
   (22 checks).

## Verification (all logs in ~/workspace/hr-gate162/)

- Build OK release, full rebuild (touch + rebuild 1m27s,
  build162-before.log), 9 warnings identical to before
  (build162-before.log 1m27s; before binary sha 4a6b123c...,
  identical to round 161's after binary, confirming the
  tree is exactly the round-161 end state; after binary sha
  de9a35a7...; build162-after.log 1m25s, 9 warnings
  identical -- diff of the warning lines is empty).
- cargo test 142/142 (cargotest162.log; before run
  cargotest162-before.log also 142/142).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck162.log).
- Coverage: PASS in both modes, before and after
  (probe162.py, FAILURES: 0): 8 probes -- StrZero 3-arg
  int (`StrZero(5, 6, 2)` -> "005.00", f64 path via
  len==3, 1 `call hbc_str_f64`, 0 `call hbc_str_int_field`);
  StrZero F64 2-arg (`StrZero(1.5, 6)` -> "000002", f64
  path via Ty::F64 -- the float formats as an integer
  field, 1.5 rounds to 2, zero-filled to width 6;
  measured on the before binary, not theorised); StrZero
  1-arg int (`StrZero(5)` -> "0000000005", int path) and
  2-arg int (`StrZero(5, 6)` -> "000005", int path);
  Str 3-arg int (`Str(5, 6, 2)` -> "  5.00", f64 path via
  `handles`, the second call site); Str F64 (`Str(1.5)` ->
  "         1.5", f64 path via `handles`); Str 1-arg int
  (`Str(42)` -> "        42", generic arm) and 2-arg int
  (`Str(42, 5)` -> "   42", generic arm) -- plus 2 compile
  rejections (`StrZero(5, 6, 2, 1)` "`strzero` takes one
  to three arguments"; `StrZero("hi")` "`strzero`
  argument 1 must be an integer or a float") and 2
  fixtures (strfmt.prg 86 `call hbc_str_f64`; the
  round-157 kinds_batch probe, exact stdout
  "\n  ab\n*abc**\n         4\naXcdef\n.T.\n.T.\n.T.\n.T.\n005\n0000000005\n0000123.46").
  Marker note (round-156 lesson): `call hbc_str_int_field`
  is NOT exclusive to the StrZero int path -- the generic
  `Str` arm emits it too (probe162-strint/strint2 show
  it); the classifier is the PAIR (f64calls, intfield)
  plus the exact run stdout. Probe directories
  byte-identical before vs after (diff -r
  --exclude='*.bin' probe-before probe-after: no
  differences).
- Assembler gate 523/523 PASS in both modes (list162.txt =
  list161.txt 515 + 8 str_needs_f64 probes;
  gate162-instrument.log: 523 programs, 392 with .s,
  0 differences; gate162-normal.log: 523 programs,
  393 with .s, 0 differences).
- Full manifest --instrument: 1993/1993 (header instrument
  true; results.tsv 1998 lines = 5 header + 1993 rows, all
  pass true). Full manifest normal: 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard, the instrument-only guard -- the
  known ceiling, not a regression).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to round 161; the moved predicate emits no
  labels.
- Remote verified at start and end: 920a742, no changes;
  no rebase or merge.

## Accumulated patch

10 modified files + 152 new notes + 138 new modules; real
figure hbc.rs 52,081 (HEAD) -> 28,786 lines.

## Next candidate

`check_str_num_args` (L15453-L15461 post-splice, 9 lines,
measured by brace count). The checker helper for the Str
batch: `fn check_str_num_args(id: &str, args: &[Expr],
env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) ->
Result<(), String>` -- a `for` loop over the args typing
each one (`dyn_num_arg_ty` for a `str` first arg,
`type_expr` otherwise) and returning `Err(...)` on the
first bad kind, `Ok(())` at the end. TWO call sites, both
in hbc.rs's checker with `?` (L7258, the StrZero branch,
and L7592, the `str` branch). Free names (to confirm in
the round-163 audit): is_builtin, dyn_num_arg_ty,
type_expr, STR_DYN, Ty, Expr, Local, Sig. One closure,
`STR_DYN.with(|c|c.set(true))`, capturing nothing
(round-120 lesson), moving verbatim. One `return Err(...)`
inside the loop -- it returns from the fn itself, and the
`?` at both call sites is untouched, so no
return-equivalence argument is needed (whole-fn move).
The multi-line comment block above it (L15447-L15452)
describes the whole Str batch, not just this fn, so it
STAYS in hbc.rs (round-158 precedent). No module named
`check_str_num_args` exists, so the new module takes the
helper's own name and both call sites are qualified
(round-160 lesson (2)). After that one, the Str batch's
remaining whole-function candidates are the bigger
`cg_str_f64` (L15464-L15478, 15 lines, FOUR call sites:
hbc.rs:15662, cg_str_f64.rs:124, cg_hb_cstr.rs:95,
cg_hb_ntos_f64.rs:118 -- and a module named `cg_str_f64`
already exists, so it needs the `_helper` name, round-161
precedent) and `cg_str_builtin` (L15659-L15722, 64 lines,
ONE call site in hbc.rs:15396 via the dispatcher module
-- whose own `pub(crate) fn cg_str_builtin` (cg_str_builtins.rs:66)
calls the hbc.rs one, so the round-163+ audit must map
that name sharing before moving it).
