# HBC-SPLIT-STR-BUILTIN-ARITY-TY-2026-12-10

Round 158 (2026-12-10): the whole top-level functions
`str_builtin_arity` and `str_builtin_ty` moved together to
new `src/str_builtin_arity.rs` (36 lines: 30-line header +
6-line function) and `src/str_builtin_ty.rs` (38 lines:
29-line header + `use super::Ty;` + blank + 7-line
function), same pure-table shape as round 157
(`str_builtin_kinds`). No commit, no push.

Round 157's candidate named exactly these two siblings
(same pure-table shape, 6 and 7 lines; `str_builtin_ty`
with THREE call sites). The audit (audit158.py,
AUDIT158 OK) confirms both are separable whole, so both
moved in this round. `cg_expr` / `cg_expr_inner` still
offer nothing (re-audited: `cg_expr` keeps the min/max
mid-function `return;` x2, `cg_expr_inner` has no inline
arm left); `cg_stmts` stays BLOCKED.

## What moved

- `str_builtin_arity` L15445-L15450 (6 lines) ->
  `pub(crate) fn str_builtin_arity` in
  `src/str_builtin_arity.rs`. Pure table: `id: &str ->
  &'static str` -- "two or three" (padc), "two" (rat),
  "four" (stuff), "one to three" (strzero), "exactly one"
  (default).
- `str_builtin_ty` L15451-L15457 (7 lines) ->
  `pub(crate) fn str_builtin_ty` in
  `src/str_builtin_ty.rs`. Pure table: `id: &str -> Ty` --
  I64 (rat), Bool (isdigit/isalpha/isupper/islower),
  StrOwn (default). Needs exactly one import,
  `use super::Ty;` (single-item form, precedent
  `cg_altd_blocknil.rs:88`); `Ty` is `enum Ty` at hbc.rs
  L304.
