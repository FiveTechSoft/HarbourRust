# HBC-SPLIT-CG-DARR3-2026-12-10

Round 156 (2026-12-10): the whole top-level function
`cg_darr3_literal` moved to new `src/cg_darr3_literal.rs`
(89 lines) as one module-qualified call, same shape as
rounds 54-155. This is the LAST remaining literal helper in
the `cg_value` ArrLit chain: darr1 (round 153), darrdyn
(round 154), darr2 (round 155) and now darr3 are all modules;
`cg_value` dispatches to them by guard only. No commit, no
push.

Round 155 moved `cg_darr2_literal` and named this function
as the next candidate (darr3 calls darr2 for nested literals,
so darr2 went first), flagging the study point that darr3
takes the same full `(es, env, sigs, strs, out, target)`
signature and its own stack shape (`sub $16, %rsp`, one
slot). The study (audit156.py, AUDIT156 OK) says it is
separable entire: the function returns `()`, has ONE call
site, and contains no `return` / `break` / `continue`, so
there is no return-equivalence argument to make at all --
the `cg_value` call site keeps its `return helper(...)`
shape, only qualified with the module path, the exact form
the all-strings arm took in round 152 and darr1/darrdyn/
darr2 in rounds 153-155.

## What moved

- `cg_darr3_literal` L15445-L15467 (23 lines) WITH its
  header comment L15439-L15444 (6 lines, "Build a nested
  literal {{1,2},{3,4}} on the heap...") -> `pub(crate) fn
  cg_darr3_literal` in `src/cg_darr3_literal.rs`. Unlike
  darr2, darr3 HAS a header comment of its own, and it
  describes the 3-level literal, so it moves with the
  function. The header contains the brace pair
  `{{1,2},{3,4}}` (3 open / 3 close), so the move script's
  brace-balance check runs on strings/comments-stripped
  lines (round-153 lesson).

The guard stays at the call site (pure predicate over `es`,
never part of the function). Post-splice, verified by
re-reading the written files (round-125 lesson): the
cg_value dispatch call is now L15841
(`return cg_darr3_literal::cg_darr3_literal(es, env, sigs,
strs, out, target);`) with its guard directly above it
(L15840, the 3-level nesting check) and the darr3 `if`'s
closing `}` (L15842) then the darr2 guard + return + `}`
(L15843-L15845) below it; `mod cg_darr3_literal;` at L129
(after `mod cg_darr2_literal;`); the next function's
comment ("Evaluate any expression whose value might be a
Str") now at L15440, one blank line after the previous
function's close. hbc.rs: 28,928 -> 28,899 lines (-29 net:
6 comment + 23 fn lines + 1 trailing blank removed, 1 mod
line added).

## Study points (the round-155 demands, all settled)

- ENV/SIGS/STRS/TARGET: pass-through ONLY -- darr3 itself
  never calls `cg_expr` or `expr_ty`; all four are
  forwarded (1x each) to `cg_darr2_literal`, which resolves
  the inner-inner elements. Proved by the darr3_param probe:
  a function parameter is read from its env slot two levels
  down.
- STACK BASE: one slot only -- `sub $16, %rsp` on entry,
  `(%rsp)` = outer ptr; every child install reloads with
  `mov (%rsp), %r11` (one per arm: DArrNew + ArrLit); tail
  restores with `mov (%rsp), %rax` / `mov $k, %edx` /
  `add $16, %rsp`. No second slot: the child ptr never needs
  to survive a call -- darr2 leaves (ptr, len) in (rax, rdx)
  and the install follows immediately; the DArrNew arm builds
  inline with no call at all. No register-carried base
  (`mov %rax, %r11` absent from the body).
- ALLOC: raw format strings, NOT via `vas`, so both allocs
  stay `call hbc_alloc` in both modes (no valloc rewrite --
  round-154 lesson (1), same as darr2/darrdyn): outer
  (8 + k*16) + DArrNew child (8). ArrLit children alloc
  inside darr2 (3 each), not here.
- The `_ => unreachable!("checked")` arm is pre-checked
  TWICE: by the checker (`type_expr` deep3 branch, hbc.rs
  L9480: children must be ArrLit whose elements are
  ArrLit/DArrNew, or DArrNew, else "array elements cannot
  mix integers and arrays") and by the `cg_value` guard; the
  innermost elements must type `I64 | Dyn` (same "tagged
  scalars" rule as darr2, hbc.rs L9492), so no admissible
  input reaches it.
- LABELS: the body emits no fresh labels, no label
  definitions, no `.L` references at all (darr2 children
  emit none either, audit155).

## Coverage

PASS in both modes, before and after (probe156.py,
FAILURES: 0): 5 new probes in
~/workspace/hr-gate156/probes/ -- darr3_int
({{{1, 2}, {3, 4}}, {{5, 6}, {7, 8}}}, alloc 7, imul9 8,
out "\n         1\n         4\n         5\n         8\n         2"),
darr3_nil ({{{1, NIL}, {NIL, 4}}, {{5, 6}, {7, NIL}}},
alloc 7, imul9 5, out "\n         1\nNIL\n         6\nNIL
\n         2"), darr3_dnew ({{{1, 2}, {3, 4}}, {}}, the
second child is DArrNew, built inline with no darr2 call:
alloc 5, imul9 4, sub48/add48 1, out "\n         1\n
         4\n         2\n         0"), darr3_param (show(x)
builds {{{x, 2}, {3, 4}}, {{5, 6}, {7, 8}}}, arm fires in
hbc_fn_show, alloc 7, imul9 8, out "\n         5\n
         8\n         5" -- main prints the returned value
too), darr3_ret (RETURN {{{7, NIL}, {NIL, 9}}, {{1, 2},
{3, 4}}} from getarr(), arm fires in hbc_fn_getarr, alloc
7, imul9 6, out "\n         7\nNIL\nNIL\n         9\n
         4"); markers counted only in the firing fn segment:
alloc 7/5, valloc 0 (pinned), imul9 = I64 grandchildren,
sub48/add48 = ArrLit children (2/1), childptr 8/4 (4 per
darr2 call), r11base = imul9 (cg_i64_tagged's prologue, not
a register-carried base). The sub16/add16, outerptr and
stackbase markers are CONTAMINATED by the 3-level index
reads in the same segment (round-123 lesson): `mov
(%rsp), %r11` is also emitted by darr2's child installs
(outerptr = 2 darr3 + 2 per ArrLit child: 6, or 4 for
dnew); `mov %rax, (%rsp)` is also emitted once per
3-level read (stackbase = 1 darr3 + 1 per ArrLit child +
1 caller spill on assignment + 1 per read: 8/5/7/3);
`sub $16, %rsp` once per read and `add $16, %rsp` 3 per
`?` read + 1 per LEN + 2 for the RETURN read in show
(sub16/add16 5/14, 3/9, 4/9, 1/1). The composition was
verified by reading the darr3_int .s (lines 24-167 are the
literal build, 176+ are the reads) and is documented in
probe156.py, not asserted as darr3-only.

## Verification

- Build OK release, full rebuild (touch + rebuild 1m21s,
  build156-after.log), 9 warnings identical to before
  (build156-before.log, 1m27s; before binary sha
  6c4a102e..., identical to round 155's after binary,
  confirming the tree is exactly the round-155 end state;
  after binary sha 60330b78...).
- cargo test 142/142 (cargotest156.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck156.log).
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header +
  1993 rows, all pass true), normal 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard), remote verified at start and end:
  920a742, no changes; no rebase or merge. No commit, no
  push. Gate inputs and before binary in
  ~/workspace/hr-gate156/.
- Assembler gate 476/476 PASS in both modes
  (list156.txt = list155.txt 463 + 5 new probes + 8
  existing darr3 fixtures -- tests/probes/legacy-hk/
  100-hk70.prg, tests/mixed-index-groups/limit-deep.prg,
  mixed.prg, limit-compound.prg, order.prg,
  tests/shared-clone-deep-cell/depths.prg, errors.prg,
  tests/shared-cell-increment/shared.prg; 355 .s
  instrument, 356 .s normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical
  to round 155; the new module contributes no label
  templates.
- Harness slips this round: (1) the move script's
  post-splice assert indexed the darr2 guard one line
  above its real position -- the darr3 `if`'s closing `}`
  sits between the darr3 return and the darr2 guard (the
  round-155 lesson in the other direction: ci+1 is `}`,
  ci+2 the guard, ci+3 the return, ci+4 the `}`) -- the
  splice was right, the assert was fixed and the
  verification re-run standalone, MOVE156 OK. (2) the
  first probe run failed on a relative outdir: the probe
  script runs hbc with cwd=repo-root, so the outdir must
  be absolute (round-69-style harness slip, fixed by
  passing the absolute path). (3) the first darr3_param
  probe returned `a[1][2]` (a 2-level sub-array) and the
  checker rejected it ("two-level indexing needs an array
  of arrays") -- the probe now returns the scalar
  `a[1][1][1]` instead; returning a sub-array is a
  checker limitation, recorded, not worked around.
  (4) the audit's first run failed two of its own counts
  (header braces 3/3, not 2/2 -- `{{1,2},{3,4}}` has three
  pairs of braces; `out` used 9x, not 8x -- seven
  push_str/format lines + darr2 arg + sig): audit-script
  miscounts, not code findings, fixed before the move.

Accumulated unpushed patch: 10 modified files + 146 new
notes + 131 new modules; real figure hbc.rs 52,081 (HEAD)
-> 28,899 lines.

## Next candidate

The `cg_value` ArrLit chain is now fully modular: darr1,
darrdyn, darr2, darr3 are all modules, and `cg_value`
itself is only dispatch + Str + fallback. The next
candidate is back to the candidate audit: `cg_expr` has
the min/max block with a mid-function return (not a
verbatim arm move) and `cg_stmts` is BLOCKED for verbatim
moves (its arms `continue` the for loop); `parse_stmts` /
`check_stmts` are out of scope (parser/checker, no
codegen). The next round should re-audit `cg_expr`'s
remaining arms for a whole-arm move that does NOT
contain a mid-function return, or take up the next
top-level function in the `cg_value` neighbourhood
(after darr3, the next function in file order is
`str_builtin_kinds` and friends -- small helpers, or the
`cg_str_dyn` / `cg_ntos_dyn` Dyn arms).
