# HBC-SPLIT-CONST-ARRAY-INIT-2026-12-10

Round 189 (local, not pushed, 2026-12-10): the whole top-level
function `const_array_init` moved to new
`src/const_array_init.rs` (78 lines: 69-line header + 9-line
code -- one `use super` line, the fn's own 1-line comment,
and the 8-line fn). The fn (L15740-L15747, 8 lines by brace
count) is the recursive constant-array predicate directly
below the round-188 splice point: `Int(v)` folds to i64,
`Str` / `Log` / `Nil` are constant cells, `ArrLit` recurses
(all cells must be constant), anything else is false. Its
own 1-line comment ("// Module STATIC array cells: folded
constants only, nested arrays admitted.") moves WITH the fn
(round-186 precedent); the trailing blank L15748 is SPLICED
with the fn, so exactly one blank remains between the Layout
comment block and `fn layout_locals`. `mod const_array_init;`
at hbc.rs L165, right after `mod hash_cell_borrow;`. hbc.rs:
27,852 -> 27,843 lines (-9 net: 10 removed -- fn 8 + comment
1 + blank 1 -- 1 mod line added).

Audit (`~/workspace/hr-gate189/audit189.py`, AUDIT189 OK, 39
checks): braces 2/2 code-only; ZERO `return` / ZERO `break` /
ZERO `continue` (word-boundary regex, lesson 119), so no
return-equivalence argument is needed at all (round-164/167
shape); 4 `match` arms (Int / Str|Log|Nil / ArrLit / `_`);
ONE self-reference -- the ArrLit arm passes the fn itself as
the predicate (`es.iter().all(const_array_init)`), which
resolves to the fn itself inside its own module; ZERO
closures (`all(...)` takes a fn pointer, not a closure; the
`|` in the Str|Log|Nil arm is an or-pattern, lesson 187);
ZERO nested fn items; free names exactly {`Expr`}, so the
module needs exactly one `use super` statement (`use
super::Expr;`). Labels: ZERO (the fn emits nothing). The fn
gains pub(crate). It is called from 5 sites, all qualified
to the module path (round-160 lesson (2)):
hbc.rs:1160 and :3314 (the same long `matches!` guard on a
function-scope STATIC value -- byte-identical text, qualified
by their `matches!` fragment, which the fn-body line does
not match since it ends `,` not `))`), hbc.rs:13418 (the S4
rebuild guard: `const_array_init(e)` inside `const_lit`),
shared_local.rs:155 (`_ => const_array_init(e)` fallback of
`leaf` inside `literal`; file has `use super::*;`),
static_decl.rs:84 (`parse_module_static`; the `use
super::{const_array_init, ...}` line at :43 stays as-is and
now imports the module). FIVE live line pointers were
rewritten WITHOUT a line number (round-165 lesson (2),
lesson 187): cg_concat_snapshot_ex.rs:12 ("(L15770, fn
const_array_init L15771)"), cg_mul_snapshot.rs:11-12
("(L15793, fn / const_array_init L15794)"),
cg_string_dyn_concat.rs:12 ("(L15817, fn const_array_init
L15818)"), hash_cell_borrow.rs:12 ("const_array_init follows
it)"), and static_decl.rs:25 ("`parse_stmts` and
`const_array_init` resolve via `super::`" reworded to the
qualified module path).

Correction caught by the move script's own post-checks
(move189.py, then repair189.py, REPAIR189 OK): the first
draft of the move left the fn's 1-line comment in hbc.rs,
where it landed directly above `fn layout_locals` -- a
comment about STATIC array cells introducing the layout
pass. The post-checks (`post-comment-blank`,
`post-layout-follows`) failed on that geometry, which is
exactly what they are for; repair189.py moved the single
comment line into the module above the fn and corrected the
module header paragraph that had claimed the comment stays.
The audit and move scripts' docstrings were corrected the
same way, so the record does not claim the comment stayed.
Lesson for later rounds: a fn's own comment moves WITH the
fn (round-186 precedent) -- never leave it behind when the
next fn below is unrelated; and when the splice removes the
trailing blank but there is no blank above the fn, the
comment would end up glued to the next fn, so the move
must take the comment along. (The repair script's first
post-check expected 75 module lines and got 78: the
corrected header paragraph is 3 lines longer than the one
it replaced, plus the comment line -- the count was fixed
in the script, the tree was already right.)

Coverage (probes in `~/workspace/hr-gate189/probes/`,
verified on the before binary, PROBE189 OK on both
binaries, 163 probes x 2 modes -- 12 new + 151 round-188
controls, 326 probe runs per binary):
- p189-intarr: `STATIC a := {1,2,3}`; `? a[2]` -- Int arm
  (stdout 2).
