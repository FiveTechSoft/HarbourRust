# HBC-SPLIT-CG-DYN-CLONE-IF-STR-2026-12-10

Round 180 (local, not pushed, 2026-12-10): the whole top-level
function `cg_dyn_clone_if_str` moved to new
`src/cg_dyn_clone_if_str.rs` (87 lines: 82-line header +
5-line fn). The fn (L15734-L15738, 5 lines by brace count)
clones a Dyn value at a boundary: first `call
hbc_float_clone`, then -- if the tag is 2 (Str) or 4 (StrOwn)
-- a `call hbc_strcpy` of the payload; only while a class
method is being compiled (`method_results::active()`) it
first emits the tag-13 `call hrobj_retain` guard (`cmp $13,
%rax` / `jne 86f` / `86:`). It has NO own comment: the blank
L15733 above it is KEPT and the blank L15739 below it is
removed with the splice, so exactly one blank remains
between `fn hash_cell_borrow` (closes L15732) and the
`cg_concat_snapshot` comment L15740-L15742 (round-174 splice
shape). The splice removes fn + trailing blank L15734-L15739
(6 lines). `mod cg_dyn_clone_if_str;` at hbc.rs L161, right
after `mod cg_dyn_stack_release;`. hbc.rs: 27,989 -> 27,984
lines (-5 net: 6 removed, 1 mod line added).

