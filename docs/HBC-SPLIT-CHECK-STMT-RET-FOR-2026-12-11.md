# HBC-SPLIT-CHECK-STMT-RET-FOR-2026-12-11

Round 225: the Ret/If/While/For run (5 arms, 292 lines) of
`check_stmts` moved together from `src/hbc.rs` to a new
module `src/check_stmt_ret_for.rs` (383 lines, measured),
same method as rounds 14-224. First arm extraction from
check_stmts, the statement checker.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-224 uncommitted, hbc.rs 24,218 lines): fn
check_stmts L10482-L12730 (2,249 lines). Its structure is
not a tail match: `let mut falls = true;` then a
`for (si, s) in stmts.iter().enumerate()` loop whose body
is `match s { ... }` (44 top-level arms, no wildcard arm,
no guards on any top-level arm) followed by
`vas::observe(env);` per iteration, and `Ok(falls)` after
the loop. Arms sit at 12 spaces (match inside the loop),
so the moved code dedents four spaces in the helper, as
in the cg_stmts extractions, unlike type_expr.

The first contiguous run of reasonable size without a
`continue` to the check_stmts loop is Ret with value
L10801-L10865 (65), Ret without value L10866-L10879 (14),
If L10880-L10976 (97), While L10977-L11019 (43) and For
L11020-L11092 (73): 292 lines. Before it, SendStmt alone
is 6 lines and the SelfSet..Print arms all carry a
loop `continue` (Local/Static also reads `si`/`stmts`),
so none of those spans is separable verbatim. Post-splice:
`mod check_stmt_ret_for;` after
`mod type_expr_blocklit_hashlit;` (L200), one or-pattern
replacement arm at L10802-L10804 where Ret stood,
check_stmts now L10483-L12442 (1,960 lines, 40 top-level
arms). hbc.rs: 24,218 -> 23,930 lines (-288 net: 292 arm
lines removed, 3 replacement-arm lines and 1 mod line
added).

A single or-pattern replacement arm
(`Stmt::Ret(..) | Stmt::If(..) | Stmt::While(..) |
Stmt::For(..)`) preserves match order and exhaustiveness
exactly; a `handles` guard would break exhaustiveness
(the check_stmts match has no wildcard arm, round-209
lesson). No arm carries a guard, so no round-216/224
multi-arm split is needed.

All 292 lines move verbatim modulo the uniform four-space
dedent of the 291 nonblank lines; the 1 blank line moves
as-is. The span carries no multiline-string continuations
(every nonblank line indents at least 12 spaces and a
string scan finds no literal spanning lines), so the
dedent cannot touch string content. The inverse check in
move225.py re-indents and compares 0 lines different,
BEFORE writing hbc.rs (round-122 lesson).

The span carries 22 `return` statements, all of them
`return Err(...)`, 0 break and 0 continue. The returns
are equivalent in the helper: the replacement arm
propagates the helper's `Result<bool, String>` with `?`,
so the same Err leaves check_stmts either way, and the
`vas::observe(env)` after the match is skipped on the
error path in both shapes. The `falls` flag crosses by
value in (`falls_in`) and back out as the Ok payload, so
the arm bodies keep their `falls = ...` assignments
verbatim and the caller reassigns `falls` from the result
before the observe call, exactly as the inline arms left
it. This is the new wrinkle of check_stmts versus
cg_stmts/type_expr: state written by the arms (here only
`falls`) must cross the helper boundary explicitly.

Ret with a value rejects `return` from TRY/FINALLY
contexts, types the value (float copy, static-array
materialization, persistent-codeblock and empty-array
routes), unifies the return type and clears falls. Ret
without a value unifies NIL and clears falls. If types
the condition, checks both branches on cloned envs,
merges moved/date-tag/string-pin state with the
statically-date-guarded fold fallback, and sets falls to
the branch join. While types the condition, checks the
body under a loop context, rejects variables moved or
re-tagged across the back edge, and joins pre/body/exit
state (element-type pinning monotonic). For checks the
step (dynamic-step profile gate), the bounds (integer,
with the Dyn TO route), counter reuse, checks the body
under a loop context, and joins state the same way.

