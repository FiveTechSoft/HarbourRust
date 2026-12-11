# HBC-SPLIT-CG-CONCAT-DROP-2026-12-10

Round 182 (local, not pushed, 2026-12-10): the whole top-level
function `cg_concat_drop` moved to new
`src/cg_concat_drop.rs` (90 lines: 79-line header +
comment + fn). The fn (L15767-L15775, 9 lines by brace count)
is the full-kind drop for an OWNED snapshot: it first calls
the stack release for the slot, then emits a tag-8 check
with a null-checked `hbc_dfree` of the payload, and -- only
when a class was defined (CLASSES non-empty at compile time)
and no method result is active -- a tag-13 check with a
null-checked `hrobj_release`. It carries its 2-line own
comment L15765-L15766 ("Full-kind drop for an OWNED
snapshot, including invalid nonstring call returns. Mirrors
Dyn slot cleanup, not the borrowed source's lifetime."),
which moves WITH the fn (round-167 precedent: it documents
this fn, not the batch). The blank L15764 above the comment
is KEPT and the trailing blank L15776 is removed with the
splice (round-174 splice shape), so exactly one blank
remains between `fn cg_concat_snapshot_ex` (closes L15763)
and `fn cg_dyn_dyn_plus`. The splice removes comment + fn +
trailing blank L15765-L15776 (12 lines). `mod
cg_concat_drop;` at hbc.rs L163, right after `mod
cg_concat_snapshot;`. hbc.rs: 27,979 -> 27,968 lines (-11
net: 12 removed, 1 mod line added).

Audit (`~/workspace/hr-gate182/audit182.py`, AUDIT182 OK, 58
checks): braces 13/13 raw (the format strings carry
`{off}` / `{k}` / `{}` placeholders -- round-163 lesson:
brace counts include the format-literal pairs), 2/2 code
(comment+strings stripped); ZERO return / break / continue,
so no return-equivalence argument is needed at all
(round-164/167 shape); ONE closure `|c|` (the CLASSES.with
predicate), capturing nothing -- `c` is its own parameter,
verified by exact-line match (round-176 lesson (2)); ZERO
nested fn items; free names exactly
{`cg_dyn_stack_release`, `fresh_lbl`, `method_results`,
`CLASSES`} (the `c` closure parameter, the `format!` macro
name, the parameters and the fn's own name are not free
names, rounds 159/162/163/164 lessons), so the module needs
exactly one `use super` statement
(`use super::{CLASSES, cg_dyn_stack_release, fresh_lbl,
method_results};`). The release call is already
module-qualified in the body, and the sibling modules use
the same qualified path with the module imported in `use
super` (e.g. cg_dirmake.rs). Labels: exactly two
fresh-label definitions in the raw span (one for the tag-8
object branch, one for the shared drop end), counted as
DEFINITIONS, not jumps (lesson 135) -- the object-branch
label 1 jump + 1 def, the drop-end label 4 jumps + 1 def.
The lesson-160 exact marker `\.Lcs[ifd]\{k\}` catches
NEITHER label here (verified 0 in the audit): it requires a
single-letter suffix, while these labels have multi-letter
suffixes (`obj` / `drop`) -- the per-label exact regexes are
the tool for this fn. The fn gains pub(crate): it is called
from 36 sites -- 30 in hbc.rs itself (18 lines) and 6 in 4
modules (timestamp.rs x3, cg_bit_misc_builtins.rs,
cg_valtype.rs, cg_dirmake.rs x1 each). The three modules
with an explicit `use super::{cg_concat_drop, ...}` line
keep it TEXTUALLY UNCHANGED (it now binds the module);
timestamp.rs uses `use super::*;`, so the module name is in
scope there with no change (round-157 lesson (1) checked:
no other file in src/ calls it). No live line pointers
anywhere name this fn's lines (the L1576x/L1577x hits in
src/ are stale notes about other fns); the two prose
mentions of the name in module comments
(cg_bit_misc_builtins.rs:26, cg_valtype.rs:28) are not
pointers and stay untouched.

The audit failed its first pass with 4 own-check bugs
(round-178 lesson (2)): the raw brace count is 13/13, not
2/2 (format placeholders); the free-name set omitted the
closure parameter `c`; the lesson-160 marker gives 0 on
this span, not 5 (multi-letter suffixes); and the
timestamp.rs call count is 3, not 1 (one call per line over
3 lines). All four were corrected against the real tree
before the move; AUDIT182 OK (58 checks) is saved in
`audit182.log`.

