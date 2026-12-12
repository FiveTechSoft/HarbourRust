# HBC split, round 242 (2026-12-11): parse_stmt_go_to_delete

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 241: `parse_stmts` 1,745
(L1275-L3019), `type_expr` 3,302, `real_main` 393,
`check_stmts` 935 still blocked by its post-match observe.
In `parse_stmts` the next arm cluster measured go..memvar
302 (L1385-L1686). The smaller contiguous sub-cluster
go..delete/recall (203 lines, L1385-L1587) is the preferred
separable tramo: fourteen guarded Ident arms, each guard
reproduced verbatim in its own replacement arm dispatching
one fn (rounds 239-241 precedent), free locals only the
`parse_stmts` parameters `lines`/`i`/`out`/`depth` plus
per-line `n` (Copy) and `toks` (`&Vec<Tok>` borrowed from
`lines`, same dispatcher signature; shared borrows for
`lines`/`toks`, mutable `i`/`out`), no products beyond the
`out` pushes and `i` advances the arms already make.
replace, the alias->field assignment and memvar stay for a
later round.

## Move

The fourteen arms (203 lines, L1385-L1587, no blank lines:
GO/GOTO TOP/BOTTOM/`<expr>`; SKIP [`<expr>`]; inert REQUEST
of an allowlisted RDD/GT name; SET INDEX TO [file]; SET
ORDER TO `<expr>`; INDEX ON `<field>` TO `<file>`
[DESCENDING] and the TAG form; SEEK `<expr>` [SOFTSEEK];
CLOSE; CLOSE `<alias>`; CLOSE DATABASES/ALL;
COUNT/SUM/LOCATE/CONTINUE via `dbf_scan_expand`; SELECT
`<n>`/`<alias>`/`(<expr>)`; APPEND BLANK; DELETE/RECALL
[RECORD `<n>`]) moved verbatim modulo a 4-space dedent to
new `src/parse_stmt_go_to_delete.rs` (305 lines with
header), `pub(crate) fn`, free names via `super::`. No
multiline-string continuation lines (0 odd-quote lines,
min indent 12), so every line dedents cleanly. Fourteen
replacement arms (57 lines, L1385-L1441) preserve match
order and every guard exactly: each reproduces its own
`Tok::Ident(id)` guard verbatim in its own position (the
request and select guards span three lines, eleven span
two, close-bare spans one) before dispatching to the same
fn — an or-pattern would apply one guard to the whole arm,
so it is not used. `mod parse_stmt_go_to_delete;` at L218.
The extracted match closes with a wildcard `unreachable!`
arm (round-226 precedent); every guard is checked in both
places, so no other Ident reaches it.

Audit: 13 `return`, all `return Err` (propagated by `?` in
all fourteen replacement arms, same Err leaves
`parse_stmts`); 0 break; 17 standalone continues, every
one targeting the `parse_stmts` while loop (each arm
finishing after advancing `i`; the two index-on continues
keep their trailing comments) and becoming `return
Ok(());` — equivalent because nothing follows the match
inside that loop, so falling out of the replacement arm
reaches the next iteration exactly as `continue` did.
Those 17 tokens are the only rewritten tokens in the span;
braces 70/70; one thread-local access (`DYN_SEND_LINUX`,
read in the index-on arm for field-name casing) unchanged,
the thread-local stays defined in hbc.rs; closures capture
only arm parameters/locals (guard closures capture
`toks`/`n` by reference; the request allowlist and
close/delete word-list closures and the index-on `rsplit`
closure capture nothing beyond their parameters). Free
names: types Expr, Stmt, Tok; fns dbf_scan_expand,
parse_expr_tokens, parse_stmts; thread-local
DYN_SEND_LINUX. Five of the six dispatcher parameters are
used; `lines` is not (the close-alias and count arms
reparse synthesized statements, not the input lines), so
it is `_lines` to keep the dispatcher signature. Every
arm returns, so the match is the fn's tail expression
with no trailing `Ok(())` (it would be unreachable; the
first build showed that plus the unused `lines` as the
only two new warnings, 11 vs 9, both fixed structurally
and the rebuild is back to 9). The inverse check
(re-indent + un-rewrite) compares 0 lines different before
writing.

hbc.rs 19,072 -> 18,927 (-145 net); `parse_stmts` now
L1276-L2874 (1,599 lines).

## Verification (gate in ~/workspace/hr-gate242/)

- Build release (cargo from ~/.cargo/bin, full touch):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 821 = 14 new p242 (go, skip-request,
  setindex-order, indexon, seek-close, count-scan,
  select-append, delete-recall, reject-go-to,
  reject-skip-alias, reject-setorder-tag,
  reject-index-computed, reject-seek-last,
  reject-delete-all; markers are the exact raw stdout
  with 242-specific strings including Chr(92) backslashes
  — dead-code GO TOP/GOTO BOTTOM/GO n/GOTO -1, SKIP forms
  with live REQUEST, SET INDEX TO bare/file/string and
  SET ORDER TO, INDEX ON TO/DESCENDING/TAG, SEEK/SOFTSEEK
  and CLOSE/CLOSE alias/CLOSE DATABASES/CLOSE ALL,
  COUNT/SUM/LOCATE/CONTINUE, SELECT n/alias/(expr) and
  APPEND BLANK, DELETE/RECALL and RECORD forms — measured
  on the before binary, mode-stable; the six reject
  probes are rejected inside the arms) + 807 controls.
  PASS before and after, both modes, logs byte-identical.
- Assembler gate: 1,408 programs (1,394 + 14 new),
  0 differences in both modes (1,102 with .s instrument,
  1,104 normal; .s absent on both sides counts identical,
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
  gen/linux-full-{instrument,normal}-r242.

## Next

`parse_stmts` 1,599 (L1276-L2874): next arm cluster
replace..dbcreate 205 (L1443-L1647: replace, alias->field
assignment, memvar, dbcreate — four guarded Ident arms,
then the generic Ident arm at L1648), else `type_expr`
3,302 builtin-if runs, or `real_main` 393 byref prescan
(~75) / CLI+preprocess (~220); `check_stmts` 935 stays
blocked by its post-match observe.
