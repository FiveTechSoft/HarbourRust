# HBC-SPLIT-CG-PRINT-ITEMS-2026-12-11

Round 230: the whole top-level fn `cg_print_items`
(485 lines) moved from `src/hbc.rs` to a new module
`src/cg_print_items.rs` (551 lines, measured), same
method as rounds 14-229, one-module-per-fn as in rounds
166-200. Local only, on top of bfe6bb1 (rounds 201-225,
already pushed as remote 25a4e22; rounds 226-229
accumulated uncommitted): no commit, no push, no
rebase, no merge.

## Choice

Giants re-measured on the post-229 tree (hbc.rs 23,193
lines): type_expr 3,302 (L6061-L9362), parse_stmts
2,494 (L1263-L3756), real_main 1,420 (L21240-L22659),
cg_stmts 1,282 (L15181-L16462), cg_cond_jump 622
(L14053-L14674), cg_print_items 485 (L14676-L15160);
check_stmts 935/14 still has no clean contiguous run
(Assign 191 with one loop continue, SendStmt..Print,
ForEach 307 and AAdd 99 continue-blocked).

cg_print_items was studied first and chosen: it is the
smallest giant, a whole top-level fn with no recursion
and exactly two call sites (the Print arm in cg_stmts
and cg_is_output_call). cg_cond_jump was studied and
deferred: larger (622), recursive (8 self-calls), and
imported by five sibling modules (cg_dynchain, cg_iif,
cg_land_lor_cmp, cg_lnot_dyn, cg_stmt_if_while) plus
one hbc.rs call site, so its move touches more files
for the same kind of gain. It is the natural next
candidate.

## What moved

The whole fn, verbatim: the body keeps its original
sixteen-space base indent (no dedent; indent histogram
{0: 2, 16: 102, 20: 78, 24: 158, 28: 105, 32: 38,
36: 2}), no blank lines, no multiline-string
continuations. The only changed line is the signature,
which gains `pub(crate)`. The inverse check in
move230.py compares 0 lines different BEFORE writing
hbc.rs. No fn-specific header comment moves with it
(none exists above the fn; the CgFrame comment after
it stays in hbc.rs, now directly after cg_cond_jump
with one blank line). The module header contains no
hbc.rs line numbers.

Post-splice: `mod cg_print_items;` after
`mod check_stmt_arrset_memvarset;` (L206). Call sites
qualified to the module path (module and fn share the
name, round-200 precedent): the Print arm in cg_stmts
(now L15069) and cg_is_output_call.rs L140, whose
`use super::{cg_print_items, ...}` import is unchanged
and now names the module (that file is the one extra
modified file this round, one line). hbc.rs: 23,193
-> 22,708 lines (-485 net: 485 fn lines and 1 of the
2 surrounding blank lines removed, 1 mod line added).

Audit (~/workspace/hr-gate230/audit230-before.log):
1 return (inside the pend_kind closure), 17 continue
and 1 break, all internal to this whole fn; braces
121/121; closures capture only parameters and locals.
Free names via super::: types CgLocal, Expr, Sig,
Target, Ty; fns cg_expr, cg_f64_load, cg_num,
expr_mentions, fresh_lbl, print_lbl; sibling modules
cg_concat_drop, cg_dyn_clone_if_str,
cg_dyn_stack_release, cg_iif_out_rawdyn, cg_value,
dyn_expr_owned, expr_ty, hash_cell_borrow,
method_results, timestamp (qualified at the use
sites); thread-locals CLASSES, CURDIR_LINUX_NATIVE,
DBF_USED, NUM_LOCALS, THREADS. The thread-locals stay
defined in hbc.rs (shared with other fns; none is
exclusive to this cluster, so none moves with it).

The fn renders a print item list for the Print
statement (? / ??) and the QOut/QQOut/OutStd/OutErr
builtins, selected by the (inline, raw, stderr)
triple: every item is evaluated first and pushed as a
{tag, payload} pair (raw-Dyn iif arms, DArr2 child and
DArrS element cells, NumLocal/F64 pairs, renders-empty
array/hash variables, object pointers, snapshot-cloned
borrowed Dyn cells), with a landing pad releasing
already-pushed owned pairs if a later item throws;
then the render loop walks the pairs (separators,
console space hold, per-type printers, date widths,
Dyn date/timestamp dispatch, owned releases), and the
fragment is post-processed for DBF, gtstd and stderr
routing.

## Verification

Coverage: PASS in both modes, before and after
(probe230.py, PROBE230 OK; probe230-before/ vs
probe230-after/ byte-identical excluding .bin, diff 0
lines): 657 probes (16 new p230 + 641 controls). New
probes (markers measured on the before binary,
mode-stable; freestr/strcpy/float_new/alloc/
float_release call counts plus exact raw stdout with
230-specific strings): basic (?/?? multi-item, int/
string/bool/float, trailing spaces), qout (QOut/QQOut
Dyn), outstd (raw triple, array/hash renders-empty,
empty call), outerr (stderr routing, empty call),
dyn (Dyn int/string/NIL/bool snapshot path),
empty-arr-hash, strown (owned string temporaries),
pad (multiple owned pairs, landing pad), iif (raw-Dyn
cell arm, both orientations), darr2 (child cell),
darrs (string element), date (Date render, Year/
Month/Day widths), num (F64/NumLocal), order (item
evaluation order with nested ??), empty (?/??/QOut()/
QQOut() with no items) and bool-int.

Assembler gate 1244/1244 PASS in both modes (972 with
.s in --instrument, 974 in normal, 0 differences; list
230 is the 1228 of round 229 plus the 16 p230 probes
appended; a .s absent on both sides counts as
identical, *.stdout excluded). Before binary
e0b92d63... (the post-229 tree, rebuilt with a full
touch, same sha as the round-229 after binary), after
66d564de...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged before/after --
tools/audit_labels.py on both trees), instrument
manifest 2010/2010 (header instrument true;
results.tsv 2015 lines), normal 2009/2010 (header
instrument false; 2015 lines; only FAIL
t230_registry_guard, the instrument-only guard, not
fixed).

Remote verified 25a4e22 at start and end, unmoved
during the round; no rebase or merge. No commit, no
push. Gate inputs, before-tree copy (rsync excluding
target/.git/gen) and before binary in
~/workspace/hr-gate230/. On top of bfe6bb1,
uncommitted: 2 modified files (src/hbc.rs,
src/cg_is_output_call.rs) + 5 new modules + 5 new
notes (12 git status entries; gen/ ignored). Rounds
keep accumulating locally; the next push is prepared
with a rebase over remote main (now 25a4e22) and
Antonio's direct order in chat.

Next candidates, re-measured on the post-move tree
(hbc.rs 22,708 lines): cg_cond_jump 622 at
L14054-L14675 (whole fn; recursive, five importing
sibling modules plus one hbc.rs call site to qualify)
is the smallest remaining giant; then cg_stmts 1,282
at L14696, real_main 1,420 at L20755, parse_stmts
2,494 at L1264, type_expr 3,302 at L6062. Inside
check_stmts (935 lines, 14 arms, L10723-L11657) still
no clean contiguous run: Assign (191, 1 continue),
SendStmt..Print, ForEach (307) and AAdd (99) stay
continue-blocked.
