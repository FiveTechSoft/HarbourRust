# HBC-SPLIT-OBJ-FRESH-2026-12-10

Round 175 (local, not pushed, 2026-12-10): `obj_fresh`
(L15728-L15730), 3 lines, moved whole to its own new module
`src/obj_fresh.rs` (76 lines, measured). The fn is the
Obj-typed call/send freshness predicate: a Call/Send/SelfGet
expr whose expr_ty is Ty::Obj(_) is a FRESH owned reference at
the call site (borrowed returns are retained, fresh returns
transfer; hrobj_new starts at 1); vars and everything else are
shared and need a retain. The 3-line "An Obj-typed call/send
result is a FRESH owned reference at the call" comment
L15725-L15727 moves WITH the fn: it sits directly above it
with no blank between and documents exactly this fn's
contract. The 4-line "Layout pass" comment L15719-L15722 stays
in hbc.rs: it documents the layout pass above
(`object_dyn_slots` closes L15718; "the codegen walk below
rebuilds the exact same env, so offsets match"), not this fn.
The splice removes comment + fn + trailing blank L15725-L15731
(7 lines) and KEEPS the blank L15724, so exactly one blank
remains between the Layout comment and the iif_mixed comment
(round-174 splice shape). One `mod` line is added after
`mod cg_ext_call;` (L155): `mod obj_fresh;` (L156). hbc.rs
28,080 -> 28,074 lines.

Audit (`~/workspace/hr-gate175/audit175.py`, AUDIT175 OK, 54
checks, first pass): braces 1/1 on the 3-line fn (strings
and comments stripped); ZERO `return` / `break` /
`continue` -- the body is a single boolean expression (the
tail expression of the fn); ZERO closures (the two bars on
the body line are the or-pattern separators of
`Expr::Call(..) | Expr::Send(..) | Expr::SelfGet(..)`,
round-172 lesson (1)); ZERO nested fn items. Free names
exactly {CgLocal, Expr, Sig, Ty, expr_ty} (the params, the
fn's own name, the `bool` return type and the `matches!`
macro are not free names, rounds 159/162/163/164 lessons;
`expr_ty` is a path ROOT -- `expr_ty::expr_ty` -- so the
audit uses the per-occurrence rule of round 174; the
variant names Call/Send/SelfGet/Obj are preceded by `::`
and are not free). So the module needs exactly one
`use super` statement (`use super::{expr_ty, CgLocal, Expr,
Sig, Ty};`, lowercase module first, then the CamelCase
types). expr_ty is the already-moved module (mod at
hbc.rs:148); Ty is the enum at hbc.rs:323, Expr at
hbc.rs:788, Sig at hbc.rs:4094, CgLocal at hbc.rs:14913.
Labels: ZERO `.L` markers in the raw span -- the fn emits
no fresh labels (no fresh_lbl call; the Obj-null label lives
at a CALL site, hbc.rs:15131, not in this fn), so no
label-collision question arises at all. Parameter use (body
lines, signature excluded): e 2, env 1, sigs 1. Call-site
map by full name over all of `src/` (comments+strings
stripped, definition excluded): FOURTEEN bare calls -- 8 in
hbc.rs (cg_data_value L15131; cg_stmts L18079, L18261,
L18277, L18403, L19531, L19776, L19789) and 6 in
already-moved modules (cg_send.rs:361 and :385,
cg_generic_call_builtins.rs:294 and :310,
cg_mutex_builtins.rs:175, cg_threadstart_builtins.rs:116),
each qualified to `obj_fresh::obj_fresh(...)`, while the
four modules' `use super` lines stay textually identical
(round-160 lesson (2): the imported name now denotes the
MODULE, and only the call site qualifies). Three hbc.rs
call-site lines carry format strings with the Obj-null
label text (L15131, L18277, L19531): substitution is
code-only with a string-skipping scanner (round-168 lesson
(1)). Comment-only mentions left in place (no line
numbers, still valid): cg_send.rs:35,
cg_generic_call_builtins.rs:40, cg_mutex_builtins.rs:33,
cg_threadstart_builtins.rs:27, cg_ext_call.rs:17. No live
line-number pointer to the fn anywhere in `src/`. No
`_helper` suffix (no same-named fn/module anywhere).

Move (`~/workspace/hr-gate175/move175.py`): every slice
verified verbatim BEFORE any file was written (round-122
lesson); the new module is built from the exact hbc.rs span
(comment + fn) with only `pub(crate) ` added to the
signature, so the long body line is never retyped.
MOVE175 FAILED its own post-checks (9 failed) on a WRITE-
ORDER BUG, not on the tree: the script spliced hbc.rs and
inserted the `mod` line, then the call-site loop wrote
hbc.rs back from `caller_texts`, a STALE pre-splice copy of
the file -- the same shape as the round-166 lesson (never
hold a stale copy of a file the loop also writes), which
bit here because this is the first move with call sites in
hbc.rs itself AND in modules (all previous multi-site moves
had their callers only in modules, or the loop wrote hbc.rs
last from a fresh read -- move174 had a single caller
module, so the shape never fired). The module file (76
lines, sha verified) and all 14 qualified call sites had
landed correctly; only the hbc.rs splice + `mod` line were
lost (tree left with the definition still in hbc.rs, no
`mod obj_fresh;`, qualified call sites). LESSON (175): a
move script whose call-site loop writes hbc.rs must re-read
hbc.rs AFTER the splice (or apply the splice after the
loop), never write it from a pre-splice copy; and the
post-check indices must account for the `mod` insert
shifting lines below it (+1) as well as the splice (-7).
Repair (`~/workspace/hr-gate175/repair175.py`, precedent
repair166.py): re-applied ONLY the missing splice + mod
insert, with every precondition verified before writing
and the module sha recorded before/after (untouched).
Its own post-checks then failed on ONE wrong index
(`post-qualified-hbc-15131`: the site sits at L15132 after
the repair -- the `mod` insert at L156 shifts every line
below it by +1, and the splice only affects lines below
L15725, so sites before the splice net +1 and sites after
it net -6; same index-verification lesson as rounds
156/159/173). Verification (`~/workspace/hr-gate175/
verify175.py`, precedent verify173.py, read-only):
VERIFY175 OK (37 checks) -- total 28074, `mod obj_fresh;`
at L156, splice region verified by content search, all 14
qualified sites at their shifted lines (15132, 18073,
18255, 18271, 18397, 19525, 19770, 19783 in hbc.rs),
imports unchanged, no bare calls anywhere, module file
76 lines. The move script itself was NOT re-run.

Coverage (`~/workspace/hr-gate175/probe175.py`, PROBE175 OK
on the before binary and on the after binary, 0 failures;
69 probes x 2 modes: the 7 new probes plus the round-174
probes and the round-173/172/171/170/169 controls, copied
verbatim). New probes use fresh fixtures in
`~/workspace/hr-gate175/probes/` (all declare class Uno
with DATA value INIT 17 and a Make() factory returning
Uno():New(); whole-file markers; the class runtime fns
hbc_fn_uno__same / hbc_fn_uno__new contribute a constant
background of 2 retains + 2 releases -- measured with a
fresh-only decl fixture at retain=2, release=3 (the third
release is main's epilogue release of its local) vs a
borrow-only one at retain=3, release=4, the extra retain
sitting in hbc_fn_main at
the borrowed `LOCAL c := a` decl -- site 18261). The
discriminating markers are `call hrobj_retain` (borrowed
Obj sources retain; fresh ones do not) and `call
hrobj_release` (fresh Obj receivers in cg_send are
released after the read; borrowed receivers are not).
Marker counts are identical in normal and instrument
modes:
- p175-objfresh-decl (run): local decl (site 18261),
  `LOCAL b := Make()` fresh (0 retain) + `LOCAL c := a`
  borrowed (1 retain): retain 3, release 5, hbc_fn 2,
  freestr 5, float_release 3, dfree 0; stdout
  `"\n        17\n        17\n        17"`.
- p175-objfresh-ret (run): RETURN (site 18403),
  `RETURN Make()` fresh (FreshRet segment: 0 retains) vs
  `RETURN o` borrowed (BorrowRet segment: 2 retains):
  retain 5, release 7, hbc_fn 4, freestr 4,
  float_release 2; stdout `"\n        17\n        17"`.
- p175-objfresh-send (run): send on Obj receiver (cg_send
  sites 361/385), `Make():value` / `Make():ClassName()`
  fresh receivers released after the read (2 of main's 3
  releases) vs `a:value` / `a:ClassName()` borrowed
  (0): retain 2, release 5, hbc_fn 3, freestr 8,
  float_release 4; stdout
  `"\n        17\n        17\nUNO\nUNO\n        17"`.
- p175-objfresh-sendstore (reject): assigning to a member
  of a call result (`Make():value := 99`) is rejected by
  the checker, so the cg_stmts receiver-store site
  (hbc.rs:18079, post-splice L18073) has no admissible run
  probe (round-171 precedent); compile rc 1,
  `assigning to a member of a call result (`f():m := v`)
  is not in this increment`.
- p175-objfresh-assign (run): Obj->Obj sharing reassign
  (site 19776), `b := Make()` fresh (0 retain) then
  `b := a` borrowed (1 retain), plus Dyn-slot Obj assigns
  (site 19789), `d := Make()` / `d := a` with Dyn local d:
  retain 4, release 9, hbc_fn 3, freestr 5,
  float_release 3; stdout
  `"\n        17\n        17\n        17"`.
- p175-objfresh-call (run): generic call with Obj args
  (sites 294/310), `Sink(Make())` fresh (0 retain in
  main) vs `Sink(a)` borrowed (1 retain in main):
  retain 4, release 4, hbc_fn 4, freestr 5,
  float_release 3; stdout `"\n        17\n        17"`.
- p175-objfresh-data (reject): hb_base64decode rejects
  Obj args at the checker, so the cg_data_value Obj arm
  (site 15131, post-splice L15132) has no admissible run
  probe: the other cg_data_value call sites only accept
  typed-string/Dyn args (val), Hash-index args (LEN), or
  enum write-backs (cg_send.rs:141). The arm stays covered
  by the assembler-identity gate + full manifest.
  Compile rc 1, `hb_base64Decode requires a typed string
  or Dyn variable in this increment`.
  Note: the checker reports line numbers one less than the
  file line in both rejects (sendstore: "line 16" for file
  line 17; data: "line 12" for file line 13), so the
  probes match on the message text without the line
  number. The module-static Obj binding site (hbc.rs:19531,
  post-splice L19525) and the mutex/threadstart sites
  (cg_mutex_builtins.rs:175, cg_threadstart_builtins.rs:116)
  have no dedicated fixture either; they are covered by
  the identity gate + manifest (apithreads.prg is in the
  gate list, compile-only).
LESSON (175, probes): `? o:ClassName()` prints the
uppercase class name (UNO); `?` of a DATA value prints
right-aligned in a 10-wide field, as usual.

Verification (all logs in `~/workspace/hr-gate175/`):
`cargo build --release` OK (9 warnings, as before, full
rebuild from touched sources); `cargo test --release`
142/142 before and after; hello (50 bytes) and
`t1711_dyn_cstr_collision_pos` byte-exact vs expectation in
both modes (`bytecheck175.sh`, `bytecheck175.log`).
Assembler-identity gate (`gate175.sh`, list of 604 programs
= the round-174 list, unchanged): 0 differences in
instrument mode (469 with `.s`) and in normal mode (471
with `.s`). Full manifest, runner rebuilt in the
persistent workspace (`run-manifest175`, round-162
lesson): instrument 1993/1993 before and after
(`gen/linux-full-instrument-r175-before` / `-after`, header
`instrument\ttrue`, `results.tsv` 1998 lines = 5 header +
1993 rows, 1993 `pass=true`); normal 1992/1993 before and
after, the only failing row being t230 (`tests/
t230_registry_guard.prg`, the instrument-only guard -- the
known normal-mode ceiling, not a regression)
(`gen/linux-full-normal-r175-before` / `-after`, header
`instrument\tfalse`); before/after `results.tsv` diffs
contain only the compiler-path header line
(`manifest-diff-instrument175.log`,
`manifest-diff-normal175.log`). Label-collision audit
(`tools/audit_labels.py`, `audit-labels175-after.log`): 533
templates, 1564 occurrences, 0 collisions -- identical to
rounds 160-174; the moved fn emits no labels at all.

Accumulated unpushed patch: 13 modified files + 165 new
notes + 152 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,074 lines. Remote main has moved again:
1c7b37c (TYPES-5b, 1 commit ahead of bb98fa5, verified by
fetch at the close of this round) -- the next push must
rebase over 1c7b37c (not bb98fa5, a6770a8, b229508,
c61b28d, 72a9782 or 920a742). Round 176 started
(next candidate by position, post-splice: `iif_mixed`
(L15736-L15745, 10 lines, the mixed-iif admission
predicate; 3 bare call sites by survey -- hbc.rs:7128,
cg_iif.rs:143, expr_ty.rs:359; it has closures capturing
`dyn_arm` and five internal `return false` lines, so it
needs its own study, including who owns the 10-line iif
comment L15726-L15735 above it; `cg_expr`/`cg_stmts`
remain the known blocked cases; follow-up fix (not a
move): the missing Stmt::Try arm in the three byref walks
-- collect_byref_variants, scan_byref_stmts,
byref_names_in -- plus the missing IdxCompound arm in
scan_byref_expr).
