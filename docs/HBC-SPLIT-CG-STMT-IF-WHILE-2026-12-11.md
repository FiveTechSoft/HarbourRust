# HBC-SPLIT-CG-STMT-IF-WHILE-2026-12-11

Round 209: the `Stmt::If` and `Stmt::While` arms of
`cg_stmts` moved from `src/hbc.rs` to a new module
`src/cg_stmt_if_while.rs` (90 lines, measured), same method
as rounds 14-208. This is the first arm extraction from
`cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-208 uncommitted, hbc.rs 27,473 lines): fn
cg_stmts L17335-L20790 (3,456 lines, 47 top-level match
arms), fn collect_blocks_expr L20793. The candidate is the
contiguous If arm L17967-L17981 (15 lines) plus the While
arm L17982-L18012 (31 lines) = 46 lines; the Switch arm
ends L17966 above and the For arm starts L18013 below.
Post-splice: `mod cg_stmt_if_while;` after
`mod cg_foreach_obj;` (L184), the single replacement arm
`Stmt::If(..) | Stmt::While(..) => { cg_stmt_if_while::
cg_stmt_if_while(s, ...); }` at L17968 where the If arm
stood, For arm now L17969, cg_stmts now L17336,
collect_blocks_expr now L20749. hbc.rs: 27,473 -> 27,429
lines (-44 net: 46 arm lines removed, 1 replacement arm and
1 mod line added).

The variants are disjoint from every other arm, so the
or-pattern replacement preserves match order and
exhaustiveness exactly. A `handles` guard (the cg_expr_inner
dispatcher shape) would break exhaustiveness here: cg_stmts
has no wildcard arm, so a guarded wildcard would leave
If/While uncovered. Inside the module the two arms sit in a
`match s` with an unreachable wildcard.

The If arm takes the next label id, emits the then/else/end
label triple around recursive cg_stmts calls for both
branches, truncating env after each. The While arm takes
the next label id, emits the while/body/endw triple,
re-traces the header per iteration when the condition may
raise/call or is not Bool, pushes a loop flow frame (head
and end labels plus the optional arena mark from
arena_loop_members), recurses into the body, then
rewinds/clears arena members and jumps back to the head.

Audit (~/workspace/hr-gate209/audit209.py, AUDIT209 OK):
47 arms counted; 0 return/break/continue in code; braces
7/7 excluding string literals; two closures (one ignoring
its argument for the arena frame, one finding an arena
member in env; the `||` in the header trace gate is the
logical or, not a closure) capturing only arm
parameters/locals. Free names: types CgFrame / CgLocal /
Sig / Stmt / Target / Ty, fns arena_loop_members /
cg_cond_jump / cg_stmts / stmt_line / trace_location (all
still in hbc.rs, resolve via `super::`), and the sibling
modules expr_may_raise_or_call / expr_ty (qualified at the
use sites). cg_stmts is mutually recursive with this fn,
fine across modules. Each of the six label templates (then,
else, end, while, body, endw) has exactly one definition
site in the moved span.

Verbatim: 0 lines different modulo the uniform four-space
dedent (the match sits one level shallower in the module);
the inverse check in move209.py re-indents and compares
BEFORE writing hbc.rs (round-122 lesson).

## Coverage: PASS in both modes, before and after

probe209.py, PROBE209 OK; probe209-before/ vs
probe209-after/ byte-identical excluding .bin/.exe/.run
per the round-129 lesson: 380 probes (9 new p209 + 371
controls p208...p169). New probes (markers measured on the
before binary with measure209.py, mode-stable; label
DEFINITIONS for the then/else/end and while/body/endw
triples, plus jmp-to-head/endw counts):

- p209-if-then / p209-if-else: 1/1/1 then/else/end defs,
  no while labels; prints big / small.
- p209-if-elseif: nested If in the else branch, 2/2/2
  defs; prints mid.
- p209-if-noelse-local: LOCAL inside the then branch (env
  truncation), 1/1/1 defs; prints 42, 1.
- p209-while: 1/1/1 while/body/endw defs, 1 jmp to head,
  0 to endw; prints 10.
- p209-while-exit-loop: EXIT/LOOP inside nested Ifs,
  2/2/2 + 1/1/1 defs, 2 jmps to head, 0 to endw (the EXIT
  lowers through a different label, measured); prints 8.
- p209-while-nested-if: string accumulator, 1/1/1 +
  1/1/1 defs; prints aba.
- p209-while-dyn: PRIVATE (Dyn) condition, the header
  re-trace path, 1/1/1 defs, 1 jmp to head and 1 to endw
  (the Dyn condition's false jump); prints 6.
- p209-while-str: LOCAL string declared inside the body,
  1/1/1 defs; prints xxx.

## Assembler gate 906/906 PASS in both modes

gate209.sh/list209.txt: the 897-program list of round 208
plus the 9 new p209 probe files, appended (not
sed-renamed, round-206 lesson); 722 with .s in
--instrument, 724 in normal, 0 differences; before binary
ce607f16... (the round-208 after binary, rebuilt from the
current tree with a full `touch` rebuild and compared,
same sha -- tree unchanged between rounds) -- after
80b163a0... The absent paths are the same ten pre-existing
entries as round 208 (nine p181/p184 probe paths plus
tests/t184_md_lit_read.prg) -- all both-sides-absent,
identical per the round-56 lesson.

## Verification

Verified: build OK 1m27s rustc 1.100.1, 9 warnings
(build209-after.log; full rebuild via `touch src/*.rs`,
round-129 lesson), cargo test 142/142 (cargotest209.log),
hello byte-exact (50 bytes), t1711 (41 bytes), t1523
(73 bytes), t1534 (26 bytes) in both modes
(bytecheck209.log), label audit 0 collisions (539
templates, 1600 occurrences, unchanged vs round 208; the
new module header mentions no label template), instrument
manifest 2010/2010 row-audited (header instrument true;
results.tsv 2015 lines = 5 header + 2010 rows, all
pass=true), normal 2009/2010 (header instrument false;
2015 lines; 2009 rows pass=true, only FAIL
t230_registry_guard). Remote verified at start (23ec8f9)
and end: the remote MOVED during the round to d348a8e; no
rebase or merge -- the next push is prepared with a rebase
over d348a8e. No commit, no push.

Gate inputs and before binary in ~/workspace/hr-gate209/.
On top of 1a92ed0 (remote main now d348a8e), uncommitted:
8 modified files (src/hbc.rs, src/cg_bin_expr.rs,
src/cg_cstr_dyn.rs, src/cg_hb_cstr.rs,
src/cg_index_builtins.rs, src/cg_str_dyn_helper.rs,
src/cg_str_hbntos.rs, src/cg_cell_inc_builtins.rs) + 9 new
modules + 9 new notes (26 git status entries; gen/
ignored). Rounds keep accumulating locally; the next push
is prepared with a rebase over remote main (now d348a8e).
Round 210 candidate: the next cg_stmts arm, Stmt::For
(now L17969-L18044, 76 lines; ForEach L18045 below it is
369 lines and needs its own study), continuing the
arm-by-arm split of cg_stmts (now L17336-L20746, 3,411
lines, to collect_blocks_expr L20749).
