# HBC-SPLIT-CG-STMT-ASIZE-SUB-2026-12-11

Round 218: the unguarded `Stmt::ASize` arm plus the
AAddSub/ASizeSub family (7 arms, 235 lines) of `cg_stmts`
moved together from `src/hbc.rs` to a new module
`src/cg_stmt_asize_sub.rs` (282 lines, measured), same
method as rounds 14-217. Tenth arm extraction from
`cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-217 uncommitted, hbc.rs 26,081 lines): fn
cg_stmts L17344-L19398 (2,055 lines, 41 top-level match
arms). ASize (unguarded) L18618-L18633 (16), AAddSub
L18634-L18712 (79), ASizeSub L18713-L18731 (19), AAddSub2
L18732-L18766 (35), ASizeSub2 L18767-L18788 (22), AAddSub3
L18789-L18826 (38), ASizeSub3 L18827-L18852 (26); the AFill
replacement arm ends L18617 above and HSet starts L18853
below. No arm in the span carries a guard (the Dyn-guarded
ASize arm moved in round 216 and stays above the AFill
arm, so the or-pattern ASize below still only sees the
non-Dyn case). Post-splice: `mod cg_stmt_asize_sub;` after
`mod cg_stmt_afill;` (L193), a single or-pattern
replacement arm at L18619 where ASize stood, HSet now
L18620, cg_stmts now L17345-L19165 (1,821 lines, 35
top-level arms). hbc.rs: 26,081 -> 25,848 lines (-233 net:
235 arm lines removed, 1 replacement arm and 1 mod line
added).

The single or-pattern replacement arm preserves match
order and exhaustiveness exactly. A `handles` guard would
break exhaustiveness: cg_stmts has no wildcard arm
(round-209 lesson).

All 235 lines are code (indent 12-36; no multiline-string
continuations) and dedent four spaces uniformly. The
inverse check in move218.py re-indents and compares 0
lines different, BEFORE writing hbc.rs (round-122 lesson).

ASize on a typed array (kind by element type: flat,
arrays, strings, three levels; DArrRef by owner-cell
address) and AAdd/ASize on a subarray at one, two and
three index levels: index first, then the value/size,
bounds-checked pair walks, a NIL casilla is the clean
aadd/asize error, and the DArr3 middle level materializes
a static literal or copies/moves a variable child.

Audit (~/workspace/hr-gate218/audit218.py, OK): 0
return/break/continue in code (comments stripped), braces
43/43 without strings, 8 closures capturing only arm
parameters and locals. Free names via super::: types
CgFrame/CgLocal/Expr/Sig/Stmt/Target/Ty, fns
cg_expr/cg_i64_tagged, sibling modules
cg_dbf_scalar_container/cg_value/expr_ty/vas. Seven
dispatcher parameters the arms do not use are
underscore-prefixed in the new fn signature so the warning
count stays at 9.

## Verification

Coverage: PASS in both modes, before and after
(probe218.py, PROBE218 OK; probe218-before/ vs
probe218-after/ byte-identical excluding .bin/.exe/.run):
488 probes (12 new p218 + 476 controls). New probes
(markers measured on the before binary, mode-stable;
hbc_asize/hbc_aadd/bound-error/aadd-error/asize-error/
dyn_to_i64/alloc call counts): asize-darr2 (4/3, then
1/3), asize-darr3-str (2/1/2/2 b), asize-loop (4/1/2,
then 1/1), aaddsub-int (3/5/4), aaddsub-expr (3/9/2),
aaddsub-darr3-lit (2/5/6), aaddsub-darr3-var (2/7/8/2/7),
asizesub (1/1/3/4), aaddsub2 (3/9/1), asizesub2 (1/1,
then 3), aaddsub3 (3/9; Array(1,1,1,2) — a 4-level
literal is checker-rejected), asizesub3 (1, then 2).
The Bool-value and Dyn-index branches of AAddSub are
checker-rejected from .prg probes (nested elements must
be integers; array index must be an integer), so no probe
emits hbc_dyn_to_i64 here; the assembler gate covers what
reaches those branches.

Assembler gate 1014/1014 PASS in both modes (830 with .s
in --instrument, 832 in normal; list 218 is the 1002 of
round 217 + the 12 p218 probes appended, not sed-renamed;
the 10 absent paths are the same pre-existing ones).
Before binary 74052a58... (the round-217 after binary,
rebuilt with a full touch, same sha), after 5cfb0a50...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 217 — the moved span
contains no .L label templates, only numeric 87f/88f),
instrument manifest 2010/2010 (header instrument true;
results.tsv 2015 lines, 2010 rows pass=true), normal
2009/2010 (header instrument false; 2015 lines; only FAIL
t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate218/. On top
of 1a92ed0, uncommitted: 8 modified files + 18 new modules
+ 18 new notes (44 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidate: the Assign arm (504 lines, L17984) and the
AAdd arm (128 lines, L18488) are still NOT separable whole
verbatim (19 and 1 `continue` statements targeting the
cg_stmts loop). The next clean run is the hash arms
HSet..HDelAt (134 lines, L18620-L18753, 8 arms, 0
return/break/continue), movable together with an
or-pattern replacement arm, before ArrSet (269 lines,
L18754, also clean by the same count).
