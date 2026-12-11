# HBC-SPLIT-TYPE-EXPR-BIN-CMP-2026-12-11

Round 222: the Bin..Cmp run (9 arms, 438 lines) of
`type_expr` moved together from `src/hbc.rs` to a new
module `src/type_expr_bin_cmp.rs` (512 lines, measured),
same method as rounds 14-221. Second arm extraction from
`type_expr`, the expression type checker.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-221 uncommitted, hbc.rs 25,198 lines): fn
type_expr L5904-L10188 (4,285 lines, 24 top-level arms, no
wildcard arm; the match is the tail expression of the fn).
The contiguous run after the Call arm is Bin L9199-L9370
(172), Nil/ByRef/RefEval/FuncRef/Log L9371-L9377 (7),
LNot L9378-L9384 (7), LAnd|LOr L9385-L9391 (7) and Cmp
L9392-L9636 (245); the ArrLit arm stays below at L9637.
No arm in the span carries a guard. Post-splice:
`mod type_expr_bin_cmp;` after `mod type_expr_seq_var;`
(L197), a single or-pattern replacement arm at L9200 where
Bin stood, type_expr now L5905-L9752 (3,848 lines, 15
top-level arms). hbc.rs: 25,198 -> 24,762 lines (-436 net:
438 arm lines removed, 1 replacement arm and 1 mod line
added).

The single or-pattern replacement arm preserves match
order and exhaustiveness exactly. A `handles` guard would
break exhaustiveness: the type_expr match has no wildcard
arm (round-209 lesson).

All 438 lines move byte-verbatim with NO dedent: the match
sits at the same depth in the new fn as in type_expr (arms
at 8 spaces in both), unlike the cg_stmts extractions
where the match sat inside a loop. The span carries 3
blank lines and no multiline-string continuations. The
inverse check in move222.py compares the span inside the
new module against the original, 0 lines different, BEFORE
writing hbc.rs (round-122 lesson).

The span carries 71 `return` statements, 0 break and 1
continue. The returns are equivalent in the helper: the
match is the tail expression of type_expr and the helper
returns the same `Result<Ty, String>`, so a return from
either fn delivers the same value to the same caller. The
continue is internal to a `for (side, t) in [(a, ta),
(b, tb)]` loop inside the Bin arm itself (the FD1
Dyn-operand scan, pre-move L9213), not to any enclosing
fn loop, so it moves verbatim too -- unlike the cg_stmts
Assign/AAdd arms, whose continue targets the dispatcher
loop and which still cannot move whole.

Bin types the binary operators: the FD1 floaty-Dyn
rejection scan (with the continue above), date arithmetic
(date +/- days, date - date), mixed numeric LOCAL
arithmetic, string `+` concatenation and string `-`
trailing-space concatenation returning StrOwn, the
Dyn+Dyn and Dyn/string runtime-dispatch routes, DBF
decimal cell arithmetic, `%` and `^` as doubles, and the
integer/float arithmetic tail with its named rejections.
Nil types as Dyn. ByRef, RefEval and FuncRef are named
errors outside their single valid positions (call
argument, message receiver, hb_threadStart first
argument). Log types as Bool. LNot and LAnd|LOr require
logical (Bool or Dyn) operands and return Bool. Cmp types
the comparisons: `$` string containment, object `==`
identity with named rejections for the other object
operators, NIL comparisons, exact string `==`,
dynamic-array and hash reference identity, date and
numeric ordering, and the mixed-type named rejections.

Audit (~/workspace/hr-gate222/audit222.py, OK): 71 return,
1 continue (internal, see above), 0 break in code
(comments and strings stripped), braces 102/102, 16
closures capturing only arm parameters and locals. Free
names via super::: types CmpOp/Expr/Local/Sig/Ty, fns
dynplus_marked/fd1_data_read/mark_dynplus/mul_mixed_tys/
ty_name/type_expr, sibling modules dyn_expr_owned/
method_arrays/method_results/shared_local, thread-locals
CURDIR_LINUX_NATIVE/DBF_USED/DECIMAL_LOCAL_PROFILE/
FD1_FLOATY/FD1_PENDING/FD2_FLOAT_VARS/INT_ONLY_DATA/
MACRO_CONTEXT. All four dispatcher parameters are used,
so no underscore prefixes.

## Verification

Coverage: PASS in both modes, before and after
(probe222.py, PROBE222 OK; probe222-before/ vs
probe222-after/ byte-identical excluding .bin): 536 probes
(12 new p222 + 524 controls). New probes (markers measured
on the before binary, mode-stable; freestr/strcpy/
float_new/alloc/float_release call counts, reject probes
pinning the moved error messages): bin-int
(10/-3/42/3.50/3.00), bin-float-str (3.00/abcd/xyz/2.25),
bin-dyn (15/20/90), bin-date (01/15/26, 01/07/26, 10 via
CToD), nil-log (NIL/.T./.F.), logic (.F./.F./.T./.T.),
cmp-int-str (.T./.F./.T./.F./.T./.T.), cmp-contains
(.T./.F./.F.), cmp-eqeq-nil (.T. x4), reject-bin-mixed,
reject-lnot-int and reject-cmp-mixed. The ByRef/RefEval/
FuncRef arms are not reachable as bare .prg expressions
(the parser intercepts them); the assembler gate covers
what reaches those branches.

Assembler gate 1062/1062 PASS in both modes (871 with .s
in --instrument, 873 in normal; list 222 is the 1050 of
round 221 + the 12 p222 probes appended, not sed-renamed;
the absent paths are the same pre-existing ones). Before
binary afc4fb55... (the round-221 after binary, rebuilt
with a full touch, same sha), after 7b5c5a96...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 221 -- the moved span and
the new header contain no label templates and the
replacement arm adds none), instrument manifest 2010/2010
(header instrument true; results.tsv 2015 lines, 2010 rows
pass=true), normal 2009/2010 (header instrument false;
2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate222/. On top
of 1a92ed0, uncommitted: 8 modified files + 22 new modules
+ 22 new notes (52 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidates, re-measured on the post-move tree
(hbc.rs 24,762 lines): inside type_expr (3,848 lines, 15
arms) the Call arm alone is 3,266 lines (L5934-L9199, an
if-chain on the callee id, not a match -- splitting it is
its own study); the next clean contiguous arm run after
the replacement arm is ArrLit..Index4, 249 lines
(L9201-L9449: ArrLit 74, IdxCompound 36, Index 86,
Index2 19, Index3 17, Index4 17), then BlockLit..HashLit,
302 lines (L9450-L9751, carries the guarded Send arm at
L9462, which keeps its guard verbatim in its own
replacement arm, round-216 lesson). cg_stmts is 1,281
lines at L16799 (Assign/AAdd still inline,
continue-to-status study pending), check_stmts 2,249 lines
at L11026, parse_stmts 2,464 at L1183, real_main 1,372 at
L22857, cg_cond_jump 622 at L15671, cg_print_items 485 at
L16294 (closing-brace spans).