Audit (~/workspace/hr-gate225/audit225-before.log, OK):
22 return (all return Err), 0 continue, 0 break in code
(comments and strings stripped), braces 80/80, no
multiline strings, closures capturing only arm parameters
and locals. Free names via super::: types ChkCtx, Expr,
Local, Sig, Stmt, Ty; fns allow_mixed_iif, apply_moves,
check_stmts, cond_mentions_date, date_static_cond,
dyn_for_reads_only, expr_mentions, fd2b_has_float_lit,
free_vars, mark_dynplus, type_expr, unify_ret; sibling
modules dyn_expr_owned, method_arrays, method_results,
module_static, shared_local; thread-locals
CURDIR_LINUX_NATIVE, CUR_FN, DECIMAL_LOCAL_PROFILE,
ESCAPE_BLOCKS, FOR_LOCAL_NAMES,
LLVM_DYNAMIC_STEP_PROFILE, MACRO_CONTEXT,
PERSISTENT_BLOCK_RETURNS, PERSISTENT_INTEGER_BLOCKS,
RETYPED_VAL_FUNCTIONS, THREADS. All nine dispatcher
parameters are used, so no underscore prefixes.

## Verification

Coverage: PASS in both modes, before and after
(probe225.py, PROBE225 OK; probe225-before/ vs
probe225-after/ byte-identical excluding .bin): 573
probes (13 new p225 + 560 controls). New probes (markers
measured on the before binary, mode-stable;
freestr/strcpy/float_new/alloc/float_release call counts,
reject probes pinning the moved error messages):
ret-int (42/43), ret-str (hi/2), ret-float (1/0/0/1/0,
1.5/3.0), ret-none (4/0/0/3/2, 5/NIL -- bare return
unifying with an integer return), ret-array (5/1/0/3/3,
2/2), if-else (1/1), if-return (1/2), while (15/6),
for (25/11, reused counter left at 11), reject-if-bare,
reject-while-bare, reject-for-bounds and
reject-ret-mismatch.

Assembler gate 1099/1099 PASS in both modes (898 with .s
in --instrument, 900 in normal; list 225 is the 1086 of
round 224 + the 13 p225 probes appended, not
sed-renamed; the absent paths are the same pre-existing
ones). Before binary 81f7f464... (the round-224 after
binary, rebuilt with a full touch, same sha), after
77aff50c...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 224 -- the moved span and
the new header contain no label templates and the
replacement arm adds none), instrument manifest 2010/2010
(header instrument true; results.tsv 2015 lines, 2010
rows pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate225/. On
top of 1a92ed0, uncommitted: 8 modified files + 25 new
modules + 25 new notes (58 git status entries; gen/
ignored). Rounds keep accumulating locally; the next push
is prepared with a rebase over remote main (now 9a41a10).

Next candidates, re-measured on the post-move tree
(hbc.rs 23,930 lines): inside check_stmts (1,960 lines,
40 arms) the next clean run is ForEachMulti..Loop
(110+43+40+6+9+16+21 = 245 lines, L11112-L11356; falls
crosses the same way, the Loop arm's one break is
internal to its context scan) once ForEach (307 lines,
1 loop continue) is skipped, or the AAddSub..HMerge run
(448 lines) after AAdd (99 lines, 1 loop continue);
SendStmt..Print stay continue-blocked. Other giants:
parse_stmts 2,464 lines at L1186, type_expr 3,302 at
L5908 (only the Call arm, 3,266 lines, inline; if-chain
study pending), cg_stmts 1,281 at L15967 (Assign/AAdd
inline, continue-to-status study pending), real_main
1,372 at L22025, cg_cond_jump 622 at L14839,
cg_print_items 485 at L15462.
