# HBC split round 322: ty_name whole body (2026-12-15)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-321 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the sixth round of
the 317-326 batch: it accumulates
uncommitted on 48f759d1, and push
preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end, per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told.

## Census and choice

Re-measured on the tree with rounds
317-321 accumulated (hbc.rs 10,199 lines;
census322.log in ~/workspace/hr-gate322/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
ty_name, scope_check and
finalize_tag_kind_accessors tie at 29
lines as the largest remaining whole
bodies, then operr_helper,
mark_settime_argv, foreach_lv_int_ok and
borrow_expr_ok at 28. ty_name is taken
first as the smallest blast radius of the
tie: a pure match with one free name,
against scope_check's thread-local class
tables and finalize_tag_kind_accessors'
assembly rewriting.

What it does: it names a checked type for
diagnostics, returning a static English
noun phrase ("an integer", "a float",
"a dynamic array", "an object", ...) for
each of the 25 Ty variants. Callers embed
the phrase in named rejection messages:
member access on a non-object, Int / Abs /
Descend / Transform / hb_jsonEncode
argument kinds, object comparisons,
discarding a return, DATA holding a
non-scalar, codeblock captures, parameter
pinning and the Extend boundary.

Audit: the return type is &'static str
and the body is a single tail match; the
wrapper is a tail call returning the
dispatch result unchanged, so every arm's
value is exact. No explicit return, no
break or continue, no closures, no nested
fns and no recursion. No direct
thread-local or static access and no
callees at all: the match reads only the
Ty value passed in, so no shared state is
touched and no declaration moves. The one
free name is the type Ty, via super::.
The 26 call sites (in hbc.rs and eleven
sibling modules, several via super::)
keep calling the hbc.rs wrapper with name
and signature exact.

## Move

Whole body (span 29, body 27) to
src/ty_name_dispatch.rs (123 lines),
verbatim modulo a uniform four-space
dedent; inverse check 0/27 lines
different, 0 exempt, before writing
hbc.rs (move322.py / move322.log).
hbc.rs 10,199 -> 10,174 lines, keeping a
3-line wrapper with the signature intact
plus one `mod ty_name_dispatch;` line.

## Verification (all measured, evidence in ~/workspace/hr-gate322/)

- Build release OK before/after (full
  rebuild via touch src/*.rs), 9 warnings,
  warning lists identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B /
  t1523 73 B / t1534 26 B byte-exact in
  both modes.
- Label audit 553 templates, 1,645
  occurrences, 0 brute-force and 0
  syntactic collisions before/after;
  template multiset 554/1,592 identical.
- Coverage: 55 new p322 probes (47 rejects
  exact in both modes naming the Ty arm via
  member-on-non-object, Int, Transform
  picture, Descend, hb_jsonEncode,
  object-compare, discarding-return,
  DATA-holding and pin-params call sites;
  8 run controls at the same call sites
  with admissible types) + 2,618 controls
  = 2,673 probes, PASS before/after in
  both modes, logs byte-identical
  (9,043 lines). Arms named by the new
  rejects include NumLocal, F64, I64, Str,
  Bool, Date, Arr, DArr2, DArr3, DArr4,
  DArrS, a dynamic-array arm, Block, Dyn,
  Hash and Obj; the RefI64 / RefDyn /
  AView / RefStrOwn / DArrRef arms have no
  admissible probe found and are covered
  by the verbatim move, gate and manifest.
  Note: the first probe-before run was cut
  by a runtime restart; the truncated log
  is preserved as
  probe322-before-truncated-restart.log,
  the tree was verified intact, and the
  run was re-executed from scratch; no
  figure comes from the truncated run.
- Assembler-identity gate: 3,611 programs
  (round-321 list 3,556 + 55 p322, none
  missing), 0 differences in both modes
  (2,442 .s instrument, 2,484 normal).
- Manifest instrument 2010/2010
  row-counted (results.tsv 2,015 lines,
  header instrument true, 2,010 data rows,
  0 false); normal 2009/2010 (header
  false, only t230_registry_guard).

Remote HEAD (git ls-remote origin HEAD):
0d5839d at start and at end, unmoved.

Accumulated patch on 48f759d1 after this
round: 13 git status entries (M
src/hbc.rs +12/-172 vs 48f759d1, 10,174
lines; 6 new dispatch modules
bare_block_locals, cg_data_value,
lift_thread_blocks,
discard_unobserved_forward_blocks,
fold_int, ty_name; 6 notes).

Next candidate re-measured on the
after tree (census322-after.log):
scope_check / finalize_tag_kind_accessors
tied at 29, then operr_helper /
mark_settime_argv / foreach_lv_int_ok /
borrow_expr_ok at 28; giants
emit_asm_inner 3,379, check_stmts 970,
real_main 447.
