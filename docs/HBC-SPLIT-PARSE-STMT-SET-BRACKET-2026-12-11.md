# HBC split, round 246 (2026-12-11): parse_stmt_set_bracket

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 245: `parse_stmts` 962, generic
Ident arm 747 (terminators 12, altd 8, quit 11, cls 8, SET
169, bracket assignment 192, mutating-builtin dispatch,
colon send 46, QOut 30, AEval 118, bare call 52,
inc/dec/op=/assign tail 95), `type_expr` 3,302,
`real_main` 393, `check_stmts` 935 still blocked by its
post-match observe. The contiguous SET + bracket-assignment
blocks (361 lines with conditions and closing braces) are
the clean tramo.

## Move

Two dispatches, not one combined fn: each condition line
and closing brace stays verbatim in the caller in its
original position and order (SET first, bracket second,
between cls and the mutating-builtin dispatch), each caller
block gains only dispatch + its own `continue`, so
statement-form order and fall-through when a condition
fails are unchanged by construction; a single fn holding
both conditions would have needed a handled/not-handled
signal to preserve fall-through to colon send. SET body
(167 lines, L1502-L1668) and bracket body (190 lines,
L1671-L1860) moved verbatim modulo 16-space dedent to new
`src/parse_stmt_set_bracket.rs` (436 lines with header):
`pub(crate) fn parse_stmt_set(toks: &Vec<Tok>, n: usize,
i: &mut usize, out: &mut Vec<Stmt>) -> Result<(), String>`
(SET uses neither `id` nor outer `depth` nor `lines`) and
`pub(crate) fn parse_stmt_bracket_assign(id: String, toks:
&Vec<Tok>, n: usize, i: &mut usize, out: &mut Vec<Stmt>)
-> Result<(), String>` (`id` by value: the span moves it
into ArrSet/ArrSet2/3/4; caller continues right after the
dispatch, so later arm code is reachable only unmoved; its
`depth` is its own bracket counter). `mod
parse_stmt_set_bracket;` after `mod
parse_stmt_builtin_mutate;`. hbc.rs 18,293 -> 17,941
(-352 net); parse_stmts 962 -> 609 (L1280-L1888); Ident
arm 747 -> 395.

Audit: no blank lines, no multiline-string continuations
(min indent 20, 0 odd-quote lines in both spans); inverse
check in move246.py 0 lines different in both spans before
writing. SET 10 `return`, all `return Err`, 0 break, 11
continues (9 standalone after `*i += 1;`, 2 inline
`*i+=1;continue;`); bracket 9 `return`, all `return Err`,
7 breaks inside its own bracket scans / chained-target
while verbatim, 8 continues (7 standalone, 1 inline).
Every continue follows the `*i` advance and targets the
parse_stmts while loop, becoming `return Ok(());` —
equivalent because the caller continues right after the
dispatch returns Ok and nothing else follows inside either
if-block. Those 19 tokens are the only rewrites; braces
53/53 and 56/56; no trailing `Ok(())` needed (SET ends in
final `return Err`, bracket in final rewritten continue).
Thread-locals FILE_PATH_LINE and SET_CONSOLE_LINE touched
in SET span via `super::` (same statics). Closures capture
only parameters / in-span bindings. Free names via
`super::`: check_ident, parse_expr_tokens, Expr, Stmt,
Tok, FILE_PATH_LINE, SET_CONSOLE_LINE.

## Verification

- Coverage probes: 871 (14 new p246 + 857 controls), PASS
  before and after in both modes, logs byte-identical.
  New live: SET DECIMALS/FIXED, SET DATE/CENTURY/EPOCH/
  FORMAT, SET TALK/ECHO/UI switches, SET PATH/DEFAULT,
  bracket plain + literal inc/dec, comma 2/3 levels,
  nested bracket 2/3/4 levels, op= + chained ArrSet;
  exact raw stdout with Chr(92) escapes. 6 rejects inside
  the blocks (SET PRINTER, SET TALK MAYBE, SET DATE bad
  word, SET EPOCH out of range, `a[i]` without assign,
  >4 comma levels).
- Assembler gate: 1,458 programs, 0 differences both modes
  (1,127 .s instrument, 1,129 normal; absent both sides =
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
  ~/workspace/hr-gate246/. On bfe6bb1 uncommitted: 7
  modified + 21 modules + 21 notes (49 git status).

Next: Ident arm 395 remaining — colon-send 46 + QOut 30 +
AEval 118 + bare call 52 + tail 95 contiguous (341), or
AEval+bare+tail 265, else type_expr 3,302 / real_main
393; check_stmts 935 still blocked by post-match observe.
