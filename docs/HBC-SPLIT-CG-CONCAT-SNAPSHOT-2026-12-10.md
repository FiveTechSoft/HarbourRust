# HBC-SPLIT-CG-CONCAT-SNAPSHOT-2026-12-10

Round 181 (local, not pushed, 2026-12-10): the whole top-level
function `cg_concat_snapshot` moved to new
`src/cg_concat_snapshot.rs` (78 lines: 72-line header +
comment + fn). The fn (L15738-L15740, 3 lines by brace count)
is a one-line dispatcher: its body is exactly the call
`cg_concat_snapshot_ex(e,env,sigs,strs,out,target,false);`
-- no guard, no extra statement. It carries its 3-line own
comment L15735-L15737 ("Each admitted operand is normalized
to an exclusively owned snapshot..."), which moves WITH the
fn (round-167 precedent: it documents this fn, not the
batch). The blank L15734 above the comment is KEPT and there
is NO trailing blank (the next line L15741 is directly `fn
cg_concat_snapshot_ex`), so exactly one blank remains
between `fn hash_cell_borrow` (closes L15733) and `fn
cg_concat_snapshot_ex` (round-174 splice shape). The splice
removes comment + fn L15735-L15740 (6 lines). `mod
cg_concat_snapshot;` at hbc.rs L162, right after `mod
cg_dyn_clone_if_str;`. hbc.rs: 27,984 -> 27,979 lines (-5
net: 6 removed, 1 mod line added).

Audit (`~/workspace/hr-gate181/audit181.py`, AUDIT181 OK, 37
checks): braces 1/1 raw, 1/1 code (comment+strings
stripped); ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); ZERO closures (no `|` bars at all); ZERO nested fn
items; free names exactly {`cg_concat_snapshot_ex`,
`CgLocal`, `Expr`, `Sig`, `Target`} (the `Vec`/`String` std
types, the `false` literal, the parameters and the fn's own
name are not free names, rounds 159/162/163/164 lessons),
so the module needs exactly one `use super` statement
(`use super::{cg_concat_snapshot_ex, CgLocal, Expr, Sig,
Target};`); cg_concat_snapshot_ex is the sibling fn in
hbc.rs (it stays there). Labels: ZERO -- the dispatcher
emits nothing itself; the label definitions live in
cg_concat_snapshot_ex. Call-site map by full name over all
of `src/` (comments+strings stripped, definition excluded):
TWO bare calls, both in hbc.rs itself, both in
cg_string_dyn_concat (L15851, L15857) -- each qualified to
`cg_concat_snapshot::cg_concat_snapshot(...)`. NAME
SHARING: the module is named the same as the fn, so the
call sites qualify to the module path and hbc.rs imports
nothing new -- the name now denotes the MODULE (round-160
lesson (2)); no `_helper` suffix (rounds 159/161/166
precedent). ONE live pointer updated without a line number
(round-165 lesson (2)): src/cg_dyn_clone_if_str.rs:10
named the moved comment with stale lines L15740-L15742
(the true lines were L15735-L15737; the round-180 note
repeated the stale numbers) and now names
src/cg_concat_snapshot.rs; the historical prose mentions in
docs/HBC-SPLIT-CG-DYN-CLONE-IF-STR-2026-12-10.md (lines 16
and 131) are a dated round-180 note and stay untouched.

