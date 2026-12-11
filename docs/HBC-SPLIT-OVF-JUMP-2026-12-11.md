# HBC-SPLIT-OVF-JUMP-2026-12-11

Round 206: `ovf_jump` moved whole from `src/hbc.rs` to a new
module `src/ovf_jump.rs` (40 lines, measured), same shape as
rounds 166-205 (one module per fn, shared module/fn name,
free names via `super::`).

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-205 uncommitted, hbc.rs 27,727 lines): bigmul_guard
wrapper L17327 (stays), LIT_ORIGIN thread_local! L17328
(stays), fn ovf_jump L17329-L17340 (12 lines); fn ovf_stmt_end
L17344 (next candidate, stays). Post-splice: `mod ovf_jump;`
after `mod ovf_label;` (L181). hbc.rs: 27,727 -> 27,716 lines
(-11 net: 12 lines removed plus 1 mod line).

The fn returns the `jo` for a checked-I64 imul/add: with an
OVF site (an UNTRACED statement -- the site stack pushes
Some) it lazily creates the per-statement label ".Lovs{n}"
(OVF_SEQ counter) and returns `jo .Lovs{n}`; without a site
(a traced statement pushes None) it returns
`jo hbc_static_overflow`. The label is the bigmul guard's
trap (guard emits jae/ja {trap}, ovf_jump emits jo {label},
ovf_stmt_end emits the stub .Lovs{n}: + location + jmp
hbc_static_overflow).

Audit (~/workspace/hr-gate206/audit206.py, AUDIT206 OK):
single contiguous fn span; 0 return/break/continue; braces
7/7 (5 structural -- fn, match, arm, `|| {`, `|c| {` -- plus
2 `{}` format placeholders in ".Lovs{}" and "jo {}\n");
3 closures (`|v|`, `|| {`, `|c| {`) capturing only body
locals and the thread-locals, moving verbatim inside the fn;
only free names OVF_SITES / OVF_SEQ (thread-locals, still in
hbc.rs, via `super::`); the single ".Lovs{}" format string is
the label-creating site, not a collision template. Six call
sites, all `ovf_jump()` in other modules, qualified to the
module path (round-200 precedent): cg_bin_expr.rs:246, :278,
:313 (imm, slot, generic spill) and cg_cell_inc_builtins.rs:60
(cell increment) and cg_index_builtins.rs:105 (`*=` path);
no call sites inside hbc.rs itself. This makes
cg_cell_inc_builtins.rs an 8th modified file in the
accumulated patch.

The ovf_label.rs call site (round-205 note) is qualified as
part of this round: `ovf_jump::ovf_jump()` in src/ovf_label.rs,
and its header comment is updated to past tense (the round-205
header said this qualification would happen in round 206;
the edit also shortens the header by one line, so ovf_label's
body is now one line higher). The `use super::ovf_jump;`
imports in all four caller files stay: after the move the
name denotes the module.

Verbatim: 0 lines different (inverse check in move206.py,
BEFORE writing hbc.rs -- round-122 lesson).

## Coverage: PASS in both modes, before and after

probe206.py, PROBE206 OK; probe206-before/ vs probe206-after/
byte-identical excluding .bin/.exe/.run per the round-129
lesson): 356 probes (8 new p206 + 348 controls p205...p169).
New probes (~/workspace/hr-gate206/probes/, markers measured
on the before binary with measure206.py, mode-stable; label
DEFINITIONS for .Lovs, round-135 lesson):

- p206-cellinc (untraced `a[1]++`, the cg_cell_inc_builtins
  site): the statement is TRACED, so ovf_jump takes the static
  arm -- 0 labels, jo_static 1; prints 7.
- p206-cellinc-pre (`LOCAL b := ++a[1]`): traced, jo_static 1;
  prints 7, 7.
- p206-cellinc-traced (traced `? a[1]++`): jo_static 1; prints
  6, 7 (post-increment value, then the cell).
