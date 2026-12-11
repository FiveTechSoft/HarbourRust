# HBC-SPLIT-TYPE-EXPR-SEQ-VAR-2026-12-11

Round 221: the Seq..Var run (7 arms, 114 lines) of
`type_expr` moved together from `src/hbc.rs` to a new
module `src/type_expr_seq_var.rs` (174 lines, measured),
same method as rounds 14-220. First arm extraction from
`type_expr`, the expression type checker.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-220 uncommitted, hbc.rs 25,310 lines): fn
type_expr L5903-L10300 (4,398 lines; 4,405 to the next
top-level fn). A pre-match prologue (the @dynchain /
@dynchain_d sends, the timestamp guards and the
shared-local early returns, L5904-L5928) precedes a single
`match e` at L5929 with 30 top-level arms and NO wildcard
arm; the match is the tail expression of the fn. The first
contiguous run is Seq L5930-L5964 (35), Set L5965-L6016
(52), Int L6017 (1), Float|FloatV L6018 (1), Str L6019
(1), Inc L6020-L6035 (16) and Var L6036-L6043 (8); the
blank line L6044 and the Call arm (3,266 lines) stay below.
No arm in the span carries a guard. Post-splice:
`mod type_expr_seq_var;` after `mod cg_stmt_arrset;`
(L196), a single or-pattern replacement arm at L5931 where
Seq stood, type_expr now L5904-L10188 (4,285 lines, 24
top-level arms). hbc.rs: 25,310 -> 25,198 lines (-112 net:
114 arm lines removed, 1 replacement arm and 1 mod line
added).

The single or-pattern replacement arm preserves match
order and exhaustiveness exactly. A `handles` guard would
break exhaustiveness: the type_expr match has no wildcard
arm (round-209 lesson).

All 114 lines move byte-verbatim with NO dedent: the match
sits at the same depth in the new fn as in type_expr (arms
at 8 spaces in both), unlike the cg_stmts extractions
where the match sat inside a loop. The span carries no
blank lines and no multiline-string continuations. The
inverse check in move221.py compares the span inside the
new module against the original, 0 lines different, BEFORE
writing hbc.rs (round-122 lesson).

The span carries 13 `return` statements and no
break/continue. They are equivalent in the helper: the
match is the tail expression of type_expr and the helper
returns the same `Result<Ty, String>`, so a return from
either fn delivers the same value to the same caller. This
is the difference from cg_stmts, where Assign/AAdd carry
`continue` to the dispatcher loop and cannot move whole.

Seq types a parenthesized comma list element by element in
a list-local env, rejecting owned Dyn, array and block
element results (borrowed strings, Dyn variables and
nil-returning output calls excepted), rejecting owned-
string elements outside ordinary Linux without threads,
and propagating moved flags back to the caller env. Set
types inline assignment as an expression: integer/logical
values in the portable subset, scalar Dyn and Date under
the decimal-local profile, and a fresh (non-variable)
string RHS into an owned-string local returning StrOwn;
undeclared, for-loop read-only, by-reference and
type-mismatched targets are named errors, and reassignment
clears the moved flag. Int, Float|FloatV and Str are the
literal arms. Inc types expression ++/--: integer locals,
plus Dyn locals under the decimal-local profile outside
macro, byref, static and shared storage. Var looks the
name up in env, rejecting undefined and moved values (with
the date-or-integer join wording for moved Date/I64).

Audit (~/workspace/hr-gate221/audit221.py, OK): 13 return,
0 break/continue in code (comments and strings stripped),
braces 19/19, 14 closures (13 named, 1 empty) capturing
only arm parameters and locals. Free names via super:::
types Expr/Local/Sig/Ty, fns apply_moves/is_output_call/
is_sarr/static_dyn/type_expr, thread-locals
CURDIR_LINUX_NATIVE/DECIMAL_LOCAL_PROFILE/IN_BLOCK/
MACRO_CONTEXT/THREADS. All four dispatcher parameters are
used, so no underscore prefixes.

## Verification

Coverage: PASS in both modes, before and after
(probe221.py, PROBE221 OK; probe221-before/ vs
probe221-after/ byte-identical excluding .bin): 524 probes
(12 new p221 + 512 controls). New probes (markers measured
on the before binary, mode-stable; freestr/strcpy/
float_new/alloc/float_release call counts, reject probes
pinning the moved error messages): seq-int (3/6/5),
seq-str-bool (IF Working/hi/.F.), seq-dyn-var (7/10),
seq-reject-arr (comma-list rejection), set-int-bool
(42/.T./42/.T.), set-str (x/x/xy), set-reject-float and
set-undeclared (inline-assign rejections), literals
(42/1.5/hi/17), inc-int (6/6/6/6), inc-dyn (6/6, Dyn
local), var-moved (moved-value rejection). A PRIVATE Dyn
++ is checker-rejected from .prg probes ("Dyn expression
++/-- requires ordinary Linux non-macro local storage"), so
that rejection branch is covered by the assembler gate;
the Dyn-local probe covers the Ok branch.

Assembler gate 1050/1050 PASS in both modes (862 with .s
in --instrument, 864 in normal; list 221 is the 1038 of
round 220 + the 12 p221 probes appended, not sed-renamed;
the absent paths are the same pre-existing ones). Before
binary d7f0cb77... (the round-220 after binary, rebuilt
with a full touch, same sha), after afc4fb55...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 220 — the moved span and
the new header contain no label templates and the
replacement arm adds none), instrument manifest 2010/2010
(header instrument true; results.tsv 2015 lines, 2010 rows
pass=true), normal 2009/2010 (header instrument false;
2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate221/. On top
of 1a92ed0, uncommitted: 8 modified files + 21 new modules
+ 21 new notes (50 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidates, re-measured on the post-move tree
(hbc.rs 25,198 lines): inside type_expr (4,285 lines, 24
arms) the Call arm alone is 3,266 lines (L5933, an if-chain
on the callee id, not a match — splitting it is its own
study); the next clean contiguous arm run after it is
Bin..Cmp, 438 lines (L9199-L9636: Bin 172, Nil/ByRef/
RefEval/FuncRef/Log 7, LNot 7, LAnd|LOr 7, Cmp 245; 71
return, 1 continue inside a Bin-arm loop, 0 break), then
ArrLit..Index4, 249 lines (L9637-L9885), and
BlockLit..HashLit, 302 lines (L9886-L10187, carries the
guarded Send arm). The other giants of hbc.rs:
funcs_have_shared_arrays and parse_stmts/check_stmts/
real_main keep their round-220 figures shifted by the
splice (check_stmts now L11462, 2,249 lines to its closing
brace), cg_stmts 1,281 lines at L17235 (Assign/AAdd still
inline, continue-to-status study pending), cg_cond_jump
622 at L16107, cg_print_items 485 at L16730.
