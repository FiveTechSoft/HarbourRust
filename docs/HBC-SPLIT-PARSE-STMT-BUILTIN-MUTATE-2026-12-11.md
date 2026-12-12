# HBC split, round 245 (2026-12-11): parse_stmt_builtin_mutate

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 244: `parse_stmts` 1,273
(L1278-L2550), generic Ident arm 1,058 (L1460-L2517),
`type_expr` 3,302, `real_main` 393, `check_stmts` 935
still blocked by its post-match observe. Intra-arm study:
the Ident arm is a flat sequence of if-blocks by statement
form, each ending in `continue` or `return Err` and falling
through to the next when its condition fails — terminators
(12), altd/ctinit/ctexit (8), quit (11), cls (8), SET
(169), bracket assignment (192), mutating builtins (315),
colon send (46), QOut (30), AEval (118), bare call (52),
inc/dec/op=/assign tail (95). The mutating-builtin block
(L1861-L2175) is the clean 200-450 tramo: one condition,
clear free locals, no products beyond the `out` pushes and
`i` advances it already makes, every exit a `continue`
after `*i += 1` or a `return Err`.

## Move

The block body (313 lines, L1862-L2174, no blank lines:
hb_HClear, hb_HCopy with start/count, AIns/ADel/AFill,
hb_HSet, and the shared head/value split for AAdd/ASize
plain/`a[i]`/`a[i][j]`/`a[i][j][k]` onto the
AAddSub/ASizeSub families and hb_HDel/hb_HDelAt/hb_HFill/
hb_HMerge/hb_HSetCaseMatch, hash variable only) moved
verbatim modulo a 16-space dedent to new
`src/parse_stmt_builtin_mutate.rs` (390 lines with header),
`pub(crate) fn parse_stmt_builtin_mutate(id: &str, toks:
&Vec<Tok>, n: usize, i: &mut usize, out: &mut Vec<Stmt>)
-> Result<(), String>`, free names via `super::`
(check_ident, is_builtin, parse_expr_tokens, Expr, Stmt,
Tok). No multiline-string continuation lines (0 odd-quote
lines, min indent 20), so every line dedents cleanly. The
condition line (thirteen is_builtin names, toks.len() >= 4,
LParen second, RParen last) and the closing brace stay
verbatim in the caller in the same position, between the
bracket-assignment and colon-send blocks; the caller gains
only the dispatch plus its own `continue` (2 lines), so
statement-form order and fall-through when the condition
fails are unchanged. `mod parse_stmt_builtin_mutate;` at
L221. hbc.rs 18,603 -> 18,293 (-310 net); parse_stmts
1,273 -> 962 (L1279-L2240); Ident arm 1,058 -> 747
(L1461-L2207).

Audit: 22 `return`, all `return Err` (propagated by `?` at
the single dispatch site, same Err leaves parse_stmts);
3 break, each inside the block's own comma/bracket scans,
moved verbatim; 6 continues, every one standalone and
immediately after `*i += 1`, targeting the parse_stmts
while loop, becoming `return Ok(());` — equivalent because
the caller continues the loop right after the dispatch
returns Ok and nothing else follows inside the if-block.
Those 6 tokens are the only rewritten tokens in the span;
braces 142/142; inverse check in move245.py re-indents,
un-rewrites and compares 0 lines different before writing.
Every path ends in one of those returns or an Err, so no
trailing `Ok(())`. Free locals: `id` (only borrowed/
displayed in the span, passed as &str; `&id` inside is
&&str and coerces at is_builtin/check_ident, tokens
unchanged), `toks`, `n` (Copy), `i`/`out` mutable.
`lines` and outer `depth` unused (span shadows depth with
its own bracket counter), not passed. No thread-locals
touched; the one closure captures nothing beyond its
parameter.

## Verification

- Coverage probes: 857 (12 new p245 + 845 controls), PASS
  before and after in both modes, logs byte-identical.
  New: live AAdd/ASize plain + subscript, AIns/ADel/AFill,
  hb_HSet+hb_HClear, hb_HCopy+hb_HMerge,
  hb_HDel+hb_HFill+hb_HDelAt, hb_HSetCaseMatch, exact raw
  stdout with Chr(92) escapes; 6 rejects inside the block
  (hb_HClear two args, AAdd(1,2), hb_HSet two args, AFill
  one arg, hb_HCopy self-copy, hb_HDel subscript).
- Assembler gate: 1,444 programs, 0 differences both modes
  (1,119 .s instrument, 1,121 normal; absent both sides =
  identical, .bin/.exe/.stdout excluded).
- Build release (full touch): 9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions; template multiset
  identical before/after (539 / 1,547).
- Manifests: instrument 2010/2010 (header instrument=true,
  results.tsv 2,015 lines), normal 2009/2010 (header
  instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate245/. On bfe6bb1 uncommitted: 7
  modified + 20 modules + 20 notes (47 git status).

Next: Ident arm 747 remaining — SET block 169 + bracket
assignment 192 contiguous (361) or AEval+bare-call+tail
cluster, else type_expr 3,302 / real_main 393;
check_stmts 935 still blocked by post-match observe.
