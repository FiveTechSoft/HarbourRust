# HBC split, round 276 (2026-12-12): prescan_dyn_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 275: `prescan_dyn` 82 lines (body
80 under a one-line signature, no call line in hbc.rs, one
in `real_main_pass1`), `borrow_stmts_ok` 77, `real_main`
393, `check_stmts` 935, `emit_asm_inner` 3,357. Candidates
studied: (1) `prescan_dyn` whole body, two nested helper
fns (`scan_darr`, `collect`) local to the body, one `break`
in the fixed-point loop, no return/continue, no
self-recursion; (2) `borrow_stmts_ok`, smaller, left as
next candidate; (3) `real_main` still needs a
non-self-referential span (`pos` borrows
`args`/`default_output`); (4) `check_stmts` still needs the
enum-observe design for its post-match observe; (5)
`emit_asm_inner` would need a separable contiguous
sub-span study. Chosen: the whole `prescan_dyn` body — the
dynamic-name pre-scan for one function: Dyn/DArr parameters
seed the sets, `scan_darr` adds dynamic arrays declared in
the body ({} or a nested literal, through
If/While/For/ForEach/ForEachMulti/Switch), `collect`
flattens Local/Static/Assign pairs through the same
nesting, and a fixed-point loop marks every name that may
receive a Dyn value (NIL, decimal-profile float stores and
var +/-/* float forms, an index into a dynamic array, a
Dyn variable, a DBF field read or arithmetic over one, a
call whose signature returns Dyn with Len/Eval/hb_memcheck
exempt, plus the integer-origin float-call widening).
Splitting any stage out would thread the two name sets and
the pair list through a new signature for no gain.

## Move

The 80 body lines moved verbatim modulo a uniform
four-space dedent to new `src/prescan_dyn_dispatch.rs`
(160 lines with header):
`pub(crate) fn prescan_dyn_dispatch(...)` with the
original signature. Zero exempt lines: no blank lines, no
column-0 lines, no backslash-ending lines, no odd-quote
lines, no raw or multiline string literals. Inverse check
in move276.py 0 of 80 different before writing. `hbc.rs`
keeps the `prescan_dyn` wrapper (signature intact, one
delegating line), so the `real_main_pass1` call line
resolves exactly as before. No return/continue; the one
`break` leaves the fixed-point loop inside the helper.
`mod prescan_dyn_dispatch;` after
`mod foreach_lv_readonly_dispatch;`. hbc.rs
11,734 -> 11,656 (-78 net); prescan_dyn 82 -> 3.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references. The only side effect is
reading the `DECIMAL_LOCAL_PROFILE` thread-local, on the
same static via `super::`, exactly as often and in the
same short-circuit order as before. The `may_be_dyn`
closure captures only `sigs` and locals of the span. Free
names via `super::`: types `Expr`, `Func`, `Sig`, `Stmt`,
`Ty`; fns `has_dbf_read`, `is_builtin`; thread-local
`DECIMAL_LOCAL_PROFILE`. Header carries no hbc.rs line
numbers.

## Verification

- Coverage probes: 1,377 (14 new p276 + 1,363 controls),
  PASS before and after in both modes, logs
  byte-identical (probe output trees identical excluding
  .bin/.exe/.stdout). New live both modes, exercising the
  span: reverse-order NIL fixpoint chain; Dyn parameter
  propagation; dynamic-array element and Index2 widening;
  nested-literal array; Switch/While/For/ForEach/If
  collect nesting; STATIC {} scan; decimal float store and
  var+float form; integer-origin Val/Seconds float-call
  widening; Dyn-returning call propagation; Len exemption;
  reject: element of an unpinned {} array. Exact raw
  stdout with Chr(92) escapes.
- Assembler gate: 1,964 programs (1,950 + 14 new), 0
  differences both modes (1,380 .s instrument, 1,390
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
  ~/workspace/hr-gate276/. On bfe6bb1 uncommitted:
  7 modified + 51 modules + 51 notes (109 git status).

## Next candidate

`borrow_stmts_ok` 77 whole-body (body 75, recursion
through the wrapper from its If/While/For/ForEach/
ForEachMulti arms, one external call line, early return);
then real_main 393 non-self-referential span;
check_stmts 935 enum-observe pending; emit_asm_inner
3,357 large remaining span.
