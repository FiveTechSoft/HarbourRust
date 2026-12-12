# HBC-SPLIT-CHECK-STMT-HDEL-HMERGE-2026-12-11

Round 228: the HDel..HMerge run (8 arms, 171 lines) of
`check_stmts` moved together from `src/hbc.rs` to a new
module `src/check_stmt_hdel_hmerge.rs` (242 lines,
measured), same method as rounds 14-227. Fourth arm
extraction from check_stmts, the statement checker. Local
only, on top of bfe6bb1 (rounds 201-225, already pushed as
remote 25a4e22; rounds 226-227 accumulated uncommitted):
no commit, no push, no rebase, no merge.

## What moved

Pre-move geometry re-measured on the current tree (hbc.rs
23,700 lines after round 227): fn check_stmts
L10720-L12163 (1,444 lines, 26 top-level arms, no wildcard
arm, no guards). Its structure is `let mut falls = true;`
then a `for (si, s) in stmts.iter().enumerate()` loop whose
body is `match s { ... }` followed by `vas::observe(env);`
per iteration, and `Ok(falls)` after the loop. Arms sit at
12 spaces, so the moved code dedents four spaces in the
helper, as in rounds 225-227.

The chosen run is the second half of the AAddSub..HMerge
run whose first half moved in round 227: HDel
L11454-L11471 (18), HDelAt L11472-L11494 (23), HClear
L11495-L11510 (16), HFill L11511-L11530 (20),
HSetCaseMatch L11531-L11556 (26), HSet L11557-L11581 (25),
HCopy L11582-L11606 (25) and HMerge L11607-L11624 (18):
171 lines, 8 top-level arms, 8 variants. Post-splice:
`mod check_stmt_hdel_hmerge;` after
`mod check_stmt_aaddsub_asizesub3;` (L204), one or-pattern
replacement arm at L11455-L11457 where HDel stood,
check_stmts now L10721-L11996 (1,276 lines, 19 top-level
arms). hbc.rs: 23,700 -> 23,533 lines (-167 net: 171 arm
lines removed, 3 replacement-arm lines and 1 mod line
added).

A single or-pattern replacement arm
(`Stmt::HDel(..) | Stmt::HDelAt(..) | Stmt::HClear(..) |
Stmt::HFill(..) | Stmt::HSetCaseMatch(..) | Stmt::HSet(..) |
Stmt::HCopy(..) | Stmt::HMerge(..)`) preserves match order
and exhaustiveness exactly; a `handles` guard would break
exhaustiveness (the check_stmts match has no wildcard arm,
round-209 lesson). No arm carries a guard.

All 171 lines move verbatim modulo the uniform four-space
dedent; the span has no blank lines and no multiline-string
continuations (every line indents at least 12 spaces and a
string scan finds no literal spanning lines), so the dedent
cannot touch string content. The inverse check in
move228.py re-indents and compares 0 lines different,
BEFORE writing hbc.rs (round-122 lesson); the replacement
call site was checked at its shifted index before writing.

The span carries 31 `return` statements, all of them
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

Every arm first checks its hash variable is declared,
hash-typed and not moved. HDel then requires a string key,
only borrowed. HDelAt requires an integer position. HClear
needs nothing more. HFill requires an integer, logical or
NIL value, only read. HSetCaseMatch accepts a logical flag,
and also an integer, a string literal or NIL (accepted and
ignored); other flag expressions are a named rejection.
HSet requires a string key (borrowed) and a tagged scalar
value, integer or NIL, with a narrow string-literal
exception on the Linux-native non-threaded path; the value
moves. HCopy checks both hash variables, borrowed, and
optional integer start/count. HMerge checks both hash
variables, borrowed.

Audit (~/workspace/hr-gate228/audit228-before.log, OK):
31 return (all return Err), 0 continue, 0 break, 0 falls,
0 si/stmts/ret/ctxs/dyn_names/byref_names/
mixed_finally_line in code (comments and strings
stripped), braces 42/42, no blank lines, no multiline
strings, closures capturing only arm parameters and
locals. Free names via super::: types ChkCtx, Expr, Local,
Sig, Stmt, Ty; fns apply_moves, type_expr; thread-locals
CURDIR_LINUX_NATIVE, THREADS.

## Verification

Coverage: PASS in both modes, before and after
(probe228.py, PROBE228 OK; probe228-before/ vs
probe228-after/ byte-identical excluding .bin, diff 0
lines): 622 probes (17 new p228 + 605 controls). New
probes (markers measured on the before binary, mode-stable;
freestr/strcpy/float_new/alloc/float_release call counts
plus exact raw stdout with 228-specific strings, reject
probes pinning the moved arms' own error messages): hdel
(7/4/0/4/3, 2/1/3/2/hdel228), hdelat (7/4/0/4/2,
2/b228/228/hdelat228), hclear (6/3/0/5/2,
0/1/228/hclear228), hfill (7/5/0/4/4, 228/228/3/NIL/
hfill228), hcasematch (5/3/0/5/2, .T./.F./.T./228/.F./
hcase228), hset (7/5/0/4/4, 2/228/2/9/NIL/hset228), hcopy
(6/4/0/4/2, 1/b228/228/3/hcopy228), hmerge (7/5/0/4/4,
3/1/228/3/2/hmerge228), reject-hdel-type, reject-hdel-key
(undeclared), reject-hdelat-pos, reject-hclear-type,
reject-hfill-value, reject-hcasematch-flag,
reject-hset-value, reject-hcopy-start and
reject-hmerge-type.

Assembler gate 1209/1209 PASS in both modes (948 with .s
in --instrument, 950 in normal, 0 differences; list 228 is
the 1192 of round 227 plus the 17 p228 probes appended; a
.s absent on both sides counts as identical, *.stdout
excluded). Before binary e849058e... (the post-227 tree,
rebuilt with a full touch, same sha as the round-227 after
binary), after 0a6f2931...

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
and before binary in ~/workspace/hr-gate228/. On top of
bfe6bb1, uncommitted: 1 modified file (src/hbc.rs) + 3 new
modules + 3 new notes (7 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 25a4e22) and Antonio's
direct order in chat.

Next candidates, re-measured on the post-move tree
(hbc.rs 23,533 lines): inside check_stmts (1,276 lines,
19 arms) the next clean run is ArrSet..MemvarSet (344
lines, 6 arms, L11458-L11801; falls does not cross),
before Assign (191 lines, 1 loop continue). SendStmt..
Print, ForEach and AAdd stay continue-blocked. Other
giants: parse_stmts 2,494 lines at L1262, type_expr 3,302
at L6060 (only the Call arm inline; if-chain study
pending), cg_stmts 1,282 at L15521, real_main 1,420 at
L21580, cg_cond_jump 622 at L14393, cg_print_items 485
at L15016.
