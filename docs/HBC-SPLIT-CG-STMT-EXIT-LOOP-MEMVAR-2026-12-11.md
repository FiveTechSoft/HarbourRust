# HBC-SPLIT-CG-STMT-EXIT-LOOP-MEMVAR-2026-12-11

Round 215: the contiguous `Stmt::Exit` (13 lines),
`Stmt::Loop` (18), `Stmt::MemvarUse` (5) and
`Stmt::MemvarDecl`/`Stmt::MemvarSet` (6) arms of `cg_stmts`
moved together from `src/hbc.rs` to a new module
`src/cg_stmt_exit_loop_memvar.rs` (88 lines, measured), same
method as rounds 14-214. Seventh arm extraction from
`cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-214 uncommitted, hbc.rs 26,621 lines): fn
cg_stmts L17341-L19938 (2,598 lines, 45 top-level match
arms). Exit L17979-L17991, Loop L17992-L18009, MemvarUse
L18010-L18014, MemvarDecl/MemvarSet L18015-L18020; the
CatchBind/Break replacement arm stands L17978 above and the
Assign arm starts L18021 below. Post-splice:
`mod cg_stmt_exit_loop_memvar;` after
`mod cg_stmt_catchbind_break;` (L190), one or-pattern
replacement arm at L17980 where Exit stood, Assign arm now
L17981, cg_stmts now L17342-L19898 (2,557 lines, 42
top-level arms). hbc.rs: 26,621 -> 26,581 lines (-40 net:
42 arm lines removed, 1 replacement arm and 1 mod line
added).

The variants are disjoint from every other arm, so the
or-pattern replacement arm preserves match order and
exhaustiveness exactly. A `handles` guard would break
exhaustiveness: cg_stmts has no wildcard arm (round-209
lesson).

All 42 lines are code lines (indent 12-32, no
multiline-string continuations), so the dedent is uniform
four spaces; the inverse check in move215.py re-indents and
compares 0 lines different, BEFORE writing hbc.rs
(round-122 lesson).

Exit jumps to the innermost loop end (rewinding the
iteration arena mark inline when one is pending) or out of
a switch. Loop jumps to the innermost loop continue label,
rewinding and clearing arena members inline for a while
head. MemvarUse only registers the slot in env.
MemvarDecl/MemvarSet register the slot, declare the memvar
(private/public) and, for Set, store the initial value.

Audit (~/workspace/hr-gate215/audit215.py, OK): 0
return/break/continue in code (comments stripped), braces
19/19 without strings, 4 closures capturing only arm
parameters/locals. Free names via super:: types
CgFrame/CgLocal/Sig/Stmt/Target/Ty, fns arena_loop_members,
cg_memvar_context, cg_memvar_put. Six dispatcher parameters
the arms do not use are underscore-prefixed in the new fn
signature so the warning count stays at 9.

## Verification

Coverage: PASS in both modes, before and after
(probe215.py, PROBE215 OK; probe215-before/ vs
probe215-after/ byte-identical excluding .bin/.exe/.run):
452 probes (12 new p215 + 440 controls). New probes
(markers measured on the before binary, mode-stable;
hrmacro_declare / hbc_arena_rewind / jmp-label counts):
exit-for (10), exit-while (4, arena string local so the
inline arena_rewind branch fires), exit-switch (42),
loop-for (18), loop-while (6, arena rewind), loop-foreach
(7), exit-foreach (11), memvar-use (15), memvar-decl
(10 x, 2 declares), private-bare (33), public-set (42),
loop-exit-memvar (8).

Assembler gate 978/978 PASS in both modes (794 with .s in
--instrument, 796 in normal; list 215 is the 966 of round
214 + the 12 p215 probes appended, not sed-renamed; the 10
absent paths are the same pre-existing ones). Before binary
b27f27c5... (the round-214 after binary, same sha), after
e65359ea...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 214), instrument manifest
2010/2010 (header instrument true; results.tsv 2015 lines,
2010 rows pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate215/. On top
of 1a92ed0, uncommitted: 8 modified files + 15 new modules
+ 15 new notes (38 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidate: the Assign arm (504 lines, now L17981) and
the AAdd arm (128 lines, L18485) are NOT separable whole
verbatim (19 and 1 `continue` statements targeting the
cg_stmts loop). The next clean run is the guarded
Stmt::ASize Dyn arm (107 lines, L18613) + Stmt::AIns (88,
L18720) + Stmt::ADel (88, L18808), 283 lines with no
return/break/continue, movable together if the ASize guard
is preserved on its replacement arm (two replacement arms:
the guarded ASize dispatch plus an AIns|ADel or-pattern),
before the Stmt::AFill arm (222 lines, L18896).
