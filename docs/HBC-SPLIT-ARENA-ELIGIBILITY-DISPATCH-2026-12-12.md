# HBC split, round 279 (2026-12-12): arena_eligibility_dispatch

Local only, uncommitted on `push-prep4` / `38da628` (tree
identical to remote `d30a3bb`, rounds 226-277 pushed; the
round-278 patch was already accumulated uncommitted on top).
Remote `d30a3bb` verified by ls-remote at start and end of
the round, unmoved. No commit, push, rebase or merge.
README and docs/BASELINE-2026-11-13.md untouched.

## Choice / design study

Re-measured after round 278: `arena_eligibility` 63 lines
(six-line signature, 56-line body, closing brace; one
external call line, in `real_main`, passing the escape
reports and the HBC_ARENA_DUMP flag; no recursion; five
`continue` statements, all targeting loops inside the body;
no early return, no break, no thread-locals/statics),
`round_lowering_gap` 58, `real_main` 393, `check_stmts`
935, `emit_asm_inner` 3,357. Candidates studied:
(1) `arena_eligibility` whole body, wrapper keeping the
multi-line signature intact; (2) `round_lowering_gap`
whole body (recursion through the wrapper, `&dyn Fn`
parameter) — left for round 280; (3) `real_main` still
needs a non-self-referential span (`pos` borrows
`args`/`default_output`); (4) `check_stmts` still needs
the enum-observe design for its post-match observe;
(5) `emit_asm_inner` would need a separable contiguous
sub-span study. Chosen: the whole `arena_eligibility`
body — the arena eligibility decision. Per function it
groups the escape report's entries by union class and
admits a class only when every member is a NoEsc,
non-param, StrOwn, non-crossing local with no bad
producer, no concat operand and no loop control variable
(the EligW walk collecting those stays in hbc.rs). A class
whose members are all declared in the same single loop and
not mentioned after that loop routes to the per-iteration
loop zone (members and loop head recorded); every other
admitted class routes to the function zone. Splitting any
guard out would thread the type map, the walker state and
the arena record through a new signature for no gain; the
whole-body inputs are already exactly the caller's.

## Move