- p189-strarr: `STATIC a := {"aa","bb"}`; `? a[2]` -- Str
  arm ('bb').
- p189-logarr: `STATIC a := {.T.,.F.}`; `? a[1]` -- Log arm
  ('.T.').
- p189-nilarr: `STATIC a := {NIL,5}`; `? a[2]` -- Nil arm
  (5).
- p189-nested: `STATIC a := {{1,2},{3,4}}`; `? a[2][1]` --
  ArrLit recursion (3).
- p189-empty: `STATIC a := {}`; `? len(a)` -- empty ArrLit
  (0).
- p189-mixed: `STATIC a := {1,"x",3}`; `? a[2]` -- mixed
  cells ('x').
- p189-rebuild: `STATIC a := {1,2,3}`; `a := {9,9,9}`;
  `? a[1]` -- the hbc.rs:13418 rebuild guard accepts a
  constant literal (9; sarr_build 3).
- p189-localstatic: function-scope `STATIC b := {4,5,6}`;
  `? b[3]` -- the hbc.rs:1160/3314 validation route (6).
- p189-reject-float: `STATIC a := {1.5,2.5}` -- Float is not
  a constant cell; compile reject rc 1, "module STATIC
  requires a folded i64..." (static_decl.rs:84 route).
- p189-reject-var: `STATIC a := {b,2}` -- Var is not a
  constant cell; same reject.
- p189-rebuild-reject: `a := {1.5}` rebuild -- Float literal
  fails the hbc.rs:13418 guard; compile reject rc 1,
  "rebuilding the shared module array `a` takes a literal
  of constants...".
Marker signature (whole .s, both modes identical):
sarr_build 2 (3 for rebuild), alloc 5, strcpy 2 (1 for
empty), freestr 5 (3 for empty), print_dyn 1 (0 for empty,
which prints via Len), pstrt 2 (0 for empty), float_new 1.

Verification (logs in `~/workspace/hr-gate189/`):
- Build OK after the move (1m 25s, 9 warnings -- same count
  as before; `touch` of the four touched sources first, so
  the log is a real rebuild, lesson 129);
  `cargo test --release` 142/142; `git diff --check` clean
  (`build189-before.log`, `build189-after.log`,
  `cargotest189-after.log`).
- PROBE189 OK on the before binary and on the after binary
  (163 probes x 2 modes; `probe189-before.log`,
  `probe189-after.log`).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck189.log`, run from the repo root, lesson 185).
- Assembler-identity gate over 732 programs (720 from round
  188 + the 12 new probes): 0 differences in both modes --
  instrument 560 with `.s`, normal 562 with `.s`
  (`gate189-instrument-after.log`,
  `gate189-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 188). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; both files byte-identical to
  the round-188 `results.tsv` (`manifest189-instrument-after.log`,
  `manifest189-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 188
  (`audit-labels189-after.log`).
- Accumulated patch (local, not pushed): 15 files modified
  (was 14; +1 `src/shared_local.rs` this round -- its
  `leaf` fallback now calls the qualified module path) +
  179 untracked docs files (174 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 166
  new modules; hbc.rs 52,081 (HEAD) -> 27,843 lines.
  `src/static_decl.rs` is itself untracked (new file in the
  accumulated patch, never committed to HEAD) -- its edits
  this round do not show as a modification. Remote HEAD
  moved during the round: 63200f0 -> 5f578a9 ("TYPES-11:
  admit a typed string variable or concatenation as the
  dbCreate file name", 1 commit ahead of 63200f0), verified
  via ls-remote + fetch; next push must rebase over
  5f578a9, not 63200f0.

Next candidate (round 190): `cg_str_cmp_inline`
(L15997-L16045 post-move, 49 lines) -- the inline string
compare emitter directly below `layout_locals`
(L15740-~15996, ~257 lines: the layout pass itself, too big
for a whole move). It has 1 call site (hbc.rs:16533, plus a
comment mention at :16531) and emits the `.Lsiw` / `.Lsit` /
`.Lsipd` / `.Lsin` label families with the `{k}` counter, so
the round-190 probes must cover the `=` / `#` / ordering
arms. Free names to confirm in the round-190 audit: `CmpOp`
(and `String`). The follow-up fixes (not moves) from
rounds 171/188 are still open: the three byref walks lack
a Stmt::Try arm and `scan_byref_expr` lacks IdxCompound;
and the dead `hash_cell_borrow` guards (round 188 finding)
are a separate cleanup, not a move.
