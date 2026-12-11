# HBC-SPLIT-CG-STR-BUILTIN-HELPER-2026-12-10

Round 165 (2026-12-10): the whole top-level function
`cg_str_builtin` moved to new `src/cg_str_builtin_helper.rs`
(136 lines: 71-line header + `use super::{...}` + blank +
6-line comment + 64-line function). No commit, no push.

Round 164's candidate named exactly this one next:
`cg_str_builtin` (L15635-L15698 post-splice, 64 lines by
brace count), with the `_helper` name. The audit
(audit165.py, AUDIT165 OK, 71 checks) confirms it is
separable whole, so it moved in this round. CORRECTION to
the round-164 note: its "ONE call site in hbc.rs:15398 via
the dispatcher" is the DISPATCHER's call site, not the
candidate's. The dispatcher module `cg_str_builtins`
defines its own `pub(crate) fn cg_str_builtin`
(cg_str_builtins.rs:66, the round-54 dispatcher for 26
one-arg string builtins), called module-qualified from
hbc.rs:15398; the candidate top-level fn's ONE real call
site is src/cg_pad_val_builtins.rs:65 (via
`use super::{..., cg_str_builtin, ...}`). The audit maps
the name sharing first and applies the `_helper` name.
`cg_expr` / `cg_expr_inner` still offer nothing
(re-audited in round 157: `cg_expr` keeps a mid-function
`return;`); `cg_stmts` stays BLOCKED.

## What moved

- `cg_str_builtin` L15635-L15698 (64 lines, re-verified
  verbatim by audit165.py and move165.py -- the round-164
  figure was exact) -> `pub(crate) fn cg_str_builtin` in
  `src/cg_str_builtin_helper.rs`. Signature
  `fn cg_str_builtin(id: &str, args: &[Expr], env: &[CgLocal],
  sigs: &[Sig], strs: &mut Vec<String>, out: &mut String,
  target: Target)`: arguments evaluate once, left to right,
  into 16-byte stack slots (a borrowed string is snapshotted
  with `hbc_strcpy` when a later argument contains a call;
  owned temporaries and snapshots are released with
  `hbc_freestr` after the helper returns; slots map onto
  the SysV argument registers in order, a string taking
  two); StrZero reuses Str's integer field -- via
  `cg_str_f64_helper::cg_str_f64` + `hbc_strzero_fix` for a
  float first arg, via `cg_expr` + `hbc_str_int_field` +
  `hbc_strzero_fix` for an int first arg (width below 1
  treated as absent, Harbour oracle sz9); PadC / RAt /
  Stuff / IsDigit / IsAlpha / IsUpper / IsLower go through
  the kinds table (`str_builtin_kinds`, `.expect("checked")`)
  + `hbc_padc` / `hbc_rat` / `hbc_stuff` / `hbc_ischar`
  (IsDigit/IsAlpha/IsUpper fall through to the `_ =>` arm
  with fold 1, i.e. IsAlpha). A Dyn PadC width goes through
  `cg_dyn_count_or_zero`. The fn-specific comment above it
  (L15629-L15634) moves WITH the fn: it describes only this
  function (round-159/160 precedent). No batch comment
  stays behind. The fn gains `pub(crate)`: it is called
  from a dispatcher module.
- Its ONE call site, qualified with the module path:
  src/cg_pad_val_builtins.rs:65 (the pad/val dispatcher,
  which routes padc/rat/stuff/isdigit/isalpha/isupper/
  islower/strzero here). The import is re-pointed from
  the FUNCTION to the MODULE (round-160 lesson (2):
  importing the function path would bind the function
  name and the module-qualified call site could not
  resolve).
- `mod cg_str_builtin_helper;` added at hbc.rs L46, right
  after `mod cg_str_builtins;` (L45). hbc.rs: 28,762 ->
  28,693 lines (-69 net: 70 lines removed -- 6 comment +
  64 fn -- 1 mod line added).
- Prose updated in the same edit (round-163/164
  precedent: it became false by the move): the
  free-identifiers list + "via cg_str_builtin" in
  `src/cg_pad_val_builtins.rs` (now the module, called
  module-qualified), and FIVE live line pointers into
  the moved fn in `src/str_builtin_kinds.rs` (L15792
  `.expect("checked")`), `src/str_builtin_ty.rs` (L15824
  `xor %edx, %edx`), `src/str_needs_f64.rs`
  (hbc.rs:15664 strzero branch),
  `src/cg_str_f64_helper.rs` (hbc.rs:15654 strzero
  branch) and `src/cg_str_f64.rs` (two spots: the
  `str_needs_f64` definition pointer L16146, stale since
  round 162, and the strzero-branch pointer L16348) --
  all now point at `src/cg_str_builtin_helper.rs`
  (file, no line number: the fn moved whole). Historical
  "old L..." pre-move numbers elsewhere are NOT touched:
  they document where code came from, not live pointers.

