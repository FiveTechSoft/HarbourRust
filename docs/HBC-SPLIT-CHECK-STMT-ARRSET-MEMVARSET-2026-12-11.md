# HBC-SPLIT-CHECK-STMT-ARRSET-MEMVARSET-2026-12-11

Round 229: the ArrSet..MemvarSet run (6 arms, 344 lines) of
`check_stmts` moved together from `src/hbc.rs` to a new
module `src/check_stmt_arrset_memvarset.rs` (427 lines,
measured), same method as rounds 14-228. Fifth arm
extraction from check_stmts, the statement checker. Local
only, on top of bfe6bb1 (rounds 201-225, already pushed as
remote 25a4e22; rounds 226-228 accumulated uncommitted):
no commit, no push, no rebase, no merge.

## What moved

Pre-move geometry re-measured on the current tree (hbc.rs
23,533 lines after round 228): fn check_stmts
L10721-L11996 (1,276 lines, 19 top-level arms, no wildcard
arm, no guards). Its structure is `let mut falls = true;`
then a `for (si, s) in stmts.iter().enumerate()` loop whose
body is `match s { ... }` followed by `vas::observe(env);`
per iteration, and `Ok(falls)` after the loop. Arms sit at
12 spaces, so the moved code dedents four spaces in the
helper, as in rounds 225-228.

The chosen run is the clean run before Assign: ArrSet
L11458-L11636 (179), ArrSet2 L11637-L11683 (47), ArrSet3
L11684-L11731 (48), ArrSet4 L11732-L11781 (50), MemvarUse
L11782-L11792 (11) and MemvarDecl/MemvarSet
L11793-L11801 (9): 344 lines, 6 top-level arms, 7
variants. Post-splice: `mod check_stmt_arrset_memvarset;`
after `mod check_stmt_hdel_hmerge;` (L205), one or-pattern
replacement arm at L11459-L11461 where ArrSet stood,
check_stmts now L10722-L11656 (935 lines, 14 top-level
arms). hbc.rs: 23,533 -> 23,193 lines (-340 net: 344 arm
lines removed, 3 replacement-arm lines and 1 mod line
added).

A single or-pattern replacement arm
(`Stmt::ArrSet(..) | Stmt::ArrSet2(..) | Stmt::ArrSet3(..) |
Stmt::ArrSet4(..) | Stmt::MemvarUse(..) |
Stmt::MemvarDecl(..) | Stmt::MemvarSet(..)`) preserves
match order and exhaustiveness exactly; a `handles` guard
would break exhaustiveness (the check_stmts match has no
wildcard arm, round-209 lesson). No arm carries a guard.

All 344 lines move verbatim modulo the uniform four-space
dedent; the span has no blank lines and no multiline-string
continuations (every line indents at least 12 spaces and a
string scan finds no literal spanning lines), so the dedent
cannot touch string content. The inverse check in
move229.py re-indents and compares 0 lines different,
BEFORE writing hbc.rs (round-122 lesson); the replacement
call site and the mod line were checked at their shifted
indices before writing.

The span carries 55 `return` statements, all of them
`return Err(...)`, 0 continue and 0 break. The returns are
equivalent in the helper: the replacement arm propagates
the helper's `Result<(), String>` with `?`, so the same Err
leaves check_stmts either way, and the `vas::observe(env)`
after the match is skipped on the error path in both
shapes. The `falls` flag does not cross (no arm mentions
it), so the helper returns `Result<(), String>` and the
caller leaves falls untouched, exactly as the inline arms
did. Of the eight dispatcher parameters only s, env and
sigs are used, so ret, ctxs, dyn_names, byref_names and
mixed_finally_line carry underscore prefixes.

ArrSet checks the root is declared and not a for loop
variable (a read-only DArr borrowed element write is
allowed), then dispatches on the root type: hash (tagged
scalar value, string key, with narrow literal exceptions),
dynamic array (tagged scalar element, integer index),
string array, fixed array (integer element and index,
literal bounds), array of arrays (child moves in, no
self-element), named rejections for unpinned, four-level
and mixed roots, shared module array and Dyn-held array
cell stores; the parent must not move while the indexed
borrow exists. ArrSet2/3/4 require the matching nested
array type (or a Dyn root for shared module arrays),
integer elements and integer indices, value first, and the
parent must not move. MemvarUse registers the runtime
memvar slot as Dyn, creating nothing, and rejects a
same-name non-Dyn local. MemvarDecl/MemvarSet type the
optional value (scalar M0 storage only) and register the
slot the same way.

