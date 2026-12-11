# HBC-SPLIT-CG-IIF-TAGGED-2026-12-10

Round 177 (local, not pushed, 2026-12-10): `cg_iif_tagged`
(comment L15727-L15730, fn L15731-L15752), 22 lines, moved whole
to its own new module `src/cg_iif_tagged.rs` (111 lines,
measured). The fn emits one arm of a mixed iif as an owned
tagged cell (rax = tag, rdx = payload): the Dyn branch screens
the tag at runtime (scalar tags only, otherwise the "Limit: Dyn
IIF arms support scalar values only" message + panic) and
clones a borrowed string arm; the Nil arm is a plain cg_expr;
the Var/StrOwn arm MOVES an owned-string variable's buffer
(the slot is zeroed) and retags it 4; anything else goes to
cg_data_value. The 4-line comment L15727-L15730 moves WITH the
fn: it sits directly above it with no blank between and
documents exactly this fn's contract. The 4-line "Layout pass"
comment L15722-L15725 stays in hbc.rs: it documents the layout
pass above (`object_dyn_slots` closes L15720; "the codegen walk
below rebuilds the exact same env, so offsets match"), not this
fn (round-175/176 precedent). The splice removes comment + fn
L15727-L15752 (26 lines; there is NO trailing blank -- `fn
dyn_expr_owned` starts directly at L15753) and KEEPS the blank
L15726, so exactly one blank remains between the Layout comment
and `fn dyn_expr_owned`. One `mod` line is added after `mod
iif_mixed;` (L157): `mod cg_iif_tagged;` (L158). hbc.rs 28,055
-> 28,030 lines.

Audit (`~/workspace/hr-gate177/audit177.py`, AUDIT177 OK, 96
checks): raw braces 12/12 on the 22-line fn (6 code + 6
format-literal pairs, round-163 lesson: the counts must include
the `{}` pairs of the format literals), code-only braces 6/6.
ONE bare `return;` -- INTERNAL to the fn (round-163 precedent:
an internal return is fine in a top-level fn, not a moved
arm) -- it sits inside the Dyn `if` block (L15739) and the
`match` that follows is the fn's LAST statement, so it can only
ever exit this fn; ZERO `break` / `continue`. TWO closures
moving verbatim (round-120 lesson): `|x| x.name == *v && x.ty
== Ty::StrOwn` twice (the StrOwn guard and the StrOwn find);
each captures ONLY `v`, bound by the match-arm pattern
`Expr::Var(v)` on the line directly above, plus `env`, a fn
parameter (round-172 lesson (1)). ZERO nested fn items. Free
names exactly {expr_ty, cg_expr, fresh_lbl, dyn_expr_owned,
cg_dyn_clone_if_str, cg_value, cg_data_value, Expr, CgLocal,
Sig, Target, Ty} (the per-occurrence rule of round 174:
`expr_ty` and `cg_value` are path ROOTS --
`expr_ty::expr_ty` / `cg_value::cg_value`). So the module needs
exactly one `use super` statement (`use super::{cg_data_value,
cg_dyn_clone_if_str, cg_expr, cg_value, dyn_expr_owned,
expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};`,
lowercase names first, then the CamelCase types -- the order of
cg_iif.rs:103). expr_ty is the already-moved module (mod at
hbc.rs:148); cg_value is the already-moved module (mod at
hbc.rs:146); cg_expr is the top-level fn at hbc.rs:14974;
cg_data_value at hbc.rs:15107; dyn_expr_owned at hbc.rs:15753
(the fn directly below, which stays); cg_dyn_clone_if_str at
hbc.rs:15800; fresh_lbl at hbc.rs:786; Ty is the enum at
hbc.rs:325, Expr at hbc.rs:790. Labels: FOUR `.L` occurrences
in the raw span, all inside ONE format string (round-160/173
lesson: counted raw, not string-stripped) -- the scalar-screen
label x3 (two jumps + the definition) and the string-table
label x1, both fed by runtime values (`k` from fresh_lbl(),
`si` the string-table index), so no static label-collision
question arises; the templates are covered by the global audit
(`tools/audit_labels.py`: 533 templates, 1564 occurrences, 0
collisions). The Dyn branch is the ONLY emitter of
scalar-screen defs in the whole tree. Parameter/local use (body
lines, signature excluded): e 8, env 7, sigs 5, strs 6, out 8,
target 4, k 1, message 3, si 1, v 3, lv 2. Call-site map by full
name over all of `src/` (comments+strings stripped, definition
excluded): TWO bare calls, both in cg_iif.rs (L144, L146), each
qualified to `cg_iif_tagged::cg_iif_tagged(...)`, while the
module's `use super` line stays textually identical (round-160
lesson (2): the imported name now denotes the MODULE, and only
the call site qualifies). NO call site in hbc.rs itself. NAME
SHARING: none -- no module named cg_iif_tagged exists; the
existing `cg_iif` module is the iif DISPATCHER, a different
name, so no `_helper` suffix applies (rounds 159/161/166
precedent). STALE POINTERS: no line contains both
'cg_iif_tagged' and a line number; the only historical pointers
nearby are in src/iif_mixed.rs:20, which records the PRE-176
splice (L15746/L15725) as history of round 176 -- they describe
where the comment stood before round 176 moved iif_mixed out,
not the fn's current location, and stay as historical record.
The audit's first pass failed 1 of its own checks
(`line-pointers-only-historical-iif_mixed`): the L15746 pointer
and the cg_iif_tagged mention sit on ADJACENT lines of
iif_mixed.rs (19/20), not the same line -- the check was
corrected to assert no same-line pointer plus the historical
line verbatim, and then passed (round-176 lesson (1): verify
audit counts against the actual tree).

Move (`~/workspace/hr-gate177/move177.py`, MOVE177 OK, 44
checks, first pass): pre-write verification, then the splice +
mod insert + qualification of the 2 call sites in cg_iif.rs.
Post-checks verified the splice shape against the real tree
with sed/grep (round-173/174 lesson): Layout comment,
exactly one blank, `fn dyn_expr_owned` at L15728 post-move.
No hbc.rs call site exists, so no hbc.rs qualification step
was needed (verified by the post-write no-bare survey over all
of src/). The move script's write order follows the round-175
lesson (re-read after the splice); it was not needed here
beyond the cg_iif.rs loop, which re-reads per file.

Coverage probes (`~/workspace/hr-gate177/probe177.py`,
PROBE177 OK, 84 probes x 2 modes, on the before binary AND
the after binary -- markers whole-file counts in the .s,
definitions for labels, stdout exact):
- p177-owned-str -- the StrOwn var arm: `local s := "a" +
  "b"` is StrOwn. A plain `"ab"` local is Str, NOT StrOwn, and
  falls to the `_` arm with a copy -- the first fixture
  measured that (segment: cg_value copy via hbc_strcpy, no
  slot zeroing), so the fixture was corrected to the concat
  form. Segment shows `movq $0, -16(%rbp)` (slot zeroed = the
  move) + `mov $4, %eax`, strcpy 0. stdout ab.
- p177-nil-arm -- the literal NIL arm vs I64. stdout NIL / 42.
- p177-dyn-memvar -- the Dyn arm with dyn_expr_owned TRUE: a
  PRIVATE memvar Dyn (`private y := NIL`), so
  cg_dyn_clone_if_str is SKIPPED: after the scalar-screen
  label comes the join label directly, no clone in the branch
  (the 1 whole-file float_clone is print-path background).
  Control: borrowed Dyn var (p176-mixed-dynvar) clones after
  the screen (`call hbc_float_clone` + strcpy). stdout NIL / 1.
  The memvar path emits a large cvtsi2sd background (36,
  identical in both modes) -- a stable whole-file marker, not
  a per-arm count.
- p177-dyn-owned -- REJECT: a Call-result Dyn arm (`getdyn()`
  returning a Dyn local) is not admitted by iif_mixed (its Dyn
  disjunct admits Var/Index only), so the owned-Dyn
  Call/Send/Seq/Bin sub-branch (dyn_expr_owned true) has NO
  admissible probe through any iif arm: every expr form
  dyn_expr_owned returns true for is outside iif_mixed's Dyn
  disjunct. Covered by the assembler-identity gate + manifest.
  rc 1, `branches must share a scalar type`.
Plus the round-176/175/174/173/172/171/170/169 probes as
controls (80 probes), copied verbatim from probe176.py.

Verification (all logs in `~/workspace/hr-gate177/`):
- build OK before and after (9 warnings, unchanged);
  cargo test 142/142 before and after.
- bytecheck (hello 50 bytes + t1711 byte-exact vs expectation,
  both modes, before vs after): 4/4 exact.
- Assembler-identity gate (654 programs: list176.txt + the 4
  new p177 fixtures): instrument 654 programs, 496 with .s, 0
  differences; normal 654 programs, 498 with .s, 0
  differences.
- Full manifest, instrument: 1993/1993 before AND after;
  results.tsv byte-identical except the compiler-path header
  line (hbc-before vs target/release/hbc), 1998 lines each.
- Full manifest, normal: 1992/1993 before AND after, only
  t230_registry_guard fails (instrument-only guard, the known
  ceiling, not a regression); results.tsv byte-identical except
  the compiler-path header line, 1998 lines each.
- Label-collision audit (`tools/audit_labels.py`) on the after
  tree: 533 templates, 1564 occurrences, 0 brute-force
  collisions, 0 syntactic collisions (same counts as round
  176: the format string moved verbatim, no new template).

Accumulated patch (local, not pushed): 13 modified files +
167 notes + 154 modules; hbc.rs 52,081 (HEAD) -> 28,030
lines. Remote main has moved again and is NOT rebased in this
round: 18133e0 (TYPES-6, 15 commits ahead of 920a742,
2026-12-10), verified in vivo at the close of round 176 -- the
next push must rebase over 18133e0, not 1c7b37c, bb98fa5,
a6770a8, b229508, c61b28d, 72a9782 or 920a742.

Next candidate: `dyn_expr_owned` (L15728-L15747 post-move,
the fn directly below the splice, 20 lines by brace count) --
it is the Dyn-ownership predicate cg_iif_tagged calls, with
its own `__enumvalue` / `__enumbase` Send guards and the
Dyn+Dyn `+`/`-`/`*` disjunct; needs its own study (free names
include the CG_MEMVAR_NAMES / ENUM_VALUE_EMIT thread-locals
and dynplus_marked). `cg_expr` / `cg_stmts` remain blocked.
The round-171 byref Try/IdxCompound fix remains pending and
separate (not a split).
