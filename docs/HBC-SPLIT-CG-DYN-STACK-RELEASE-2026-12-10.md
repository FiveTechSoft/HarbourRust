# HBC-SPLIT-CG-DYN-STACK-RELEASE-2026-12-10

Round 179 (local, not pushed, 2026-12-10): the whole top-level
function `cg_dyn_stack_release` moved to new
`src/cg_dyn_stack_release.rs` (105 lines: 82-line header +
2-line comment + 21-line fn). The fn (L15731-L15751, 21 lines
by brace count) releases a tag-4 snapshot at an rsp offset:
first a float release of the cell, then -- if the tag is 4 --
a freestr of the payload, then -- only when a class method is
being compiled (`method_results::active()`) -- a tag-13 object
release; `preserve` parks the rax/rdx result pair on the stack
around each destructive step. The 2-line comment L15729-L15730
moves WITH the fn (it documents exactly this fn's contract);
the 4-line "Layout pass" comment L15724-L15727 stays in
hbc.rs (it documents the layout pass above, round-175/176/177
precedent). The splice removes comment + fn L15729-L15751 (23
lines); there is NO trailing blank (`fn hash_cell_borrow`
starts directly at L15752), and the blank L15728 is KEPT, so
exactly one blank remains between the Layout comment and
hash_cell_borrow (round-174 splice shape). `mod
cg_dyn_stack_release;` at hbc.rs L160, right after `mod
dyn_expr_owned;`. hbc.rs: 28,011 -> 27,989 lines (-22 net: 23
removed, 1 mod line added).

Audit (`~/workspace/hr-gate179/audit179.py`, AUDIT179 OK, 92
checks): braces 24/24 raw, 14/14 code (comment+strings
stripped); ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); ZERO closures (no `|` bars at all); ZERO nested fn
items; parameter use `out` 13, `off` 5, `preserve` 9, `base` 3,
`k` 4 (body lines only, signature excluded); free names
exactly {`fresh_lbl`, `method_results`} (the `format!` macro,
the `String` std type, the method names after `.`/`::` and
the fn's own name are not free names, rounds 159/162/163/164
lessons), so the module needs exactly one `use super`
statement (`use super::{fresh_lbl, method_results};`);
fresh_lbl is the top-level fn at hbc.rs:788, method_results
the module at hbc.rs:18. Labels: FOUR occurrences in the raw
span, all fresh_lbl-fed -- the hashdrop label (jump + 1
definition) and the dynobjdrop label (jump + 1 definition);
ONE definition each (round-135 lesson). Call-site map by
full name over all of `src/` (comments+strings stripped,
definition excluded): SEVENTY-TWO bare calls -- 29 in hbc.rs
over 27 lines (L27737 and L27739 carry TWO calls each) plus
43 in 21 modules -- each qualified to
`cg_dyn_stack_release::cg_dyn_stack_release(...)`; every
calling module already imports the name in its `use super`
line, which stays textually identical (round-160 lesson
(2)); the two `use super::*;` callers (method_arrays.rs:2,
method_results.rs:2) need no import change (round-166
lesson (3)). No `_helper` suffix (no same-named fn/module
anywhere). ONE live pointer updated without a line number
(round-165 lesson (2)): src/cg_ext_call.rs:37 ("at
hbc.rs:15882", already stale vs the true L15731) now names
src/cg_dyn_stack_release.rs; the two prose mentions in
src/dyn_expr_owned.rs:13,16 describe the ROUND-178 splice
itself and stay untouched.

Coverage: PASS in both modes, before and after
(probe179.py, PROBE179 OK): 7 new probes in
~/workspace/hr-gate179/probes/ plus the 95 round-178/177/
176/175/174/173/172/171/170/169 controls (102 probes x 2
modes), exact stdout in both modes with measured `.s` marker
totals. p179-asc-dyn -- preserve=false off=0 tag-4 arm
(`asc` over a Dyn local string; cg_asc_dyn calls the fn
twice, hashdrop defs 2; stdout 97); p179-asc-int -- non-Dyn
control (every marker 0; stdout 97); p179-hgetdef-owned --
preserve=false off=32 (`hb_HGetDef` with an owned Dyn
default; hashdrop defs 2; stdout canary / 0);
p179-hsetdef-owned -- preserve=true off=16 (`hb_HSetDef`
with an owned Dyn default; whole-file markers IDENTICAL to
hgetdef-owned -- the preserve/off difference does not show
in whole-file counts and is covered by the gate byte-compare;
stdout canary / 0); p179-method-tag13 -- the tag-13 arm
(verbatim copy of tests/method-arrays-b2/basic.prg, a B2
program; hashdrop defs 5, dynobjdrop defs 5; stdout 4 4 r3 /
5 5 tail); p179-ntos-dyn -- owned=TRUE (`hb_ntos` over a
PRIVATE memvar Dyn int; the helper calls the fn on all three
branches, hashdrop defs 4, cvtsi2sd 36 memvar background;
stdout 42); p179-ntos-borrowed -- owned=FALSE control (LOCAL
Dyn int; the helper emits NO release, hashdrop defs 0;
stdout 42). Tried and DISCARDED (measured, not pinned):
`hb_asc` is not a builtin -- the name is `asc`; a hand-made
class fixture with `asc(d)` in main or in a method fails
once B1/B2 is active (the checker rejects `asc(Dyn)`: "B1
Dyn builtin consumer `asc` is not covered") in main AND in
the method; a method with no `{}` leaves method_results
inactive (dynobjdrop defs 0); a `fwd(o)` helper sending
`o:Get()` to its Dyn param does NOT activate it either (Get
is a pinned class method, so the param is never recorded in
PARAMS); only a B2 program -- a METHOD body containing `{}`
(DArrNew), which sets method_arrays active -- emits the
tag-13 arm. No admissible run probe for the preserve=true
arm's stack choreography beyond hsetdef-owned, nor for the
tag-13 arm outside a B2 program -- both covered by gate +
manifest.

Gate: assembler-identity before vs after, 671 programs
(list179.txt: the 664 of round 178 + the 7 new fixtures),
0 differences in BOTH modes (instrument: 512 with .s;
normal: 514 with .s). Full manifest: instrument 1993/1993
(gen/linux-full-instrument-r179, header instrument true,
1993 rows); normal 1992/1993 (gen/linux-full-normal-r179,
header instrument false, 1993 rows) -- the single FAIL is
tests/t230_registry_guard.prg, the known instrument-only
guard, not a regression. Label audit
(tools/audit_labels.py): 533 distinct templates, 1564
occurrences, 0 brute-force collisions, 0 syntactic
collisions -- identical counts to round 178. Build OK (9
warnings, as before), cargo test 142/142 before and after;
hello (50 bytes) and t1711 byte-exact vs expectation in both
modes, before vs after.

Lessons (own): (1) the dynobjdrop definition line uses an
INLINE format capture (`.Ldynobjdrop{k}:` with NO `,k`
argument -- `{k}` captures the local directly, unlike the
hashdrop line's positional `{}` + `,k`); a sed/awk read
showed `,k` but the byte truth had none -- the audit's
verbatim check caught it, and the move script's pre-check
aborted safely pre-write (tree untouched) on the same line
before the byte-surgery fix. Verify long format lines
byte-for-byte, not by eye. (2) The first audit pass failed
4 of its own checks: two body-use counts (off 5 not 6,
preserve 9 not 10 -- the signature line must be excluded
from body counts), the hbc call-line count (27 lines, not
26 -- 29 calls over 27 lines), and the dynobjdrop line
above. Verify audit counts against the tree before the
move. (3) `move179.py` qualifies hbc.rs call sites on the
in-memory lines BEFORE the splice (pre-splice numbers still
valid), then splices + inserts the mod in the same list and
writes once -- the round-178 repair pattern, applied
directly (MOVE179 OK first pass, 138 checks, no repair
script needed).

Next candidate: `cg_dyn_clone_if_str` (L15734-L15738
post-move, 5 lines, no own comment -- the comment above it
belongs to `cg_concat_snapshot`). The byref Try/IdxCompound
fix from round 171 is still pending as separate non-move
work. `cg_expr`/`cg_stmts` remain blocked.
