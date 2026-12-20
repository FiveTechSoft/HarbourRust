# HBC split round 378: cg_aview_whole whole body (2026-12-19)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the SECOND round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted.

A first attempt at this round died in a runtime restart
before anything was moved; the tree was verified intact at
the round-377 state (3 git status entries, hbc.rs 9,387
lines, remote 6a4e48f). Its before-tree rsync was truncated
mid-copy, so the before build, binary and tree were redone
from zero and verified identical to the current tree
(src diff empty); no figure comes from a truncated run.

## Census and choice

Re-measured on the round-377 tree (hbc.rs 9,387 lines;
census378.log in ~/workspace/hr-gate378/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands at 27
and two bodies tie at 15: cg_sarr_root and cg_aview_whole.
cg_aview_whole goes next as the smallest blast radius of
the tie: it emits asm from the root's type alone, reads no
thread-local or static and calls nothing, where
cg_sarr_root emits asm and reads CUR_FN through
module_static, and compute_int_only writes four
thread-locals the checker reads program-wide (FD1_OPEN,
FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and dereferences raw
store pointers under unsafe. Its two call sites,
cg_aview_cell in hbc.rs and cg_generic_call_builtins, keep
the hbc.rs wrapper with name and signature exact, so no
caller changes.

What it does: materialize the array-view header for a
checked root variable into the caller's scratch slot and
leave its address in rax. A Ty::AView root forwards its
existing header pointer and returns at once, storing no
kind. Otherwise the kind word is 0 for Ty::Arr(n) (lea the
root, mov $n as the length), 1 for
DArr/DArrDyn/DArrS/DArrU and for Ty::Dyn, 2 for DArr2, 3
for DArr3 and 4 for DArr4; the ptr/len pair comes from the
root slot, except Dyn, whose tag-8 guard jumps to
hbc_type_error before the count word at -8(DATA) is read.
Any other type is unreachable!("checked view root").
Measured bounds, kept as they are: mixed/string/fixed-size
roots, DArr2 and DArr3 roots and cells, Arr(n) literals, a
Dyn root holding an array and view forwarding (whole,
chained and by cell) all run; a Dyn root holding a string,
NIL or an integer and a static root compile and type-error
at runtime; scalar, string, hash, boolean, literal and NIL
roots and a DArr4 literal are named checker rejections, so
the kind-4 and unreachable arms are not reached from
checked programs tried; a private/memvar root panics the
compiler elsewhere (pre-existing, excluded from the
probes).

## Audit

The one early return, in the AView arm, moves whole with
the body; no break, continue, closure or recursion. No
thread-local or static is read or written and no
declaration moves; the free names are the Ty and CgLocal
types via super::. The body's two comment lines move with
it; no comment sits above the signature. The asm text, its
@HBC_TAG_KIND@ markers and the emission order are
byte-exact as before, so every caller's .s is unchanged.

DESIGN (whole body as one helper): the arms are one header
layout over one root type sharing the slot; splitting any
arm out would publish a partial header whose caller could
no longer hand the view on. The whole-body input is
already exactly the caller's: the root, the scratch slot
and the output in, the header address in rax out.

EQUIVALENCE: the same root type emits the same header
stores in the same order, the same Dyn guard fires, and
the same view is handed on, exactly as before.

## Move

Span 15 lines, body 13, moved verbatim modulo a uniform
four-space dedent to src/cg_aview_whole_dispatch.rs
(134 lines with header). Inverse check 0/13 lines
different, 0 exempt, run before writing hbc.rs
(move378.py). hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line: 9,387 -> 9,376
lines. Accumulated against c3b9df8e: +4/-26 tracked,
5 git status entries (M src/hbc.rs + 2 dispatch modules
+ 2 notes).

## Verification

Evidence in ~/workspace/hr-gate378/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py); labels378.py multiset identical
  before/after (554 templates, 1,592 occurrences by its
  own pattern).
- Coverage: 5,647 probes (39 new p378: 21 run, 4
  runfail, 9 rejects, 5 winplain) PASS before/after in
  both modes, logs 18,459 lines each, byte-identical
  (4 parallel shards merged to the exact sequential log).
- Assembler-identity gate: 6,545 programs, 0
  differences in both modes, 4,353 .s instrument /
  4,515 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census378-after.log):
compute_int_only alone at 27, then cg_sarr_root alone at
15, then four bodies at 14 (operr_code_for_expr,
dbf_windows_literal_path, dbf_result, cg_dyn_string_unary);
giants emit_asm_inner 3,379, check_stmts 970, real_main
628. The chain chooses; nothing is queued.