Coverage: PASS in both modes, before and after
(probe181.py, PROBE181 OK): 6 new probes in
~/workspace/hr-gate181/probes/ plus the 108 round-180/179/
178/177/176/175/174/173/172/171/170/169 probes as controls
(114 probes x 2 modes), exact stdout in both modes with
measured `.s` marker totals. The dispatcher is reached only
from cg_string_dyn_concat, i.e. `+` with one Dyn operand and
the other Str|StrOwn (cg_bin_expr.rs:100); the probes pin
the _ex Dyn branch as reached through it -- one
`.Lcscopy<N>:` / `.Lcsdone<N>:` definition pair per Dyn
operand snapshotted. p181-dynstr-left -- Dyn borrowed local
string + Str literal (`? d + "cd"`, d := "ab"; defs 1/1,
`je .Lcscopy` 2, strcpy 4, strcat 1; stdout 'abcd');
p181-dynstr-right -- Str literal + Dyn borrowed (`? "ab" +
d`, d := "cd"; same markers; stdout 'abcd' -- the first
fixture had d := "ab", stdout 'abab', markers unchanged);
p181-dyn-owned -- PRIVATE memvar Dyn (owned) + Str literal
(`je .Lcscopy` 1 -- the tag-4 arm jumps straight to
`.Lcsdone`; float_clone 0, strcpy 5, float_new 2, cvtsi2sd
34 -- memvar-store background; stdout 'abcd');
p181-strown-dyn -- StrOwn (`local s := "a" + "b"`) + Dyn
borrowed (strcat 2, one from the StrOwn construction
itself; strcpy 4; stdout 'abcd'); p181-dynint -- Dyn int +
Str (the snapshot turns the nonstring into NIL and the
concat dispatch rejects it after both operands evaluated;
run rc 1, 'Error BASE/1081  Argument error: +'; strcpy 3);
p181-dyn-nil -- Dyn NIL + Str (same reject path; run rc 1;
freestr 12, float_release 9 -- one fewer than the int twin,
no int payload to release). The `.Lcscopy`/`.Lcsdone`
definitions are _ex emissions, also reachable directly from
cg_dyn_dyn_plus (Dyn+Dyn, keep_int=true) -- in these
fixtures only the dispatcher calls _ex. No admissible probe
for Dyn+Dyn through the dispatcher (Dyn+Dyn takes
cg_dyn_dyn_plus, which calls _ex directly) -- covered by
gate + the p170-concat-seq control.

Gate: assembler-identity before vs after, 683 programs
(list181.txt: the 677 of round 180 + the 6 new fixtures),
0 differences in BOTH modes (instrument: 524 with .s;
normal: 526 with .s). Full manifest: instrument 1993/1993
(gen/linux-full-instrument-r181, header instrument true,
1998 lines in results.tsv); normal 1992/1993
(gen/linux-full-normal-r181, header instrument false, 1998
lines) -- the single FAIL is tests/t230_registry_guard.prg,
the known instrument-only guard, not a regression. Label
audit (tools/audit_labels.py): 533 distinct templates, 1564
occurrences, 0 brute-force collisions, 0 syntactic
collisions -- identical counts to rounds 178/179/180. Build
OK (9 warnings, as before), cargo test 142/142 after the
move (the before tree is round 180's verified after-tree;
the before binary was built from it and all 114 probes pass
on it); hello (50 bytes) and t1711 byte-exact vs expectation
in both modes, before vs after.

Lessons (own): (1) the round-180 note (and the
cg_dyn_clone_if_str.rs header it was copied from) recorded
the moved comment as L15740-L15742; the true lines were
L15735-L15737 -- the audit caught the stale numbers before
the move, and the pointer is now rewritten without a line
number. Verify every line number the previous round's note
asserts against the tree, don't copy it. (2) The first
p181-dynstr-right fixture (`d := "ab"`, `? "ab" + d`) gave
stdout 'abab', not 'abcd' -- the fixture, not the compiler;
the literal was changed to "cd" and the markers re-measured
identical. (3) `move181.py` follows the round-178/179/180
pattern directly (qualify hbc.rs call sites on the
in-memory lines BEFORE the splice, then splice + insert the
mod in the same list and write once) -- MOVE181 OK first
pass, 48 checks, no repair script needed.

Next candidate: `cg_concat_drop` (L15767-L15775 post-move,
9 lines, fresh_lbl-fed `.Lcsobj`/`.Lcsdrop` labels,
round-160 marker rule applies -- the `.Lcs` prefix is
shared with cg_concat_snapshot_ex, so the exact marker is
the `.Lcsobj{k}` / `.Lcsdrop{k}` form). The byref
Try/IdxCompound fix from round 171 is still pending as
separate non-move work. `cg_expr`/`cg_stmts` remain blocked.