Audit (~/workspace/hr-gate229/audit229-before.log, OK):
55 return (all return Err), 0 continue, 0 break, 0 falls,
0 si/stmts/ret/ctxs/dyn_names/byref_names/
mixed_finally_line in code (comments and strings
stripped), braces 86/86, no blank lines, no multiline
strings, closures capturing only arm parameters and
locals. Free names via super::: types ChkCtx, Expr, Local,
Sig, Stmt, Ty; fns apply_moves, expr_mentions, fd2c_ix,
hash_i64_literal, is_sarr, scalar_cell_store_index,
static_dyn, type_expr; module shared_local; thread-locals
CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT,
THREADS.

## Verification

Coverage: PASS in both modes, before and after
(probe229.py, PROBE229 OK; probe229-before/ vs
probe229-after/ byte-identical excluding .bin, diff 0
lines): 641 probes (19 new p229 + 622 controls). New
probes (markers measured on the before binary, mode-stable;
freestr/strcpy/float_new/alloc/float_release call counts
plus exact raw stdout with 229-specific strings, reject
probes pinning the moved arms' own error messages):
arrset-darr (2/0/0/0/1, 7/229/3/arr229), arrset-hash
(6/4/0/4/3, 2/9/229/hash229), arrset-strarr (5/3/0/2/1,
zz229/bb229/str229), arrset2 (7/3/0/6/5, 8/229/4/a2229),
arrset3 (6/2/0/10/4, 229/3/a3229), arrset4 (8/3/0/8/5,
229/9/NIL/a4229), memvar (14/2/3/4/10, 229/230/mv229,
PRIVATE + MEMVAR read in a helper), memvar-decl
(5/2/2/4/2, 229/pv229), reject-arrset-undeclared,
reject-hash-value, reject-hash-key, reject-arr-value,
reject-arr-index, reject-arrset2-flat,
reject-arrset3-flat, reject-arrset4-flat,
reject-memvar-value, reject-memvar-samename and
reject-not-array.

Assembler gate 1228/1228 PASS in both modes (956 with .s
in --instrument, 958 in normal, 0 differences; list 229 is
the 1209 of round 228 plus the 19 p229 probes appended; a
.s absent on both sides counts as identical, *.stdout
excluded). Before binary 0a6f2931... (the post-228 tree,
rebuilt with a full touch, same sha as the round-228 after
binary), after e0b92d63...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs before -- the moved span and the
new header contain no label templates and the replacement
arm adds none), instrument manifest 2010/2010 (header
instrument true; results.tsv 2015 lines), normal 2009/2010
(header instrument false; 2015 lines; only FAIL
t230_registry_guard, the instrument-only guard, not fixed).

Remote verified 25a4e22 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs, before-tree copy (rsync excluding target/.git/gen)
and before binary in ~/workspace/hr-gate229/. On top of
bfe6bb1, uncommitted: 1 modified file (src/hbc.rs) + 4 new
modules + 4 new notes (9 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 25a4e22) and Antonio's
direct order in chat.

Next candidates, re-measured on the post-move tree
(hbc.rs 23,193 lines): inside check_stmts (935 lines,
14 arms) no clean contiguous run of size remains: Assign
(191 lines, L11462, 1 loop continue) and SendStmt..Print,
ForEach (307) and AAdd (99) stay continue-blocked; the
Ret..For and the already-extracted dispatchers cross
falls. Study Assign's continue (vas::observe + continue
equivalence) or move to another giant: parse_stmts 2,494
lines at L1263, type_expr 3,302 at L6061 (only the Call
arm inline; if-chain study pending), cg_stmts 1,282 at
L15181, real_main 1,420 at L21240, cg_cond_jump 622 at
L14053, cg_print_items 485 at L14676.
