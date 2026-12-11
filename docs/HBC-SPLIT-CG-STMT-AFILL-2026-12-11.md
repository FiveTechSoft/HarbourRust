# HBC-SPLIT-CG-STMT-AFILL-2026-12-11

Round 217: the `Stmt::AFill` arm (222 lines) of `cg_stmts`
moved alone from `src/hbc.rs` to a new module
`src/cg_stmt_afill.rs` (270 lines, measured), same method as
rounds 14-216. Ninth arm extraction from `cg_stmts`, the
statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-216 uncommitted, hbc.rs 26,301 lines): fn
cg_stmts L17343-L19618 (2,276 lines, 41 top-level match
arms). AFill L18616-L18837; the AIns/ADel replacement arm
ends L18615 above and the unguarded ASize arm starts
L18838 below. Post-splice: `mod cg_stmt_afill;` after
`mod cg_stmt_asize_ains_adel;` (L192), a single replacement
arm at L18617 where AFill stood, unguarded ASize now
L18618, cg_stmts now L17344-L19398 (2,055 lines, 41
top-level arms). hbc.rs: 26,301 -> 26,081 lines (-220 net:
222 arm lines removed, 1 replacement arm and 1 mod line
added).

The single replacement arm preserves match order and
exhaustiveness exactly. A `handles` guard would break
exhaustiveness: cg_stmts has no wildcard arm (round-209
lesson).

72 of the 222 lines are code (indent 12-28) and dedent four
spaces; the 150 multiline-string continuations at
indentation 0/4 moved byte-verbatim (round-211 lesson: a
uniform dedent would corrupt the emitted assembler). The
inverse check in move217.py re-indents the code lines and
compares 0 lines different, BEFORE writing hbc.rs
(round-122 lesson).

AFill is the scalar fill on a Dyn-held array: a string
value is cloned per cell (no shared payload pointers), a
Dyn RHS dispatches at runtime (tag 8 is a clean type
error; a borrowed string source is cloned once at entry,
an owned temporary is consumed and freed after the fill),
start = 0 clamps to 1, start < 0 / start > len /
count <= 0 are no-ops, count clamps at len, each
overwritten cell's tag-4 payload is freed first, and the
emitted block is rewritten for a shared local.

Audit (~/workspace/hr-gate217/audit217.py, OK): 0
return/break/continue in code (comments stripped), braces
16/16 without strings, 1 closure capturing only an arm
parameter. Free names via super::: types
CgFrame/CgLocal/Expr/Sig/Stmt/Target/Ty, fns
cg_expr/cg_i64_tagged/cg_sarr_root/fresh_lbl, sibling
modules cg_value/dyn_expr_owned/expr_ty/shared_local.
Seven dispatcher parameters the arm does not use are
underscore-prefixed in the new fn signature so the warning
count stays at 9.

## Verification

Coverage: PASS in both modes, before and after
(probe217.py, PROBE217 OK; probe217-before/ vs
probe217-after/ byte-identical excluding .bin/.exe/.run):
476 probes (12 new p217 + 464 controls). New probes
(markers measured on the before binary, mode-stable; AFill
label definitions `.Lf[a-z]+<n>:` — 12 per scalar fill, 16
per borrowed-Dyn fill, 17 per owned-Dyn fill — plus
strcpy/freestr/float_clone/float_release call counts):
afill-int (3/9/9), afill-str-range (a z z d),
afill-bool-nil (.T. .T. 3, then .T. U), afill-cellrhs
(a a a, then MUT a), afill-dynvar (PRIVATE Dyn, z z c z),
afill-owned-temp (a pq pq), afill-clamp (7 7 7, then
7 8), afill-noop (3/1/3), afill-dynfloat (19.25 x3),
afill-strvar (a z z z), afill-empty-loop (0, then 1 2 U),
afill-expr-range (1 9 9 9; start/count must be integer
expressions — a bare variable is rejected by the checker,
`s + 0` is accepted).

Assembler gate 1002/1002 PASS in both modes (818 with .s
in --instrument, 820 in normal; list 217 is the 990 of
round 216 + the 12 p217 probes appended, not sed-renamed;
the 10 absent paths are the same pre-existing ones).
Before binary 939f7a67... (the round-216 after binary,
rebuilt with a full touch, same sha), after 74052a58...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 216), instrument manifest
2010/2010 (header instrument true; results.tsv 2015 lines,
2010 rows pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate217/. On top
of 1a92ed0, uncommitted: 8 modified files + 17 new modules
+ 17 new notes (42 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidate: the Assign arm (504 lines, L17983) and the
AAdd arm (128 lines, L18487) are still NOT separable whole
verbatim (19 and 1 `continue` statements targeting the
cg_stmts loop). The next clean run is the unguarded
Stmt::ASize arm (16 lines, L18618) plus the
AAddSub/ASizeSub family (219 lines, L18634-L18852) =
235 contiguous clean lines, movable together with an
or-pattern replacement arm, before the hash arms
(HSet..HDelAt, also clean).
