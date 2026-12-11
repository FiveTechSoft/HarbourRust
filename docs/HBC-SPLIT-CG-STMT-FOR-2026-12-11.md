# HBC-SPLIT-CG-STMT-FOR-2026-12-11

Round 210: the `Stmt::For` arm of `cg_stmts` moved from
`src/hbc.rs` to a new module `src/cg_stmt_for.rs`
(122 lines, measured), same method as rounds 14-209.
Second arm extraction from `cg_stmts`, the statement
dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-209 uncommitted, hbc.rs 27,429 lines): fn
cg_stmts L17336-L20746 (3,411 lines, 46 top-level match
arms), fn collect_blocks_expr L20749. The candidate is the
For arm L17969-L18044 (76 lines); the If/While replacement
arm stands L17968 above and the ForEach arm starts L18045
below (369 lines, needs its own study). Post-splice:
`mod cg_stmt_for;` after `mod cg_stmt_if_while;` (L185),
the single replacement arm
`Stmt::For(..) => { cg_stmt_for::cg_stmt_for(s, ...); }`
at L17970 where the For arm stood, ForEach arm now L17971,
cg_stmts now L17337-L20672 (3,336 lines),
collect_blocks_expr now L20675. hbc.rs: 27,429 -> 27,355
lines (-74 net: 76 arm lines removed, 1 replacement arm and
1 mod line added).

The variant is disjoint from every other arm, so the single
replacement arm preserves match order and exhaustiveness
exactly. A `handles` guard would break exhaustiveness:
cg_stmts has no wildcard arm (round-209 lesson).

The arm evaluates START once into a reused or fresh counter
slot (a Dyn counter is freed and re-tagged), re-evaluates TO
at every condition (a numeric Dyn TO compares through
hbc_dynxcmp_n; otherwise a plain cmp whose sense follows the
STEP sign, re-observed per iteration for a non-literal STEP
via the forneg/forbody labels), pushes a loop flow frame
(forn/fore targets plus the optional arena mark),
rewinds/clears arena members at NEXT, and advances the
counter with an overflow exit to the fore label. It takes
the next label id.

Audit (~/workspace/hr-gate210/audit210.py, AUDIT210 OK):
single contiguous arm span; 0 return/break/continue
(comments stripped first, round-208 lesson), braces 36/36
without strings, 5 closures (counter lookup x2, offset map,
arena-frame tag, arena-member find) capturing only arm
parameters/locals; free names via super:: (types CgFrame,
CgLocal, Expr, Sig, Stmt, Target, Ty; fns
arena_loop_members, cg_i64_tagged, cg_stmts, size_of;
sibling modules cg_dyn_free_old, cg_value, expr_ty,
method_arrays). cg_stmts is mutually recursive with this
fn, fine across modules. Verbatim: 0 lines different modulo
a uniform 4-space dedent, inverse check in move210.py
BEFORE writing hbc.rs (round-122 lesson).

Correction during the round: the dyn-counter and
numeric-dyn-TO branches were not reached from .prg probes --
the checker rejects a PRIVATE counter (`for` loop variable
reuses a non-integer or read-only slot) and a PRIVATE bound
(`for` bounds must be integers), and an untyped parameter is
inferred I64, so those two probes became parameter variants
(p210-for-paramcounter, p210-for-paramto); the assembler
gate over the full list covers whatever reaches the Dyn
branches.

## Verification

Coverage: PASS in both modes, before and after
(probe210.py, PROBE210 OK; probe210-before/ vs
probe210-after/ byte-identical excluding .bin/.exe/.run,
round-129 lesson): 392 probes (12 new p210 + 380 controls
p209...p169). New probes (markers measured on the before
binary with measure210.py, mode-stable; label DEFINITIONS
for forc/forn/fore/forneg/forbody, round-135 lesson, plus
hbc_dynxcmp_n calls, jo to fore, jmp to forc): basic
(prints 10, 5), negstep (9), dynstep (16), dynstep-neg
(22), stepcall (12), paramto (10), paramcounter (6), reuse
(6, 4), exit-loop (8), nested (2 of each label def, 18),
empty (7), str (xxx). The non-literal-STEP probes are the
only ones with forneg/forbody defs (1 each); no probe
emitted hbc_dynxcmp_n.

Assembler gate 918/918 PASS in both modes (734 with .s in
--instrument, 736 in normal, 0 differences; list210.txt =
the 906-program list of round 209 plus the 12 p210 probe
files appended, not sed-renamed, round-206 lesson; the 10
absent paths are the same pre-existing ones from rounds
208-209, absent on both sides). Before binary 80b163a0...
(the round-209 after binary, rebuilt from the current tree
with a full touch rebuild and compared, same sha), after
4d3f4aeb...

Build OK 1m31s, 9 warnings (build210-after.log; full
rebuild via touch src/*.rs, round-129 lesson), cargo test
142/142 (cargotest210.log), hello byte-exact (50 bytes),
t1711 (41 bytes), t1523 (73 bytes), t1534 (26 bytes) in
both modes (bytecheck210.log), label audit 0 collisions
(539 templates, 1600 occurrences, unchanged vs round 209;
the new module header mentions no label template),
instrument manifest 2010/2010 row-audited (header
instrument true; results.tsv 2015 lines = 5 header + 2010
rows, all pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified at start (d348a8e) and end: the remote
MOVED during the round, past 6da1038 to 5572d16; no rebase
or merge -- the next push is prepared with a rebase over
remote main (now 5572d16). No commit, no push. Gate inputs
and before binary in ~/workspace/hr-gate210/. On top of
1a92ed0, uncommitted: 8 modified files + 10 new modules +
10 new notes (28 git status entries; gen/ ignored). Rounds
keep accumulating locally.

Next candidate: the Stmt::ForEach arm of cg_stmts
(L17971-L18339, 369 lines -- needs its own study; it calls
cg_foreach_obj for the object-collection case and carries
the array/hash/string machinery inline).
