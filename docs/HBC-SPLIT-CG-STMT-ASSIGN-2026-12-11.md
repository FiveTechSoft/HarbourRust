# HBC split, round 235 (2026-12-11): cg_stmt_assign

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

`cg_stmts` re-measured after round 234: 540 lines
(L14074-L14613). The only remaining large inline arm was
Assign (504 lines, 19 continues, L14099-L14602); every
other arm already delegates. Chose Assign, completing the
`cg_stmts` dispatcher extraction.

## Move

The Assign arm (504 lines, 1 arm, no guard, 3 blank lines)
moved verbatim modulo a 4-space dedent to new
`src/cg_stmt_assign.rs` (612 lines with header),
`pub(crate) fn` with the standard dispatcher signature
(frame/fname/label/flow/slots/dyn_names/byref_names unused
by the arm and underscored; the `label` hits are a
shadowing local), free names via `super::`. The 40
multiline-string continuation lines in the object FOR EACH
RefDyn block keep their exact bytes (their leading spaces
are string content). Single replacement arm at L14100,
order preserved; `mod cg_stmt_assign;` at L211. Match
order and exhaustiveness preserved (no handles guard:
cg_stmts has no wildcard arm).

Continue equivalence, re-verified for each of the 19 code
continues (module-static object store, memvar put,
shared-array rebuild, FOR EACH RefDyn array-literal write,
FOR EACH RefDyn scalar write, persistent RefDyn store,
i64 store, string grow, f64 store, RefI64 store,
RefStrOwn self-assign, RefStrOwn store, object NIL,
object share, object-into-Dyn, hash-literal reassign,
NumLocal store, Dyn array-literal store, Dyn self-assign
inside the nested type match): the match is the last
statement of the for-loop body and the overflow entry is
closed at the top of the next iteration via the `open`
flag, which this arm never touches (no `open` reference in
the span), so `continue` there is exactly "arm finished" =
`return` from the dispatcher; each also skips the same arm
tail under both shapes. Those 19 tokens rewritten
continue->return; the inverse check (re-indent +
continuation lines verbatim + map back) compares 0 lines
different before writing. Audit: 0 break, 0 other return
in code, braces 225/225, closures capture only arm
parameters/locals.

hbc.rs 21,344 -> 20,842 (-502 net); cg_stmts now
L14075-L14111 (37 lines, pure dispatcher).

## Verification (gate in ~/workspace/hr-gate235/)

- Build release (full touch, cargo from ~/.cargo/bin):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 737 = 16 new p235 (i64/strgrow/f64
  continues in loops with after-statement prints, Dyn
  re-typing + self-assign, hash-literal and Dyn-array-
  literal reassign in loops, array move/self, object
  share/NIL/Dyn-object, memvar put, static sarr rebuild
  + static object, byref RefI64/RefStrOwn-self/RefDyn
  persistent, object FOR EACH RefDyn frame scalar +
  bool/int writes, bool reassign, undeclared reject;
  markers hbc_strgrow/hbc_sarr_build/hrobj_release/
  hrobj_retain/hbc_hput/hbc_freestr/hbc_strcpy/
  hbc_float_new/hbc_dfree/hrmacro_put counts plus exact
  raw stdout, measured on the before binary) + 721
  controls. PASS before and after, both modes, logs
  byte-identical. (A string write through the object
  FOR EACH variable trips a pre-existing instrument-mode
  allocation-registry mismatch on the before binary; the
  probe uses bool/int writes instead — not this move.)
- Assembler gate: 1,324 programs (1,308 + 16 new), 0
  differences in both modes (1,049 with .s instrument,
  1,051 normal; .s absent on both sides counts identical,
  .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions, before and after;
  template multiset identical.
- Manifests: instrument 2010/2010 (header instrument=true,
  results.tsv 2,015 lines), normal 2009/2010
  (instrument=false, only t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r235.

## Next

cg_stmts is done (37-line dispatcher). Next candidates:
real_main 1,420 (L18889-L20308), parse_stmts 2,494
(L1269-L3762), type_expr 3,302 (L6067-L9368);
check_stmts 935 (L10728-L11662) stays blocked by its
post-match observe.
