# HBC split, round 233 (2026-12-11): cg_stmt_aadd

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

`cg_stmts` re-measured after round 232: 1,022 lines
(L14072-L15093). Remaining inline: SendStmt..Local
(356 lines, 7 continues, needs stmts/si lookahead
parameters), Assign (504 lines, 19 continues), AAdd
(128 lines, 1 continue). Chose AAdd, the smallest
contiguous separable run.

## Move

The AAdd arm (128 lines, one arm, no guard, no blank
lines, no multiline strings) moved verbatim modulo a
4-space dedent to new `src/cg_stmt_aadd.rs` (200 lines
with header), `pub(crate) fn` with the standard
dispatcher signature (unused parameters underscored),
free names via `super::`. Single replacement arm at
L14957 (`Stmt::AAdd(..)`); `mod cg_stmt_aadd;` at L209.
Match order and exhaustiveness preserved (no handles
guard: cg_stmts has no wildcard arm).

Continue equivalence, re-verified for this arm: the only
code `continue` is at the end of the mutable-AView
branch. In cg_stmts the match is the last statement of
the for-loop body and the overflow entry is closed at
the top of the next iteration via the `open` flag, which
this arm never touches (no `open` reference in the span),
so `continue` there is exactly "arm finished" = `return`
from the dispatcher; both also skip the DArrU pinning
block at the arm tail identically. That one token is
rewritten continue->return; the inverse check (re-indent
+ map back) compares 0 lines different before writing.
Audit: 0 break, 0 other return, braces 69/69, closures
capture only arm parameters/locals (env lookups).

hbc.rs 21,824 -> 21,698 (-126 net); cg_stmts now
L14073-L14967 (895 lines).

## Verification (gate in ~/workspace/hr-gate233/)

- Build release (full touch, cargo from ~/.cargo/bin):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 703 = 12 new p233 (scalar int/bool/nil,
  dyn element, string literal+owned move, nested literal,
  nested var move, nested static copy, loop growth,
  AView mutable optional, date element, static sarr,
  borrowed-middle ref, fixed reject; markers
  hbc_aadd/hbc_sarr_aadd/hbc_strcpy/hbc_alloc/
  hbc_freestr counts and the AView tag-8 guard count plus
  exact raw stdout, measured on the before binary; the
  AView probe proves the rewritten continue semantics:
  the statement after AAdd prints every iteration, a bool
  AAdd follows, and the caller's array is grown) + 691
  controls. PASS before and after, both modes, logs
  byte-identical.
- Assembler gate: 1,290 programs (1,278 + 12 new), 0
  differences in both modes (1,017 with .s instrument,
  1,019 normal; .s absent on both sides counts identical,
  .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions, before and after.
- Manifests: instrument 2010/2010 (header instrument=true,
  results.tsv 2,015 lines), normal 2009/2010
  (instrument=false, only t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r233.

## Next

cg_stmts (895) remaining inline: SendStmt..Local
(356 lines, 7 continues, needs stmts/si params), Assign
(504, 19 continues) — the continue->return equivalence
applies to both. Then real_main 1,420, parse_stmts
2,494, type_expr 3,302; check_stmts 935 stay blocked by
its post-match observe.