Move (`~/workspace/hr-gate182/move182.py`): the move wrote
the tree correctly first pass (hbc.rs 27,968, module 90
lines, all 36 sites qualified) but failed 1 own post-check
(`post-splice-prev-body` indexed li-3, which is the `    }`
closing the `else` block inside cg_concat_snapshot_ex; the
`.Lcscopy` emission line is li-4 -- same class of bug as
rounds 156/159/173). The tree was verified, not re-moved:
`~/workspace/hr-gate182/verify182.py` re-ran the
post-checks corrected (VERIFY182 OK, 21 checks).

Probes (`~/workspace/hr-gate182/probe182.py`, PROBE182 OK,
120 probes x 2 modes on the before binary): 6 new probes,
all marker counts identical in normal and instrument modes.
The discriminating markers are the two label definitions
and the `jne` to the object-branch label: exactly 1 per
drop call, exclusive to this fn (the release prefix uses
the hashdrop/dynobjdrop labels). `call hbc_dfree` and
`cmpq $8,` are NOT exclusive (background from
cg_dyn_free_old and friends) -- their totals are asserted
as measured, not as drop counts.
- p182-dyndyn-str: Dyn+Dyn string concat, 8 drops
  (success/int/error/catch x 2 slots in cg_dyn_dyn_plus):
  obj/drop defs 8/8, jne 8, je 8, jmp 0, cmp13 0, dfree 15
  (8 drop + 7 background), hrobj_release 0; stdout 'abcd'.
- p182-dyndyn-int: Dyn+Dyn int concat, same drop markers
  (strcpy 4, not 6); stdout 7.
- p182-abs-dyn: `abs(Dyn int)`, cg_dyn_abs emits 2 drops:
  obj/drop defs 2/2; stdout 5.
- p182-minmax-dyn: `min`/`max` of Dyn ints, cg_dyn_minmax
  emits 6 drops per call, 12 total; stdout 3 / 7.
- p182-class-drop: as dyndyn-str but with a class defined
  (CREATE CLASS Dummy, hbclass.ch): the tag-13 arm is live
  -- je to the drop-end label 16 (tag-8 null check + tag-13
  null check per drop), jmp 8 (live over the tag-13 block),
  cmp13 12 (8 drop + 4 background), hrobj_release 14 (8
  drop + 6 background); stdout 'abcd'.
- p182-print-dyn: PRIVATE memvar Dyn + Str literal
  (`? d + "cd"`): takes the Dyn+Dyn path (the Str literal
  snapshots to tag 4), but the int path is pruned as
  statically unreachable (the second operand is a known
  Str, so the str-check jumps straight to the error label)
  -- 6 drops (success/error/catch x 2); stdout 'abcd'.

Peephole note (pre-existing, verified in the `.s`): the
`jmp` to the drop-end label that the fn emits after `call
hbc_dfree` is removed by the default peephole pass
(`peep::peephole`, hbc.rs L27329) when the tag-13 block is
absent -- falling through the object-branch label lands
directly on the drop-end label, so the jump is dead. With a
class defined the tag-13 block sits between the two labels,
the jump stays live, and `jmp` to the drop-end label counts
1 per drop call. The probes assert the measured 0 / 8, not
an assumed 1 per drop.

No isolated fixture for the print-site drop (hbc.rs:17284)
or the data-value drop (hbc.rs:18014): the print of an
owned Dyn result is inside every `?` of a Dyn concat, and
the data-value drop fires only on a Dyn temporary in a data
statement -- covered by gate + manifest.

Verification (logs in `~/workspace/hr-gate182/`):
- Build OK after the move (1m 27s, 9 warnings -- same count
  as before); `cargo test --release` 142/142.
- PROBE182 OK on the after binary too (120 probes x 2
  modes; `probe182-after.log`).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck182.log`).
- Assembler-identity gate over 689 programs (683 from
  list181 + the 6 new p182 fixtures): 0 differences in both
  modes -- instrument 524 with `.s`, normal 526 with `.s`
  (`gate182-instrument-after.log`,
  `gate182-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed).
  Both `results.tsv` have 1998 lines (5 header + 1993
  rows); headers `instrument\ttrue` / `instrument\tfalse`
  verified (`manifest182-instrument-after.log`,
  `manifest182-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 181
  (`audit-labels182-after.log`).
- Accumulated patch (local, not pushed): 14 files modified
  + 172 untracked docs files (167 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 159
  new modules; hbc.rs 52,081 (HEAD) -> 27,968 lines. Next
  push must rebase over remote 17063e7.
