# HBC split round 376: stmt_write_targets whole body (2026-12-19)

Local only, on ac29ab17 plus the round-367/368/369/370/371/372/373/374/375
patch (push of batch 357-366 confirmed in remote main as e825730
over 09467ea). No commit, no push, no rebase/merge. This is
the TENTH and LAST round of the 367-376 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close,
after this round (transplant onto the then-current remote HEAD
plus full re-verification, then push in chunks), per Antonio's
standing instruction of 2026-12-14 to push everything pending
without waiting to be told.

Remote HEAD f5b9cdf by ls-remote at the start (the remote
moved from e825730 to f5b9cdf during round 372) and f5b9cdf
by ls-remote at the end. Nothing was rebased, merged or
reverted; the batch-close transplant onto the then-current
remote HEAD is where that movement is taken in, with full
re-verification.

## Census and choice

Re-measured on the round-375 tree (hbc.rs 9,409 lines;
census376.log in ~/workspace/hr-gate376/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands at 27 and four bodies tie
at 15: stmt_write_targets, cg_sarr_root, cg_aview_whole and
aview_stmts_safe. stmt_write_targets goes next as the smallest
blast radius of the tie: a pure match over one statement, no
thread-local or static, no asm emission, no recursion and no
callee beyond vec! and one iterator map, where cg_sarr_root
emits asm and reads CUR_FN through module_static,
cg_aview_whole emits asm with an unreachable! arm,
aview_stmts_safe recurses and calls aview_expr_safe, and
compute_int_only writes four thread-locals the checker reads
program-wide (FD1_OPEN, FD1_PENDING, FD2_DEPS, INT_ONLY_DATA)
and dereferences raw store pointers under unsafe. Its two call
sites, borrow_readonly_args_dispatch and
retain_readonly_argv_dispatch, keep importing the hbc.rs
wrapper through super:: with name and signature exact, so no
caller changes; hbc.rs itself has no direct call site.

What it does: the names one statement writes, for the
BORROW-1 read-only parameter test and the argv retain proof.
Thirty-one single-target forms (declaration, assignment,
memvar declaration/use, hash delete/clear/fill/set/case-match,
array element set at depths one to four, AIns/ADel/AFill/
AAdd/ASize and their subscript forms, FOR, FOR EACH and the
CATCH/RECOVER binding) yield their one name; hb_HMerge and
hb_HCopy yield both hash names, source included, so a merge
or copy source counts as written conservatively; FOR EACH
over several collections yields every enumerate variable;
every other statement yields no name. Measured bounds, kept
as they are: a callee that writes its parameter by assignment
(typed, dyn, case-variant, dead-branch or nested), any hash
mutator on either side of a merge or copy, a depth-two or
depth-three element set or subscript AAdd/ASize, or a FOR
EACH / multi-collection FOR EACH over the parameter it also
reads blocks the borrow, and passing a heap local twice is
the named use-of-moved-value rejection; a read-only or
print-only callee, a write to another local, a FOR EACH or
CATCH binding that shadows an unread parameter, a FOR over an
integer parameter and an hb_SToD argv parameter nothing
writes all compile and run as they are; a LOCAL/STATIC
redeclaration of the parameter, a MEMVAR set/declare/use of
its name, a typed-array element set or AAdd/ASize,
AIns/ADel/AFill on a parameter, depth-four nesting, a typed
CATCH variable and a FOR over a string parameter are named
rejections of their own, so those arms stay defensive in
this dialect.

## Audit

The return type is Vec<&str> borrowed from the statement, and
the match is the whole body: no return, break or continue,
and no recursion. The one closure, the ForEachMulti map from
enumerate variables to &str, moves whole with its capture.
No thread-local or static is read or written and no
declaration moves; the only free name is the Stmt type via
super::, variants included. Both callers compare the returned
names exactly as before (case-insensitively against parameters
in borrow_readonly_args, exactly against the argv set in
retain_readonly_argv), so the read-only flags and the blocked
set are unchanged. The BORROW-1 comment above the signature
stays in hbc.rs with the wrapper.

DESIGN (whole body as one helper): the four arms are one
classification of one statement; splitting the single-target
list from the two- and multi-target arms would publish a
partial write set whose callers could no longer bound a
parameter or an argv name. The whole-body input is already
exactly the callers': one statement in, the written names out.

EQUIVALENCE: the same statement yields the same names in the
same order, the same borrow is blocked or allowed and the
same argv name is retained or dropped, exactly as before.

## Move

Span 15 lines, body 13, moved verbatim modulo a uniform
four-space dedent to src/stmt_write_targets_dispatch.rs
(171 lines with header). Inverse check 0/13 lines
different, 0 exempt, run before writing hbc.rs (move376.py).
hbc.rs keeps the 3-line wrapper with signature intact plus
one mod line: 9,409 -> 9,398 lines. Accumulated against
ac29ab17: +20/-200, 21 git status entries (M src/hbc.rs
+ 10 dispatch modules + 10 notes).

## Verification

Evidence in ~/workspace/hr-gate376/.

- Build release before/after OK, 9 warnings, lists identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B
  byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0 brute-force
  and 0 syntactic collisions (audit_labels.py); labels376.py
  multiset identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 5,555 probes (54 new p376: 9 run, 41 rejects,
  4 winplain) PASS before/after in both modes, logs
  18,185 lines each, byte-identical (4 parallel shards
  merged to the exact sequential log).
- Assembler-identity gate: 6,453 programs, 0 differences in
  both modes, 4,299 .s instrument / 4,461 normal.
- Manifests row-counted: instrument 2010/2010 (results.tsv
  2,015 lines, 2,010 data rows, header true), normal
  2009/2010 (header false, only t230_registry_guard, the
  instrument-only guard).

A runtime restart truncated the first probe-after run (cargo
test, bytecheck, labels and both gates already complete):
truncated shards and verify log preserved as
*.truncated-restart, tree verified intact (20 git status
entries, hbc.rs 9,398, remote f5b9cdf unmoved), probe after
and both manifests re-run from zero with the exact
invocations (verify376-resume.sh); no figure comes from a
truncated run.

## Next candidates

Re-measured after this round (census376-after.log):
compute_int_only alone at 27, then cg_sarr_root,
cg_aview_whole and aview_stmts_safe tied at 15; giants
emit_asm_inner 3,379, check_stmts 970, real_main 628. The
chain resumes after the batch-close push; nothing is queued.
