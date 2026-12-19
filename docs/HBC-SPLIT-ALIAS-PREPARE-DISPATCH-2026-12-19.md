# HBC split round 374: alias_prepare whole body (2026-12-19)

Local only, on ac29ab17 plus the round-367/368/369/370/371/372/373
patch (push of batch 357-366 confirmed in remote main as e825730
over 09467ea). No commit, no push, no rebase/merge. This is
the EIGHTH round of the 367-376 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD f5b9cdf by ls-remote at the start (the remote
moved from e825730 to f5b9cdf during round 372) and f5b9cdf
by ls-remote at the end. Nothing was rebased, merged or
reverted; the batch-close transplant onto the then-current
remote HEAD is where that movement is taken in, with full
re-verification.

## Census and choice

Re-measured on the round-373 tree (hbc.rs 9,451 lines;
census374.log in ~/workspace/hr-gate374/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27, and
data_store_check and alias_prepare tie at 25, the smallest
remaining span in this sweep. alias_prepare goes next as the
smaller blast radius of the tie: it writes the ALIAS_INFO
thread-local exactly once, at the end, and its only reader is
alias_hazard (moved in round 338), while data_store_check
touches DATA_OBJ twice (a borrow_mut insert and a borrow
contains_key) where DATA_OBJ is read program-wide
(nullable_objs, the pass-1 convergence snapshot, class
runtime emission), raises three named errors, gates on the
method-results / object-lifetime profiles and notes the store
into fd1_note_store; compute_int_only writes four
thread-locals the checker reads program-wide and dereferences
raw pointers under unsafe. Its two call sites, both in
real_main_pass1 (the first check of a function and its
never-returns retry), keep calling the hbc.rs wrapper with
name and signature exact through super::, so no caller
changes.

What it does: the per-function record alias_hazard reads. One
visit over the statements collects the element writes in
their fifteen statement forms (ArrSet, ArrSet2/3/4, AAdd,
AAddSub, ASizeSub, AAddSub2, ASizeSub2, AAddSub3, ASizeSub3,
ASize, AIns, ADel, AFill) with their lines and lowercased
names, the bare-variable copies (Local or Assign from a Var,
both names lowercased) and the loop spans (While, For,
ForEach, ForEachMulti: the min and max statement line of the
body, only when the body is non-empty); a second visit
collects the expression-level IdxCompound writes, which have
no own line here and are recorded at line MAX so they count
for the whole function (conservative). The finished AliasInfo
replaces whatever ALIAS_INFO held. Measured bounds, kept as
they are: every one of the fifteen write forms after a
fixed-size-array copy hazards (the subscript-depth forms on a
flat array included: the record is syntactic and the hazard
at the copy fires before the write statement itself is
checked), as do a write to the source name, a write before
the copy inside a While / For / ForEach / ForEachMulti span
holding the copy (nested loops included), a write to a name
reached through a transitive copy chain, a case-variant
name, a copy in a dead branch, a self-copy with a later
write and an IdxCompound anywhere in the function (before
the copy, after it, in a print expression, inside a loop, on
a chain name); and read-only copies, a write before the copy
outside any loop holding it, an unrelated write, a helper
function's own write, a second function's read-only copy, an
IdxCompound on an unrelated name, an index increment after
the copy, a nested-array ArrSet2 write, a dynamic copy
written afterwards, a scalar copy and an empty copy all
compile and run with the copy semantics as they are.

## Move

Whole body (span 25, body 23) to
src/alias_prepare_dispatch.rs (187 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move374.py re-indents and compares 0/23 lines different, 0
exempt, before writing hbc.rs. hbc.rs keeps a 3-line wrapper
with the signature intact plus one `mod` line: 9,451 ->
9,430 lines. No blank lines in the body; its one comment
line (the IdxCompound whole-function note) moves with it,
and the ALIASCOPY1 comment, the AliasInfo struct and the
ALIAS_INFO declaration above the signature stay in hbc.rs
with the wrapper.

Audit: the return type is unit and the body ends with the
ALIAS_INFO store; there is no early return, no break or
continue, and no recursion. The six closures (the statement
collector and its empty expression closure, the loop-span
inner visit and its empty expression closure, and the second
visit's empty statement closure with the IdxCompound
collector) move whole with their captures: info, lo/hi and ew
respectively, nothing else. The ALIAS_INFO declaration stays in hbc.rs; the body
writes it via super:: exactly once, at the same point,
borrowing it mutably for the same span, so the overwrite of
the previous function's record is unchanged. No other
thread-local or static is read or written and no declaration
moves. Free names via super::: AliasInfo, ALIAS_INFO, Expr,
Stmt, stmt_line and visit_stmts_ref. alias_clear and
alias_hazard stay as they are: the clear still empties the
same cell and the hazard still reads the record this body
prepared.

## Verification (~/workspace/hr-gate374/)

Build before/after OK, 9 warnings, warning lists identical.
cargo test --release 142/142. Fixtures hello 50 B, t1711 41 B,
t1523 73 B, t1534 26 B byte-exact in both modes. Labels
553 templates / 1,645 occurrences, 0 collisions (554 / 1,592
by labels374.py, multiset identical before/after). Coverage
5,449 probes (53 new p374: 33 hazard rejects - all fifteen
recorded write forms after a fixed-size-array copy, a
source-name AFill, write-before-copy inside While / For /
ForEach / ForEachMulti / nested loop spans, copy-then-write
in one span, long/assign copy chains, case-variant names,
dead-branch copy, second-function hazard, self-copy, and
IdxCompound before/after/in-print/in-loop/on a chain name;
16 run controls; 4 winplain windows-compile controls; plus
5,396 accumulated) PASS before/after in both modes, merged
logs 17,899 lines each, byte-identical (4 parallel shards
merged to the exact sequential log; the p323-memvarnum-dbf
stdout flake did not appear this round). Assembler-identity
gate 6,347 programs (list374.txt, absolute paths, round-373
list plus the 53 p374 probes), 0 differences in both modes,
4,254 .s instrument / 4,416 normal. Manifests row-counted:
instrument 2010/2010 (results.tsv 2,015 lines, header
instrument true), normal 2009/2010 (header false, only
t230_registry_guard, the instrument-only guard).

Continuation after a runtime restart killed the first agent
mid-verification: the move was re-verified independently
before trusting anything (reverify374.py/log: body verbatim
modulo the uniform 4-space dedent against before-tree,
inverse 0/23, wrapper + mod exact, hbc.rs pre-move
reconstructed byte-for-byte from the current tree + module,
ALIAS_INFO declaration in hbc.rs written via super:: exactly
once, no return/break/continue/recursion). The truncated
probe-before shards were preserved renamed
*.truncated-restart and coverage re-run from zero on both
sides; no figure comes from a truncated run.
mergeprobe374.py still asserted the round-373 probe count
(5,396) and was corrected to 5,449. The module header said
"five closures"; the body has six, the header was corrected
(same line count) and the after build re-run clean
(build374-after-preheaderfix.log kept). Gate and manifests
ran in parallel with coverage under shared CPU, same
binaries, lists and logs.

Remote HEAD f5b9cdf at start and f5b9cdf at end (git
ls-remote origin HEAD). Nothing was rebased, merged or
reverted; the batch-close transplant onto the then-current
remote HEAD is where any movement is taken in, with full
re-verification.

Accumulated patch on ac29ab17, batch 367-376 round 8 of 10:
17 git status entries (M src/hbc.rs +16/-164, 9,430 lines;
new modules method_lookup_dispatch,
cg_f64_operand_dispatch, cg_num_dispatch, main_dispatch,
receiver_pin_class_dispatch, finalize_threads_dispatch,
finalize_threads_windows_dispatch and
alias_prepare_dispatch; the eight round notes). No commit,
no push. The chain continues with round 375 in this batch;
no push preparation until batch close.

Next re-measured (census374-after.log): data_store_check
alone at 25, then compute_int_only alone at 27; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
