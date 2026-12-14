# HBC split round 300: foreach_string_body_safe_m whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-299 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e.

## Census and choice

Re-measured on the current tree (after
round 299, hbc.rs 10,858 lines): no
43-line whole body remains. The pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 407. Below
them the largest whole bodies are
foreach_string_body_safe_m 42,
gtstd_terminal_boundaries 41,
discard_main_return_values 41, cg_expr
41, emit_sarr_desc 40,
cg_round_discard_arg 39, cg_hb_at 39,
fd1_floaty 38, rewrite_field_expr 37,
cg_stmts 37, validate_persistent 36 and
str_dyn_fail_helper 36 (census300.py /
census300.log in ~/workspace/hr-gate300/).
Tranche options inside the giants were
weighed and set aside this round: the
remaining check_stmts arms before the
round-225 Ret/If/While/For tranche carry
continue to the statement loop and are
not separable verbatim; real_main is a
sequential CLI/prepare pipeline over many
mutated locals with process exits; and
emit_asm_inner's runs share its large
mutable emission state. A whole body at
42 lines is the cleanest separable unit
in the 40-120 range.

Took foreach_string_body_safe_m
whole-body: the largest remaining whole
body. Call sites: the
foreach_string_body_safe wrapper in
hbc.rs (asg=false, string iteration),
check_stmts in hbc.rs (asg=true, the
STRARR borrowed-string verdict) and
cg_stmt_foreach (asg=true, the same
verdict at codegen); all keep calling
the hbc.rs wrapper, so the callers are
unchanged. The verdict is directly
probeable: false on a string collection
is the named observation-only rejection,
and false on a string array drops the
loop variable to the Dyn path (no
.Lfsn/.Lfso borrowed-string labels;
scalar stores of Len/Asc results or hash
lookups by the variable are then
rejected by name), while true compiles
and runs.

Audit: no return, break or continue in
the body (one all() expression); the
wrapper tail-calls the helper. The two
recursive calls in the If arm keep their
verbatim spelling and resolve through
the imported hbc.rs wrapper (the
aview_expr_safe precedent), so recursion
goes wrapper -> helper as before. The
nested int_only and read fns move with
the body (only the body calls them, plus
their own recursion; they capture
nothing). The closures capture only the
parameters lv and asg. The thread-local
ENUM_INDEX_CHECK declaration stays in
hbc.rs (check_stmts pushes/pops it); the
body reads it once, in the original
position inside the Send guard, via
super::. Free names via super::: types
Expr and Stmt, fns
foreach_string_body_safe_m (the wrapper,
for recursion) and is_builtin, and the
thread-local ENUM_INDEX_CHECK.

The span is the shared body-safety proof
for borrowed-string for-each variables:
every statement must be a print of
read-only observations (literals,
variables, operators, hash index by the
variable, the enum getter sends, or the
pure builtin calls asc/len/valtype/
empty/chr/hb_ntos/str/trim/ltrim/
rtrim/alltrim/iif), an if whose
condition reads safely and whose
branches recurse, an exit/loop/bare
return, or -- only when asg -- an
assignment to another name of a scalar
expression where the variable appears
only as the direct argument of
len/asc/valtype/empty or as a hash
index. Everything else fails closed.

## Move

Whole body (40 lines; span 42) to new
src/foreach_string_body_safe_m_dispatch.rs
(148 lines incl. header); hbc.rs keeps
the 3-line wrapper with signature intact
plus one mod line. hbc.rs 10,858 ->
10,820 (-38 net); foreach_string_body_
safe_m 42 -> 3. Verbatim modulo uniform
4-space dedent, 0 exempt lines (no
blank, column-0, backslash-ending,
odd-quote or raw-string lines; the raw
check excludes name-ending quotes such
as "trim"), inverse check 0/40 different
before writing hbc.rs (move300.py/
move300.log in ~/workspace/hr-gate300/).

## Verification (all measured, gate in ~/workspace/hr-gate300/)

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
  labels300.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,527 lines):
  1,919 probes = 23 new p300
  foreach_string_body_safe_m probes
  (13 run: str-print, str-if, str-builtins,
  str-hashidx, str-exitloop, str-enumindex,
  arr-len, arr-asc-if, arr-hashidx,
  arr-print-assign, arr-valtype, arr-empty,
  arr-selfassign; 10 reject: str-assign,
  str-store, str-upper, str-while,
  str-retval, str-else, str-nested,
  arr-dyn-store, arr-upperlen, arr-while;
  markers are the .Lfsn/.Lfso label counts
  -- 1/1 on the true strarr verdict, 0/0 on
  string iteration and on the false-verdict
  Dyn path -- and the rejects pin the named
  observation-only / borrowed-variable /
  type-mismatch diagnostics) + 1,896
  controls. A runtime restart killed the
  first probe-after run at 2,479 log lines;
  the partial log is preserved
  (probe300-after-partial-restart.log), the
  tree was verified intact, and probe-after
  was re-run from zero with the exact
  invocation.
- Assembler-identity gate 2,784 programs
  (the round-299 list of 2,761 + 23 p300
  absolute paths), 0 differences in both
  modes (1,893 .s instrument, 1,903 normal,
  each +13 exactly for the new run probes
  over round 299's 1,880 / 1,890; gate trees
  7,461 / 7,471 files per side excluding
  .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, 2,009 rows
  true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 184447a at round
start (remote-start.log), 184447a at round
end (remote-end.log) -- it did not move
during the round. No rebase/merge in the
round; nothing upstream was reverted.

Accumulated patch on 1ae914e after round
300: 9 git status entries = 1 modified
(src/hbc.rs, 10,820 lines; diff 8
insertions, 163 deletions) + 4 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs,
src/foreach_string_body_safe_m_dispatch.rs)
+ 4 notes (rounds 297, 298, 299 and this
one). No commit, no push; the next push
happens when Antonio asks directly in chat,
after rebase over the then-current remote
main and full re-verification.

## Next

Re-measure first. The pending spans
re-measured after this round: real_main
407, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are
gtstd_terminal_boundaries,
discard_main_return_values and cg_expr
at 41 lines each (gtstd and discard have
one call site each in an already-split
module; cg_expr is the 319-call-site
dispatcher), then emit_sarr_desc 40.