- Call sites, all qualified with the module path: arity,
  ONE -- the checker L7249 -> L7251 (inside the "takes {}
  arguments" error). Ty, THREE -- the checker L7260 ->
  L7262 (`return Ok(...)`), cg_str_builtin L15824 ->
  L15813 (the `xor %edx, %edx` emission for non-StrOwn
  rows), type_expr L16098 -> L16087 (`return ...`). Whole
  `src/` tree searched by the audit (round-157 lesson (1)):
  no other module calls either function, and no other
  module holds either body chunk.
- The header comment L15441-L15444 ("Evaluate any
  expression whose value might be a Str... / String
  batch...") STAYS in hbc.rs: it describes the whole Str
  batch and the functions below it (check_str_num_args,
  cg_str_dyn, ...) stay behind. Post-splice it sits
  directly above the check_str_num_args comment
  (L15443-L15446 batch comment, L15447-L15448 Str/StrZero
  comment, check_str_num_args now L15449). `mod
  str_builtin_arity;` at L47 and `mod str_builtin_ty;`
  at L48 (after `mod str_builtin_kinds;` L46). hbc.rs:
  28,889 -> 28,878 lines (-11 net: 13 fn lines removed,
  2 mod lines added).

## Study points

- BARS: arity has 0 `|`; ty has 3x (L15454) but they are
  MATCH PATTERN ALTERNATION
  (`"isdigit"|"isalpha"|"isupper"|"islower"`), not
  closures: no `|name|` closure form anywhere (round-120
  lesson).
- PARAMS: id 2x on code lines in each fn (signature +
  match scrutinee).
- FREE NAMES: arity NONE beyond std (to_ascii_lowercase /
  as_str are inherent str methods) -- its module needs NO
  `use super` statement at all; ty exactly {Ty}.
- LABELS: none -- pure tables, no asm emission of their
  own. The `xor %edx, %edx` marker is emitted by the
  CALLER cg_str_builtin, not by the table (see Coverage).
- Reachability: every arity row fires (padc "two or
  three", rat "two", stuff "four", strzero "one to
  three", default "exactly one" via 2-arg IsDigit -- kinds
  is None there, so the checker reports the arity string);
  every ty row fires (rat -> I64, Is* -> Bool, padc/stuff/
  strzero -> StrOwn).

## Coverage

PASS in both modes, before and after (probe158.py,
FAILURES: 0): 7 probes in ~/workspace/hr-gate158/probes/
-- 4 reused from round 157 (kinds_batch: every table row
-- PadC 2-arg "  ab" and 3-arg "*abc**", RAt 4, Stuff
"aXcdef", IsDigit/IsAlpha/IsUpper/IsLower all .T. on
first-char checks, StrZero 2-arg "005", 1-arg
"0000000005", 3-arg float "0000123.46"; output
"\n  ab\n*abc**\n         4\naXcdef\n.T.\n.T.\n.T.\n.T.\n005\n0000000005\n0000123.46", no trailing newline --
which exercises every ty row: RAt prints right-aligned
as I64, Is* print .T. as Bool, PadC/Stuff/StrZero print
as StrOwn strings; kinds_reject_arity, kinds_reject_kind,
kinds_reject_strzero) plus 3 new arity probes:
arity_rat (RAt("an") -> rc 1, "takes two arguments"),
arity_stuff (Stuff 3 args -> rc 1, "takes four
arguments"), arity_default (IsDigit 2 args -> rc 1,
"takes exactly one arguments").
- The ty asm marker: `xor %edx, %edx` count in the
  kinds_batch .s is 13 in BOTH modes, before and after.
  Composition, read from the before .s (instrument):
  5 are the ty emission (RAt L690 + IsDigit/IsAlpha/
  IsUpper/IsLower L772/812/852/892); the other 8 are
  print/div/main-return paths (the `?` print of the RAt
  number L691, main return L1001, div loops L1071/1136/
  1892, helpers L2568/2672/2731). Flat count, not an
  exclusive marker (round-156 lesson (3)): a ty break
  drops it (1 per row, 5 if all non-StrOwn rows broke).

## Verification

- Build OK release, full rebuild (touch + rebuild 1m26s,
  build158-after.log), 9 warnings identical to before
  (build158-before.log, 1m27s; before binary sha
  336a823d..., identical to round 157's after binary,
  confirming the tree is exactly the round-157 end state;
  after binary sha 510f1356...).
- cargo test 142/142 (cargotest158.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck158.log).
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header +
  1993 rows, all pass true), normal 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard), remote verified at start and end:
  920a742, no changes; no rebase or merge. No commit, no
  push. Gate inputs and before binary in
  ~/workspace/hr-gate158/.
- Assembler gate 489/489 PASS in both modes
  (list158.txt = list157.txt 482 + 7 probes; 358 .s
  instrument, 359 .s normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical
  to round 157; the new modules emit no labels.
- Harness slips this round: (1) the audit's first run
  failed its own whole-tree call-site check for ty: it
  searched for `ty(` instead of `str_builtin_ty(` and
  matched every `*_ty(` in src/ -- audit-script miscount,
  fixed before the move (round-156 lesson (4)). (2) the
  first bytecheck run reported DIFF on all four checks
  because it was run from ~/workspace/hr-gate158 instead
  of the repo root -- the script uses relative `tests/...`
  paths (round-157 lesson (3), round-69 lesson); re-run
  from the repo root, all four byte-exact.

Accumulated unpushed patch: 10 modified files + 148 new
notes + 134 new modules; real figure hbc.rs 52,081 (HEAD)
-> 28,878 lines.

## Next candidate

The Dyn helpers, next in file order after
check_str_num_args: `cg_str_dyn` (L15459-L15499, 41 lines,
`.Lsd*` labels), `cg_ntos_dyn` (L15504-L15521, 18 lines,
`.Lnt*` labels, smallest of the three) and `cg_cstr_dyn`
(L15526-L15549, 24 lines, `.Lcs*` labels) -- spans measured
by brace count this round (round 157's 45/22/30 were
estimates). Each has exactly ONE call
site, in its own arm module, so moving one also means
re-pointing that module's `use super::{...}` import:
cg_str_dyn <- src/cg_str_dyn.rs:120 (import L100),
cg_ntos_dyn <- src/cg_ntos_dyn.rs:130 (import L111),
cg_cstr_dyn <- src/cg_hb_cstr.rs:95 (import L60).
`cg_ntos_dyn` is the smallest; start there.
