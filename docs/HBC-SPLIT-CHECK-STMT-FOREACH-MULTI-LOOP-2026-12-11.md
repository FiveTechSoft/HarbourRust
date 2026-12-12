# HBC-SPLIT-CHECK-STMT-FOREACH-MULTI-LOOP-2026-12-11

Round 226: the ForEachMulti..Loop run (7 arms, 236 lines) of
`check_stmts` moved together from `src/hbc.rs` to a new
module `src/check_stmt_foreach_multi_loop.rs` (324 lines,
measured), same method as rounds 14-225. Second arm
extraction from check_stmts, the statement checker. Local
only, on top of bfe6bb1 (rounds 201-225, already pushed as
remote 25a4e22): no commit, no push, no rebase, no merge.

## What moved

Pre-move geometry re-measured on the current tree (bfe6bb1,
clean, hbc.rs 24,205 lines; the round-225 figures were
pre-rebase and were not trusted): fn check_stmts
L10718-L12668 (1,951 lines, 40 top-level arms, no wildcard
arm, no guards). Its structure is `let mut falls = true;`
then a `for (si, s) in stmts.iter().enumerate()` loop whose
body is `match s { ... }` followed by `vas::observe(env);`
per iteration, and `Ok(falls)` after the loop. Arms sit at
12 spaces, so the moved code dedents four spaces in the
helper, as in round 225.

The chosen run is the next contiguous span without a
`continue` to the check_stmts loop once the single ForEach
arm before it (307 lines, 1 loop continue) is skipped:
ForEachMulti L11347-L11456 (110), Switch L11457-L11490
(34), Try L11491-L11530 (40), CatchBind L11531-L11536 (6),
Break L11537-L11545 (9), Exit L11546-L11561 (16) and Loop
L11562-L11582 (21): 236 lines. (The AAddSub..HMerge run
after AAdd, 448 lines, was the other named candidate; the
236-line run is the smaller cluster.) Post-splice:
`mod check_stmt_foreach_multi_loop;` after
`mod check_stmt_ret_for;` (L202), one or-pattern
replacement arm at L11348-L11350 where ForEachMulti stood,
check_stmts now L10719-L12436 (1,718 lines, 34 top-level
arms). hbc.rs: 24,205 -> 23,973 lines (-232 net: 236 arm
lines removed, 3 replacement-arm lines and 1 mod line
added).

A single or-pattern replacement arm
(`Stmt::ForEachMulti(..) | Stmt::Switch(..) | Stmt::Try(..)
| Stmt::CatchBind(..) | Stmt::Break(..) | Stmt::Exit(..) |
Stmt::Loop(..)`) preserves match order and exhaustiveness
exactly; a `handles` guard would break exhaustiveness (the
check_stmts match has no wildcard arm, round-209 lesson).
No arm carries a guard.

All 236 lines move verbatim modulo the uniform four-space
dedent; the span has no blank lines and no multiline-string
continuations (every line indents at least 12 spaces and a
string scan finds no literal spanning lines), so the dedent
cannot touch string content. The inverse check in
move226.py re-indents and compares 0 lines different,
BEFORE writing hbc.rs (round-122 lesson); the replacement
call site was checked at its shifted index before writing.

The span carries 21 `return` statements, all of them
`return Err(...)`, 0 continue and 1 break, the break
internal to the Loop arm's context scan (it leaves that
arm's own `for` over ctxs, not the check_stmts loop). The
returns are equivalent in the helper: the replacement arm
propagates the helper's `Result<bool, String>` with `?`, so
the same Err leaves check_stmts either way, and the
`vas::observe(env)` after the match is skipped on the error
path in both shapes. The `falls` flag crosses by value in
(`falls_in`) and back out as the Ok payload, so the arm
bodies keep their `falls = ...` assignments verbatim (5
mentions) and the caller reassigns `falls` from the result
before the observe call, exactly as the inline arms left it.

ForEachMulti checks the lockstep multi-enumeration:
duplicate variables, plain-variable collections of iterable
types, the loop variable not being its own collection,
declared read-only loop variables with the enum thread-local
stacks pushed around the body check, string-body and
borrowed-value restrictions, moved variables across the back
edge and the post-loop join with saved slot types restored.
Switch types the selector (integer, string or dynamic),
checks the fall-through arm chain plus OTHERWISE under a
non-loop context and joins the no-match, chain-end and exit
paths into falls. Try checks the body under a sequence
context, the CATCH variable (dynamic, not a for counter,
auto-declared when new) and the FINALLY body under its own
context, and always falls through. CatchBind pins the
generated CATCH binding to a writable dynamic slot. Break
types its value (integer, string or dynamic) and clears
falls. Exit and Loop reject use from TRY/FINALLY contexts
and outside a loop (Exit also allows switch), snapshot moved
state for Exit and reject moved variables across the Loop
back edge.