The 56 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/arena_eligibility_dispatch.rs` (143 lines with
header): `pub(crate) fn arena_eligibility_dispatch(...)`
with the original multi-line signature. Zero exempt lines:
no blank lines, no column-0 lines, no backslash-ending
lines, no odd-quote lines, no raw or multiline string
literals. Inverse check 0 of 56 different, in move279.py
before writing hbc.rs. `hbc.rs` keeps the
`arena_eligibility` wrapper (multi-line signature intact,
one delegating line, 8 lines total), so the single call
line resolves exactly as before.
`mod arena_eligibility_dispatch;` after
`mod aview_expr_safe_dispatch;`. hbc.rs 11,522 -> 11,468
(-54 net: -55 for the span, +1 for the mod line);
arena_eligibility 63 -> 8. Module and fn share the name,
so the caller qualifies to the module path (round-200
precedent). Header carries no hbc.rs line numbers.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references and flag. No early return and
no break; the five `continue` statements (four class
guards and the loop-zone admission) all continue loops
inside the moved body, so they keep their targets. The
closures moved verbatim and capture only body locals (the
walker state, the class members, the loop end). The only
side effect is the dump `eprintln`, same order, same flag.
No thread-locals or statics are touched: the caller stores
the returned map. HashMap iteration order is unchanged:
same maps, same insertion order, same code (see the
finding below for what that order already did before the
move). Free names via `super::`: types `Func`, `Sig`,
`EscReport`, `ArenaFn`, `EscEntry`, `EscClass`, `Ty`,
`CgLocal`, `EligW`.

## Finding (pre-existing, not fixed in a split round)

Two separate eligible classes declared in the same loop
expose a pre-existing nondeterminism in this span, found
by the first design of probe p279-sameloop2 (two
independent loop-zone classes in one `for`): each class
does `arena.loop_members.insert(head, members)`, so the
second class processed overwrites the first, and only one
class's members get the per-iteration NIL-clear after
`hbc_arena_rewind`. Which class wins follows HashMap
iteration order over the classes, which varies per process
(RandomState): 12 runs of the before binary split 7/5
between the two clear targets, 12 runs of the after binary
split 6/6 (evidence in `~/workspace/hr-gate279/
nondet279.log`, probe kept as
`sameloop2-twoclasses-nondet.prg`). The first normal-mode
gate run therefore showed exactly 1 difference, on that
probe, in the single NIL-clear line; instrument happened
to agree. This is not a move regression — both binaries
vary run to run — and fixing it (accumulate instead of
insert, and/or deterministic class order) is a behaviour
change that does not belong in a verbatim split round; it
is left as a named candidate for a dedicated fix round.
The probe was redesigned to one class with two members
(`t := s` inside the loop), which is deterministic (12/12
identical .s, both members cleared) and still exercises
the same-loop admission with multiple members. Note the
used-after-loop branch could not be exercised from source:
a local declared inside a loop is out of scope after it
(the checker rejects the mention), so that guard appears
defensive/unreachable through ordinary source; the mixed
class route (members not all in one loop) is covered by
the function-zone probes instead.

## Verification

- Coverage probes: 1,432 (22 new p279 + 1,410 controls),
  PASS before and after in both modes, logs byte-identical
  (probe output trees identical excluding .bin/.exe/
  .stdout; 4,162 files each side, 0 diffs; gate output
  trees likewise 5,458 instrument / 5,468 normal files
  each side, 0 diffs).
  New p279 probes exercise the span with arena markers
  (`call hbc_arena_enter/mark/rewind/leave` counts, which
  distinguish function zone from loop zone and count loop
  heads): function zone, for/while/foreach loop zones,
  same-loop two-member class, two loops, nested loops,
  exit and loop-continue inside an arena loop, two-member
  union class by move, param-containing class rejected,
  eligible + ineligible classes side by side, branch local,
  Seq producer, Str-var concat producer, builtin producer
  rejected beside an eligible concat, and the disqualifiers
  user-call producer, rodata literal producer, concat
  operand, self-append, escaping return and Dyn foreach
  variable. Exact raw stdout with Chr(92) escapes; outcomes
  cross-checked against HBC_ARENA_DUMP before the move.
- Assembler gate: 2,019 programs (1,997 + 22 new; list =
  round-278 list plus the 22 p279 probes, absent-on-disk
  entries counting identical on both sides), 0 differences
  both modes (1,420 .s instrument, 1,430 normal; absent
  both sides = identical, .bin/.exe/.stdout excluded).
  First normal run had the 1 nondeterminism difference
  documented above; after the probe redesign both modes
  re-ran to 0.
- Build release: 9 warnings before and after (full
  compiles via touch src/*.rs; warning lists identical).
- cargo test --release: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines, 2,010 true
  rows counted), normal 2009/2010 (header
  instrument=false, results.tsv 2,015 lines, 2,009 true /
  1 false, only t230_registry_guard, the known
  instrument-only guard).
- Remote d30a3bb at start and end, unmoved. Gate in
  ~/workspace/hr-gate279/. On 38da628 uncommitted:
  `M src/hbc.rs` + `?? src/aview_expr_safe_dispatch.rs` +
  `?? src/arena_eligibility_dispatch.rs` + the round-278
  note + this note (5 git status entries).

## Next candidate

`round_lowering_gap` 58 whole-body (one-line signature,
56-line body, recursion through the wrapper via `super::`,
`&dyn Fn(&str) -> bool` parameter, one external call line;
early return in the call_arg guard leaves the helper with
the same value); then the dedicated arena loop_members
accumulation/determinism fix noted above; real_main 393
non-self-referential span; check_stmts 935 enum-observe
pending; emit_asm_inner 3,357 large remaining span.
