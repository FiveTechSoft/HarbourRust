# HBC split, round 261 (2026-12-12): type_expr_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 260: `type_expr` 165 lines, Call arm
129; `real_main` 393; `check_stmts` 935. Candidates studied:
(1) Call arm alone as handled helper (129, below the usual
150-400 tranche): leaves the pre-match guards (@dynchain_d /
@dynchain, timestamp Bin/Cmp, shared_local shortcuts) in a
stub whose only job is calling the arm helper; moving only
the dispatcher guards would scatter one ordered guard chain
across two files. (2) `real_main` CLI/preprocess span:
`pos` holds references into `args` and `default_output`, so
a helper returning it would be self-referential; the
preprocess/parse sub-span alone is ~101 lines. (3)
`check_stmts` arms with an observe-enum design: post-match
`vas::observe(env)` per iteration, arms that `continue` past
it after their own observe, plus `falls`/`ret` crossing —
workable but a bigger design step. Chosen: the whole
`type_expr` body, 163 lines, inputs/output already exactly
the caller's (`e`, `env`, `sigs`, `n` ->
`Result<Ty, String>`).

## Move

The 163 body lines moved verbatim modulo a uniform
four-space dedent to new `src/type_expr_dispatch.rs` (260
lines with header): `pub(crate) fn type_expr_dispatch(e:
&Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) ->
Result<Ty, String>`. Five blank lines exempt, byte-exact; no
column-0, backslash-ending or odd-quote lines; inverse check
in move261.py 0 of 163 different before writing. `hbc.rs`
keeps the 3-line `type_expr` wrapper (signature unchanged
for the dozens of call sites in hbc.rs and extracted modules
resolving `super::type_expr`) delegating in one line;
`mod type_expr_dispatch;` after `mod type_expr_call_sigtail;`.
hbc.rs 14,478 -> 14,317 (-161 net); type_expr 165 -> 3.

Equivalence: every guard, arm and recursive `type_expr`
call runs in original order exactly once; recursion still
resolves to the wrapper, which delegates here, so the
recursion shape is unchanged. 35 returns, 0 break/continue,
`?` propagations unchanged. Side effects (STMT_SEND toggling
around @dynchain_d branches, thread-local guard reads,
recursive argument typing in original order) run exactly
once inside the helper. Free names via `super::`: types
Expr, Local, Sig, Ty; fns dbf_result, expr_mentions,
is_bitindex, is_bitop, is_builtin, is_output_call, type_expr;
modules expr_shape, method_arrays, method_results,
module_static, shared_local, timestamp and the type_expr_*
dispatch helpers; constants INTERNAL_CDPSELECT,
INTERNAL_CELL_INC, INTERNAL_GTINFO, INTERNAL_MEMVAR_READ,
INTERNAL_SETTERMCP; thread-locals DECIMAL_LOCAL_PROFILE,
EXTERNS, IN_BLOCK, MACRO_CONTEXT, NUM_LOCALS, STMT_SEND,
USER_FUNC_NAMES. Closures capture only span locals. Header
carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,165 (6 new p261 + 1,159 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: dispatch basics (Seq/Var/Bin/Cmp/
  logic/ArrLit/Index/HashLit/BlockLit-Eval/NIL/Call), Call
  guards (Min/Empty/PCount/Round/Upper/DToS/Sqrt/hb_HKeys),
  Send/class, cell increment a[1]++. Exact raw stdout with
  Chr(92) escapes. 2 rejects (PCount with arguments; unknown
  function).
- Assembler gate: 1,752 programs (1,746 + 6 new), 0
  differences both modes (1,212 .s instrument, 1,222
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (full touch src/*.rs): 9 warnings before
  and after.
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
  ~/workspace/hr-gate261/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 36 modules + 36
  notes (79 git status).

Next: apply_moves 374 (whole-body candidate like this
round) or a cg_func 357 span; real_main 393 still needs a
non-self-referential span; check_stmts 935 still blocked by
post-match observe (observe-enum design).
