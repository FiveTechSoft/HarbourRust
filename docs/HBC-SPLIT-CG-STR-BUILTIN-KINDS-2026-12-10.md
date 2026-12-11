# HBC-SPLIT-CG-STR-BUILTIN-KINDS-2026-12-10

Round 157 (2026-12-10): the whole top-level function
`str_builtin_kinds` moved to new `src/str_builtin_kinds.rs`
(42 lines: 31-line header + 11-line function) as one
module-qualified table, same shape as rounds 153-156
(darr1/darrdyn/darr2/darr3). No commit, no push.

Round 156 demanded a re-audit of `cg_expr`'s remaining arms
for a whole-arm move without a mid-function return, or the
next top-level function in file order after darr3. The
re-audit (audit157.py, AUDIT157 OK) says `cg_expr` offers
nothing: `cg_expr_inner` is all one-line module dispatches
plus `unreachable!` (no inline arm left), and `cg_expr`
itself keeps the min/max block with a MID-FUNCTION `return;`
(L14962) plus a second `return;` (L14975) -- the known
not-separable case. `cg_stmts` stays BLOCKED (arms `continue`
the for loop); `parse_stmts` / `check_stmts` out of scope.
Next in file order after darr3 is the str-builtin batch:
`str_builtin_kinds` (pure, 11 lines) is the smallest safest
whole move; the Dyn helpers `cg_str_dyn` / `cg_ntos_dyn` /
`cg_cstr_dyn` are bigger, label-emitting, and called from
their own arm modules -- later rounds.

## What moved

- `str_builtin_kinds` L15444-L15454 (11 lines) ->
  `pub(crate) fn str_builtin_kinds` in
  `src/str_builtin_kinds.rs`. The function is a pure table:
  `id: &str, argc: usize -> Option<&'static [u8]>` with the
  fixed positional kinds per accepted arity ('s' = string,
  'i' = integer) for PadC (2/3), RAt (2), Stuff (4),
  IsDigit/IsAlpha/IsUpper/IsLower (1), StrZero (1/2/3), and
  `_ => None` otherwise.
- Two call sites in hbc.rs, both qualified: the checker
  L7247 -> L7248 (`let Some(kinds)=
  str_builtin_kinds::str_builtin_kinds(id,args.len()) else {`)
  and cg_str_builtin L15792 -> L15782 (`.expect("checked")`).
- A THIRD call site the audit missed, found by the compiler
  (see below): `src/pin_params.rs:626`, which calls the
  function through its `use super::{...}` import (L42);
  the import now reads
  `str_builtin_kinds::str_builtin_kinds` (module-path form,
  the `use super::pp` precedent). The call site itself is
  unchanged.
