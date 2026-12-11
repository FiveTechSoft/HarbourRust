# HBC-SPLIT-CG-DYN-FREE-OLD-2026-12-10

Round 173 (local, not pushed, 2026-12-10): `cg_dyn_free_old`
(L15727-L15742), 16 lines, moved whole to its own new module
`src/cg_dyn_free_old.rs` (75 lines, measured). The fn is the
Dyn-slot write prelude: every store into a Dyn slot first
releases a live tag-4 payload -- an unconditional heap-float
release (`call hbc_float_release`), then a tag chain over the
slot with fresh numeric labels: tag 4 -> `hbc_freestr`, tag 8
-> `hbc_dfree` (with `-8(DATA)` as the live count), and, only
when any class is defined in the program (`CLASSES` non-empty),
tag 13 -> `hrobj_release`; tag 2 (borrowed) and scalar tags own
nothing. The 5-line "Dyn slot write preludes (hk242)" comment
L15722-L15726 moves WITH the fn: it sits directly above it with
no blank between and documents exactly this fn's contract
("Every store into a Dyn slot first releases a live tag-4
payload"). The 4-line "Layout pass" comment L15718-L15721 stays
in hbc.rs: it documents the layout pass above
(`object_dyn_slots` closes L15716; "the codegen walk below
rebuilds the exact same env, so offsets match"), not this fn.
The splice removes comment + fn L15722-L15742 (21 lines) and
KEEPS the trailing blank L15743, so exactly one blank remains
between the Layout comment and the Extend-System comment
(round-169 splice shape, blank kept instead of removed because
the comment above the move is not part of it). One `mod` line
is added after `mod dyn_live_cg;` (L153): `mod
cg_dyn_free_old;` (L154). hbc.rs 28,182 -> 28,162 lines.

Audit (`~/workspace/hr-gate173/audit173.py`, AUDIT173 OK, 84
checks, first pass): braces 3/3 on the 16-line fn (strings and
comments stripped); ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); ONE closure, moving verbatim with the body
(round-120): `CLASSES.with(|c| !c.borrow().is_empty())`
captures nothing -- its body uses only its own parameter `c`
(`.borrow()`, `.is_empty()` are methods on `c`); the body line
holds exactly 2 `|` bars (verified by script, not by hand --
round-172 lesson (1) on miscounting bars). Free names exactly
{`CLASSES`, `fresh_lbl`} (the `format!` macro, the method
names after `.` -- push_str, with, borrow, is_empty -- the
params/locals out/off/k/c, the `String` std type in the
signature and the fn's own name are not free names, rounds
159/162/163/164 lessons), so the module needs exactly one
`use super` statement (`use super::{CLASSES, fresh_lbl};`);
CLASSES is the thread_local at hbc.rs:4461
(`RefCell<Vec<ClassInfo>>`); fresh_lbl is the top-level fn at
hbc.rs:782; both already resolve via `use super` in moved
modules (cg_send.rs:69 imports both -- precedent). Labels
live inside the format literals, so the audit counts them on
the RAW span (round-160 lesson): `.Ld8a` 4, `.Ld8b` 2,
`.Ld8z` 12, total 18. Per emission the no-classes branch has
Ld8a 2 / Ld8z 5 and the CLASSES branch Ld8a 2 / Ld8b 2 /
Ld8z 7 (counted from the format strings and confirmed by the
script totals on the whole fn). `fresh_lbl` 1x, CLASSES 1x.
Parameter use (body lines, signature excluded): out 3x (the
three push_str calls), off 12x (float line 2 + CLASSES branch
6 + no-classes branch 4), k 19x (1 binding + 11 CLASSES-branch
placeholders + 7 no-classes placeholders). Call-site map by
full name over all of `src/` (comments+strings stripped,
definition excluded): SEVENTEEN bare calls -- thirteen in
hbc.rs itself (L18022, L18081, L18784, L19462, L19570,
L19897, L19943, L19956, L19988, L19998, L20042, L20051,
L20059) and four in already-moved modules via `use super::{...,
cg_dyn_free_old, ...}` (cg_send.rs:325, cg_seq_set_self.rs:173
and :184, cg_str_builtins.rs:209) -- all qualified to
`cg_dyn_free_old::cg_dyn_free_old(...)`, while the three
`use super` lines stay textually identical (round-160 lesson
(2): the imported name now denotes the MODULE, and only the
call site qualifies). Comment-only mentions left in place
(no line numbers, still valid): cg_date_math_builtins.rs:86,
cg_send.rs:32, cg_seq_set_self.rs:43 and :46,
cg_str_builtins.rs:20. No live line-number pointer to the fn
anywhere in `src/` (the hk242 mention at hbc.rs:13457 is a
different comment about the tag-4 casilla at a call site, not
a pointer to this fn). No `_helper` suffix (no same-named
fn/module anywhere).

Move (`~/workspace/hr-gate173/move173.py`): every slice
verified verbatim BEFORE any file was written (round-122
lesson); the new module is built from the exact hbc.rs span
(comment + fn) with only `pub(crate) ` added to the
signature, so the two ~600-char format lines are never
retyped; call-site substitution is code-only with a
string-skipping scanner (round-168 lesson (1)). LESSON
(173): the first run of move173.py wrote the tree correctly
and then failed ONE of its own post-checks,
`post-splice-prev-close` -- it indexed the
`object_dyn_slots` close at li-6, but between the close and
the Layout comment there is a blank line (pre-move L15717),
so the close is at li-7 (same class of bug as rounds 156/159:
assert index vs real splice). The tree was already in the
correct post-move state (28,162 lines, mod line at L154,
splice region `}` / blank / Layout comment / blank /
Extend-System comment, 17 qualified call sites, single def
in `src/cg_dyn_free_old.rs:60`); `verify173.py` re-ran the
post-checks with the corrected index: VERIFY173 OK (37
checks). move173.py itself was patched with the corrected
index for the record. The module header carries no literal
label marker (round-149 lesson).

Coverage (`~/workspace/hr-gate173/probe173.py`, PROBE173 OK
on the before binary and on the after binary, 0 failures;
49 probes x 2 modes: the 6 new probes plus the round-172
probes and the round-171/170/169 controls, copied verbatim).
New probes in `~/workspace/hr-gate173/probes/`, whole-file
marker counts in the `.s` (the Ld8 labels are emitted ONLY
by this fn, so whole-file counts discriminate; the
float/freestr/dfree totals also include print-temp and
epilogue emissions from other helpers):
- p173-dynstr (run): no-classes branch, 4 Dyn-slot stores
  (string, longer string, int, string): float 11, freestr 14,
  dfree 7, hrobj 0, Ld8a 8 / Ld8b 0 / Ld8z 20 (4 emissions x
  Ld8a 2 / Ld8z 5); stdout `"\nabc\nabcdefgh\n         5\nz"`.
- p173-dynarr (run): no-classes branch, 3 stores (array,
  array, int): float 7, freestr 10, dfree 6, hrobj 0, Ld8a 6 /
  Ld8b 0 / Ld8z 15; stdout `"\n         3\n         2\n         7"`.
- p173-dynfloat (run): no-classes branch, 3 stores (float,
  float, int): float 9, freestr 12, dfree 6, hrobj 0, Ld8a 6 /
  Ld8b 0 / Ld8z 15; stdout `"\n         1.5\n         2.5\n         3"`.
- p173-dynint (run): control, 2 int stores: float 6, freestr
  9, dfree 5, hrobj 0, Ld8a 4 / Ld8b 0 / Ld8z 10; stdout
  `"\n         2"`.
- p173-dynstrcls (run): CLASSES branch -- a dummy class is
  defined, so every emission takes the tag-13 arm: same 4
  stores as dynstr, float 11, freestr 14, dfree 7, hrobj 7,
  Ld8a 8 / Ld8b 8 / Ld8z 28 (4 emissions x Ld8a 2 / Ld8b 2 /
  Ld8z 7); stdout identical to dynstr.
- p173-dynobj2 (run): CONTROL with 0 Ld8 markers. A Dyn
  PARAM holding an object, overwritten with a fresh object,
  does NOT go through this fn: the param-assign path emits a
  specialized `test %rdi / call hrobj_release` release (the
  checker knows the old value is an object) and the `?`
  print temp uses the `.Lhashdrop` path (float_release +
  `cmpq $4` + freestr, no Ld8 labels). Markers float 1,
  freestr 3, dfree 0, hrobj 4, Ld8a/b/z 0; stdout
  `"\n         7\n         7\nNIL"`. (The first attempt,
  p173-dynobj with `LOCAL o`, never reached the fn at all:
  `o := A()` infers a static Obj type for the local, so no
  Dyn prelude is emitted -- fixture deleted, precedent
  169/151: document paths without an admissible probe rather
  than forcing one.)

Verification (all logs in `~/workspace/hr-gate173/`):
`cargo build --release` OK (9 warnings, as before, full
rebuild from touched sources); `cargo test --release`
142/142 before and after; hello (50 bytes) and
`t1711_dyn_cstr_collision_pos` byte-exact vs expectation in
both modes (`bytecheck173.sh`, `bytecheck173.log`).
Assembler-identity gate (`gate173.sh`, list of 593 programs
= the round-172 list plus the 6 new probe programs plus
`t657_dyn_str_assign`, the hk242 oracle fixture): 0
differences in instrument mode (460 with `.s`) and in normal
mode (461 with `.s`). Full manifest, runner rebuilt in the
persistent workspace (`run-manifest173`, round-162 lesson):
instrument 1993/1993 before and after
(`gen/linux-full-instrument-r173-before` / `-after`, header
`instrument\ttrue`, `results.tsv` 1998 lines = 5 header +
1993 rows, 1993 `pass=true`); normal 1992/1993 before and
after, the only failing row being t230 (`tests/
t230_registry_guard.prg`, the instrument-only guard -- the
known normal-mode ceiling, not a regression)
(`gen/linux-full-normal-r173-before` / `-after`, header
`instrument\tfalse`); before/after `results.tsv` diffs
contain only the compiler-path header line
(`manifest-diff-instrument173.log`,
`manifest-diff-normal173.log`). Label-collision audit
(`tools/audit_labels.py`, `audit-labels173-after.log`): 533
templates, 1564 occurrences, 0 collisions -- identical to
rounds 160-172; the moved fn's labels are fresh-numbered per
emission.

Accumulated unpushed patch: 13 modified files + 163 new
notes + 150 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,162 lines. Remote main is a6770a8 (verified in
vivo at the close of round 172, no rebase in this round);
the next push must rebase over a6770a8 (not b229508,
c61b28d, 72a9782 or 920a742). Round 174 started (next
candidate by position, post-splice: `cg_ext_call`
(L15733-L15805, 73 lines, the Extend-System C boundary);
`cg_expr`/`cg_stmts` remain the known blocked cases;
follow-up fix (not a move): the missing Stmt::Try arm in
the three byref walks -- collect_byref_variants,
scan_byref_stmts, byref_names_in -- plus the missing
IdxCompound arm in scan_byref_expr).
