# HBC split, round 232 (2026-12-11): cg_stmt_print_ret_switch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

`cg_stmts` re-measured after round 231: 1,282 lines
(L14071-L15352), the smallest giant left (type_expr 3,302,
parse_stmts 2,494, real_main 1,420; check_stmts 935 with no
clean run). Whole-fn move (1,282) rejected in favour of a
contiguous arm cluster in the 200-450 range. Candidates:
SendStmt..Local (356 lines, 6 arms, 7 code `continue`s and a
non-standard `stmts`/`si` lookahead parameter pair for the
bare-local probes) vs Print..Switch (261 lines, 4 arms,
standard dispatcher signature, 1 code `continue`). Chose
Print..Switch.

## Move

Print, Ret(Some), Ret(None), Switch (261 lines, no guards,
no blank lines, no multiline strings) moved verbatim modulo
a 4-space dedent to new `src/cg_stmt_print_ret_switch.rs`
(337 lines with header), `pub(crate) fn`, free names via
`super::`, thread-locals CLASSES/DBF_USED stay in hbc.rs.
Single or-pattern replacement arm at L14444
(`Stmt::Print(..) | Stmt::Ret(..) | Stmt::Switch(..)`);
`mod cg_stmt_print_ret_switch;` at L208. Match order and
exhaustiveness preserved (no handles guard: cg_stmts has no
wildcard arm).

Continue equivalence, demonstrated: the only code `continue`
is the empty-SWITCH no-op (selector not evaluated). In
cg_stmts the match is the last statement of the for-loop
body and the overflow entry is closed at the top of the next
iteration via the `open` flag, which the arm does not touch,
so `continue` there is exactly "arm finished" = `return`
from the dispatcher. That one line is rewritten
continue->return; the inverse check (re-indent + map back)
compares 0 lines different before writing. Audit: 0 break,
1 return inside the byref-mask closure (internal), braces
126/126, closures capture only arm parameters/locals,
recursive cg_stmts calls (Switch bodies) resolve via
super::.

hbc.rs 22,083 -> 21,824 (-259 net); cg_stmts now
L14072-L15093 (1,022 lines).

## Verification (gate in ~/workspace/hr-gate232/)

- Build release (full touch, cargo from ~/.cargo/bin):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 691 = 17 new p232 (print basic/types,
  ret int/str/float/bool-nil/none/dyn/array/hash/loop/
  switch, switch int/str/empty/loop/dyn; markers jmp .Lret_,
  .Lcase_ labels, hbc_print_str/freestr/strcpy/
  float_release/alloc counts plus exact raw stdout, measured
  on the before binary; the empty-switch probe proves the
  selector side effect never runs) + 674 controls.
  PASS before and after, both modes, logs byte-identical.
- Assembler gate: 1,278 programs (1,261 + 17 new), 0
  differences in both modes (1,006 with .s instrument,
  1,008 normal; .s absent on both sides counts identical,
  .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions, before and after.
- Manifests: instrument 2010/2010 (header instrument=true,
  results.tsv 2,015 lines), normal 2009/2010
  (instrument=false, only t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r232.

## Next

cg_stmts (1,022) remaining inline: SendStmt..Local
(356 lines, 7 continues, needs stmts/si params), Assign
(504, 19 continues), AAdd (128). The continue->return
equivalence proven here applies to all of them (match is
last in the loop body). Then real_main 1,420, parse_stmts
2,494, type_expr 3,302; check_stmts 935 stay blocked by its
post-match observe.
