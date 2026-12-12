# HBC split, round 269 (2026-12-12): cg_expr_inner_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 268: `cg_expr_inner` 141 lines
(body 139, seven call lines: one in hbc.rs in `cg_expr`,
after its min/max pre-pass and before its operr rewrite,
plus six in extracted modules — method_valtype, cg_dispbox,
cg_dyn_send, cg_send twice, cg_seq_set_self — all importing
it via `super::`), `check_block_body_inner` 128 (one call
line in its `check_block_body` wrapper), `stmt_mentions`
104, `emit_block` 88, `real_main` 393, `check_stmts` 935,
`emit_asm_inner` 3,357. Candidates studied: (1)
`cg_expr_inner` whole body, the expression dispatcher;
(2) `real_main` still needs a non-self-referential span
(`pos` borrows `args`/`default_output`); (3) `check_stmts`
still needs the enum-observe design for its post-match
observe; (4) `check_block_body_inner` is a clean whole-body
candidate but smaller. Chosen: the whole `cg_expr_inner`
body — the three shared_local pre-checks (constructor,
literal, optional, each returning early) and then the
single match over `Expr` with 130 arm lines, 102 `handles`
guards into the already extracted cg_* modules and 28
`unreachable` fallthrough arms naming their owner module.
The guard order is the dispatch contract (cg_lnot_dyn
before cg_lnot, cg_var memvar before cg_var, cg_dyn_send
before cg_send, the Call families in fixed sequence,
cg_generic_call_builtins last before its unreachable), so
splitting the match would scatter that order across files;
moving the whole body keeps every arm, guard and
unreachable in the original sequence, and the cg_* handles
resolve via `super::` to the same modules, unchanged.

## Move

The 139 body lines moved verbatim modulo a uniform
four-space dedent to new `src/cg_expr_inner_dispatch.rs`
(256 lines with header):
`pub(crate) fn cg_expr_inner_dispatch(...)` with the
original signature. Zero exempt lines: no blank lines, no
column-0 lines, no backslash-ending lines, no odd-quote
lines, no raw or multiline string literals. Inverse check
in move269.py 0 of 139 different before writing. `hbc.rs`
keeps the 3-line `cg_expr_inner` wrapper with its signature
intact, delegating in one line, so all seven call lines
resolve exactly as before. No direct recursion inside the
span; the arms call the cg_* builtin modules, which may
call back into `cg_expr` / `cg_expr_inner` through the same
wrapper, exactly as before.
`mod cg_expr_inner_dispatch;` after
`mod build_class_table_dispatch;`. hbc.rs 12,413 -> 12,276
(-137 net); cg_expr_inner 141 -> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
passing the same references. The 3 returns (shared_local
pre-checks) keep their destination: returning from the
helper returns from the wrapper at the same point, before
the match; no break or continue. No thread-locals are read
or written directly in the span; `fresh_lbl` (the
shared-optional label) is the same fn via `super::`, and
the cg_* arms keep their own effects. Side effects are only
the emitted assembly in `out` and the string table in
`strs`, as before. Free names via `super::`: 94 modules
(shared_local plus 93 cg_* arm modules), fn `fresh_lbl`,
types CgLocal, Expr, Sig, Target. Header carries no hbc.rs
line numbers.

## Verification

- Coverage probes: 1,279 (18 new p269 + 1,261 controls),
  PASS before and after in both modes, logs
  byte-identical. New live both modes, exercising
  dispatcher families and guard order: scalars
  (int/nil/log/lnot/inc-prefix/inc-postfix), logic
  (land/lor/cmp/bin), seq/set, call basics (iif, valtype,
  len, upper/lower), strings (substr, padr/padl, str,
  hb_ntos, asc, chr), numerics (abs/min/max/mod/round/int),
  arrays (afill/ascan/index), nested index assignment,
  hash (hkeys/hhaskey), blocklit/eval/pcount, generic user
  calls, send/self/classname, date (stod/ctod/year/month/
  day/dtos), json encode/decode, memvar (private, M->,
  __mvExist), bit ops, transform/strtran/sha1, defaults
  (hb_DefaultValue, empty, hb_IsNumeric/hb_IsArray/
  hb_IsString). Exact raw stdout with Chr(92) escapes.
- Assembler gate: 1,866 programs (1,848 + 18 new), 0
  differences both modes (1,300 .s instrument, 1,310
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
  ~/workspace/hr-gate269/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified
  + 44 modules + 44 notes (95 git status).

Next: check_block_body_inner 128 whole-body (one call line
in its check_block_body wrapper) or stmt_mentions 104, or
the real_main 393 non-self-referential span study;
check_stmts 935 still blocked by post-match observe
(enum-observe design); emit_asm_inner 3,357 is the large
remaining span.
