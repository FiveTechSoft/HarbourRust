# HBC split, round 280 (2026-12-12): round_lowering_gap_dispatch

Local only, uncommitted on `push-prep4` / `38da628` (tree
identical to remote `d30a3bb`, rounds 226-277 pushed; the
rounds 278-279 patch was already accumulated uncommitted on
top). Remote `d30a3bb` verified by ls-remote at start of
the round, unmoved; verified again at the end (see
Verification). No commit, push, rebase or merge. README
and docs/BASELINE-2026-11-13.md untouched.

## Choice / design study

Re-measured after round 279: `round_lowering_gap` 58 lines
(one-line signature, 56-line body, closing brace; two
external call lines — `type_expr_call_replicateround`
(the checker rejects) and `cg_mod_chr_round_builtins`
(the codegen arm asserts the same predicate) — plus one
in hbc.rs itself from `val_lowering_gap`; 21 recursive
call occurrences in the body; one early return, the
`call_arg` by-reference admission; no break/continue, no
thread-locals/statics), `real_main` 393, `check_stmts`
935, `emit_asm_inner` 3,357. Candidates studied:
(1) `round_lowering_gap` whole body, wrapper keeping the
signature and the `&dyn Fn` parameter exact, recursion
through the wrapper; (2) the arena `loop_members`
accumulation fix (round-279 finding: two separate
eligible classes in the same loop overwrite each other in
`loop_members.insert(head, ...)`, only one gets the
per-iteration NIL-clear, winner follows HashMap order) —
a behaviour change, left for a dedicated fix round, not
part of a verbatim split; (3) `real_main` still needs a
non-self-referential span (`pos` borrows
`args`/`default_output`); (4) `check_stmts` still needs
the enum-observe design for its post-match observe;
(5) `emit_asm_inner` would need a separable contiguous
sub-span study. Chosen: the whole `round_lowering_gap`
body — the single "has expression-position lowering"
classifier for Round argument admission, shared by the
type checker and the codegen arm so the two can never
drift into bypasses. Literals and plain variable reads
pass; a whole static array (read, inline assign or
++/-- step), a non-empty array or hash literal, a
`::name` field read and a by-reference form outside a
call argument list have no lowering and are reported by
description; every composite form recurses at every
depth, with `call_arg` marking positions inside another
call's or send's argument list, where `@x` / `@f()` do
have lowering. The admission rule and its error text stay
with the callers; this span only classifies. Splitting
any arm out would thread the predicate closure and the
`call_arg` flag through a new signature for no gain; the
whole-body inputs are already exactly the callers'.

## Move

The 56 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/round_lowering_gap_dispatch.rs` (138 lines with
header): `pub(crate) fn round_lowering_gap_dispatch(...)`
with the original one-line signature, `&dyn Fn` parameter
exact. Zero exempt lines: no blank lines, no column-0
lines, no backslash-ending lines, no odd-quote lines, no
raw or multiline string literals. Inverse check 0 of 56
different, in move280.py before writing hbc.rs. `hbc.rs`
keeps the `round_lowering_gap` wrapper (signature intact,
one delegating line, 3 lines total) under its original
doc comment, so all three call lines resolve exactly as
before. `mod round_lowering_gap_dispatch;` after
`mod arena_eligibility_dispatch;`. hbc.rs 11,468 ->
11,414 (-54 net: -55 for the span, +1 for the mod line);
round_lowering_gap 58 -> 3. Module and fn share the
name, so the caller qualifies to the module path
(round-200 precedent). Header carries no hbc.rs line
numbers.

Equivalence: every arm runs in the original order exactly
once; nothing is evaluated in the caller beyond passing
the same references and flag. The single early return
(the `call_arg` by-reference admission) returns from the
helper exactly as it returned from the original function;
there is no break or continue. The 21 recursive calls
resolve to the wrapper in hbc.rs via `super::`, which
forwards with the same arguments, so recursion depth and
evaluation order are unchanged. The closures in the body
capture only the parameters. No thread-locals or statics
are touched: the classifier is pure. Free names via
`super::`: type `Expr` and the wrapper
`round_lowering_gap`.

## Verification

Evidence in `~/workspace/hr-gate280/` (before-tree,
hbc-before, move280.py, probe280.py, gate280.sh,
bytecheck280.sh, labels280.py, logs).

- Build release OK, full rebuild via `touch src/*.rs`
  before and after: 9 warnings both, warning lists
  identical.
- `cargo test --release` 142/142.
- Coverage: 1,457 probes (25 new p280 + 1,432 controls
  from round 279), PASS before and after in both modes,
  logs byte-identical. The new probes exercise the moved
  classifier: 10 run probes (literals, var/Bin, Index,
  by-reference admitted inside a nested call argument
  list, extra-argument LAnd/Cmp/LNot, BlockLit body via
  eval, nested Index, IdxCompound `a[1]++`, Inc/Set
  admitted, Seq) with `chr(92)` markers and exact stdout,
  and 15 reject probes pinning each gap description
  (array literal, hash literal, by-reference `@x` and
  `@f()`, whole static array read / inline assign /
  ++ step, nested call, send argument, block body,
  index expression, Seq, dec position, extra argument,
  `::name` field read), each with its specific
  classifier text, not the shared exit path.
- Assembler-identity gate: 2,044 programs (round-279 list
  of 2,019 + 25 p280), 0 differences in both modes;
  1,430 with `.s` instrument, 1,440 normal. Output trees
  compared file by file excluding `.bin`/`.exe`/`.stdout`:
  5,518 files per side instrument, 5,528 normal, 0
  differences.
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B, identical before/after.
- Label audit: 539 templates, 1,600 occurrences, 0
  brute-force and 0 syntactic collisions, before and
  after; template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header instrument
  true, results.tsv 2,015 lines, all 2,010 rows true);
  normal 2009/2010 (header false, 2,015 lines, only FAIL
  t230_registry_guard, the known instrument-only guard).
- Remote `d30a3bb` verified by ls-remote at start and
  end of the round, unmoved. No commit, push, rebase or
  merge.

## Next

Round 281 candidate: the dedicated arena `loop_members`
accumulation/determinism fix (round-279 finding, in
`src/arena_eligibility_dispatch.rs`): accumulate members
per loop head across classes instead of overwriting, so
every eligible class in the same loop gets its
per-iteration NIL-clear and the result no longer depends
on HashMap iteration order. It is a behaviour change and
needs its own before/after evidence (the two-classes
probe from round 279, kept at
`~/workspace/hr-gate279/sameloop2-twoclasses-nondet.prg`).
After that: `real_main` 393 (non-self-referential span),
`check_stmts` 935 (enum-observe), `emit_asm_inner` 3,357
(separable sub-span study).
