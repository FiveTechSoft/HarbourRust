# HBC split, round 270 (2026-12-12): check_block_body_inner_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 269: `check_block_body_inner` 128
lines (body 126, exactly one call line, in its
`check_block_body` wrapper in hbc.rs, which adds the
EVAL_HINT string-parameter rejection rewrite after the call;
no extracted module calls it directly —
type_expr_blocklit_hashlit calls `check_block_body`),
`stmt_mentions` 104, `emit_block` 88, `real_main` 393,
`check_stmts` 935, `emit_asm_inner` 3,357. Candidates
studied: (1) `check_block_body_inner` whole body, the
codeblock body check; (2) `stmt_mentions` / `emit_block`,
clean whole-body candidates but smaller; (3) `real_main`
still needs a non-self-referential span (`pos` borrows
`args`/`default_output`); (4) `check_stmts` still needs the
enum-observe design for its post-match observe; (5)
`emit_asm_inner` would need a separable contiguous sub-span
study. Chosen: the whole `check_block_body_inner` body —
parameter typing by capture/comparator/eval mode, the
nested-STATIC, static-only and escaping-capture guards,
capture resolution against the enclosing env (moved, byref,
escaping and type rejections), registration of
BLOCK_CAPTURES / BLOCK_PARAM_TYS / ESCAPE_MUT /
PERSISTENT_INTEGER_BLOCKS, then typing every body
expression and the discarded-NIL, final-NIL, final-bool,
ASort-literal and scalar-FOR tail rules. The guard order is
the rejection contract (nested-STATIC before static-only
before escaping before the historical no-capture fallback;
capture checks in moved/byref/escaping/type order), so
splitting the span would scatter that order across files;
moving the whole body keeps every guard in the original
sequence.

## Move

The 126 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/check_block_body_inner_dispatch.rs` (227 lines with
header): `pub(crate) fn check_block_body_inner_dispatch(...)`
with the original signature. Zero exempt lines: no blank
lines, no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move270.py 0 of 126 different before
writing. `hbc.rs` keeps the 3-line `check_block_body_inner`
wrapper with its signature intact, delegating in one line,
so its one call line resolves exactly as before. No direct
recursion inside the span; the body types each block
expression through `type_expr`, which may reach
`check_block_body` again for a nested block literal,
through the same wrapper, exactly as before.
`mod check_block_body_inner_dispatch;` after
`mod cg_expr_inner_dispatch;`. hbc.rs 12,276 -> 12,152
(-124 net); check_block_body_inner 128 -> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
passing the same references. The 12 returns keep their
destination: returning from the helper returns from the
wrapper at the same point, so the `check_block_body`
EVAL_HINT rewrite still sees the same Err; the single
continue (skipping a parameter or already-registered
capture) stays in its own loop; no break. The 13
thread-locals read or written in the span are the same
statics via `super::`, with the same effects in the same
order. Closures capture only locals of the span itself.
Free names via `super::`: modules block_ret, module_static,
shared_local; fns free_vars, is_output_call,
module_scalar_getter, ty_name, type_expr, visit_expr_ref;
types Expr, Local, Sig, Ty; thread-locals BLOCK_CAPTURES,
BLOCK_PARAM_TYS, CAPTURE_MODE, COMPARATOR_MODE,
CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, ESCAPE_BLOCKS,
ESCAPE_MUT, ESC_ENV_USED, EVAL_HINT, FOR_INLINE_BLOCKS,
MACRO_CONTEXT, PERSISTENT_INTEGER_BLOCKS. Header carries
no hbc.rs line numbers.

## Verification

- Coverage probes: 1,293 (14 new p270 + 1,279 controls),
  PASS before and after in both modes, logs byte-identical
  (probe output trees identical excluding .bin/.exe/.stdout).
  New live both modes, exercising the span's branches:
  basic int params / final-bool / discarded-NIL QOut,
  AScan int+string captures (lim/tag) with index param,
  ASort comparator int+string, escaping integer capture
  assigned across Eval calls, Eval string-parameter hint,
  STATIC integer capture, AEval capture, Dyn capture,
  final-NIL QOut block; rejects: no-context capture,
  string body, float capture type, capture assignment,
  escaping string assignment. Exact raw stdout with
  Chr(92) escapes.
- Assembler gate: 1,880 programs (1,866 + 14 new), 0
  differences both modes (1,309 .s instrument, 1,319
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
  ~/workspace/hr-gate270/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified
  + 45 modules + 45 notes (97 git status).

Next: stmt_mentions 104 whole-body or emit_block 88, or
the real_main 393 non-self-referential span study;
check_stmts 935 still blocked by post-match observe
(enum-observe design); emit_asm_inner 3,357 is the large
remaining span.
