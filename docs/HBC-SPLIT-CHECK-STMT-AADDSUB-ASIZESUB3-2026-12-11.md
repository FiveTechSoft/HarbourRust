# HBC-SPLIT-CHECK-STMT-AADDSUB-ASIZESUB3-2026-12-11

Round 227: the AAddSub..ASizeSub3 run (9 arms, 277 lines) of
`check_stmts` moved together from `src/hbc.rs` to a new
module `src/check_stmt_aaddsub_asizesub3.rs` (355 lines,
measured), same method as rounds 14-226. Third arm
extraction from check_stmts, the statement checker. Local
only, on top of bfe6bb1 (rounds 201-225, already pushed as
remote 25a4e22; round 226 accumulated uncommitted): no
commit, no push, no rebase, no merge.

## What moved

Pre-move geometry re-measured on the current tree (hbc.rs
23,973 lines after round 226): fn check_stmts
L10719-L12436 (1,718 lines, 34 top-level arms, no wildcard
arm, no guards). Its structure is `let mut falls = true;`
then a `for (si, s) in stmts.iter().enumerate()` loop whose
body is `match s { ... }` followed by `vas::observe(env);`
per iteration, and `Ok(falls)` after the loop. Arms sit at
12 spaces, so the moved code dedents four spaces in the
helper, as in rounds 225-226.

The chosen run is the smaller first half of the
AAddSub..HMerge run (448 lines, 17 arms), once the single
AAdd arm before it (99 lines, 1 loop continue) is skipped:
AAddSub L11450-L11504 (55), ASize L11505-L11538 (34),
AIns/ADel L11539-L11558 (20), AFill L11559-L11587 (29),
ASizeSub L11588-L11618 (31), AAddSub2 L11619-L11645 (27),
ASizeSub2 L11646-L11671 (26), AAddSub3 L11672-L11699 (28)
and ASizeSub3 L11700-L11726 (27): 277 lines, 9 top-level
arms, 10 variants. Post-splice:
`mod check_stmt_aaddsub_asizesub3;` after
`mod check_stmt_foreach_multi_loop;` (L203), one or-pattern
replacement arm at L11451-L11453 where AAddSub stood,
check_stmts now L10720-L12163 (1,444 lines, 26 top-level
arms). hbc.rs: 23,973 -> 23,700 lines (-273 net: 277 arm
lines removed, 3 replacement-arm lines and 1 mod line
added).

A single or-pattern replacement arm
(`Stmt::AAddSub(..) | Stmt::ASize(..) | Stmt::AIns(..) |
Stmt::ADel(..) | Stmt::AFill(..) | Stmt::ASizeSub(..) |
Stmt::AAddSub2(..) | Stmt::ASizeSub2(..) |
Stmt::AAddSub3(..) | Stmt::ASizeSub3(..)`) preserves match
order and exhaustiveness exactly; a `handles` guard would
break exhaustiveness (the check_stmts match has no wildcard
arm, round-209 lesson). No arm carries a guard.

All 277 lines move verbatim modulo the uniform four-space
dedent; the span has no blank lines and no multiline-string
continuations (every line indents at least 12 spaces and a
string scan finds no literal spanning lines), so the dedent
cannot touch string content. The inverse check in
move227.py re-indents and compares 0 lines different,
BEFORE writing hbc.rs (round-122 lesson); the replacement
call site was checked at its shifted index before writing.

The span carries 58 `return` statements, all of them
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

AAddSub grows the subarray a[i] in place: two-level roots
take integer elements, three-level roots take flat dynamic
arrays (a literal materializes, a variable moves in, self
insertion rejected), four-level roots are a named
rejection. ASize resizes a dynamic root (flat,
array-of-arrays, string-array, three-level or Dyn; an
unpinned or four-level root and a non-integer size are
named rejections). AIns/ADel insert and delete in place on
a Dyn-held array only, with an integer-or-Dyn index. AFill
fills a Dyn-held array with a scalar value (float and
array values are named rejections) over an optional integer
start and count. ASizeSub resizes a[i] on two- and
three-level roots. AAddSub2 and ASizeSub2 grow and resize
the innermost a[i][j] of a three-level root, integer
elements only. AAddSub3 and ASizeSub3 grow and resize the
level-4 a[i][j][k] of a four-level root, integer elements
only. Every arm checks the root is declared and not moved
after the index and value expressions are typed, so the
parent cannot move inside either.

Audit (~/workspace/hr-gate227/audit227-before.log, OK):
58 return (all return Err), 0 continue, 0 break, 0 falls,
0 si/stmts/ret/ctxs/dyn_names/byref_names/
mixed_finally_line in code (comments and strings
stripped), braces 71/71, no blank lines, no multiline
strings, closures capturing only arm parameters and
locals. Free names via super::: types ChkCtx, Expr, Local,
Sig, Stmt, Ty; fns apply_moves, fd2c_ix, type_expr.

## Verification

Coverage: PASS in both modes, before and after
(probe227.py, PROBE227 OK; probe227-before/ vs
probe227-after/ byte-identical excluding .bin, diff 0
lines; a service restart truncated the first probe-after
run, the tree was verified intact and the run re-executed
exactly from scratch): 605 probes (17 new p227 + 588
controls). New probes (markers measured on the before
binary, mode-stable; freestr/strcpy/float_new/alloc/
float_release call counts plus exact raw stdout with
227-specific strings, reject probes pinning the moved
arms' own error messages): aaddsub (5/1/0/7/3, 3/227/
sub227), asize (5/1/0/3/3, 2/2/4/size227), ains-adel
(11/3/0/4/8, 3/2/3/NIL/ins227), afill (14/6/0/4/11,
1/7/7/4/fill227), asizesub (6/1/0/7/3, 1/1/3/ssub227),
sub2 (6/1/0/8/3, 3/9/2/sub2227), sub3 (7/2/0/8/4,
3/8/1/7/sub3227), aaddsub3level (6/2/0/8/4, 2/5/6/
mid227), asize-dyn (9/2/0/5/6, 2/2/dyn227),
reject-aaddsub-flat, reject-asize-unpinned,
reject-ains-typed, reject-afill-float,
reject-asizesub-flat, reject-aaddsub2, reject-asize-str
and reject-aaddsub3.

Assembler gate 1192/1192 PASS in both modes (940 with .s
in --instrument, 942 in normal, 0 differences; list 227 is
the 1175 of round 226 plus the 17 p227 probes appended; a
.s absent on both sides counts as identical, *.stdout
excluded). Before binary 04b4621b... (the post-226 tree,
rebuilt with a full touch, same sha as the round-226
after binary), after e849058e...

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
and before binary in ~/workspace/hr-gate227/. On top of
bfe6bb1, uncommitted: 1 modified file (src/hbc.rs) + 2 new
modules + 2 new notes (5 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 25a4e22) and Antonio's
direct order in chat.

Next candidates, re-measured on the post-move tree
(hbc.rs 23,700 lines): inside check_stmts (1,444 lines,
26 arms) the next clean run is HDel..HMerge (171 lines,
8 arms, L11454-L11624; falls does not cross), then
ArrSet..MemvarSet (344 lines, 6 arms, L11625-L11968)
before Assign (191 lines, 1 loop continue). SendStmt..
Print, ForEach and AAdd stay continue-blocked. Other
giants: parse_stmts 2,494 lines at L1261, type_expr 3,302
at L6059 (only the Call arm inline; if-chain study
pending), cg_stmts 1,282 at L15688, real_main 1,420 at
L21747, cg_cond_jump 622 at L14560, cg_print_items 485
at L15183.