- The header comment L15440-L15443 ("Evaluate any expression
  whose value might be a Str... / String batch...") STAYS in
  hbc.rs: it describes the whole Str batch (kinds + arity +
  ty) and the siblings `str_builtin_arity` / `str_builtin_ty`
  stay behind. Post-splice it sits directly above
  `str_builtin_arity` (now L15445). `mod str_builtin_kinds;`
  at L46 (after `mod cg_str_builtins;`). hbc.rs: 28,899 ->
  28,889 lines (-10 net: 11 fn lines removed, 1 mod line
  added); the new module needs NO `use super::{...}` at all
  (only inherent str methods and byte-string literals).

## Study points (the round-156 demands, all settled)

- BARS: the body contains `|` (3x, L15450) but they are MATCH
  PATTERN ALTERNATION (`"isdigit"|"isalpha"|...`), not
  closures: no `|name|` closure form anywhere (round-120
  lesson).
- PARAMS: id 2x / argc 2x / l 2x on code lines (signature +
  one use each: `id.to_ascii_lowercase()`, the match
  scrutinee `(l.as_str(), argc)`).
- FREE NAMES: none beyond std -- the signature's `str`,
  `usize`, `u8`, `'static` and the byte-string prefix `b`
  are types/literals, not imports.
- LABELS: none -- a pure table lookup, no asm emission at
  all, so there is no asm marker to count; coverage is the
  run + the rejections (below).
- The `_ => None` arm is reachable: PadC with 1 or 4 args,
  RAt with 1 or 3, StrZero with 4 -- the checker then errors
  with "takes ... arguments in this increment".

## Coverage

PASS in both modes, before and after (probe157.py,
FAILURES: 0): 4 new probes in
~/workspace/hr-gate157/probes/ -- kinds_batch (every table
row: PadC 2-arg "  ab" and 3-arg "*abc**", RAt 4, Stuff
"aXcdef", IsDigit/IsAlpha/IsUpper/IsLower all .T. on
first-char checks, StrZero 2-arg "005", 1-arg "0000000005",
3-arg float "0000123.46"; output
"\n  ab\n*abc**\n         4\naXcdef\n.T.\n.T.\n.T.\n.T.\n005\n0000000005\n0000123.46",
no trailing newline), kinds_reject_arity (PadC("ab") ->
rc 1, "takes two or three arguments"), kinds_reject_kind
(PadC(5, 6) -> rc 1, "argument 1 must be a string"),
kinds_reject_strzero (StrZero(5, 3, 1, 2) -> rc 1, "takes
one to three arguments").

## Verification

- Build OK release, full rebuild (touch + rebuild 1m24s,
  build157-after.log), 9 warnings identical to before
  (build157-before.log, 1m24s; before binary sha
  60330b78..., identical to round 156's after binary,
  confirming the tree is exactly the round-156 end state;
  after binary sha 336a823d...).
- cargo test 142/142 (cargotest157.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck157.log).
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header +
  1993 rows, all pass true), normal 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard), remote verified at start and end:
  920a742, no changes; no rebase or merge. No commit, no
  push. Gate inputs and before binary in
  ~/workspace/hr-gate157/.
- Assembler gate 482/482 PASS in both modes
  (list157.txt = list156.txt 476 + tests/string-extra/
  strfns.prg + tests/fd1/builtins-probe/padc.prg + 4 new
  probes; 357 .s instrument, 358 .s normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical
  to round 156; the new module emits no labels.
- Harness slips this round: (1) the audit grepped call
  sites ONLY in hbc.rs and missed the third call site in
  pin_params.rs (L626, via `use super` import L42) -- the
  first after-build failed E0423 and the compiler pointed
  at it; the import was fixed to the module-path form and
  the build passed. The audit's call-site check must grep
  the whole src/ tree, not just hbc.rs. (2) the move
  script's last assert tripped on its own header prose
  ("use super" appears in the module comment explaining
  that NO use super is needed) -- the splice was already
  correct; the assert was fixed to check for a `use super`
  STATEMENT line and the post-splice verification re-run
  standalone (verify157.py, MOVE157 OK). (3) the first
  bytecheck run reported DIFF on all four checks because
  it was run from ~/workspace/hr-gate157 instead of the
  repo root -- the script uses relative `tests/...` paths
  (round-69 lesson: an rc 127 wall is a harness failure,
  not a code failure); re-run from the repo root, all four
  byte-exact. (4) the audit's first run failed five of its
  own counts (id/argc/l 2x not 1x -- the signature/binding
  occurrence; free names `b/str/usize/u8/static` are the
  signature's types and byte-string prefix, not imports;
  the body-chunk glob `src/*.rs` also matched hbc.rs
  itself) -- audit-script miscounts, fixed before the
  move (round-156 lesson (4)).

Accumulated unpushed patch: 10 modified files + 147 new
notes + 132 new modules; real figure hbc.rs 52,081 (HEAD)
-> 28,889 lines.

## Next candidate

The str-builtin batch still holds its two siblings in
hbc.rs (`str_builtin_arity`, `str_builtin_ty` -- same
pure-table shape, 6 and 7 lines; `str_builtin_ty` has THREE
call sites: checker L7260, cg_str_builtin L15824, and
type_expr L16098, so its audit must grep the whole src/
tree per this round's lesson (1)), and then the Dyn
helpers `cg_str_dyn` (L15470, 45 lines, `.Lsd*` labels),
`cg_ntos_dyn` (L15515, 22 lines, `.Lnt*` labels) and
`cg_cstr_dyn` (L15537, 30 lines, `.Lcs*` labels) -- each
called from its own arm module, so moving one also means
re-pointing that module's `use super::{...}` import.
`cg_ntos_dyn` is the smallest of the three.
