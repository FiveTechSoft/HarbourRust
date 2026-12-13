# Arena loop_members fix, round 281 (2026-12-12)

Local only, uncommitted on `push-prep4` / `38da628` (tree
identical to remote `d30a3bb` at the start of the round,
rounds 226-277 pushed; the rounds 278-280 patch was
already accumulated uncommitted on top). This round is
the dedicated behaviour fix foreseen in rounds 279-280,
not a verbatim split. No commit, push, rebase or merge.
README and docs/BASELINE-2026-11-13.md untouched.

Remote moved during the round: `d30a3bb` by ls-remote at
the start, `d5615b5` at the end (two upstream commits,
`d232372` hb_SToD argv and `d5615b5` typed-date weekday
count; 17 files, `src/hbc.rs` +42 lines, no arena file
touched). Nothing was rebased or reverted; the usual
rebase over the then-current remote plus full
re-verification applies at push time.

## Finding (round 279) and cause

In `arena_eligibility` (moved to
`src/arena_eligibility_dispatch.rs` in round 279), a
class whose members are all declared in the same single
loop and not mentioned after it routes to the
per-iteration loop zone: after `hbc_arena_rewind`, each
recorded member slot is cleared to NIL, reproducing
Harbour's re-initialization of a body-local on the next
iteration. The admission stored the members with
`arena.loop_members.insert(head, ...)`, keyed by loop
head. When two separate eligible classes share the same
loop, the second insert overwrote the first, so only one
class received the NIL-clear; which one won followed
HashMap iteration order over the classes and varied per
process. The other class's slots kept pointing into the
rewound arena region.

Reproduced before the fix on the current tree
(`~/workspace/hr-gate281/nondet281-before.log`): probe
`p281-twoclasses-loop` (two string classes `s`/`t` in
one `for` loop), 24 compiler runs, the single NIL-clear
after `hbc_arena_rewind` split 12 runs
`movq $0, -56(%rbp)` / 12 runs `movq $0, -72(%rbp)` —
one clear per run, never both.

## Fix

Only `src/arena_eligibility_dispatch.rs` (143 -> 169
lines, header note included; `src/hbc.rs` unchanged at
11,414 lines):

1. Accumulate instead of overwrite:
   `arena.loop_members.entry(head).or_default().extend(...)`
   so every eligible class sharing the loop head records
   its members.
2. Deterministic clear order: classes are visited in
   HashMap order, so after the class loop each head's
   member list is reordered by escape-report position
   (`sort_by_key` on the report index). For a single
   class this is the order already stored (members were
   grouped in report order), so single-class loops are
   byte-identical; only multi-class loops change, gaining
   the missing clears in declaration order.

No other semantics touched: eligibility guards, fn-zone
routing, mark/rewind emission and the clear sites in the
loop codegen are unchanged.

## Verification (evidence in ~/workspace/hr-gate281/)

- Determinism after: 24 runs of `p281-twoclasses-loop`,
  24/24 both clears (`-56` and `-72`, declaration order)
  and one identical .s md5
  (`nondet281-after.log`). Exact stdout in both modes:
  `tc281\a` + 24 (2 iterations x (6+6)).
- New probes (8, stdout exact both modes, markers pin
  arena call counts and total `movq $0` slots after the
  fix): two classes, three classes, one-class control,
  multi-member class + second class, nested loops with
  two classes each, while loop, two sequential loops
  with two classes each, and a conditional-assignment
  control that is not arena-eligible (no initializer, so
  no StrOwn type; arena counts 0, stdout 2212) — the
  last two controls pass before and after unchanged.
- Coverage: 1,465 probes (1,457 from round 280 + 8 new)
  both modes. After: PROBE281 OK. Before: FAIL only on
  the six multi-class probes' `movq $0` marker (the
  intentional change; e.g. two-classes 9 want 10,
  three-classes 11 want 13, both modes), every control
  passing. Logs identical apart from the p281 lines and
  the verdict; output trees 4,234 files/side excl.
  .bin/.exe/.stdout, differing only in the 12 .s files
  of the six multi-class probes (both modes).
- Assembler gate: 2,052 programs (round-280 list 2,044
  + 8 p281), 1,438 with .s instrument / 1,448 normal.
  Exactly 6 differences per mode, precisely the six
  multi-class p281 probes, and each diff is only added
  NIL-clear lines (`gate281-diffs.log`): +1 two-classes,
  +2 three-classes, +1 multi-member (the before run's
  winner was the two-member class), +2 nested, +1
  while, +2 two-loops. No other program in the list —
  in particular no manifest/sample program — exercises
  two eligible classes in one loop, so nothing else
  changes.
- Build release OK, full rebuild via `touch src/*.rs`,
  9 warnings before and after (same list).
  `cargo test --release` 142/142.
- Fixtures byte-exact both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Labels: audit 539 templates / 1,600 occurrences / 0
  collisions before and after; template multiset
  identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header true,
  results.tsv 2,015 lines, 2,010 rows all true); normal
  2009/2010 (header false, 2,015 lines, only FAIL
  `t230_registry_guard`, the instrument-only guard).
- Remote: `d30a3bb` at start, `d5615b5` at end (moved
  upstream during the round, see above; no rebase).
- Git status on `38da628`: 1 modified (`src/hbc.rs`,
  the accumulated 278-280 split patch) + 3 modules + 4
  notes = 8 entries. This round's own change is inside
  the already-untracked
  `src/arena_eligibility_dispatch.rs` plus this note.

## Next candidate (round 282)

Back to the split roadmap, re-measured on the current
tree at dispatch: `real_main` 393 (needs a
non-self-referential span), `check_stmts` 935
(enum-observe design pending), `emit_asm_inner` 3,357
(the large remaining span). Sizes above are the
round-280 figures; re-measure before choosing, and note
the remote `src/hbc.rs` grew by 42 lines upstream, which
only matters at rebase/push time.