Audit (~/workspace/hr-gate226/audit226-before.log, OK):
21 return (all return Err), 0 continue, 1 break (internal,
above) in code (comments and strings stripped), braces
78/78, no blank lines, no multiline strings, closures
capturing only arm parameters and locals. Free names via
super::: types ChkCtx, Expr, Local, Sig, Stmt, Ty; fns
apply_moves, check_stmts, foreach_coll_untouched,
foreach_lv_int_ok, foreach_lv_readonly,
foreach_string_body_safe, type_expr, ty_name; const
PLAIN_SEQ; thread-locals ENUM_INDEX_CHECK, ENUM_KEY_CHECK,
ENUM_VALUE_CHECK. All nine dispatcher parameters are used,
so no underscore prefixes.

## Verification

Coverage: PASS in both modes, before and after
(probe226.py, PROBE226 OK; probe226-before/ vs
probe226-after/ byte-identical excluding .bin, diff 0
lines): 588 probes (15 new p226 + 573 controls). New probes
(markers measured on the before binary, mode-stable;
freestr/strcpy/float_new/alloc/float_release call counts
plus exact raw stdout with 226-specific strings, reject
probes pinning the moved arms' own error messages):
foreach-multi (12/4/0/3/9, sums to 33 at the shortest
collection), foreach-multi-three (16/9/0/4/12),
foreach-multi-mixed (10/3/0/3/7, string collection),
switch-int (0/0/0/0/0, two226/done226), switch-str
(0/0/0/0/0, soth226/sdone226), try-break (8/3/0/3/5,
caught226/fin226), try-noerror (8/2/0/3/5, always226),
exit-loop (0/0/0/0/0, 1/2/sal226), loop-stmt (0/0/0/0/0,
1/3/4/5/fin226), reject-foreach-multi-dup,
reject-foreach-multi-self, reject-switch-float,
reject-break-array, reject-exit-outside and
reject-loop-outside.

Assembler gate 1175/1175 PASS in both modes (931 with .s
in --instrument, 933 in normal, 0 differences; list 226 is
the 1099 of round 225 plus the 61 extra entries of the
push-prep3 list not in it, plus the 15 p226 probes
appended; a .s absent on both sides counts as identical,
*.stdout excluded). Before binary 7a82a556... (the bfe6bb1
tree, rebuilt with a full touch), after 04b4621b...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs before -- the moved span and the
new header contain no label templates and the replacement
arm adds none), instrument manifest 2010/2010 (header
instrument true; results.tsv 2015 lines, 2010 rows
pass=true), normal 2009/2010 (header instrument false;
2015 lines; only FAIL t230_registry_guard, the
instrument-only guard, not fixed).

Remote verified 25a4e22 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs, before-tree copy (rsync excluding target/.git/gen)
and before binary in ~/workspace/hr-gate226/. On top of
bfe6bb1, uncommitted: 1 modified file (src/hbc.rs) + 1 new
module + 1 new note (3 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 25a4e22) and Antonio's
direct order in chat.

Next candidates, re-measured on the post-move tree
(hbc.rs 23,973 lines): inside check_stmts (1,718 lines,
34 arms) the next clean run is AAddSub..HMerge (448 lines,
17 arms, L11450-L11897; falls does not cross, no arm
mentions it) once AAdd (99 lines, 1 loop continue) is
skipped, or its first half AAddSub..ASizeSub3 (277 lines,
9 arms, L11450-L11726) as the smaller cluster; then
ArrSet..MemvarSet (344 lines, 6 arms) before Assign (191
lines, 1 loop continue). SendStmt..Print and ForEach stay
continue-blocked. Other giants: parse_stmts 2,494 lines at
L1260, type_expr 3,302 at L6058 (only the Call arm inline;
if-chain study pending), cg_stmts 1,282 at L15961,
real_main 1,420 at L22020, cg_cond_jump 622 at L14833,
cg_print_items 485 at L15456.