## Separability audit (audit165.py, before touching anything)

- TWO `return;` on code lines (L15640, L15653), both
  INTERNAL early exits of the fn's own strzero branches
  (round-163 internal-return shape, NOT the dispatcher
  case of rounds 54-161): the whole fn moves, so each
  `return;` still returns from this fn in the new module;
  the fn falls through to its end otherwise (last
  statement is the `str_builtin_ty` if, no trailing
  return). `break` / `continue` 0.
- Closures: none; the only `|` bars are the two of the
  single `||` in `release[i]=owned||snapshot` (L15666,
  round-120 lesson: `||` is logical OR, not a closure
  form). Braces 38/38 on code lines with strings KEPT,
  21/21 with strings STRIPPED (round-163 lesson: the
  counts must include the `{}` / `${}` pairs of the
  format literals); the 17-pair difference is exactly
  those placeholders. Running balance ends 0, never
  negative. Span is 64 lines.
- Parameter use (signature + body): args 20, env 10,
  sigs 10, strs 7, out 28, target 7 -- every parameter
  is used.
- Free names exactly {cg_dyn_count_or_zero, cg_expr,
  cg_value, expr_has_call, expr_ty, str_builtin_kinds,
  str_builtin_ty, str_needs_f64, cg_str_f64_helper,
  CgLocal, Expr, Sig, Target, Ty} -- so the new module
  needs exactly one `use super::{...}` statement with
  those 14 names (all visible to a child module:
  cg_dyn_count_or_zero L516, expr_has_call L4876,
  cg_expr L14961, cg_value L15699 and expr_ty L15754
  are private fns of hbc.rs; Ty/Expr/CgLocal/Sig/Target
  are types of hbc.rs; the four others are modules).
  The free-name set needs the fn's own name, the
  Ty::*/Expr::* variants, the `cg_str_f64` callee
  behind its module path, the `str` primitive, the
  `return` keyword and the `_` wildcard patterns in
  KNOWN -- caught by the audit's own exact-set check
  before the move (see Harness slips).
- Call sites in the whole src/ tree, searched by the
  FULL function name `cg_str_builtin(` (round-158
  lesson (2): never a suffix; round-157 lesson (1):
  search ALL of src/), comments stripped first
  (round-149 lesson): TWO definitions (hbc.rs:15635
  candidate, cg_str_builtins.rs:66 dispatcher), ONE
  bare call (cg_pad_val_builtins.rs:65) and ONE
  module-qualified dispatcher call (hbc.rs:15398,
  preceded by `::`). No bare call in hbc.rs. No labels
  emitted: no `.L` template and no `fresh_lbl` in the
  span -- the fn emits only `call hbc_*` lines (the
  `.Ldz` labels in a Dyn-width program come from the
  `cg_dyn_count_or_zero` callee, in unchanged call
  order).
- Module name `cg_str_builtin_helper` required: the
  dispatcher module `cg_str_builtins` defines a fn of
  the same name (round-159/161 precedent) -- checked
  before naming, round-161 lesson (1). A module named
  `cg_str_builtin` does not exist, but the name is NOT
  used, per the task and the precedent.

## Harness slips (audit / move-script miscounts, fixed before or at the move)

1. The audit's first run failed 6 of its own checks --
   audit-script miscounts, fixed before the move
   (round-159/162/163 lesson): five spot-checks used
   4-space indent where the file has 8/12 spaces (the
   strzero-fix line, the snapshot/release/Dyn-padc
   lines inside the `for` loop, the ischar line), and
   the free-names KNOWN set missed three tokens the
   identifier regex catches but which are not names:
   `return` (keyword), `str` (primitive in `id: &str`)
   and `cg_str_f64` (callee behind the
   `cg_str_f64_helper::` module path). AUDIT165 OK on
   the re-run (71 checks); braces 38/38 and 21/21 and
   all 6 parameter counts were exact on the first run.
2. The first probe run failed all 20 checks with rc 2
   ("cannot write probe-before/...") because it was run
   with a RELATIVE outdir while the script runs hbc
   with cwd=repo root (round-156 lesson (2): pass an
   ABSOLUTE outdir to probe scripts); re-run with the
   absolute path, 0 failures.
3. Two probe expectations were wrong, not the code:
   `?` trims trailing spaces per line, so `PadC(s, 6)`
   prints `"\n  ab"` (not `"\n  ab  "`) and
   `PadC(Upper("ab"), 6)` prints `"\n  AB"`; the `*`
   fill in the snapshot probe is unaffected (`**ab**`).
   Expectations corrected to the measured stdout;
   probe165-before.log re-run clean (FAILURES: 0).
