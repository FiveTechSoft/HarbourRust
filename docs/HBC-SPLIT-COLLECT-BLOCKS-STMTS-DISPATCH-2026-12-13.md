# HBC split round 295: collect_blocks_stmts whole body (2026-12-13)

Local only, on 197e71f (push-prep6; rounds 278-291
already in remote as 4fd2940 over b7cbb2e, tree
identical) plus the uncommitted rounds 292-294. No
commit, no push, no rebase/merge. Rounds
accumulate uncommitted on 197e71f until Antonio
asks for the push directly in chat.

## Study and choice

Re-measured on the current tree:
collect_blocks_stmts 44 (one-line signature,
42-line body, closing brace), real_main 407,
check_stmts 970, emit_asm_inner 3,379 -- the
pending three unchanged from the round-294 note.
Took collect_blocks_stmts whole-body, the
round-294 candidate; set_numeric, lower_dyn_send,
emit_class_runtime and bare_local_stores_only,
each 43, are the next whole-body candidates seen
this round.

Audit: no return, no break, no continue, no
closure. The body recurses 11 times through the
hbc.rs wrapper imported via super:: (round-262/293
precedent) and calls collect_blocks_expr 51 times,
in the original order and number. No thread-local
or static is touched; the only effect is pushes
into out (inside collect_blocks_expr) in walk
order. One production call site, in cg_func_dispatch
(collecting a function's block literals before
emitting them after it); hbc.rs keeps the 3-line
wrapper with signature intact, so the caller is
unchanged. No unit test calls it directly.

The span is the statement walk collecting every
codeblock literal in deterministic order: Try
body/catch/finally recurse in that order;
expression-bearing statements (Local/Static/
Assign/MemvarSet, hash and array stores at one to
four index levels, Print, Ret, send/call
statements, AAdd/ASize/AIns/ADel/AFill and their
sub forms, Break) hand each expression to
collect_blocks_expr in source order;
If/While/For/ForEach/ForEachMulti/Switch walk
condition or selector expressions first, then
nested statement lists in order;
MemvarDecl/MemvarUse/CatchBind/HClear/HMerge/
Ret-none/Exit/Loop collect nothing. The collected
(id, params, body) triples fix the emission order
of the hbc_blk functions after the owner. Free
names via super::: types Expr and Stmt, fns
collect_blocks_expr and collect_blocks_stmts (the
wrapper, for the recursion).

## Move

Whole body (42 lines; span 44) to new
src/collect_blocks_stmts_dispatch.rs (132 lines
incl. header); hbc.rs keeps the 3-line wrapper
with signature intact plus one mod line. hbc.rs
11,054 -> 11,014 (-40 net); collect_blocks_stmts
44 -> 3. Verbatim modulo uniform 4-space dedent,
0 exempt lines, inverse check 0/42 different
before writing hbc.rs (move295.py).

## Verification (all measured, gate in ~/workspace/hr-gate295/)

- Build release OK (touch src/*.rs full rebuild),
  9 warnings before and after, warning lists
  identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B
  byte-exact in both modes (instrument and normal).
- Label audit 553 templates, 1,645 occurrences, 0
  collisions (brute-force and syntactic); template
  multiset before/after identical.
- Coverage PASS before and after in both modes,
  logs byte-identical (6,165 lines): 1,804 probes
  = 24 new p295 codeblock-collection probes (20
  run, each with hbc_blk_<id>: label-def markers
  counted per collected block: AAdd, AEval-bound,
  ArrSet, AScan, assign, call-statement, dead
  branch, For, ForEach, hash store, If/Else, Local,
  nested block, Print, Return, sequence body,
  Switch arms, BEGIN SEQUENCE, two functions,
  While; 4 reject: capture, Eval of integer,
  STATIC block initializer, undefined capture)
  + 1,780 controls. No control expectation needed
  re-measuring this round.
- Assembler-identity gate 2,669 programs (the
  round-294 list of 2,645 + 24 p295 absolute
  paths), 0 differences in both modes (1,827 .s
  instrument, 1,837 normal, each +20 exactly for
  the new run probes over round 294's 1,807 /
  1,817; gate trees 9,834 / 9,844 files per side,
  0 diffs excluding .stdout/.bin/.exe/.dbf).
- Manifest instrument 2010/2010 (header instrument
  true, results.tsv 2,015 lines, 2,010 rows true);
  normal 2009/2010 (header false, 2,015 lines,
  2,009 rows true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 4fd2940 at round start,
4fd2940 at round end -- it did not move during the
round. No rebase/merge in the round; nothing
upstream was reverted.

Accumulated patch on 197e71f after round 295:
9 git status entries = 1 modified (src/hbc.rs,
11,014 lines; diff 8 insertions, 176 deletions) +
4 new dispatch modules + 4 notes (rounds 292,
293, 294 and 295).
No commit, no push.

## Next

Re-measure first; the next whole-body candidates
seen this round are set_numeric, lower_dyn_send,
emit_class_runtime and bare_local_stores_only,
each 43 (set_numeric first: two production call
sites, in cg_func_dispatch and
escape_analysis_dispatch); real_main 407,
check_stmts 970 (enum-observe) and emit_asm_inner
3,379 remain pending.
