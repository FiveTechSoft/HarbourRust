# HBC split round 291: mark_dynplus_rec whole body (2026-12-12)

Local only, on 38da628 (push-prep4). No commit, no push, no
rebase/merge. Last round of the 278-291 batch: Antonio asked
again in chat to push HarbourRust, so the chain stops here
and no round 292 starts until the push is confirmed in
remote.

## Study and choice

Re-measured on the current tree: mark_dynplus_rec 50
(one-line signature, 48-line body, closing brace),
compute_param_mut 48, date_static_cond 46, real_main 393,
check_stmts 935, emit_asm_inner 3,357.

Took mark_dynplus_rec whole-body, the round-290 candidate.
Audit: three returns, all the function's own early exits
(comparison, logical binary, logical not), moving with the
whole body; no break, no continue. The strish/dynt closures
capture nothing. The body recurses seven times (comparison,
logical and arithmetic children); those calls resolve to
the hbc.rs wrapper via the super:: import in the new
module, exactly as the production caller does (round-289
precedent), so the body stays verbatim. One production
call site, the mark_dynplus wrapper beside it in hbc.rs;
every mark_dynplus caller (print items, Dyn assignment,
DATA stores, conditions, return, Dyn-parameter call
arguments, and the numeric-builtin route through
dyn_num_arg_ty) is unchanged. No unit test calls it
directly.

The span is the Dyn-marking walk: a comparison or logical
node keeps its children's marks; a '+', '-' or '*' node
whose operands type Dyn/Dyn or mixed Dyn/numeric (and no
DBF use) marks itself and keeps its children's marks, a
string/Dyn '+' keeps only the children's, and any other
arithmetic parent un-marks the children it inserted. The
two type_expr calls are speculative and the moved flags
are snapshot/restored around them, verbatim.

Thread-local audit: DYNPLUS_NODES is inserted into and
removed from here; its declaration stays in hbc.rs because
dynplus_marked reads it and parse_units_dispatch clears
it, so the users do not all move together (lessons
30/285/287/289/290). DBF_USED is only read here, once, in
the Dyn/Dyn decision; its declaration likewise stays in
hbc.rs because emit_asm_inner, expr_ty, cg_bin_expr and
type_expr_bin_cmp also read it. Both are reached via
super:: in the same order and the same number of times as
before. Free names via super::: types Expr, Local, Sig and
Ty, fns mark_dynplus_rec (the wrapper, for the recursion),
mul_mixed_tys and type_expr, and thread-locals DBF_USED
and DYNPLUS_NODES.

## Move

Whole body (48 lines; span 50) to new
src/mark_dynplus_rec_dispatch.rs (154 lines incl. header);
hbc.rs keeps the 3-line wrapper with signature intact plus
one mod line. hbc.rs 10,972 -> 10,926 (-46 net);
mark_dynplus_rec 50 -> 3. Verbatim modulo uniform 4-space
dedent, 0 exempt lines (no blank/col0/backslash-end/
odd-quote/raw), inverse check 0/48 different before
writing hbc.rs (move291.py).

## Verification (all measured, gate in ~/workspace/hr-gate291/)

- Build release OK (touch src/*.rs full rebuild), 9
  warnings before and after, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B
  byte-exact in both modes (instrument and normal).
- Label audit 539 templates, 1,600 occurrences, 0
  collisions; template multiset before/after identical
  (539 distinct, 1,547 occurrences).
- Coverage PASS before and after in both modes, logs
  byte-identical (5,827 lines): 1,705 probes = 24 new
  p291 Dyn-marking probes (21 run + 3 reject: Dyn/Dyn
  +,-,*, mixed Dyn/integer and Dyn/float both ways,
  chains, comparison and logical mark retention, Dyn
  assignment numeric and string, string/Dyn concat and
  chains, return, IF/WHILE conditions, Abs/Round, Str,
  Sqrt and %, Dyn-parameter call argument, DATA member
  store, the speculative moved-flag restore case, Dyn
  locals, a DBF program reading DBF_USED, and the
  integer-context / mixed int+float parameter /
  string-subtraction rejections) + 1,681 controls.
  Markers: hbc_print_dyn, hbc_print_f64, hbc_strcat,
  hbc_float_new and hbc_fn_f291 counts.
- Assembler-identity gate 2,292 programs (2,268 + 24 p291
  absolute paths), 0 differences in both modes (1,584 .s
  instrument, 1,594 normal, each +21 exactly for the new
  run probes; gate trees 8,460 / 8,470 files per side,
  0 diffs).
- Manifest instrument 2010/2010 (header instrument true,
  results.tsv 2,015 lines, 2,010 rows true); normal
  2009/2010 (header false, 2,015 lines, 2,009 rows true,
  only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 0bdf5bc at round start,
1c708b4 at round end — it moved again during the round
(and upstream has touched src/hbc.rs in this period).
No rebase/merge in the round; the local patch stays on
38da628 and nothing upstream was reverted. The rebase
over the then-current remote HEAD belongs to the push
preparation.

Accumulated patch on 38da628 after rounds 278-291:
28 git status entries = 1 modified (src/hbc.rs, 10,926
lines; diff 26 insertions, 683 deletions) + 13 new
dispatch modules + 14 notes (this one included). No commit, no push.

## Next

Chain stopped for the push (see above). When rounds
resume, re-measure first; the next whole-body candidate
seen this round is compute_param_mut 48 (one call site in
emit_asm_inner; PARAM_MUT declaration stays in hbc.rs
because param_mutated reads it), then date_static_cond
46; real_main 393, check_stmts 935 (enum-observe) and
emit_asm_inner 3,357 remain pending.
