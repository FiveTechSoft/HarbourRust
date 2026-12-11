# HBC-SPLIT-TYPE-EXPR-BLOCKLIT-HASHLIT-2026-12-11

Round 224: the BlockLit..HashLit run (7 arms, 301 lines) of
`type_expr` moved together from `src/hbc.rs` to a new
module `src/type_expr_blocklit_hashlit.rs` (383 lines,
measured), same method as rounds 14-223. Fourth arm
extraction from `type_expr`, the expression type checker;
after it, only the Call arm remains inline in type_expr
besides replacement arms.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-223 uncommitted, hbc.rs 24,515 lines): fn
type_expr L5906-L9505 (3,600 lines, 11 top-level arms
counting the three or-pattern replacement arms, no
wildcard arm; the match is the tail expression of the fn).
The contiguous run after the ArrLit..Index4 replacement
arm is BlockLit L9203-L9210 (8), SelfObj L9211-L9214 (4),
guarded Send L9215-L9225 (11, guard
`name.starts_with("&dyn#")`), Send L9226-L9461 (236),
SelfGet L9462-L9486 (25), DArrNew plus its comment
L9487-L9491 (5) and HashLit L9492-L9503 (12); the match
closing brace at L9504 is not part of the span (the 302
figure in the round-222 note included it). Post-splice:
`mod type_expr_blocklit_hashlit;` after
`mod type_expr_arrlit_index4;` (L199), three replacement
arms at L9204-L9206 where BlockLit stood, type_expr now
L5907-L9208 (3,302 lines, 7 top-level arms). hbc.rs:
24,515 -> 24,218 lines (-297 net: 301 arm lines removed,
3 replacement arms and 1 mod line added).

The guarded Send keeps its guard verbatim in its own
replacement arm (round-216 lesson), so a Send that fails
the guard still falls through to the unguarded Send
below it. Because the guarded arm sits mid-span, three
replacement arms preserve match order and exhaustiveness
exactly: BlockLit|SelfObj, the guarded Send (bindings
renamed `_recv`/`_args` to keep the warning count; the
guard text itself is verbatim), then
Send|SelfGet|DArrNew|HashLit. Two arms cannot do it here:
the arms before and after the guarded Send need separate
or-patterns. A `handles` guard would break
exhaustiveness: the type_expr match has no wildcard arm
(round-209 lesson).

All 301 lines move byte-verbatim with NO dedent: the match
sits at the same depth in the new fn as in type_expr (arms
at 8 spaces in both), unlike the cg_stmts extractions
where the match sat inside a loop. The span carries 1
blank line and no multiline-string continuations. The
inverse check in move224.py compares the span inside the
new module against the original, 0 lines different, BEFORE
writing hbc.rs (round-122 lesson).

The span carries 55 `return` statements, 0 break and 0
continue. The returns are equivalent in the helper: the
match is the tail expression of type_expr and the helper
returns the same `Result<Ty, String>`, so a return from
either fn delivers the same value to the same caller.

BlockLit checks the codeblock body under the IN_BLOCK and
shared-block-params guards, restoring both on every path.
SelfObj types Self as the current method class, rejecting
Self outside a method. The guarded Send lowers
`obj:&name(...)` dynamic dispatch through lower_dyn_send
and records the lowering. Send types `obj:msg(...)`: the
refeval receiver rejection, the FOR EACH enumerator
pseudo-messages, the B1 method-results route, method
dispatch with the receiver as explicit leading argument
(constructors typed at the receiver class), the universal
ClassName, DATA reads, virtual ACCESS members, and the
no-member rejection. SelfGet types `::name` inside a
method the same way. DArrNew types the empty array
literal as DArrU. HashLit types hash literals with string
keys and tagged-scalar values.

Audit (~/workspace/hr-gate224/audit224-before.log, OK):
55 return, 0 continue, 0 break in code (comments and
strings stripped), braces 88/88, closures capturing only
arm parameters and locals. Free names via super::: types
Expr/Local/Sig/Ty; fns check_block_body, class_name,
data_lookup, data_obj_get, lower_dyn_send,
method_lookup, nil_method_arg_nothrow,
receiver_pin_class, refeval_root, scope_check, ty_name,
type_expr, virtual_lookup; sibling modules dyn_live_ck,
method_arrays, method_results, module_static,
shared_local; thread-locals CAPTURE_MODE, CLASSES,
CURDIR_LINUX_NATIVE, CUR_METHOD_CLASS,
DECIMAL_LOCAL_PROFILE, DYN_SEND_LOWER,
ENUM_ARRBASE_USED, ENUM_INDEX_CHECK, ENUM_KEY_CHECK,
ENUM_OBJ_CHECK, ENUM_OBJ_DEF, ENUM_VALUE_CHECK,
IN_BLOCK, MACRO_CONTEXT, SEND_SITES,
SHARED_BLOCK_PARAMS, STMT_SEND, THREADS. All four
dispatcher parameters are used, so no underscore
prefixes.

## Verification

Coverage: PASS in both modes, before and after
(probe224.py, PROBE224 OK; probe224-before/ vs
probe224-after/ byte-identical excluding .bin): 560 probes
(12 new p224 + 548 controls). New probes (markers measured
on the before binary, mode-stable; freestr/strcpy/
float_new/alloc/float_release call counts, reject probes
pinning the moved error messages): blocklit (42/42),
selfget (5/15 via ::s and Self return), send-data (3/17),
send-method (17/8), send-dyn (16/24, the guarded
`o:&m(...)` arm with the name switched at runtime),
send-classname (CN/4), hashlit (42/7/.T.), hashdup
(1/2, duplicate key overwrites), darrnew (2/15 via {}
plus AAdd), reject-self, reject-hashval and
reject-member.

Assembler gate 1086/1086 PASS in both modes (889 with .s
in --instrument, 891 in normal; list 224 is the 1074 of
round 223 + the 12 p224 probes appended, not sed-renamed;
the absent paths are the same pre-existing ones). Before
binary a91168a1... (the round-223 after binary, rebuilt
with a full touch, same sha), after 81f7f464...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 223 -- the moved span and
the new header contain no label templates and the
replacement arms add none), instrument manifest 2010/2010
(header instrument true; results.tsv 2015 lines, 2010 rows
pass=true), normal 2009/2010 (header instrument false;
2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate224/. On top
of 1a92ed0, uncommitted: 8 modified files + 24 new modules
+ 24 new notes (56 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidates, re-measured on the post-move tree
(hbc.rs 24,218 lines): inside type_expr (3,302 lines, 7
arms) only the Call arm remains inline, 3,266 lines
(L5936-L9201, an if-chain on the callee id, not a match
-- splitting it is its own study); there is no further
clean arm run in type_expr. Other giants: parse_stmts
2,464 lines at L1185, check_stmts 2,249 at L10482,
real_main 1,372 at L22313, cg_stmts 1,281 at L16255
(Assign/AAdd still inline, continue-to-status study
pending), cg_cond_jump 622 at L15127, cg_print_items 485
at L15750 (closing-brace spans). Next clean candidate:
an arm run of check_stmts or parse_stmts, or the Call
if-chain study.
