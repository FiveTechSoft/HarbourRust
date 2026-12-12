# HBC split, round 243 (2026-12-11): parse_stmt_replace_dbcreate

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 242: `parse_stmts` 1,599
(L1276-L2874), `type_expr` 3,302, `real_main` 393,
`check_stmts` 935 still blocked by its post-match observe.
The candidate replace..dbcreate cluster measured exactly
205 lines (L1443-L1647: replace, alias->field assignment,
memvar, dbcreate — four guarded Ident arms, then the
generic Ident arm at L1648, whose order is untouched), a
clean separable tramo by the rounds 239-242 precedent:
each guard reproduced verbatim in its own replacement arm
dispatching one fn, free locals only the `parse_stmts`
parameters plus per-line `n`/`toks`, no products beyond
the `out` pushes, `i` advances and thread-local writes
the arms already make.

## Move

The four arms (205 lines, L1443-L1647, no blank lines:
REPLACE field/alias->field/FIELD->/_FIELD-> WITH expr,
multi-field split at top-level commas; alias->name :=
expr field store, `m->`/`memvar->` excluded by the guard;
bare MEMVAR declaration with the E0004 executable-statement
check; literal dbCreate(cFile, aStruct) with C/N/D/L/=/M
rows, variable/concatenated paths and the memo paired-file
form) moved verbatim modulo a 4-space dedent to new
`src/parse_stmt_replace_dbcreate.rs` (300 lines with
header), `pub(crate) fn`, free names via `super::`. No
multiline-string continuation lines (0 odd-quote lines,
min indent 12), so every line dedents cleanly; the nested
`path_shape` fn and the `push_e`/`chr`/`dt` closures move
verbatim inside the dbcreate arm. Four replacement arms
(15 lines, L1444-L1458) preserve match order and every
guard exactly: each reproduces its own `Tok::Ident(id)`
guard verbatim in its own position (alias->field spans
three lines, memvar two, replace and dbcreate one each)
before dispatching to the same fn — an or-pattern would
apply one guard to the whole arm, so it is not used.
`mod parse_stmt_replace_dbcreate;` at L219. The extracted
match closes with a wildcard `unreachable!` arm
(round-226 precedent); every guard is checked in both
places, so no other Ident reaches it.

Audit: 22 `return`, all `return Err` (propagated by `?`
in all four replacement arms, same Err leaves
`parse_stmts`); 0 break; 3 standalone continues
(replace, alias->field, dbcreate memo path keeping its
trailing comment), every one targeting the `parse_stmts`
while loop (each finishing after advancing `i`) and
becoming `return Ok(());` — equivalent because nothing
follows the match inside that loop, so falling out of
the replacement arm reaches the next iteration exactly
as `continue` did. Those 3 tokens are the only rewritten
tokens in the span; braces 110/110. Unlike rounds
239-242, the memvar arm and the non-memo dbcreate path
fall out of the match, so the fn ends with a trailing
`Ok(())` after the match (reachable, no new warning;
build stays at 9 warnings first try). Thread-locals:
`MACRO_CONTEXT` set and `PARSE_MEMVARS`/`AMP_MEMVARS`
inserted into by the memvar arm, unchanged, all defined
in hbc.rs. Closures capture only arm parameters/locals
(scope-word and field-name closures capture nothing
beyond their parameters; thread-local closures capture
the memvar name by reference; dbcreate
`push_e`/`chr`/`dt`/`rsplit` closures capture nothing).
Free names: types Expr, Stmt, Tok; fns parse_expr_tokens,
check_global_ident; module tok_shape; thread-locals
MACRO_CONTEXT, PARSE_MEMVARS, AMP_MEMVARS. Four of the
six dispatcher parameters are used; `lines` is not and
the memvar arm shadows `depth` with its own
bracket-depth counter, so both are `_lines`/`_depth` to
keep the dispatcher signature. The inverse check
(re-indent + un-rewrite) compares 0 lines different
before writing.

hbc.rs 18,927 -> 18,738 (-189 net); `parse_stmts` now
L1277-L2685 (1,409 lines).

## Verification (gate in ~/workspace/hr-gate243/)

- Build release (cargo from ~/.cargo/bin, full touch):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 833 = 12 new p243 (replace,
  alias-field, memvar, dbcreate, dbcreate-memo-path,
  reject-replace-scope, reject-replace-nowith,
  reject-memvar-after, reject-memvar-malformed,
  reject-dbcreate-type, reject-dbcreate-path,
  reject-dbcreate-memo; markers are the exact raw stdout
  with 243-specific strings including Chr(92) backslashes
  — dead-code REPLACE multi-field/alias->/FIELD->/
  _FIELD-> WITH, alias->/FIELD->/_FIELD-> stores, live
  MEMVAR + PRIVATE use, dead-code dbCreate C/N/D/L and
  wide-C rows, memo/stamp rows with variable and
  concatenated paths — measured on the before binary,
  mode-stable; the seven reject probes are rejected
  inside the arms) + 821 controls. PASS before and
  after, both modes, logs byte-identical.
- Assembler gate: 1,420 programs (1,408 + 12 new),
  0 differences in both modes (1,107 with .s instrument,
  1,109 normal; .s absent on both sides counts identical,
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
  gen/linux-full-{instrument,normal}-r243.

## Next

`parse_stmts` 1,409 (L1277-L2685): the generic Ident arm
alone is 1,058 lines (L1459-L2516, needs sub-cluster
slicing inside the arm, not arm extraction); the tail
cluster KwPrivate/KwPublic..KwSelfTok is 164 lines
(L2517-L2680, eight arms, then the `t =>` fallback),
the next clean arm cluster; else `type_expr` 3,302
builtin-if runs, or `real_main` 393 byref prescan (~75)
/ CLI+preprocess (~220); `check_stmts` 935 stays blocked
by its post-match observe.
