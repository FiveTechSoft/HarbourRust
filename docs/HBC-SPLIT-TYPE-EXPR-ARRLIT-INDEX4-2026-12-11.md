# HBC-SPLIT-TYPE-EXPR-ARRLIT-INDEX4-2026-12-11

Round 223: the ArrLit..Index4 run (6 arms, 249 lines) of
`type_expr` moved together from `src/hbc.rs` to a new
module `src/type_expr_arrlit_index4.rs` (316 lines,
measured), same method as rounds 14-222. Third arm
extraction from `type_expr`, the expression type checker.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-222 uncommitted, hbc.rs 24,762 lines): fn
type_expr L5905-L9752 (3,848 lines, 16 top-level arms
counting the two or-pattern replacement arms, no wildcard
arm; the match is the tail expression of the fn). The
contiguous run after the Bin..Cmp replacement arm is
ArrLit L9201-L9274 (74), IdxCompound L9275-L9310 (36),
Index L9311-L9396 (86), Index2 L9397-L9415 (19), Index3
L9416-L9432 (17) and Index4 L9433-L9449 (17); the BlockLit
arm stays below at L9450. No arm in the span carries a
guard. Post-splice: `mod type_expr_arrlit_index4;` after
`mod type_expr_bin_cmp;` (L198), a single or-pattern
replacement arm at L9202 where ArrLit stood, type_expr now
L5906-L9505 (3,600 lines, 11 top-level arms). hbc.rs:
24,762 -> 24,515 lines (-247 net: 249 arm lines removed,
1 replacement arm and 1 mod line added).

The single or-pattern replacement arm preserves match
order and exhaustiveness exactly. A `handles` guard would
break exhaustiveness: the type_expr match has no wildcard
arm (round-209 lesson).

All 249 lines move byte-verbatim with NO dedent: the match
sits at the same depth in the new fn as in type_expr (arms
at 8 spaces in both), unlike the cg_stmts extractions
where the match sat inside a loop. The span carries 1
blank line and no multiline-string continuations. The
inverse check in move223.py compares the span inside the
new module against the original, 0 lines different, BEFORE
writing hbc.rs (round-122 lesson).

The span carries 25 `return` statements, 0 break and 0
continue. The returns are equivalent in the helper: the
match is the tail expression of type_expr and the helper
returns the same `Result<Ty, String>`, so a return from
either fn delivers the same value to the same caller.

ArrLit types array literals: the deep three-level literal
as DArr3 and the nested literal as DArr2, both with
tagged-scalar innermost elements and the mixed
integer/array rejection; the all-strings literal as
DArrS; a mixed scalar literal (integer, string, logical,
NIL elements) as DArrDyn; a logical-carrying literal as
DArr; and the plain integer literal as a fixed Arr of its
length, with the named rejections for other element
types. IdxCompound types `a[i] op= e` on fixed integer
arrays only, with the literal-index bounds check and the
named rejections for dynamic cells, hashes and nested
dynamic arrays. Index types `a[i]`: hash reads by string
key yielding Dyn, dynamic and Dyn-held reads yielding Dyn
(with the index-mentions-root rejection), string-array
reads yielding an owned StrOwn copy, the
subarray-extraction rejections for DArr2 and DArr4, the
unknown-element rejection for DArrU, and fixed-array
reads yielding I64 with the literal-index bounds check.
Index2, Index3 and Index4 type the two-, three- and
four-level indexed reads `a[i][j]`, `a[i][j][k]` and
`a[i][j][k][l]` as Dyn over DArr2, DArr3 and DArr4 (or a
Dyn-held module array), with the extraction rejections
for the shallower reads of a DArr4 and the named
wrong-shape rejections.

Audit (~/workspace/hr-gate223/audit223.py, OK): 25 return,
0 continue, 0 break in code (comments and strings
stripped), braces 67/67, 14 closures capturing only arm
parameters and locals. Free names via super::: types
Expr/Local/Sig/Ty, fns expr_mentions/fd2c_ix/
hash_i64_literal/is_sarr/static_dyn/type_expr. All four
dispatcher parameters are used, so no underscore
prefixes.

## Verification

Coverage: PASS in both modes, before and after
(probe223.py, PROBE223 OK; probe223-before/ vs
probe223-after/ byte-identical excluding .bin): 548 probes
(12 new p223 + 536 controls). New probes (markers measured
on the before binary, mode-stable; freestr/strcpy/
float_new/alloc/float_release call counts, reject probes
pinning the moved error messages): arrlit-int (20/3/40),
arrlit-nested2 (3/2), arrlit-nested3 (2/3), arrlit-str
(bb/aa), arrlit-mixed (1/x/.T.), arrlit-log (1/.T.),
idxcompound (15/60), index-hash (42/7), index4 (7/NIL via
Array(2,2,2,2)), reject-arrlit-mix, reject-index-oob and
reject-extract (the DArr2 extraction rejection fires in
assignment context; a bare `? a[1]` print does not reach
it).

Assembler gate 1074/1074 PASS in both modes (880 with .s
in --instrument, 882 in normal; list 223 is the 1062 of
round 222 + the 12 p223 probes appended, not sed-renamed;
the absent paths are the same pre-existing ones). Before
binary 7b5c5a96... (the round-222 after binary, rebuilt
with a full touch, same sha), after a91168a1...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 222 -- the moved span and
the new header contain no label templates and the
replacement arm adds none), instrument manifest 2010/2010
(header instrument true; results.tsv 2015 lines, 2010 rows
pass=true), normal 2009/2010 (header instrument false;
2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate223/. On top
of 1a92ed0, uncommitted: 8 modified files + 23 new modules
+ 23 new notes (54 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidates, re-measured on the post-move tree
(hbc.rs 24,515 lines): inside type_expr (3,600 lines, 11
arms) the Call arm alone is 3,266 lines (L5935-L9200, an
if-chain on the callee id, not a match -- splitting it is
its own study); the next clean contiguous arm run after
the replacement arm is BlockLit..HashLit, 301 lines
(L9203-L9503: BlockLit 8, SelfObj 4, guarded Send 11,
Send 236, SelfGet 25, DArrNew 5, HashLit 12; the guarded
Send arm at L9215 keeps its guard verbatim in its own
replacement arm, round-216 lesson -- two replacement arms
in total). cg_stmts is 1,281 lines at L16552 (Assign/AAdd
still inline, continue-to-status study pending),
check_stmts 2,249 lines at L10779, parse_stmts 2,464 at
L1184, real_main 1,372 at L22610, cg_cond_jump 622 at
L15424, cg_print_items 485 at L16047 (closing-brace
spans).
