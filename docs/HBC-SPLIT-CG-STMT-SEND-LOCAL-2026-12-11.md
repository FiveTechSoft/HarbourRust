# HBC split, round 234 (2026-12-11): cg_stmt_send_local

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

`cg_stmts` re-measured after round 233: 895 lines
(L14073-L14967). Remaining inline: SendStmt..Local
(356 lines, 6 arms, 7 continues, needs stmts/si lookahead
parameters) and Assign (504 lines, 19 continues). Chose
SendStmt..Local, the smaller contiguous separable run.

## Move

The SendStmt, SelfSet, SendSet, CallStmt, Static, Local
arms (356 lines, 6 arms, no guards, no blank lines) moved
verbatim modulo a 4-space dedent to new
`src/cg_stmt_send_local.rs` (466 lines with header),
`pub(crate) fn` with the standard dispatcher signature
plus `stmts: &[Stmt], si: usize` in front for the Local
arm's bare-local lookaheads (unused fname/label/flow
underscored), free names via `super::`. The 15
multiline-string continuation lines in the CallStmt
discard match keep their exact bytes (their leading
spaces are string content). Single or-pattern replacement
arm at L14090, order preserved; `mod cg_stmt_send_local;`
at L210. Match order and exhaustiveness preserved (no
handles guard: cg_stmts has no wildcard arm).

Continue equivalence, re-verified for each of the 7 code
continues (SelfSet setter, SendSet RefEval, SendSet
setter, CallStmt Var, CallStmt F64, Local bare-slot,
Local hash-literal): the match is the last statement of
the for-loop body and the overflow entry is closed at
the top of the next iteration via the `open` flag, which
none of these arms touches (no `open` reference in the
span), so `continue` there is exactly "arm finished" =
`return` from the dispatcher; each also skips the same
arm tail under both shapes. Those 7 tokens rewritten
continue->return; the inverse check (re-indent +
continuation lines verbatim + map back) compares 0 lines
different before writing. Audit: 0 break, 0 other return
in code, braces 184/184, closures capture only arm
parameters/locals; stmts/si lookaheads are read-only.

hbc.rs 21,698 -> 21,344 (-354 net); cg_stmts now
L14074-L14613 (540 lines).

## Verification (gate in ~/workspace/hr-gate234/)

- Build release (full touch, cargo from ~/.cargo/bin):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 721 = 18 new p234 (send/self-set/
  send-set data+setter, setter+data continues in loops
  with after-statement prints, chained sends,
  call-statement discards incl. F64 continue in a loop,
  array/string/nested discards, statics module+function+
  dyn, local scalars, i64->Dyn widening / empty-literal /
  byref / concat locals, hash-literal local continue in a
  loop, bare-local for-counter / fresh-AFill / nested /
  hkeys+hvalues lookaheads — the .Lbaretoken_empty label
  proves the hkeys lookahead fired — typed tokens local,
  object locals, loop-redeclared locals, unknown-function
  reject; markers hrobj_release/hbc_freestr/hbc_strcpy/
  hbc_float_release/hbc_sfree/hbc_dfree/hbc_free2/
  hbc_hput counts plus exact raw stdout, measured on the
  before binary) + 703 controls. PASS before and after,
  both modes, logs byte-identical.
- Assembler gate: 1,308 programs (1,290 + 18 new), 0
  differences in both modes (1,034 with .s instrument,
  1,036 normal; .s absent on both sides counts identical,
  .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions, before and after.
- Manifests: instrument 2010/2010 (header instrument=true,
  results.tsv 2,015 lines), normal 2009/2010
  (instrument=false, only t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r234.

## Next

cg_stmts (540) remaining inline: Assign (504 lines, 19
continues, L14099-L14602) — the continue->return
equivalence applies. Then real_main 1,420, parse_stmts
2,494, type_expr 3,302; check_stmts 935 stay blocked by
its post-match observe.
