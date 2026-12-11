# HBC-SPLIT-CG-STMT-TRY-2026-12-11

Round 213: the `Stmt::Try` arm of `cg_stmts` moved from
`src/hbc.rs` to a new module `src/cg_stmt_try.rs` (170
lines, measured), same method as rounds 14-212. Fifth arm
extraction from `cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-212 uncommitted, hbc.rs 26,864 lines): fn
cg_stmts L17339-L20181 (2,843 lines, 46 top-level match
arms). The candidate is the Try arm L17975-L18092 (118
lines); the ForEachMulti replacement arm stands L17974
above and the CatchBind arm starts L18093 below (13
lines). Post-splice: `mod cg_stmt_try;` after
`mod cg_stmt_foreach_multi;` (L188), the single
replacement arm
`Stmt::Try(..) => { cg_stmt_try::cg_stmt_try(s, ...); }`
at L17976 where the Try arm stood, CatchBind arm now
L17977, cg_stmts now L17340-L20065 (2,726 lines).
hbc.rs: 26,864 -> 26,748 lines (-116 net: 118 arm lines
removed, 1 replacement arm and 1 mod line added).

The variant is disjoint from every other arm, so the single
replacement arm preserves match order and exhaustiveness
exactly. A `handles` guard would break exhaustiveness:
cg_stmts has no wildcard arm (round-209 lesson).

The arm carries multiline string literals whose
continuations sit at indentation 0/4 (41 of 118 lines);
those moved byte-verbatim and only the 77 code lines
dedented four spaces (round-211 lesson: a uniform dedent
would corrupt the emitted assembler). The split is
unambiguous (code at indent 12 or more, string
continuations at 0/4). The inverse check in move213.py
re-indents the code lines and compares 0 lines different,
BEFORE writing hbc.rs (round-122 lesson).

TRY/CATCH/FINALLY and BEGIN SEQUENCE/RECOVER/ALWAYS on the
runtime sequence stack: a plain BEGIN SEQUENCE pushes the
break-only handler, the WITH form and TRY push the full
one; the FINALLY body is emitted once as a local
subroutine both the normal and the handler path call; a
TRY without CATCH re-enters the unwind after its FINALLY;
a CATCH without a variable consumes and releases the
pending exception (float payload, owned string, owned
Dyn-cell array, and object reference when classes exist);
an undeclared catch variable gets a fresh Dyn slot in
lockstep with layout_locals; the enum-object try counter
is armed around the body. It takes the next label id.

Audit (~/workspace/hr-gate213/audit213.py, OK): 0
return/break/continue in code (comments stripped), braces
16/16 without strings, 6 closures capturing only arm
parameters/locals and thread-locals; free names via
super:: (types CgFrame/CgLocal/Sig/Stmt/Target/Ty; fns
cg_stmts, fresh_lbl; const PLAIN_SEQ; thread-locals
CLASSES, ENUM_OBJ_EMIT, ENUM_OBJ_TRY).

## Verification

Coverage: PASS in both modes, before and after
(probe213.py, PROBE213 OK; probe213-before/ vs
probe213-after/ byte-identical excluding .bin/.exe/.run):
428 probes (12 new p213 + 416 controls). New probes
(markers measured on the before binary, mode-stable;
tryh/tryf/trye/trym label definitions plus seq
push/pop/unwind/exc_take calls and bare-catch xda/xdb/xdx
defs): catchvar (42), catchbare (9), finally-normal (12,
1 unwind jmp), catch-finally (105), catch-finally-normal
(5), finally-reunwind (9, 2 tryh defs), seq-plain (12,
push_bo), seq-with (21), nested (5, 2 of each def),
catchautovar (12), bare-loop (300 bare catches),
bare-class (2, 3 hrobj_release calls whole-file; note
Break(object) is checker-rejected, so the probe breaks an
int with a class defined, which arms the object-release
branch).

Assembler gate 954/954 PASS in both modes (770 with .s in
--instrument, 772 in normal, 0 differences; list213.txt =
the 942-program list of round 212 plus the 12 p213 probe
files appended, not sed-renamed, round-206 lesson; the 10
absent paths are the same pre-existing ones from rounds
208-212, absent on both sides). Before binary 4d8c3bb1...
(the round-212 after binary, rebuilt from the current tree
with a full touch rebuild, same sha), after d9651e65...

Build OK 1m23s, 9 warnings (build213-after.log; full
rebuild via touch src/*.rs, round-129 lesson), cargo test
142/142 (cargotest213.log), hello byte-exact (50 bytes),
t1711 (41 bytes), t1523 (73 bytes), t1534 (26 bytes) in
both modes (bytecheck213.log), label audit 0 collisions
(539 templates, 1600 occurrences, unchanged vs round 212;
the new module header mentions no label template),
instrument manifest 2010/2010 row-audited (header
instrument true; results.tsv 2015 lines = 5 header + 2010
rows, all pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified at start and end: 2949d13, unmoved during
the round; no rebase or merge -- the next push is prepared
with a rebase over remote main (now 2949d13). No commit, no
push. Gate inputs and before binary in
~/workspace/hr-gate213/. On top of 1a92ed0, uncommitted:
8 modified files + 13 new modules + 13 new notes (34 git
status entries; gen/ ignored). Rounds keep accumulating
locally.

Next candidate: the contiguous Stmt::CatchBind (13 lines,
L17977-L17989) + Stmt::Break (116 lines, L17990-L18105)
arms of cg_stmts, movable together with an or-pattern
replacement arm (round-209 precedent), or Break alone.
