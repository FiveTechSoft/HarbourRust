# HBC-SPLIT-CG-STMT-ASIZE-AINS-ADEL-2026-12-11

Round 216: the contiguous guarded `Stmt::ASize` Dyn arm
(107 lines), `Stmt::AIns` (88) and `Stmt::ADel` (88) arms of
`cg_stmts` moved together from `src/hbc.rs` to a new module
`src/cg_stmt_asize_ains_adel.rs` (332 lines, measured), same
method as rounds 14-215. Eighth arm extraction from
`cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-215 uncommitted, hbc.rs 26,581 lines): fn
cg_stmts L17342-L19898 (2,557 lines, 42 top-level match
arms). Guarded ASize L18613-L18719, AIns L18720-L18807,
ADel L18808-L18895; the AAdd arm ends L18612 above and the
AFill arm starts L18896 below. Post-splice:
`mod cg_stmt_asize_ains_adel;` after
`mod cg_stmt_exit_loop_memvar;` (L191), two replacement arms
at L18614-L18615 where ASize stood, AFill arm now L18616,
cg_stmts now L17343-L19618 (2,276 lines, 41 top-level
arms). hbc.rs: 26,581 -> 26,301 lines (-280 net: 283 arm
lines removed, 2 replacement arms and 1 mod line added).

Two replacement arms preserve match order and
exhaustiveness exactly: the first keeps the ASize Dyn guard
verbatim (`env.iter().any(|v| v.name == *id && v.ty ==
Ty::Dyn)`), so a non-Dyn ASize still falls through to the
later unguarded ASize arm; the second is an AIns/ADel
or-pattern. A `handles` guard would break exhaustiveness:
cg_stmts has no wildcard arm (round-209 lesson).

72 of the 283 lines are code (indent 12-20) and dedent four
spaces; the 211 multiline-string continuations at
indentation 0/4 moved byte-verbatim (round-211 lesson: a
uniform dedent would corrupt the emitted assembler). The
inverse check in move216.py re-indents the code lines and
compares 0 lines different, BEFORE writing hbc.rs
(round-122 lesson).

ASize reallocates a Dyn-held array by copy at exact fit
(shared module arrays take the sarr path; discarded shrink
cells lose their tag-4 payloads before the old block is
freed, grown cells read NIL). AIns inserts NIL at the index
and ADel deletes the cell there, both at fixed length with
the discarded tag-4 payload freed first, clamp/no-op index
rules, a Dyn index converted through hbc_dyn_to_i64, and
the emitted block rewritten for a shared local.

Audit (~/workspace/hr-gate216/audit216.py, OK): 0
return/break/continue in code (comments stripped), braces
17/17 without strings, 6 closures capturing only arm
parameters/locals and the CUR_FN thread-local. Free names
via super::: types CgFrame/CgLocal/Sig/Stmt/Target/Ty, fns
cg_expr/cg_sarr_root/fresh_lbl/is_sarr, sibling modules
expr_ty/module_static/shared_local, thread-local CUR_FN.
Seven dispatcher parameters the arms do not use are
underscore-prefixed in the new fn signature so the warning
count stays at 9.

## Verification

Coverage: PASS in both modes, before and after
(probe216.py, PROBE216 OK; probe216-before/ vs
probe216-after/ byte-identical excluding .bin/.exe/.run):
464 probes (12 new p216 + 452 controls). New probes
(markers measured on the before binary, mode-stable; label
definitions of the three arms plus dyn_to_i64/free/dfree
call counts): asize-grow (5/1/NIL), asize-shrink-str (1 a),
asize-neg-zero (0/0), asize-dynexpr (4/1), ains-mid
(3/1/2), ains-str (3 a b), ains-clamp-noop (NIL 1, then
3/1), ains-dynidx (Dyn index, 3/1/2), adel-mid (Dyn index,
4/1/3/4), adel-str (3 b c), adel-clamp-noop (2/3, then
3/3), combined-loop (2 a).

Assembler gate 990/990 PASS in both modes (806 with .s in
--instrument, 808 in normal; list 216 is the 978 of round
215 + the 12 p216 probes appended, not sed-renamed; the
absent paths are the same pre-existing ones). Before binary
e65359ea... (the round-215 after binary, rebuilt with a
full touch, same sha), after 939f7a67...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 215), instrument manifest
2010/2010 (header instrument true; results.tsv 2015 lines,
2010 rows pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate216/. On top
of 1a92ed0, uncommitted: 8 modified files + 16 new modules
+ 16 new notes (40 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidate: the Assign arm (504 lines, L17982) and the
AAdd arm (128 lines, L18486) are still NOT separable whole
verbatim (19 and 1 `continue` statements targeting the
cg_stmts loop). The next clean run is the Stmt::AFill arm
(222 lines, L18616, no return/break/continue), movable
alone with a single replacement arm, before the unguarded
Stmt::ASize arm (16 lines, L18838) and the AAddSub/ASizeSub
family run (235 lines, L18854-L19072, also clean).
