# HBC split round 303: cg_expr whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-302 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e.

## Census and choice

Re-measured on the current tree (after
round 302, hbc.rs 10,746 lines): the
pending giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 407. Below
them the largest whole body is cg_expr at
41 lines, then emit_sarr_desc 40,
cg_round_discard_arg 39, cg_hb_at 39 and
fd1_floaty 38 (census303.py /
census303.log in ~/workspace/hr-gate303/;
real_main measured by brace span, the
census script's string handling skips it).

Took cg_expr whole-body. Deferred in
rounds 301-302 as the central dispatcher,
it is separable by the whole-body pattern:
hbc.rs keeps a 3-line wrapper with the
signature intact, so all 314 external call
occurrences (316 cg_expr( call occurrences
in src/*.rs outside comments, minus the
definition and the 2 recursive calls inside
the body; earlier rounds cited ~319) keep
calling the wrapper unchanged, and the 2
recursive min/max argument calls resolve
via super::cg_expr to that same wrapper
(precedent aview_expr_safe /
foreach_string_body_safe_m). The effect is
directly probeable: i64 Min/Max emit the
.Limeta metadata snapshot with jg/jl
(nested Min recurses), float Min/Max fall
through with no .Limeta, dyn bin/inc/
builtin forms get their operr codes, and
the metadata tail emits mov $1, %edx for
folded values, xor %edx, %edx otherwise,
and nothing extra for the Var / Inc / Set /
Seq / Int / Iif / user-fn-i64 arms.

Audit: two early returns (after the i64
min/max snapshot, and the non-i64 guard
before the metadata tail); both return
from the dispatch fn exactly where they
returned from cg_expr, since the wrapper
does nothing after the call. No break or
continue, no nested fn, no thread-locals
or statics read or written directly
(fresh_lbl and the operr helpers keep
their own state in hbc.rs, called in the
same order and number of times). Closures:
the args.iter().all(operr_simple) fn
pointer and the sigs.iter().any closure
capturing id, both unchanged. Free names
via super::: types Expr, Ty, CgLocal, Sig
and Target; fns cg_expr (recursion),
cg_expr_inner, is_builtin, fresh_lbl,
operr_simple, operr_code_for_expr,
operr_rewrite, operr_builtin_code,
operr_code_for_cmp and fold_int; modules
expr_ty and cg_expr_i64_var.

The span is the cg_expr wrapper logic
around cg_expr_inner: the i64 min/max
metadata snapshot (on equality Harbour
returns the first item's metadata), the
operr rewrite of the emitted tail for
simple bin/call/inc/cmp forms, and the
i64 display-metadata tail (folded values
keep provenance, Var/Inc/Set/Seq/Int/Iif/
eval/user-i64 routes already return their
metadata).

## Move

Whole body (39 lines; span 41) to new
src/cg_expr_dispatch.rs (142 lines incl.
header); hbc.rs keeps the 3-line wrapper
with signature intact plus one mod line.
hbc.rs 10,746 -> 10,709 (-37 net); cg_expr
41 -> 3. Verbatim modulo uniform 4-space
dedent, 0 exempt lines (no blank, column-0,
backslash-ending, odd-quote or raw-string
lines), inverse check 0/39 different before
writing hbc.rs (move303.py / move303.log
in ~/workspace/hr-gate303/).

## Verification (all measured, gate in ~/workspace/hr-gate303/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic) before and after; template
  multiset before/after identical (554
  templates, 1,592 occurrences by the
  labels303.py count; the .Limeta template
  moved with the body, so no count change).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,777 lines):
  1,985 probes = 24 new p303 cg_expr run
  probes (min, max, minmax, nestedmin,
  minvar, minfloat, binop, divop, negop,
  cmpop, absdyn, lenop, incdyn, decdyn,
  inc, dec, fold, varmeta, intmeta,
  iifmeta, fnmeta, setmeta, seqmeta,
  strmeta; markers are the .Limeta label /
  jg / jl counts, the operr movq codes
  1081/1084/1080/1086/1087/1089/1111 on
  dyn locals (cmpop pins the 1073 arm
  firing no rewrite on that shape, and
  inc/dec/intmeta pin 1086/1087/1090
  absence on the typed shapes), and the
  mov $1, %edx / xor %edx, %edx counts in
  the hbc_fn_main segment, plus exact
  stdout and rc) + 1,961 controls.
- Assembler-identity gate 2,851 programs
  (the round-302 list of 2,827 + 24 p303
  absolute paths), 0 differences in both
  modes (1,952 .s instrument, 1,964 normal,
  +24 / +24 exactly for the new run probes
  over round 302's 1,928 / 1,940; gate trees
  7,654 / 7,666 files per side excluding
  .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  0 rows false); normal 2009/2010 (header
  false, 2,015 lines, only
  t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 8d9efdd at round
start (remote-start.log) and 8d9efdd at
round end (remote-end.log) -- it did not
move during this round (it had moved
during round 301). No rebase/merge in the
round; nothing upstream was reverted. The
next push must rebase over the
then-current remote main and re-verify in
full.

Accumulated patch on 1ae914e after round
303: 15 git status entries = 1 modified
(src/hbc.rs, 10,709 lines; diff 14
insertions, 280 deletions) + 7 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs,
src/foreach_string_body_safe_m_dispatch.rs,
src/gtstd_terminal_boundaries_dispatch.rs,
src/discard_main_return_values_dispatch.rs,
src/cg_expr_dispatch.rs) + 7 notes (rounds
297, 298, 299, 300, 301, 302 and this one).
No commit, no push; the next push happens
when Antonio asks directly in chat, after
rebase over the then-current remote main
and full re-verification.

## Next

Re-measure first. The pending spans
re-measured after this round: real_main
407, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole body
below them is emit_sarr_desc at 40 lines
(one external call site, one recursive
call, no return/break/continue), then
cg_round_discard_arg / cg_hb_at 39 and
fd1_floaty 38.
