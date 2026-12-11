# HBC-SPLIT-CG-STMT-HASH-2026-12-11

Round 219: the hash run HSet..HDelAt (8 arms, 134 lines)
of `cg_stmts` moved together from `src/hbc.rs` to a new
module `src/cg_stmt_hash.rs` (187 lines, measured), same
method as rounds 14-218. Eleventh arm extraction from
`cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-218 uncommitted, hbc.rs 25,848 lines): fn
cg_stmts L17345-L19165 (1,821 lines, 35 top-level match
arms). HSet L18620-L18645 (26), HMerge L18646-L18655 (10),
HCopy L18656-L18681 (26), HSetCaseMatch L18682-L18698
(17), HDel L18699-L18717 (19), HClear L18718-L18722 (5),
HFill L18723-L18741 (19), HDelAt L18742-L18753 (12); the
ASize/AAddSub/ASizeSub replacement arm ends L18619 above
and ArrSet starts L18754 below. No arm in the span carries
a guard. Post-splice: `mod cg_stmt_hash;` after
`mod cg_stmt_asize_sub;` (L194), a single or-pattern
replacement arm at L18621 where HSet stood, ArrSet now
L18622, cg_stmts now L17346-L19033 (1,688 lines, 28
top-level arms). hbc.rs: 25,848 -> 25,716 lines (-132 net:
134 arm lines removed, 1 replacement arm and 1 mod line
added).

The single or-pattern replacement arm preserves match
order and exhaustiveness exactly. A `handles` guard would
break exhaustiveness: cg_stmts has no wildcard arm
(round-209 lesson).

131 lines are code (indent 12-24) and dedent four spaces;
the 3 multiline-string continuations in the HSetCaseMatch
arm (indent 0/4) move byte-verbatim, so the emitted
assembler is unchanged (round-211 lesson). The inverse
check in move219.py re-indents and compares 0 lines
different, BEFORE writing hbc.rs (round-122 lesson).

hb_HSet (key first, then value; owned key temporary freed
after the call), hb_HMerge (source wins, keeps position),
hb_HCopy (start then count, start 0 becomes 1, negative
start is the clean bound error), hb_HSetCaseMatch (logical
flag writes the header flag, integer flag evaluated and
ignored), hb_HDel (owned key temporary freed after the
call), hb_HClear (keeps the CaseMatch flag under the
logical profile), hb_HFill (value normalized to the Dyn
pair), and hb_HDelAt (out of range is the clean bound
error).

Audit (~/workspace/hr-gate219/audit219.py, OK): 0
return/break/continue in code (comments stripped), braces
26/26 without strings, 10 closures capturing only arm
parameters and locals. Free names via super::: types
CgFrame/CgLocal/Expr/Sig/Stmt/Target/Ty, fns
cg_i64_tagged/hash_case_logical_profile, sibling modules
cg_dbf_scalar_container/cg_dyn_stack_release/cg_value/
dyn_expr_owned/expr_ty. Seven dispatcher parameters the
arms do not use are underscore-prefixed in the new fn
signature so the warning count stays at 9.

## Verification

Coverage: PASS in both modes, before and after
(probe219.py, PROBE219 OK; probe219-before/ vs
probe219-after/ byte-identical excluding .bin/.exe/.run):
500 probes (12 new p219 + 488 controls). New probes
(markers measured on the before binary, mode-stable;
hput/hmerge/hcopy/hsetcasematch/hdel/hclear/hfill/
hdelat/freestr/strcpy/bound-error call counts):
hset-int-str (3/2/hello/9), hset-nil-expr (NIL/5/3),
hset-owned-key (2/5/2), hset-dyn-val (42/str/3), hmerge
(3/1/22/3), hcopy-slice (2/b/4/1/9), hcopy-zero-start
(2/a/2/2), hsetcasematch-bool (.F./.T./.T./.F.),
hsetcasematch-int (.T./.T.), hdel (2/2/1/3),
hclear-hfill (7/7/.F./0/0/9), hdelat-hfill-dyn
(42/2/b/1/b). Bool and string-variable hb_HSet values are
checker-rejected from .prg probes ("hash values are
tagged scalars (integer or NIL)"), so those value branches
are covered only by the assembler gate.

Assembler gate 1026/1026 PASS in both modes (842 with .s
in --instrument, 844 in normal; list 219 is the 1014 of
round 218 + the 12 p219 probes appended, not sed-renamed;
the 10 absent paths are the same pre-existing ones).
Before binary 5cfb0a50... (the round-218 after binary,
rebuilt with a full touch, same sha), after 8f70282c...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 218 — the moved span
contains no .L label templates, only numeric 83f/84f/87f),
instrument manifest 2010/2010 (header instrument true;
results.tsv 2015 lines, 2010 rows pass=true), normal
2009/2010 (header instrument false; 2015 lines; only FAIL
t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate219/. On top
of 1a92ed0, uncommitted: 8 modified files + 19 new modules
+ 19 new notes (46 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidate: the Assign arm (504 lines, L17985) and the
AAdd arm (128 lines, L18489) are still NOT separable whole
verbatim (19 and 1 `continue` statements targeting the
cg_stmts loop). The next clean run is the ArrSet family
ArrSet..ArrSet4 (408 lines, L18622-L19029, 4 arms, 0
return/break/continue, no guards), movable together with
an or-pattern replacement arm; it is also the last run in
cg_stmts, after which only Assign and AAdd remain inline.
