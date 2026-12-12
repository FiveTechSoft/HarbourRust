# HBC split, round 266 (2026-12-12): parse_units_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 265: `parse_units` 245 lines
(body 243, three call lines, all in hbc.rs itself — the
`#[cfg(test)] parse` wrapper and the two `real_main`
calls — and no recursion inside the span),
`layout_locals` 240 (twelve recursive calls inside the
span plus one call line in cg_func_dispatch), `real_main`
393, `check_stmts` 935. Candidates studied: (1)
`parse_units` whole body, inputs `src`/`single_unit` ->
`Result<Prog, String>`, thread-local writes/reads
AMP_MEMVARS, AMP_STRINGS, CASE_CHR_SITE,
CURDIR_LINUX_NATIVE, DIRMAKE_USED, DYNPLUS_NODES,
FD1_FLOATY, FD2_FLOAT_VARS, FD2_FOR_VARS, FILE_PATH_LINE,
FILE_USED, FOR_INLINE_BLOCKS, INKEY_USED, LIT_ORIGIN,
MACRO_CONTEXT, MAIN_ARGS_USED, MAIN_DELIVERS,
MAIN_PCOUNT_ARGS, MODULE_SCALAR_GETTERS, QUIT_USED,
SCOPES, SET_CONSOLE_LINE, STATIC_FN_IDX,
STR_ORIGIN_USED, SYNTH_MAIN, VARIADIC_HEADERS; (2)
`layout_locals` is a whole-body candidate of the same
kind but smaller, its recursion resolving to the wrapper;
(3) `real_main` still needs a non-self-referential span
(`pos` borrows `args`/`default_output`); (4)
`check_stmts` still needs the enum-observe design for
its post-match observe. Chosen: the whole `parse_units`
body, one self-contained unit-parse unit (thread-local
reset block, tokenization with the NOTE rule,
atsay/setcolor/class_var desugars, ordered file-scope
dispatch to the already-extracted arm helpers, EXTERNAL
Chr / class-only / no-main synthetic-Main rules, REQUEST
allowlist, module-static binding, scalar-accessor scan,
macro-text rejection, bare-block/string-array passes);
splitting the ordered dispatch would scatter the
disambiguation ordering contract across files.

## Move

The 243 body lines moved verbatim modulo a uniform
four-space dedent to new `src/parse_units_dispatch.rs`
(365 lines with header): `pub(crate) fn
parse_units_dispatch(src: &str, single_unit: bool) ->
Result<Prog, String>`. One line exempt from the dedent:
a single blank line, kept byte-exact; no column-0 lines,
no backslash-ending lines, no odd-quote lines, no raw or
multiline string literals. Inverse check in move266.py
0 of 243 different before writing. `hbc.rs` keeps the
3-line `parse_units` wrapper with its signature intact,
delegating in one line, so all three call lines resolve
exactly as before. `mod parse_units_dispatch;` after
`mod parse_stmts_dispatch;`. hbc.rs 13,042 -> 12,801
(-241 net); parse_units 245 -> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
passing the same reference and the Copy `single_unit`.
The 13 returns and 8 continues keep their targets (the
helper's own return and its while/for loops, the same
shapes as the original fn); no break. Side effects are
the same thread-local writes/reads listed above, each
exactly as before inside the helper. Free names via
`super::`: types ClassDecl, Expr, Func, MethodDef, Prog,
Stmt, Tok, Ty; fns bare_block_locals, fd1_floaty,
fd2_scan_float_assigns, str_array_locals,
visit_stmts_ref; modules atsay, class_body,
class_header, class_var, file_decls, function_body,
implicit_main, lit_origin_names, method_body,
method_header, module_static, setcolor, static_decl,
static_eval, tokenizer; const RTL_HB_NAMES; the 26
thread-locals. Closures capture only span locals.
Header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,229 (12 new p266 + 1,217 controls),
  PASS before and after in both modes, logs
  byte-identical. New live both modes: file-scope
  MEMVAR/REQUEST (local function and DBFCDX)/NOTE with
  implicit main, INIT FUNCTION + STATIC FUNCTION + PROC
  Main with body NOTE, CREATE CLASS with external METHOD
  constructor/getter, no-main first-function entry,
  class-only unit (synthetic Main, no output), module
  STATIC scalar. New rejects both modes: duplicate
  class, method for unknown class, no functions found,
  unhonorable REQUEST, STATIC first function without
  Main, macro-text string naming a bound local. Exact
  raw stdout with Chr(92) escapes. (A runtime restart
  interrupted the first after-probe run inside
  verify266.sh; state verified intact and the probe
  re-run complete green, logs identical.)
- Assembler gate: 1,816 programs (1,804 + 12 new), 0
  differences both modes (1,259 .s instrument, 1,269
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new module):
  9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate266/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified +
  41 modules + 41 notes (89 git status).

Next: layout_locals 240 whole-body (recursion to the
wrapper), or the real_main 393 non-self-referential span
study; check_stmts 935 still blocked by post-match
observe (enum-observe design).
