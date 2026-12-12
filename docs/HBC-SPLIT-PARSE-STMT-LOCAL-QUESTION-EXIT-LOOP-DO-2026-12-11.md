# HBC split, round 240 (2026-12-11): parse_stmt_local_question_exit_loop_do

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 239: `parse_stmts` 2,163
(L1273-L3435), `type_expr` 3,302, `real_main` 393,
`check_stmts` 935 still blocked by its post-match observe.
In `parse_stmts` the next arm clusters measured:
KwLocal..do 217 (KwLocal, Question, QuestionQ, KwExit,
KwLoop, guarded Ident "do"), do..use ~330 (guarded Ident
arms), go..memvar 302. The KwLocal..do cluster is the
preferred separable tramo: five consecutive unguarded arms
plus the do arm with its single Ident guard, free locals
only the `parse_stmts` parameters `lines`/`i`/`out`/`depth`
plus per-line `n` (Copy) and `toks` (`&Vec<Tok>` borrowed
from `lines`, same dispatcher signature as round 239;
shared borrows for `lines`/`toks`, mutable `i`/`out`), no
products beyond the `out` pushes and `i` advances the arms
already make (KwLocal shadows `depth` with its own nesting
counter, verbatim).

## Move

The six arms (217 lines, L1357-L1573, no blank lines:
LOCAL multi-declaration with NIL slots, array declarations
and SCAN_ST recording; ? / ?? print lists; EXIT/LOOP
expression rejection; DO WHILE, DO CASE/CASE/OTHERWISE/
ENDCASE-or-END folding, DO name [WITH args]) moved
verbatim modulo a 4-space dedent to new
`src/parse_stmt_local_question_exit_loop_do.rs` (303 lines
with header), `pub(crate) fn`, free names via `super::`.
No multiline-string continuation lines (0 odd-quote lines,
min indent 12), so every line dedents cleanly. Two
replacement arms preserve match order and the guard
exactly: one or-pattern arm where KwLocal stood (L1358)
dispatches the five unguarded tokens (consecutive arms, no
intervening guard, so consolidating changes no match), and
a second arm in the do arm's own position (L1361)
reproduces `Tok::Ident(id) if id.eq_ignore_ascii_case("do")`
verbatim before dispatching to the same fn — an or-pattern
mixing the guarded Ident binding with the unguarded tokens
would apply the guard to the whole arm, so it is not used.
`mod parse_stmt_local_question_exit_loop_do;` at L216. The
extracted match closes with a wildcard `unreachable!` arm
(round-226 precedent); the do guard is checked in both
places, so no other Ident reaches it.

Audit: 17 `return`, all `return Err` (propagated by `?` in
both replacement arms, same Err leaves `parse_stmts`);
0 break; 1 continue targets the `parse_stmts` while loop
(DO CASE finishing L1541, after extending `out`) and
becomes `return Ok(());` — equivalent because nothing
follows the match inside that loop, so falling out of the
replacement arm reaches the next iteration exactly as
`continue` did. That token is the only rewritten token in
the span; braces 79/79; 1 thread-local access (`SCAN_ST`)
unchanged, thread-locals stay defined in hbc.rs; closures
capture only arm parameters/locals (the SCAN_ST closure
captures the declared id by reference). Free names: types
Expr, Stmt, Tok; fns check_ident, check_global_ident,
parse_expr_tokens, parse_stmts; module tok_shape; constant
INTERNAL_DECL_ARRAY; thread-local SCAN_ST. The inverse
check (re-indent + un-rewrite) compares 0 lines different
before writing.

hbc.rs 19,488 -> 19,278 (-210 net); `parse_stmts` now
L1274-L3225 (1,952 lines).

## Verification (gate in ~/workspace/hr-gate240/)

- Build release (cargo from ~/.cargo/bin, full touch):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 795 = 12 new p240 (local, question,
  exitloop, dowhile, docall, docase, reject-local,
  reject-exit, reject-loop, reject-do, reject-docase,
  reject-dowhile; markers are the exact raw stdout with
  240-specific strings including a Chr(92) backslash —
  LOCAL multi-decl with NIL slot and array declaration,
  bare ? plus ?/?? lists, EXIT/LOOP in WHILE, DO WHILE,
  DO name WITH args, DO CASE match + OTHERWISE/END (the
  continue path) — measured on the before binary,
  mode-stable; the six reject probes are rejected inside
  the arms) + 783 controls. PASS before and after, both
  modes, logs byte-identical.
- Assembler gate: 1,382 programs (1,370 + 12 new),
  0 differences in both modes (1,088 with .s instrument,
  1,090 normal; .s absent on both sides counts identical,
  .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions; template multiset
  identical before/after (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (instrument=false, only
  t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r240.

## Next

`parse_stmts` 1,952 (L1274-L3225): next arm clusters
break..use 227 (L1364-L1590: break x2, begin, try, field,
use — all guarded Ident arms, each guard reproduced
verbatim in its own replacement arm dispatching one fn)
or go..memvar 302 (L1591-L1892, many guarded Ident arms,
outer-loop continues), else `type_expr` 3,302 builtin-if
runs, or `real_main` 393 byref prescan (~75) /
CLI+preprocess (~220); `check_stmts` 935 stays blocked by
its post-match observe.
