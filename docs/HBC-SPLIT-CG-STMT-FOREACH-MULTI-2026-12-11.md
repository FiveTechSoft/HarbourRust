# HBC-SPLIT-CG-STMT-FOREACH-MULTI-2026-12-11

Round 212: the `Stmt::ForEachMulti` arm of `cg_stmts` moved
from `src/hbc.rs` to a new module
`src/cg_stmt_foreach_multi.rs` (178 lines, measured), same
method as rounds 14-211. Fourth arm extraction from
`cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-211 uncommitted, hbc.rs 26,988 lines): fn
cg_stmts L17338-L20305 (2,968 lines, 46 top-level match
arms). The candidate is the ForEachMulti arm
L17973-L18098 (126 lines); the ForEach replacement arm
stands L17972 above and the Try arm starts L18099 below
(118 lines). Post-splice: `mod cg_stmt_foreach_multi;`
after `mod cg_stmt_foreach;` (L187), the single
replacement arm
`Stmt::ForEachMulti(..) => { cg_stmt_foreach_multi::cg_stmt_foreach_multi(s, ...); }`
at L17974 where the ForEachMulti arm stood, Try arm now
L17975, cg_stmts now L17339-L20181 (2,843 lines),
collect_blocks_expr now L20184. hbc.rs: 26,988 -> 26,864
lines (-124 net: 126 arm lines removed, 1 replacement arm
and 1 mod line added).

The variant is disjoint from every other arm, so the single
replacement arm preserves match order and exhaustiveness
exactly. A `handles` guard would break exhaustiveness:
cg_stmts has no wildcard arm (round-209 lesson).

All 126 lines are code at indent 12 or more (no
multiline-string continuations, unlike round 211), so the
move is verbatim modulo a uniform four-space dedent. The
inverse check in move212.py re-indents and compares 0
lines different, BEFORE writing hbc.rs (round-122 lesson).

One hidden pair per collection (all plain variables, per
the checker; a fixed-size stack array is iterated in place
via its static length), one bound slot holding the
shortest length, one shared 1-based index (DESCEND runs it
from the bound down to 1), one element slot per variable
(retyped Dyn/Str, saved slot restored after), the element
rebuilt per iteration from array cells, hash value words,
string bytes or static cells, the enum key/end/index/value
emitters armed around the body, and NEXT rewinds arena
members and steps the index toward the condition. It takes
the next label id.

Audit (~/workspace/hr-gate212/audit212.py, AUDIT212 OK):
single contiguous arm span; 0 return/break/continue
(comments stripped first, round-208 lesson), braces 46/46
without strings, 17 closures capturing only arm
parameters/locals and the thread-locals; free names via
super:: (types CgFrame, CgLocal, Expr, Sig, Stmt, Target,
Ty; fns arena_loop_members, cg_stmts, fresh_lbl, stmt_line,
trace_location; thread-locals ENUM_KEY_EMIT,
ENUM_END_EMIT, ENUM_INDEX_EMIT, ENUM_VALUE_EMIT; sibling
modules cg_value, expr_ty). cg_stmts is mutually recursive
with this fn, fine across modules.

## Verification

Coverage: PASS in both modes, before and after
(probe212.py, PROBE212 OK; probe212-before/ vs
probe212-after/ byte-identical excluding .bin/.exe/.run,
round-129 lesson): 416 probes (12 new p212 + 404 controls
p211...p169). New probes (markers measured on the before
binary with measure212.py, mode-stable; label DEFINITIONS
for fec/fen/fee plus jmp to fec and fem, the
shortest-bound min def specific to this arm): basic (66,
1 fem def), descend (33, 22, 11), empty (9), enumindex
(1/11, 2/22), exitloop (44), hash (33, 3 hbc_hfree
calls), nested (2 of each label def, 12), shortest (33),
strarr (a 1, b 2; 2 hbc_sfree calls), string (a 10, b 20),
three (333, 2 fem defs), writeback (A B C D, 4 hbc_sfree
calls).

Assembler gate 942/942 PASS in both modes (758 with .s in
--instrument, 760 in normal, 0 differences; list212.txt =
the 930-program list of round 211 plus the 12 p212 probe
files appended, not sed-renamed, round-206 lesson; the 10
absent paths are the same pre-existing ones from rounds
208-211, absent on both sides). Before binary ec663d47...
(the round-211 after binary, rebuilt from the current tree
with a full touch rebuild, same sha), after 4d8c3bb1...

Build OK 1m26s, 9 warnings (build212-after.log; full
rebuild via touch src/*.rs, round-129 lesson), cargo test
142/142 (cargotest212.log), hello byte-exact (50 bytes),
t1711 (41 bytes), t1523 (73 bytes), t1534 (26 bytes) in
both modes (bytecheck212.log), label audit 0 collisions
(539 templates, 1600 occurrences, unchanged vs round 211;
the new module header mentions no label template),
instrument manifest 2010/2010 row-audited (header
instrument true; results.tsv 2015 lines = 5 header + 2010
rows, all pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified at start (8cd409a) and end: the remote
MOVED during the round to 2949d13; no rebase or merge --
the next push is prepared with a rebase over remote main
(now 2949d13). No commit, no push. Gate inputs and before
binary in ~/workspace/hr-gate212/. On top of 1a92ed0,
uncommitted: 8 modified files + 12 new modules + 12 new
notes (32 git status entries; gen/ ignored). Rounds keep
accumulating locally.

Next candidate: the Stmt::Try arm of cg_stmts
(L17975-L18092, 118 lines).
