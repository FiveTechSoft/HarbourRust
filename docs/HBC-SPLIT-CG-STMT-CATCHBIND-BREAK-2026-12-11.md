# HBC-SPLIT-CG-STMT-CATCHBIND-BREAK-2026-12-11

Round 214: the contiguous `Stmt::CatchBind` (13 lines) and
`Stmt::Break` (116 lines) arms of `cg_stmts` moved together
from `src/hbc.rs` to a new module
`src/cg_stmt_catchbind_break.rs` (182 lines, measured), same
method as rounds 14-213. Sixth arm extraction from
`cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-213 uncommitted, hbc.rs 26,748 lines): fn
cg_stmts L17340-L20065 (2,726 lines, 46 top-level match
arms). CatchBind L17977-L17989, Break L17990-L18105; the Try
replacement arm stands L17976 above and the Exit arm starts
L18106 below. Post-splice: `mod cg_stmt_catchbind_break;`
after `mod cg_stmt_try;` (L189), one or-pattern replacement
arm `Stmt::CatchBind(..) | Stmt::Break(..) => { ... }` at
L17978 where CatchBind stood, Exit arm now L17979, cg_stmts
now L17341-L19938 (2,598 lines, 45 top-level arms).
hbc.rs: 26,748 -> 26,621 lines (-127 net: 129 arm lines
removed, 1 replacement arm and 1 mod line added).

The variants are disjoint from every other arm, so the
or-pattern replacement arm preserves match order and
exhaustiveness exactly. A `handles` guard would break
exhaustiveness: cg_stmts has no wildcard arm (round-209
lesson).

The arms carry multiline string literals whose continuations
sit at indentation 0/4 (50 of 129 lines); those moved
byte-verbatim and only the 79 code lines dedented four
spaces (round-211 lesson). The inverse check in move214.py
re-indents the code lines and compares 0 lines different,
BEFORE writing hbc.rs (round-122 lesson).

CatchBind releases the catch slot's previous value and takes
the pending exception into it. Break crosses its value as
the pending exception: a borrowed Dyn is cloned by kind
(float/string/array, objects retained when classes exist)
because the exception is the sole owner, an owned Dyn
temporary transfers, an integer is tagged, a string crosses
owned (literal copied, owned variable moved out and nulled);
breaking out of an object FOR EACH frees the hidden enum
slot first.

Audit (~/workspace/hr-gate214/audit214.py, OK): 0
return/break/continue in code (comments stripped), braces
14/14 without strings, 6 closures capturing only arm
parameters/locals and thread-locals. Free names via super:::
types CgFrame/CgLocal/Expr/Sig/Stmt/Target/Ty, fns
cg_i64_tagged/fresh_lbl, thread-locals
CLASSES/ENUM_OBJ_EMIT/ENUM_OBJ_TRY, sibling modules
cg_dyn_free_old/cg_value/expr_ty/dyn_expr_owned. Seven
dispatcher parameters the arms do not use are underscore-
prefixed in the new fn signature so the warning count stays
at 9.

## Verification

Coverage: PASS in both modes, before and after
(probe214.py, PROBE214 OK; probe214-before/ vs
probe214-after/ byte-identical excluding .bin/.exe/.run):
440 probes (12 new p214 + 428 controls). New probes
(markers measured on the before binary, mode-stable;
brka/brkb/brkd label definitions + seq_break/exc_take and
clone calls): catchbind-int (42), catchbind-loop (150),
catchbind-autovar (12), break-seq (12), break-str-lit
(boom), break-strown-var (hello), break-dyn-str (dynstr
twice, brk defs), break-dyn-arr (20/10), break-dyn-float
(1.5), break-dyn-owned (owned, no brk defs: owned temporary
transfers), break-dyn-class (clsstr/7; Break(object) is
checker-rejected, so a Dyn string is broken with a class
defined to arm the hrobj_retain clone branch),
break-enum-obj (99/keepme, hidden enum slot freed).

Assembler gate 966/966 PASS in both modes (782 with .s in
--instrument, 784 in normal; list 214 is the 954 of round
213 + the 12 p214 probes appended, not sed-renamed; the
absent paths are the same pre-existing ones). Before binary
d9651e65... (the round-213 after binary, rebuilt with a full
touch, same sha), after b27f27c5...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 213), instrument manifest
2010/2010 (header instrument true; results.tsv 2015 lines,
2010 rows pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote moved during the round, from 2949d13 to 9a41a10
(verified at start and end); no rebase or merge. No commit,
no push. Gate inputs and before binary in
~/workspace/hr-gate214/. On top of 1a92ed0, uncommitted:
8 modified files + 14 new modules + 14 new notes (36 git
status entries; gen/ ignored). Rounds keep accumulating
locally; the next push is prepared with a rebase over
remote main (now 9a41a10).

Next candidate: the contiguous Stmt::Exit (13 lines,
L17979-L17991) + Stmt::Loop (18 lines, L17992-L18009) +
Stmt::MemvarUse (5) + Stmt::MemvarDecl/MemvarSet (6) arms,
movable together with an or-pattern replacement arm, before
the large Stmt::Assign arm (504 lines, L18021).
