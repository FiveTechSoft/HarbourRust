# HBC split, round 247 (2026-12-11): parse_stmt_ident_tail

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 246: `parse_stmts` 609, generic
Ident arm 395 by the round-246 count (394 lines from its
pattern line through its closing brace: terminators/altd/
quit/cls about 39, SET/bracket/builtin dispatches, colon
send 46, QOut 30, AEval 118, bare call 52, inc/dec/op=/
assign tail 95), `type_expr` 3,302, `real_main` 393,
`check_stmts` 935 still blocked by its post-match observe.
The contiguous colon-send..tail span (341 lines) is the
clean tramo, taken whole rather than AEval+bare+tail (265)
alone.

## Move

One fn, not five dispatches: the blocks fall through into
each other (a short colon line falls to the tail's final
assignment error, a bare-call shape that does not parse as
a call falls to the inc/dec/op=/assign forms, the final
assignment is unconditional), so splitting them would need
a handled/not-handled signal per block; one fn holding the
whole span preserves every internal fall-through by
construction. Span L1514-L1854 moved verbatim modulo
12-space dedent to new `src/parse_stmt_ident_tail.rs`
(439 lines with header): `pub(crate) fn
parse_stmt_ident_tail(id: String, toks: &Vec<Tok>, n:
usize, i: &mut usize, out: &mut Vec<Stmt>, depth: usize)
-> Result<(), String>` (`id` by value: the final
assignment moves it, earlier uses clone/borrow; `depth`
for the THREAD STATIC check and its recursive parse_stmts
call, the scan counters inside shadow it). Caller keeps a
single unconditional dispatch at the span's old position
(L1515, right after the mutating-builtin dispatch) and the
Ident arm ends immediately after it, so no caller
`continue` is needed; `mod parse_stmt_ident_tail;` after
`mod parse_stmt_set_bracket;` (L223). hbc.rs 17,941 ->
17,602 (-339 net); parse_stmts 609 -> 269 (L1281-L1549);
Ident arm 394 -> 54 (L1463-L1516).

Audit: no blank lines, no multiline-string continuations
(min indent 16, only 2 odd-quote lines, both AEval
codeblock-limit comment lines); inverse check in
move247.py 0 lines different of 341 before writing. 9
`return`, all `return Err`; 4 breaks inside their own
scans/for/match verbatim; 12 continues (10 standalone, 2
inline, every one after the `*i` advance) ->
`return Ok(());` — equivalent because the dispatch is the
last thing in the Ident arm, so a rewritten return and the
final assignment's fall-through both reach the arm end and
the while loop iterates, as the original continues and
fall-through did. Those 12 tokens are the only rewrites;
braces 108/108; trailing `Ok(())` needed (final assignment
falls through). Thread-locals INCDEC_LINES,
THREADSTATIC_LINES, LAST_LOCATE, SCAN_ST via `super::`
(same statics). Closures capture only parameters / in-span
bindings. Free names via `super::`: CmpOp, Expr, Stmt,
Tok, check_ident, expr_mentions, is_builtin,
parse_expr_tokens, parse_stmts, visit_expr_mut,
const_array_init, parse_send, and the four thread-locals.

## Verification

- Coverage probes: 888 (17 new p247 + 871 controls), PASS
  before and after in both modes, logs byte-identical.
  New live: colon assign/op=/send-stmt, chained
  `Mk():x :=`, QOut blank + items, AEval bounds, AEval
  literal-array hoist + inline block assign, bare call
  with `@a[1]` byref write-back, inc/dec/op=/`=`/`:=`
  tail, THREAD STATIC counter; exact raw stdout with
  Chr(92) escapes. 9 rejects inside the span (colon
  non-send, colon short fall-through, AEval arity, `%=`,
  `/=`, call-result element/member assignment, identifier
  not assignment, THREAD STATIC inside a block).
- Assembler gate: 1,475 programs (1,458 + 17 new), 0
  differences both modes (1,135 .s instrument, 1,137
  normal; absent both sides = identical, .bin/.exe/.stdout
  excluded).
- Build release (full touch): 9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header instrument=true,
  results.tsv 2,015 lines), normal 2009/2010 (header
  instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate247/. On bfe6bb1 uncommitted: 7
  modified + 22 modules + 22 notes (51 git status).

Next: parse_stmts 269 / Ident arm 54 remaining (early
terminators/altd/quit/cls + three dispatches + tail
dispatch); next tramo type_expr 3,302 (intra-fn slicing)
or real_main 393; check_stmts 935 still blocked by
post-match observe.