Audit (`~/workspace/hr-gate180/audit180.py`, AUDIT180 OK, 73
checks): braces 2/2 raw, 2/2 code (comment+strings
stripped); ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); ZERO closures (no `|` bars at all); ZERO nested fn
items; parameter use `out` 3 (body lines only, signature
excluded); free names exactly {`method_results`} (the
`push_str` / `active` method names after `.`/`::`, the
`String` std type and the fn's own name are not free names,
rounds 159/162/163/164 lessons), so the module needs exactly
one `use super` statement (`use super::{method_results};`);
method_results is the module at hbc.rs:18. Labels: ZERO
fresh_lbl labels; THREE fixed numeric local labels (86, 88,
89), one forward jump + one definition each (6 occurrences
in the raw span) -- numeric labels are reusable by design in
GAS (86f/88f/89f), so no collision question arises. Call-site
map by full name over all of `src/` (comments+strings
stripped, definition excluded): THIRTY bare calls -- 11 in
hbc.rs plus 19 in 10 modules (cg_array_builtins 3,
cg_eval_pcount_builtins 1, cg_generic_call_builtins 1,
cg_hash_scan_builtins 6, cg_iif 1, cg_iif_tagged 1,
cg_mutex_builtins 1, cg_send 2, cg_seq_set_self 2,
cg_threadstart_builtins 1) -- each qualified to
`cg_dyn_clone_if_str::cg_dyn_clone_if_str(...)`; every
calling module already imports the name in its `use super`
line, which stays textually identical (round-160 lesson
(2)); no `use super::*;` caller among them (round-166
lesson (3)). No `_helper` suffix (no same-named fn/module
anywhere). ONE live pointer updated without a line number
(round-165 lesson (2)): src/cg_iif_tagged.rs:47 ("at
hbc.rs:15800", already stale vs the true L15734) now names
src/cg_dyn_clone_if_str.rs; the historical prose mentions in
hbc.rs:13984,14547,18432 and cg_generic_call_builtins.rs:278
carry no line number and stay untouched.

Coverage: PASS in both modes, before and after
(probe180.py, PROBE180 OK): 6 new probes in
~/workspace/hr-gate180/probes/ plus the 102 round-179/178/
177/176/175/174/173/172/171/170/169 probes as controls (108
probes x 2 modes), exact stdout in both modes with measured
`.s` marker totals. p180-print-dyn-str -- the `?` print path
(hbc.rs:17005) over a borrowed Dyn local string (`local d :=
NIL; d := "ab"`; float_clone 2; stdout 'ab');
p180-print-dyn-int -- same path over a borrowed Dyn local
int (float_clone 2, strcpy 2; stdout 42);
p180-iif-dyn-str -- the iif path (cg_iif.rs:176-177), both
arms Ty::Dyn (float_clone 4; stdout 'ab');
p180-data-dyn -- the DATA-value path (cg_data_value Ty::Dyn
arm, hbc.rs:15130), a Dyn method param assigned to a class
DATA slot (`::s := v`; float_clone 1, hrobj_retain 3; stdout
'hello'); p180-foreach-dyn -- FOR EACH over an array of
strings with a Dyn loop var (float_clone 1; stdout x / y / z
/ 987); p180-method-tag13 -- the tag-13 retain guard
(verbatim copy of tests/method-arrays-b2/basic.prg, a B2
program; float_clone 9, hrobj_retain 13; stdout 4 4 r3 / 5 5
tail). The `call hbc_float_clone` immediately followed by
`cmp $2, %rax` / `je 88f` / `cmp $4, %rax` in the `.s` is
exactly this fn's emission, verified by reading the `.s`.
Tried and DISCARDED (measured, not pinned): a PRIVATE memvar
Dyn (`private s := "hello"`, `? s`) is owned, so the print
path skips the clone (float_clone 0); a StrOwn local in iif
(`local s := "a"+"b"`, `? iif(.T., s, 42)`) fails the
both-arms-Dyn guard (float_clone 0); FOR EACH over a STRING
takes the string machinery, not cg_foreach_obj (float_clone
0). The hashdrop/dynobjdrop counts pinned in the iif (1),
data-dyn (1) and method-tag13 (5/5) probes are background
from cg_dyn_stack_release emissions elsewhere in those
programs, not from this fn. No admissible run probe for the
tag-13 arm outside a B2 program, nor for the tag-2 vs tag-4
distinction as a static marker (both tags take the same
strcpy branch) -- both covered by gate + manifest.

Gate: assembler-identity before vs after, 677 programs
(list180.txt: the 671 of round 179 + the 6 new fixtures),
0 differences in BOTH modes (instrument: 518 with .s;
normal: 520 with .s). Full manifest: instrument 1993/1993
(gen/linux-full-instrument-r180, header instrument true,
1998 lines in results.tsv); normal 1992/1993
(gen/linux-full-normal-r180, header instrument false, 1998
lines) -- the single FAIL is tests/t230_registry_guard.prg,
the known instrument-only guard, not a regression. Label
audit (tools/audit_labels.py): 533 distinct templates, 1564
occurrences, 0 brute-force collisions, 0 syntactic
collisions -- identical counts to rounds 178/179. Build OK
(9 warnings, as before), cargo test 142/142 before and
after; hello (50 bytes) and t1711 byte-exact vs expectation
in both modes, before vs after.

Lessons (own): (1) the first bytecheck run failed all four
cases with missing `.exe` files -- the script was run from
home, so the relative `tests/...` paths did not resolve
(round-170/172 lesson: run bytechecks from the repo root);
re-run from the repo root passes. (2) The first probe run
failed 8 marker checks: the p180 entries had asserted
hashdrop/dynobjdrop 0, but iif/data-dyn/method-tag13 carry
background `.Lhashdrop`/`.Ldynobjdrop` definitions from
cg_dyn_stack_release emissions elsewhere in those programs
-- pinned to the measured values (1, 1, 5/5) instead; the
moved fn emits no fresh_lbl labels at all. (3) `move180.py`
qualifies hbc.rs call sites on the in-memory lines BEFORE
the splice, then splices + inserts the mod in the same list
and writes once -- the round-178/179 pattern, applied
directly (MOVE180 OK first pass, 86 checks, no repair
script needed). (4) The module header must not mention a
label marker literally (round-149): the first draft wrote
"ZERO fresh_lbl `.L` labels" and the header check would
have failed it; fixed to "ZERO fresh_lbl labels" before
running the move.

Next candidate: `cg_concat_snapshot` (L15738-L15740
post-move, 3 lines, one-line dispatcher to
`cg_concat_snapshot_ex` with `keep_int=false`; its 3-line
comment L15735-L15737 belongs to it -- the comment moved
with the fn in the round-179 sense is the one directly
above, no blank between). After it, `cg_concat_drop`
(L15772-L15780, 9 lines, fresh_lbl-fed `.Lcsobj`/`.Lcsdrop`
labels, round-160 marker rule applies). The byref
Try/IdxCompound fix from round 171 is still pending as
separate non-move work. `cg_expr`/`cg_stmts` remain blocked.