4. The first bytecheck run reported DIFF on all four
   checks because it was run from the gate directory
   instead of the repo root -- the script uses relative
   tests/... paths (round-157 lesson (3)); the .out
   files held the shell's "No such file or directory"
   text. Re-run from the repo root, all four byte-exact.
5. The gate script copied from round 164 was verified
   by diff before running: only the intended
   re-pointing (hr-gate164 -> hr-gate165, list164.txt
   -> list165.txt, gate164- -> gate165-) differs
   (round-153/164 lesson (2)).

## Verification (all logs in ~/workspace/hr-gate165/)

- Build OK release, full rebuild (touch src/hbc.rs only,
  build165-before.log 1m26s), 9 warnings; before binary
  sha b1c278a4... (identical to the round-164 after binary:
  the tree was unchanged since round 164). After binary
  sha 009d92d3... (build165-after.log 1m25s, 9 warnings
  identical).
- cargo test 142/142 (cargotest165.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck165.log; first run bytecheck165.sh was
  the wrong-cwd slip, see Harness slips).
- Coverage: PASS in both modes, before and after
  (probe165.py, FAILURES: 0): 3 new probes -- PadC Dyn
  width via an untyped LOCAL (`LOCAL s := "ab", w`,
  `w := 6` / `w := 2`) -> "\n  ab\nab", 2 `call hbc_padc`
  / 6 `.Ldz` defs / 2 `call hbc_float_unpack`; PadC
  snapshot via a later `Chr(42)` call arg ->
  "\n**ab**", 1 padc / strcpy 2 / freestr 3 (snapshot
  strcpy at .s L602, after `lea .Lstr3` len 2; the 2nd
  strcpy is Chr's own 1-char build; 2 of the 3 freestr
  are the release loop, the 3rd is the `?` print
  release); PadC owned `Upper("ab")` temp -> "\n  AB",
  1 padc / strcpy 0 / freestr 2 (1 release-loop + 1
  print release); 6 round-162 int/f64 controls
  (sz3int/szf64/szint, str3int/strf64/strint, same
  (szfix, f64, intfield) triples); plus the round-157
  kinds_batch fixture (every table row: padc 2 / rat 1 /
  stuff 1 / ischar 4 / strzero_fix 3 / int_field 2 /
  str_f64 1, exact stdout). Probe directories
  byte-identical before vs after (diff -r
  --exclude='*.bin' probe-before probe-after: no
  differences).
- Assembler gate 530/530 PASS in both modes
  (list165.txt = list164.txt 527 + 3 probe165 probes;
  gate165-instrument.log: 530 programs, 399 with .s,
  0 differences; gate165-normal.log: 530 programs,
  400 with .s, 0 differences).
- Full manifest --instrument: 1993/1993 before and
  after (header instrument true; results.tsv 1998 lines
  = 5 header + 1993 rows). Full manifest normal:
  1992/1993 before and after (header instrument false;
  results.tsv 1998 lines; only FAIL t230_registry_guard,
  the instrument-only guard -- the known ceiling, not a
  regression). results.tsv rows identical before vs
  after in both modes (diff shows only the compiler
  header line). Runner rebuilt into
  ~/workspace/hr-gate165/run-manifest165 (persistent,
  round-162 lesson (1)).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to rounds 160-164; the moved helper emits
  no labels.
- Remote verified at end: 920a742, no changes; no
  rebase or merge.

## Accumulated patch

10 modified files + 155 new notes + 141 new modules; real
figure hbc.rs 52,081 (HEAD) -> 28,693 lines.

## Next candidate

`cg_value` (L15630-L15658 post-splice, 29 lines by brace
count -- measured, not estimated). The fn immediately
after the moved one: shared_local early exits, then the
`ArrLit` dispatch to the five darr literal helpers
(darr3 / darr2 / all-strings / darr1 / darrdyn), then
`Str` literals via `.Lstr` or `cg_expr` otherwise.
Measured heads-up for its audit: SEVEN `return` on code
lines, all INTERNAL to the fn (2x `return;` shared_local
early exits + 5x `return <helper>(...);` darr dispatches)
-- the round-163/165 internal-return shape for a
whole-fn move, but the audit must confirm that by
reading the body; 0 closures expected (verify with the
script). TWO warnings for the audit: the call-site map
is large -- a rough grep counts ~270 code call sites
repo-wide (it is a core helper, called from everywhere
including the just-moved `cg_str_builtin_helper.rs`),
so the audit must enumerate them by the full name over
all of src/ before any move; and no module named
`cg_value` exists (only `cg_value_all_strings`), so the
`_helper` name does NOT apply unless the audit finds a
same-named fn elsewhere. After that, `cg_expr` /
`cg_stmts` remain the known blocked cases.
