# HBC split round 296: set_numeric whole body (2026-12-13)

Local only, on 197e71f (push-prep6; rounds 278-291
already in remote as 4fd2940, tree identical) plus
the uncommitted rounds 292-295. No commit, no push,
no rebase/merge. This is the LAST round of this
batch: Antonio ordered in chat "Haz push de todo lo
que hay pendiente", so the chain stops after 296 --
no round 297 -- and the accumulated patch is left
ready for the commit/push handled separately.

Restart note: the agent running round 296 died in a
runtime restart ("restart drain", exec SIGTERM)
during verification. The move had already been
applied and most verification was complete in
~/workspace/hr-gate296/; the coverage "after" run
was truncated mid-instrument (1,523 of 1,831
instrument lines, no final verdict; preserved as
probe296-after-truncated.log) and the manifests,
this note and the memory entry were missing. A
second agent inspected the tree, re-verified the
move independently, confirmed each surviving piece
was complete, re-ran the coverage "after" from
scratch and ran both manifests. Figures below are
measured from files/logs, not from the dead agent's
report.

## Study and choice

Re-measured on the current tree: set_numeric 43
(one-line signature, 41-line body, closing brace),
lower_dyn_send, emit_class_runtime and
bare_local_stores_only also 43 each; real_main 407,
check_stmts 970 and emit_asm_inner 3,379 remain
pending. Took set_numeric whole-body, the
round-295 candidate.

Audit: no return, no break, no continue, no
recursion. The nested scalar_string fn, the
scalar_literal closure and the five visit_stmts_ref
closures capture only the local sets being built
and move with the body. The five thread-local
declarations (SCALAR_DYN_EMPTY_LOCALS,
FOR_LOCAL_NAMES, OBJ_DYN_SLOTS, NUM_LOCALS,
STATIC_DYN) stay in hbc.rs; the body writes each
exactly once, in the original order, via super::.
Three production call sites, in cg_func_dispatch,
escape_analysis_dispatch and real_main_pass1, plus
one unit test (dyn_for_context_tests) calling the
wrapper three times; hbc.rs keeps the 3-line
wrapper with signature intact, so callers are
unchanged.

The span publishes the per-function context sets
the checker and codegen read while working on one
function: SCALAR_DYN_EMPTY_LOCALS (Dyn locals born
NIL or from the main argument and only ever stored
proven scalar literals or scalar-string producers
-- concatenation of string leaves, hb_ps/
hb_DirBase, the nwuid fallback shapes, Upper/Lower
of a scalar string, Chr/Space of an integer --
with any other store, For/ForEach/ForEachMulti
counter use, byref/inc/set expression or codeblock
mention removing the name), FOR_LOCAL_NAMES
(declared locals no codeblock mentions),
OBJ_DYN_SLOTS (from object_dyn_slots), NUM_LOCALS
(from prescan_numeric) and STATIC_DYN (NIL statics
that are not object module statics, plus root
params). Free names via super::: types Expr, Func,
Stmt and Ty, fns visit_stmts_ref, is_builtin,
expr_mentions, object_dyn_slots, prescan_numeric
and root_param, modules builtin_names and
module_static, and the five thread-locals above.
Module and fn share the name, so the wrapper
qualifies to the module path (round-200 precedent).

## Move

Whole body (41 lines; span 43) to new
src/set_numeric_dispatch.rs (139 lines incl.
header); hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line. hbc.rs
11,014 -> 10,975 (-39 net); set_numeric 43 -> 3.
Verbatim modulo uniform 4-space dedent, 0 exempt
lines (no blank, column-0, backslash-ending,
odd-quote or raw-string lines), inverse check
0/41 different before writing hbc.rs
(move296.py/move296.log). Independently
re-verified after the restart: module body matches
the before-tree body line for line after dedent,
and re-inserting the original span and removing
the mod line reconstructs the before-tree hbc.rs
exactly (11,014 lines).

## Verification (all measured, gate in ~/workspace/hr-gate296/)

Pieces already complete before the restart and
confirmed complete from their logs/trees: build
before/after, cargo test, bytecheck, label audit
and multiset, coverage "before", assembler gate
both modes. Re-executed after the restart:
coverage "after" from scratch and both manifests;
the gate trees were also re-diffed independently.

- Build release OK before and after, 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B
  byte-exact in both modes (instrument and normal).
- Label audit 553 templates, 1,645 occurrences, 0
  collisions (brute-force and syntactic) before and
  after; template multiset before/after identical
  (554 templates, 1,592 occurrences by the
  labels296.py count).
- Coverage PASS before and after in both modes,
  logs byte-identical (6,251 lines): 1,831 probes
  = 27 new p296 set_numeric probes (16 run:
  chrspace, concat, dirbase, dynbound, dyncounter,
  float, forempty, hbps, int, log, nil, noinit,
  num, str, twofn, upper; 11 reject: array, byref,
  call, capture, concatvar, foreach, foreachmulti,
  inc, set, static, var) + 1,804 controls.
- Assembler-identity gate 2,696 programs (the
  round-295 list of 2,669 + 27 p296 absolute
  paths), 0 differences in both modes (1,843 .s
  instrument, 1,853 normal, each +16 exactly for
  the new run probes over round 295's 1,827 /
  1,837; gate trees 9,931 / 9,941 files per side,
  0 diffs excluding .stdout, re-diffed after the
  restart).
- Manifest instrument 2010/2010 (header instrument
  true, results.tsv 2,015 lines, 2,010 rows true);
  normal 2009/2010 (header false, 2,015 lines,
  2,009 rows true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 4fd2940 at round start
(remote-start.log), 4fd2940 at round end
(remote-end.log) -- it did not move during the
round or the restart. No rebase/merge in the
round; nothing upstream was reverted.

Accumulated patch on 197e71f after round 296:
11 git status entries = 1 modified (src/hbc.rs,
10,975 lines; diff 10 insertions, 217 deletions)
+ 5 new dispatch modules + 5 notes (rounds 292,
293, 294, 295 and 296). No commit, no push; the
chain is stopped after 296 pending Antonio's push
of everything pending.

## Next

Nothing until the push is confirmed in remote and
Antonio says to resume. Then re-measure first; the
next whole-body candidates seen this round are
lower_dyn_send, emit_class_runtime and
bare_local_stores_only, each 43; real_main 407,
check_stmts 970 (enum-observe) and emit_asm_inner
3,379 remain pending.
