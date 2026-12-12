# HBC split, round 265 (2026-12-12): parse_stmts_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 264: `parse_stmts` 269 lines
(body 267, twenty-one call lines in extracted modules —
function_body, implicit_main, method_body, static_decl and
the parse_stmt_* arm modules — plus one recursive call
inside the span, the STATIC declaration rewrite),
`parse_units` 245, `layout_locals` 240, `real_main` 393,
`check_stmts` 935. Candidates studied: (1) `parse_stmts`
whole body, inputs `lines`/`i`/`out`/`depth` ->
`Result<(), String>`, recursion resolving to the wrapper
via `super::parse_stmts`, thread-local writes/reads
LAST_LOCATE, SCAN_ST, QUIT_USED; (2) `parse_units` /
`layout_locals` are whole-body candidates of the same kind
but smaller (`layout_locals` also recurses, which would
resolve to the wrapper); (3) `real_main` still needs a
non-self-referential span (`pos` borrows `args`/
`default_output`); (4) `check_stmts` still needs the
enum-observe design for its post-match observe. Chosen:
the whole `parse_stmts` body, one self-contained
statement-dispatch unit (depth-0 LAST_LOCATE/SCAN_ST
reset, nesting-depth guard, STATIC and WAIT statement
forms, block-terminator returns/rejects, and the ordered
dispatch match over statement heads to the
already-extracted parse_stmt_* arm helpers); splitting
the ordered guard chain would scatter the disambiguation
ordering contract (specific DBF/ident heads before the
generic Ident arm) across files.

## Move

The 267 body lines moved verbatim modulo a uniform
four-space dedent to new `src/parse_stmts_dispatch.rs`
(373 lines with header): `pub(crate) fn
parse_stmts_dispatch(lines: &[(usize, Vec<Tok>)], i: &mut
usize, out: &mut Vec<Stmt>, depth: usize) -> Result<(),
String>`. No line exempt from the dedent: no blank lines,
no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals; the
multiline match guards are plain code lines whose
relative indentation the uniform dedent preserves.
Inverse check in move265.py 0 of 267 different before
writing. `hbc.rs` keeps the 3-line `parse_stmts` wrapper
with its signature and doc comment intact, delegating in
one line, so all twenty-one external call lines and the
one recursive call inside the span (imported from
`super::`) resolve exactly as before. `mod
parse_stmts_dispatch;` after `mod finalize_trace_dispatch;`.
hbc.rs 13,307 -> 13,042 (-265 net); parse_stmts 269 -> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
passing the same references and the Copy `depth`. The 25
returns and 11 continues keep their targets (the
helper's own return and its while loop, the same shapes
as the original fn); the two break words are string
literals naming the BREAK statement head. Side effects
are the same thread-local writes/reads (LAST_LOCATE,
SCAN_ST, QUIT_USED), each exactly as before inside the
helper. Free names via `super::`: types Expr, Stmt, Tok;
fns is_builtin, parse_expr_tokens, parse_ret_expr,
parse_stmts (the wrapper, for the recursion); modules
const_array_init, parse_stmt_break_begin_try_field_use,
parse_stmt_builtin_mutate, parse_stmt_for_while_switch_if,
parse_stmt_go_to_delete, parse_stmt_ident_tail,
parse_stmt_local_question_exit_loop_do,
parse_stmt_private_to_self, parse_stmt_replace_dbcreate,
parse_stmt_set_bracket, tok_shape; const MAX_DEPTH;
thread-locals LAST_LOCATE, QUIT_USED, SCAN_ST. Closures
capture only span locals. Header carries no hbc.rs line
numbers.

## Verification

- Coverage probes: 1,217 (15 new p265 + 1,202 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: for/while/if/switch/do-case with
  LOOP/EXIT and early returns at depth, STATIC numeric and
  string locals with CLS, PRIVATE/PUBLIC with ++/--,
  bracket assign, AAdd statement, SET DECIMALS, ??/?,
  DBF dispatch (REQUEST, dbCreate, USE, APPEND BLANK,
  REPLACE, INDEX ON, SET INDEX TO, SET ORDER TO, SEEK,
  GO TOP, SKIP, LOCATE FOR, DELETE, RECALL, SELECT,
  CLOSE), BEGIN SEQUENCE/RECOVER and TRY/CATCH/FINALLY,
  ident-tail assign/call with ALTD and QUIT, main-only.
  New rejects both modes: else/enddo/next/endswitch
  without opener, STATIC inside a block, WAIT with a
  non-string argument, unknown statement token, nesting
  deeper than 64. Exact raw stdout with Chr(92) escapes.
  (Study data: a STATIC string local in Main is rejected
  as module STATIC, pre-existing; the probe puts it in a
  helper. `Type()` is not a builtin here; ValType used.)
- Assembler gate: 1,804 programs (1,789 + 15 new), 0
  differences both modes (1,253 .s instrument, 1,263
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new module):
  9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate265/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified +
  40 modules + 40 notes (87 git status).

Next: a whole-body candidate among parse_units 245 /
layout_locals 240, or the real_main 393
non-self-referential span study; check_stmts 935 still
blocked by post-match observe (enum-observe design).
