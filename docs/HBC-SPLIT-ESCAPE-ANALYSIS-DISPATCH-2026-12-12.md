# HBC split, round 273 (2026-12-12): escape_analysis_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 272: `escape_analysis` 85 lines
(body 78 under a six-line signature, one call line in
hbc.rs and one in vas.rs via `use super::*`),
`emit_strings` 83, `foreach_lv_readonly` 83, `real_main`
393, `check_stmts` 935, `emit_asm_inner` the large
remaining span. Candidates studied: (1) `escape_analysis`
whole body, the I1 escape pass entry point; (2)
`emit_strings` / `foreach_lv_readonly`, clean but smaller;
(3) `real_main` still needs a non-self-referential span
(`pos` borrows `args`/`default_output`); (4) `check_stmts`
still needs the enum-observe design for its post-match
observe; (5) `emit_asm_inner` would need a separable
contiguous sub-span study. Chosen: the whole
`escape_analysis` body — checker-context save (eight
thread-locals), per-function method class, parameter
environment from the converged signature with byref
flags, re-check against a cloned signature table,
EscPass seeding (outer-owned borrowed/aview/byref/root
parameters, always-ESC pre-marks, conservative fallback
on re-check failure), statement walk, EscReport
collection and context restore. Splitting
save/per-function/restore would scatter one context
contract across two files.

## Move

The 78 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/escape_analysis_dispatch.rs` (175 lines with
header): `pub(crate) fn escape_analysis_dispatch(...)`
with the original signature. Zero exempt lines: no blank
lines, no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move273.py 0 of 78 different before
writing. `hbc.rs` keeps the `escape_analysis` wrapper
with its six-line signature intact, delegating in one
line, so both call lines resolve exactly as before. No
recursion: the body re-checks through check_stmts and
walks through EscPass, neither calling back.
`mod escape_analysis_dispatch;` after
`mod emit_block_dispatch;`. hbc.rs 11,968 -> 11,892
(-76 net); escape_analysis 85 -> 8.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references. There is no return, break
or continue in the span; the final expression is the
helper's return value, as before. Side effects
(thread-local reads/writes CUR_FN, CUR_PARAMS,
RETAGGED_DATE, CUR_METHOD_CLASS, METHOD_CLASS,
NUM_LOCALS, FOR_LOCAL_NAMES, STATIC_DYN, OBJ_NARROW,
plus set_numeric, alias_clear, check_stmts and EscPass)
run exactly once, inside the helper, on the same
statics via `super::`, as before. Closures capture only
locals of the span. Free names via `super::`: fns
alias_clear, catch_finally_return, check_stmts,
root_param, set_numeric; types ChkCtx, EscPass,
EscReport, Func, Local, Sig, Ty; the nine thread-locals
above. Header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,335 (14 new p273 + 1,321 controls),
  PASS before and after in both modes, logs
  byte-identical (probe output trees identical excluding
  .bin/.exe/.stdout). New live both modes, exercising the
  span's branches: basic multi-function, borrowed cell
  argument, branch/loop-declared locals, byref
  parameters, date/float numerics, Dyn widening,
  escaping array/string returns, hash with FOR EACH over
  hb_HKeys, class methods, direct/mutual recursion,
  module and local statics, TRY/FINALLY return; rejects:
  undeclared assignment, type mismatch. Exact raw stdout
  with Chr(92) escapes, hbc_chr marker counts per probe.
- Assembler gate: 1,922 programs (1,908 + 14 new), 0
  differences both modes (1,345 .s instrument, 1,355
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
- A runtime restart killed verify273.sh during the
  normal-mode gate; the tree was intact (102 git status,
  hbc.rs 11,892) and the remaining pieces (gate normal,
  probe after, both manifests) were re-run to completion
  in verify273-rest.sh.
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate273/ (before-tree rsync excluding
  target/.git/gen; splice diff vs before-tree is only
  src/hbc.rs plus the new module). On bfe6bb1
  uncommitted: 7 modified + 48 modules + 48 notes
  (103 git status).

Next: emit_strings 83 whole-body (body 81) or
foreach_lv_readonly 83 (body 81, recursion via wrapper),
or the real_main 393 non-self-referential span study;
check_stmts 935 still blocked by post-match observe
(enum-observe design); emit_asm_inner is the large
remaining span.
