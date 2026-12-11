# HBC-SPLIT-CG-DARR1-2026-12-10

Round 153 (2026-12-10): the whole top-level function
`cg_darr1_literal` moved to new `src/cg_darr1_literal.rs` (54
lines) as one module-qualified call, same shape as rounds
54-152. No commit, no push.

Round 152 moved the all-strings `ArrLit` block of `cg_value` and
named this function as the next candidate, flagging it as a
whole top-level function move -- NOT a dispatcher arm -- needing
its own study. The study (audit153.py, AUDIT153 OK) says it is
separable entire: the function returns `()`, has a single call
site, and contains no `return` / `break` / `continue`, so there
is no return-equivalence argument to make at all -- the call
site keeps its `return helper(...)` shape, only qualified with
the module path, the exact form the all-strings arm took in
round 152.

## What moved

- `cg_darr1_literal` L15931-L15947 (17 lines) + its 3-line
  header comment L15928-L15930 -> `pub(crate) fn
  cg_darr1_literal` in `src/cg_darr1_literal.rs`

The guard stays at the call site (all `Int`|`Log` with any
`Log`; it is a pure predicate over `es` in `cg_value` and was
never part of the function). Post-splice, verified by
re-reading the written file (round-125 lesson): dispatch call
L15913 (`return cg_darr1_literal::cg_darr1_literal(es, out);`)
with the guard directly above it; `mod cg_darr1_literal;` at
L126 (after `mod cg_darrnew;`); the darrdyn comment now at
L15929, one blank line after `cg_value`'s close.

hbc.rs: 29,013 -> 28,993 lines (-20 net: 3 comment + 17 fn
lines removed, 1 trailing blank removed, 1 `mod` line added).

## Why this function (audit before choosing)

- `cg_darr1_literal` (17 lines): fn at L15931, closes L15947;
  braces 12/12 raw (format `{}` pairs count), 5/5 on code lines
  with strings and comments stripped; return / break /
  continue 0/0/0 on code lines (word-boundary regex, comments
  stripped first -- raw return count also 0); no vertical bars
  (no closures); parameter use es 3 / out 6; locals m 4 / i 3 /
  e 2 / tag 2 / val 2 / v 2 / b 2 move with the body. Free
  names beyond parameters, locals and std: only `Expr` (enum)
  and `vas` (module, `vas::emit_flat`; precedent
  cg_darrnew.rs uses `use super::{vas};`). Single call site
  (L15912 pre-move, the only `cg_darr1_literal(` occurrence
  besides the definition). No `fresh_lbl`, no label
  definitions, no `.L` references at all in the body, so the
  label-collision audit totals cannot move; the new module's
  header mentions no label literal literally (round-120
  lesson).
- New vs round 152: the moved header comment holds a brace
  pair, `{tag, payload}`. The move script therefore does NOT
  assert a brace-free header; its balance check strips
  comments (and strings) first, and asserts the pair survives
  in the new module.
- Pre-existing mismatch, recorded not fixed: the moved header
  comment says "tag 0 = integer" but the code emits tag 9 for
  `Int` (Dyn integer literal provenance, asm_helpers.rs:8103);
  the darrdyn header says tag 0 too while its code also emits
  9. Verbatim move; the comment is not touched.

## Coverage

PASS in both modes, before and after (probe153.py, FAILURES:
0): 3 new probes in ~/workspace/hr-gate153/probes/ --
darr1_mix (`{ 1, .T., 2 }`, tag-9 x2 + tag-3 x1, out
"\n         1\n.T.\n         2\n         3"), darr1_one
(`{ .T. }`, tag-9 x0 + tag-3 x1, out "\n.T.\n         1"),
darr1_ret (`RETURN { 7, .F. }` from getarr(), arm fires in
hbc_fn_getarr, out "\n         7\n.F."). Markers counted only
inside the firing function's segment (round-134 lesson):
tag9 / tag3 cell stores, `call hbc_valloc` 1 (the arm calls
`vas::emit_flat` for the alloc and vas is active in BOTH
modes, so the call is always rewritten hbc_alloc ->
hbc_valloc, src/vas.rs:63 -- counting `call hbc_alloc`
would give 0 and be a harness error), `mov %rax, %r11` 1
(the darr1 shape: base rides a register; the darrdyn sibling
spills it to the stack), tag4 pinned at 0 (the darrdyn string
tag). tag9/tag3 alone do not separate darr1 from darrdyn --
both store Ints with tag 9 -- the separation is the guard
partition (darr1: all Int|Log with any Log; darrdyn needs a
Str|Nil element) plus `r11base`.

## Verification

- Build OK release, full rebuild (touch + rebuild,
  build153-after.log, 1m30s), 9 warnings identical to before
  (build153-before.log; before binary sha 48640a95...,
  identical to round 152's after binary, confirming the tree
  is exactly the round-152 end state; after binary sha
  c684da55...).
- cargo test 142/142 (cargotest153.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck153.log; the first
  bytecheck run DIFFed everywhere because the script was
  launched from outside the repo root so no .exe was built at
  all -- harness slip, round-151 lesson, re-run from the repo
  root passes).
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header + 1993
  rows, all pass true), normal 1992/1993 (header instrument
  false; results.tsv 1998 lines; only FAIL
  t230_registry_guard).
- Remote verified at start and end: 920a742, no changes; no
  rebase or merge. No commit, no push. Gate inputs and before
  binary in ~/workspace/hr-gate153/.
- Assembler gate 449/449 PASS in both modes (list153.txt =
  list152.txt 446 + 3 new probes; 332 .s instrument, 333 .s
  normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical to
  round 152; the new module contributes no label templates.
  (The 153-before log is the 152-after log: the tree was
  untouched between rounds, so it is the exact pre-move tree.)
- Harness slips this round: the move script's post-splice
  assert used `list.count(...)` on a list of lines, which
  never matches an indented line -- the splice itself was
  correct (verified by grep/sed directly), the assert was
  fixed to a substring count and the verification re-run
  standalone; the gate script copied from round 152 pointed
  at list152.txt (round-131 lesson) -- fixed before running;
  the cargo test run was cut by a runtime restart mid-run
  (474-byte log, no results) -- re-run whole, 142/142.

Accumulated unpushed patch: 10 modified files + 143 new
notes + 128 new modules; real figure hbc.rs 52,081 (HEAD) ->
28,993 lines.

## Next candidate

`cg_darrdyn_literal` (hbc.rs L15936-L15958 post-splice, 23
lines, 4 call sites: cg_value L15916, hbc.rs L20491 and
L20751, plus src/cg_send.rs:262) -- the remaining literal
helper in the `cg_value` ArrLit chain. Its study must settle:
the base pointer rides the stack because `hbc_strcpy` may
clobber caller-saved registers (per-element `mov (%rsp),
%r11` reloads), and the `strs` table is mutated (owned
string copies), so the helper takes `es, strs, out`.
darr3/darr2 (L15443/L15467, still in hbc.rs) come after it.
