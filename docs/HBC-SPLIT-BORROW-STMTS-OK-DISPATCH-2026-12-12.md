# HBC split, round 277 (2026-12-12): borrow_stmts_ok_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 276: `borrow_stmts_ok` 77 lines
(body 75 under a one-line signature, six recursive call
lines in its If/While/For/ForEach/ForEachMulti arms, one
external call line in the borrowed-parameter escape
post-pass, one early return, no break/continue, no
thread-locals), `real_main` 393, `check_stmts` 935,
`emit_asm_inner` 3,357. Candidates studied: (1)
`borrow_stmts_ok` whole body, recursion through the
wrapper via `super::`; (2) `real_main` still needs a
non-self-referential span (`pos` borrows
`args`/`default_output`); (3) `check_stmts` still needs
the enum-observe design for its post-match observe; (4)
`emit_asm_inner` would need a separable contiguous
sub-span study. Chosen: the whole `borrow_stmts_ok`
body — the borrowed-parameter escape scan for one
function body: it returns the line of the first use that
would let the borrow escape or reseat it (0 mapped to 1
by the early return), or None when every use is in
place. Local/Static/Assign/MemvarSet may not bind the
parameter nor store taint; Print may show the parameter
itself but nothing tainted; Ret may not return taint;
ArrSet/ArrSet2/3/4 write through the borrow when index
and value are clean; SelfSet/SendStmt/CallStmt and the
AAdd/ASize/AIns/ADel/AFill/AAddSub/ASizeSub families
check their value expressions; If/While/For/ForEach/
ForEachMulti check conditions, loop variables and
collections, then recurse into the bodies in order.
Splitting any arm out would thread `pname` and the
first-bad-line result through a new signature for no
gain.

## Move

The 75 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/borrow_stmts_ok_dispatch.rs` (156 lines with
header): `pub(crate) fn borrow_stmts_ok_dispatch(...)`
with the original signature. Zero exempt lines: no blank
lines, no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move277.py 0 of 75 different before
writing. `hbc.rs` keeps the `borrow_stmts_ok` wrapper
(signature intact, one delegating line), so all seven
call lines resolve exactly as before; the recursion
resolves through the wrapper via `super::`, one extra
delegating frame per nesting level, same arguments,
same result. `mod borrow_stmts_ok_dispatch;` after
`mod prescan_dyn_dispatch;`. hbc.rs 11,656 -> 11,583
(-73 net); borrow_stmts_ok 77 -> 3.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references. The one early return
leaves the helper with the same value it left the
original fn; no break/continue. No side effects and no
thread-locals: the span only reads the statement tree
and calls `borrow_expr_ok` and the wrapper, in the same
short-circuit order as before. Free names via `super::`:
types `Expr`, `Stmt`; fns `borrow_expr_ok`,
`borrow_stmts_ok`. Header carries no hbc.rs line
numbers.

## Verification

- Coverage probes: 1,391 (14 new p277 + 1,377 controls),
  PASS before and after in both modes, logs
  byte-identical (probe output trees identical excluding
  .bin/.exe/.stdout). New live both modes, exercising the
  span: borrowed read (Len/ValType/index, Local/Assign);
  write-through ArrSet + AAdd grow; If/While/For
  recursion; ForEach over another collection reading the
  borrow; ASize grow; Print of the parameter itself;
  reject: return of the borrow, reassignment inside If,
  ForEach over the borrow (all three with the
  borrowed-from-caller error), plus assign-to-local,
  While-body reassignment, For loop variable, AAdd of
  the borrow and ArrSet of the borrow (rejected by
  their own named checks). Exact raw stdout with Chr(92)
  escapes.
- Assembler gate: 1,978 programs (1,964 + 14 new), 0
  differences both modes (1,386 .s instrument, 1,396
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new module):
  9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after,
  logs identical; template multiset identical
  (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate277/. On bfe6bb1 uncommitted:
  7 modified + 52 modules + 52 notes (111 git status).

## Next candidate

`aview_expr_safe` 65 whole-body (body 63, recursion
through the wrapper, external call lines in
`aview_stmts_safe`, early returns in the Call arm);
then real_main 393 non-self-referential span;
check_stmts 935 enum-observe pending; emit_asm_inner
3,357 large remaining span.
