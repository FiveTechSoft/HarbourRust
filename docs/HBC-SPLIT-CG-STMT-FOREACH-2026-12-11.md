# HBC-SPLIT-CG-STMT-FOREACH-2026-12-11

Round 211: the `Stmt::ForEach` arm of `cg_stmts` moved from
`src/hbc.rs` to a new module `src/cg_stmt_foreach.rs`
(429 lines, measured), same method as rounds 14-210.
Third arm extraction from `cg_stmts`, the statement
dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-210 uncommitted, hbc.rs 27,355 lines): fn
cg_stmts L17337-L20672 (3,336 lines, 46 top-level match
arms). The candidate is the ForEach arm L17971-L18339 (369
lines); the For replacement arm stands L17970 above and the
ForEachMulti arm starts L18340 below (126 lines).
Post-splice: `mod cg_stmt_foreach;` after
`mod cg_stmt_for;` (L186), the single replacement arm
`Stmt::ForEach(..) => { cg_stmt_foreach::cg_stmt_foreach(s, ...); }`
at L17972 where the ForEach arm stood, ForEachMulti arm now
L17973, cg_stmts now L17338-L20305 (2,968 lines),
collect_blocks_expr now L20308. hbc.rs: 27,355 -> 26,988
lines (-367 net: 369 arm lines removed, 1 replacement arm
and 1 mod line added).

The variant is disjoint from every other arm, so the single
replacement arm preserves match order and exhaustiveness
exactly. A `handles` guard would break exhaustiveness:
cg_stmts has no wildcard arm (round-209 lesson).

Unlike the If/While and For arms, this arm carries multiline
string literals whose continuation lines sit at indent 0/4
(152 of 369 lines); those moved byte-verbatim and only the
217 code lines dedented by four spaces. The inverse check
in move211.py re-indents code lines only (module indent
>= 8, string lines <= 4, so the split is unambiguous) and
compares 0 lines different, BEFORE writing hbc.rs
(round-122 lesson). A uniform dedent would have corrupted
the emitted assembler strings.

Object collections delegate whole to cg_foreach_obj;
otherwise the collection is evaluated once into a hidden
pair (a variable borrowed, a call result an owned temporary
freed before re-evaluation, an indexed child of a nested
array borrowed with bounds checks, a fixed-size stack array
iterated in place), the 1-based index and the loop variable
get hidden slots (the variable retyped Dyn/Str/DArrRef, its
saved slot restored after), the element is rebuilt per
iteration from array cells, hash value words, string bytes
or static cells, the enum key/end/index/value emitters are
armed around the body, and NEXT rewinds arena members and
steps the index toward the condition, DESCEND included. It
takes the next label id.

Audit (~/workspace/hr-gate211/audit211.py, AUDIT211 OK):
single contiguous arm span; 0 return/break/continue
(comments stripped first, round-208 lesson; the word return
occurs once in a body comment), braces 66/66 without
strings, 29 closures capturing only arm parameters/locals
and the thread-locals; free names via super:: (types
CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty; fns
arena_loop_members, cg_expr, cg_stmts,
foreach_strarr_has_assign, foreach_string_body_safe_m,
fresh_lbl, stmt_line, trace_location; thread-locals
ENUM_KEY_EMIT, ENUM_END_EMIT, ENUM_INDEX_EMIT,
ENUM_VALUE_EMIT; sibling modules cg_foreach_obj, cg_value,
expr_ty, vas). cg_stmts is mutually recursive with this fn,
fine across modules.

Corrections during the round: a hash literal returned
directly (`RETURN {"k"=>3}`) panics in the before binary
(unreachable at hbc.rs:15676, pre-existing, not touched by
this round), so the callhash probe returns via a local; a
mixed `{1, "two"}` literal is checker-rejected, so that
probe became an __enumindex probe. Also a runtime restart
killed the first before-coverage run mid-way; the tree was
verified intact and the run repeated whole.

## Verification

Coverage: PASS in both modes, before and after
(probe211.py, PROBE211 OK; probe211-before/ vs
probe211-after/ byte-identical excluding .bin/.exe/.run,
round-129 lesson): 404 probes (12 new p211 + 392 controls
p210...p169). New probes (markers measured on the before
binary with measure211.py, mode-stable; label DEFINITIONS
for fec/fen/fee plus jmp to fec, fetf and feb defs): arr
(60, 0), call (18, 1 fetf def), callhash (7, 1 fetf def, 5
hbc_hfree calls), descend (30, 20, 10), empty (9),
enumindex (1/10, 2/20, 3/30), exitloop (4), hash (3, 3
hbc_hfree calls), index (7, 1 feb def), nested (2 of each
label def, 90), strarr (A B, 2 hbc_sfree calls), string
(a, b, c).

Assembler gate 930/930 PASS in both modes (746 with .s in
--instrument, 748 in normal, 0 differences; list211.txt =
the 918-program list of round 210 plus the 12 p211 probe
files appended, not sed-renamed, round-206 lesson; the 10
absent paths are the same pre-existing ones from rounds
208-210, absent on both sides). Before binary 4d3f4aeb...
(the round-210 after binary, rebuilt from the current tree
with a full touch rebuild, same sha), after ec663d47...

Build OK 1m27s, 9 warnings (build211-after.log; full
rebuild via touch src/*.rs, round-129 lesson), cargo test
142/142 (cargotest211.log), hello byte-exact (50 bytes),
t1711 (41 bytes), t1523 (73 bytes), t1534 (26 bytes) in
both modes (bytecheck211.log), label audit 0 collisions
(539 templates, 1600 occurrences, unchanged vs round 210;
the new module header mentions no label template),
instrument manifest 2010/2010 row-audited (header
instrument true; results.tsv 2015 lines = 5 header + 2010
rows, all pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified at start (5572d16) and end: the remote
MOVED during the round to 8cd409a; no rebase or merge --
the next push is prepared with a rebase over remote main
(now 8cd409a). No commit, no push. Gate inputs and before
binary in ~/workspace/hr-gate211/. On top of 1a92ed0,
uncommitted: 8 modified files + 11 new modules + 11 new
notes (30 git status entries; gen/ ignored). Rounds keep
accumulating locally.

Next candidate: the Stmt::ForEachMulti arm of cg_stmts
(L17973-L18098, 126 lines), the lockstep multi-enumeration
sibling of the arm moved here.
