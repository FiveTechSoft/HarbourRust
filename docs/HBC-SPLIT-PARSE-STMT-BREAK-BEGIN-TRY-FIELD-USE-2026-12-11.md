# HBC split, round 241 (2026-12-11): parse_stmt_break_begin_try_field_use

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 240: `parse_stmts` 1,952
(L1274-L3225), `type_expr` 3,302, `real_main` 393,
`check_stmts` 935 still blocked by its post-match observe.
In `parse_stmts` the next arm clusters measured:
break..use 227 (L1364-L1590: break x2, begin, try, field,
use — all guarded Ident arms), go..memvar 302. The
break..use cluster is the preferred separable tramo: six
guarded Ident arms, each guard reproduced verbatim in its
own replacement arm dispatching one fn (round-240 `do`
precedent), free locals only the `parse_stmts` parameters
`lines`/`i`/`out`/`depth` plus per-line `n` (Copy) and
`toks` (`&Vec<Tok>` borrowed from `lines`, same dispatcher
signature as rounds 239/240; shared borrows for
`lines`/`toks`, mutable `i`/`out`), no products beyond the
`out` pushes and `i` advances the arms already make.

## Move

The six arms (227 lines, L1364-L1590, no blank lines:
Break(value); bare/command BREAK; BEGIN SEQUENCE
[WITH {|x| Break(x)}] / RECOVER [USING var] / END with
PLAIN_SEQ marking; TRY / CATCH [var] / FINALLY / END;
FIELD name list [IN alias] into dbffielddecl markers;
bare USE and USE file with ALIAS/NEW/SHARED/EXCLUSIVE/
READONLY/INDEX clauses into dbusearea/ordlistadd) moved
verbatim modulo a 4-space dedent to new
`src/parse_stmt_break_begin_try_field_use.rs` (317 lines
with header), `pub(crate) fn`, free names via `super::`.
No multiline-string continuation lines (0 odd-quote lines,
min indent 12), so every line dedents cleanly. Six
replacement arms (20 lines, L1364-L1383) preserve match
order and every guard exactly: each reproduces its own
`Tok::Ident(id)` guard verbatim in its own position (the
second break guard and the use guard span two lines,
reproduced as two lines) before dispatching to the same
fn — an or-pattern would apply one guard to the whole
arm, so it is not used, and the two break arms keep their
relative order. `mod parse_stmt_break_begin_try_field_use;`
at L217. The extracted match closes with a wildcard
`unreachable!` arm (round-226 precedent); every guard is
checked in both places, so no other Ident reaches it.

Audit: 17 `return`, all `return Err` (propagated by `?` in
all six replacement arms, same Err leaves `parse_stmts`);
0 break; 4 continues — one inline continue inside the
FIELD name-list loop stays verbatim, and the three
standalone continues target the `parse_stmts` while loop
(FIELD finishing, bare USE, USE finishing) and become
`return Ok(());` — equivalent because nothing follows the
match inside that loop, so falling out of the replacement
arm reaches the next iteration exactly as `continue` did.
Those three tokens are the only rewritten tokens in the
span; braces 92/92; 5 thread-local accesses
(`AMP_MEMVARS` x3, `PARSE_MEMVARS` x2) unchanged,
thread-locals stay defined in hbc.rs; closures capture
only arm parameters/locals. Free names: types Expr, Stmt,
Tok; fns check_ident, parse_expr_tokens, parse_stmts;
constant PLAIN_SEQ; thread-locals AMP_MEMVARS,
PARSE_MEMVARS. The inverse check (re-indent + un-rewrite)
compares 0 lines different before writing.

hbc.rs 19,278 -> 19,072 (-206 net); `parse_stmts` now
L1275-L3019 (1,745 lines).

## Verification (gate in ~/workspace/hr-gate241/)

- Build release (cargo from ~/.cargo/bin, full touch):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 807 = 12 new p241 (breakparen,
  beginseq, beginwith, tryfinally, field, use,
  reject-beginwith, reject-beginend, reject-trybare,
  reject-tryend, reject-field, reject-use; markers are
  the exact raw stdout with 241-specific strings
  including Chr(92) backslashes — Break(value) caught,
  BEGIN SEQUENCE BREAK expr / bare BREAK / RECOVER USING
  / plain sequence, WITH {|x| Break(x)}, TRY/FINALLY and
  TRY/CATCH/FINALLY, FIELD list IN alias, bare USE plus
  dead-code USE clauses — measured on the before binary,
  mode-stable; the six reject probes are rejected inside
  the arms) + 795 controls. PASS before and after, both
  modes, logs byte-identical.
- Assembler gate: 1,394 programs (1,382 + 12 new),
  0 differences in both modes (1,094 with .s instrument,
  1,096 normal; .s absent on both sides counts identical,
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
  gen/linux-full-{instrument,normal}-r241.

## Next

`parse_stmts` 1,745 (L1275-L3019): next arm cluster
go..memvar 302 (L1385-L1686, many guarded Ident arms,
outer-loop continues; a smaller sub-cluster such as
go..close is possible), else `type_expr` 3,302 builtin-if
runs, or `real_main` 393 byref prescan (~75) /
CLI+preprocess (~220); `check_stmts` 935 stays blocked by
its post-match observe.