- p206-cellinc-ovf (`a[1]++` overflows i64): the static `jo`
  fires -> hbc_static_overflow, rc 1 with the overflow message
  + callstack at line 3.
- p206-cellinc-two (two cell incs): jo_static 2; prints 7, 1.
- p206-cellinc-expr (`s += a[1]++`): TWO static sites (the
  cell inc AND the `+=` on s): jo_static 2; prints 6, 7.
- p206-sub (untraced `a := a - 3`, bin_expr `-` path): 1 label
  def, 1 jo, 0 jae/ja; prints 4.
- p206-plus-traced (traced `? a + 3`): jo_static 1; prints 10.

Corrections: a bare `++a[1]` statement is rejected by the
checker ("expected the statement form `++x`; expression
increments require a variable lvalue and an expression
context") -- the pre-increment probe uses `LOCAL b := ++a[1]`
instead. All cell-inc probes exercise ovf_jump's static (`_`)
arm, because cell-inc statements are traced; the
label-creating branch is covered by the p205 probes
(assign/slot/gen/plus) and p206-sub.

## Assembler gate 882/882 PASS in both modes

gate206.sh/list206.txt: the 827-program list of rounds 201-204
plus the 47 unique p201-p205 probe files, plus the 8 new p206
probe files, deduped by basename; 698 with .s in --instrument,
700 in normal, 0 differences; before binary 5962817d... (the
round-205 after binary, rebuilt from the current tree and
compared -- same sha, tree unchanged between rounds) -- after
68e61878... Incident: building list206.txt with `sed
s/205/206/g` on list205.txt also renamed the nine p205 probe
paths to hr-gate206/p206-*, which do not exist; the nine lines
were restored to hr-gate205/p205-* before running, and every
absolute path in the list was checked to exist (the only
absent ones are the nine pre-existing p181/p184 entries from
list205, both-sides-absent, identical per the round-56
lesson). Lesson: when a list is built by sed-renaming the
previous round's list, verify the probe paths of the previous
round still resolve -- sed renames those too.

## Verification

Verified: build OK 1m29s rustc 1.100.1, 9 warnings
(build206-after.log; full rebuild via `touch src/*.rs`,
round-129 lesson, sha identical to the incremental build
after the move, so the gate results stay valid), cargo test
142/142 (cargotest206.log), hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both modes
(bytecheck206.log), audit 0 collisions (539 templates, 1599
occurrences, +4 vs rounds 201-205 -- the four `.Lovs`
mentions in the new module's header comment, round-120
lesson: the audit counts comment text, not a new template or
collision), instrument manifest 2010/2010 row-audited (header
instrument true; results.tsv 2015 lines = 5 header + 2010
rows, all pass=true), normal 2009/2010 (header instrument
false; 2015 lines; 2009 rows pass=true, only FAIL
t230_registry_guard), remote verified at start and end:
544247a, no changes; no rebase or merge. No commit, no push.

Manifest note: the 2010 data rows carry indices 0..2040 with
31 indices skipped identically in both modes (runner skips
non-Linux rows); a first audit script asserted contiguous
0..2009 indices and failed on that -- the row count (2010)
and the runner's own "2010 / 2010 passed" / "2009 / 2010
passed" summaries are the figures to cite, not contiguity.

Gate inputs and before binary in ~/workspace/hr-gate206/.
On top of 1a92ed0 (tree identical to remote 544247a),
uncommitted: 8 modified files (src/hbc.rs,
src/cg_bin_expr.rs, src/cg_cstr_dyn.rs, src/cg_hb_cstr.rs,
src/cg_index_builtins.rs, src/cg_str_dyn_helper.rs,
src/cg_str_hbntos.rs, src/cg_cell_inc_builtins.rs) + 6 new
modules + 5 new notes (19 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with another rebase over remote main. Round 207 started
(ovf_stmt_end, L17333 post-splice).
