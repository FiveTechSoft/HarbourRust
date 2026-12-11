# HBC-SPLIT-IIF-MIXED-2026-12-10

Round 176 (local, not pushed, 2026-12-10): `iif_mixed`
(L15736-L15745), 10 lines, moved whole to its own new module
`src/iif_mixed.rs` (95 lines, measured). The fn is the mixed-iif
admission predicate: iif() branches that are scalars of DIFFERENT
types (string, integer, logical, float) or one scalar and a
literal NIL admit a fresh OWNED Dyn cell (tag + payload);
borrowed Dyn variable arms are accepted in that scope; only the
chosen arm is evaluated; a runtime scalar screen rejects
container/date/object tags before any borrowed payload is
cloned. The 10-line iif comment L15726-L15735 moves WITH the
fn: it sits directly above it with no blank between and
documents exactly this fn's contract. The 4-line "Layout pass"
comment L15721-L15724 stays in hbc.rs: it documents the layout
pass above (`object_dyn_slots` closes L15719; "the codegen walk
below rebuilds the exact same env, so offsets match"), not this
fn (round-175 precedent: obj_fresh.rs header records the same
ownership for the Layout comment). The splice removes comment +
fn L15726-L15745 (20 lines; there is NO trailing blank -- the
cg_iif_tagged comment starts directly at L15746) and KEEPS the
blank L15725, so exactly one blank remains between the Layout
comment and the cg_iif_tagged comment. One `mod` line is added
after `mod obj_fresh;` (L156): `mod iif_mixed;` (L157). hbc.rs
28,074 -> 28,055 lines.

Audit (`~/workspace/hr-gate176/audit176.py`, AUDIT176 OK, 65
checks): braces 6/6 on the 10-line fn (strings and comments
stripped); FIVE `return false` -- all INTERNAL to the fn
(round-163 precedent: an internal return is fine in a
top-level fn); ZERO `break` / `continue`; ZERO bare
`return;`. TWO closures moving verbatim (round-120 lesson):
`|v|v.get()` captures nothing, and `|e: &Expr, t: Ty| ...`
captures only `dyn_arm`, a `let`-bound local of the body on
the line directly above (the typed closure is NOT matched by
the simple `|ident|` regex, so the audit checks it by exact
line match instead). ZERO nested fn items. Free names exactly
{DECIMAL_LOCAL_PROFILE, Expr, Ty, shared_local} (the
per-occurrence rule of round 174: `shared_local` is a path
ROOT -- `shared_local::active` / `shared_local::current`).
So the module needs exactly one `use super` statement
(`use super::{shared_local, DECIMAL_LOCAL_PROFILE, Expr, Ty};`,
lowercase module first, then the SCREAMING_SNAKE static, then
the CamelCase types -- the order of
cg_bit_misc_builtins.rs:43). DECIMAL_LOCAL_PROFILE is the
thread-local static at hbc.rs:4845; Ty is the enum at
hbc.rs:324, Expr at hbc.rs:789; shared_local is the
already-moved module (mod at hbc.rs:19). Labels: ZERO `.L`
markers in the raw span -- the fn emits no fresh labels (no
fresh_lbl call; the Liifscalar / Liift / Liife labels live at
CALL sites in cg_iif.rs and cg_iif_tagged, not in this fn), so
no label-collision question arises at all. Parameter use (body
lines, signature excluded): a 2, b 2, ta 6, tb 5. Call-site
map by full name over all of `src/` (comments+strings
stripped, definition excluded): THREE bare calls -- 1 in
hbc.rs (the checker, L7128) and 2 in already-moved modules
(cg_iif.rs:143, expr_ty.rs:359), each qualified to
`iif_mixed::iif_mixed(...)`, while the two modules' `use
super` lines stay textually identical (round-160 lesson (2):
the imported name now denotes the MODULE, and only the call
site qualifies). Comment-only mentions left in place (no line
numbers, still valid): cg_iif.rs:24, :53, :64, obj_fresh.rs:19.
No live line-number pointer to the fn anywhere in `src/`. No
`_helper` suffix (no same-named fn/module anywhere). The
audit's first pass failed 3 of its own checks, all fixed in
the audit with the tree untouched: two enum line numbers had
shifted +1 by the round-175 `mod` insert (Ty is now L324,
Expr L789, not 323/788), and the `arm` use count had included
the `let arm` def line (uses are 2, on the `if !arm...` line).

Move (`~/workspace/hr-gate176/move176.py`, MOVE176 OK, 48
checks, first pass): every slice verified verbatim BEFORE any
file was written (round-122 lesson); the new module is built
from the exact hbc.rs span (comment + fn) with only
`pub(crate) ` added to the signature, so the long body lines
are never retyped. No write-order bug this time: the call-site
loop re-reads hbc.rs AFTER the splice and locates the hbc.rs
site by content search (found at L7129, the +1 shift from the
`mod` insert), following the round-175 lesson; the module call
sites are qualified from fresh reads. The module header does
NOT mention the label markers literally (round-149 lesson:
"Liifscalar / Liift / Liife" without the dot).

Coverage (`~/workspace/hr-gate176/probe176.py`, PROBE176 OK
on the before binary and on the after binary, 0 failures;
80 probes x 2 modes: the 11 new probes plus the
round-175/174/173/172/171/170/169 controls, copied verbatim).
New probes use fresh fixtures in
`~/workspace/hr-gate176/probes/`. Marker counts are whole-file;
label markers count DEFINITIONS (round-135 lesson). All counts
identical in normal and instrument modes:
- p176-mixed-str-int (run): output position (checker site
  7128), Str vs I64 arms, both taken sides: liifscalar 0,
  liift 2, liife 2, write_bytes 0, strcpy 2, cvtsi2sd 2,
  freestr 4, float_release 2; stdout `"\nab\n        42"`.
- p176-mixed-dynvar (run): borrowed Dyn variable arm
  (`local y := NIL`, iif(.T., y, 1) / iif(.F., y, 1)): the
  ONLY probe with Liifscalar defs (2, one per iif) and
  write_bytes (2): strcpy 5, cvtsi2sd 2, freestr 12,
  float_release 9; stdout `"\nNIL\n         1"`.
- p176-mixed-scalar-nil (run): scalar vs literal NIL arm:
  liifscalar 0, liift 2, liife 2, write_bytes 0, strcpy 2,
  cvtsi2sd 2, freestr 4, float_release 2; stdout `"\nab\nNIL"`.
- p176-mixed-assign (run): Dyn-var initializer: strcpy 4,
  freestr 9, float_release 6 (rest as str-int); stdout
  `"\nab\n        42"`.
- p176-mixed-return (run): RETURN position, via a helper fn:
  liift 1, liife 1, strcpy 1, cvtsi2sd 2, freestr 5,
  float_release 3; stdout `"\nab\n        42"`.
- p176-nomixed-f64-int (run): F64 vs I64 -- iif_mixed false,
  the f64side path (cvtsi2sd 3: 2 background from `?` plus 1
  conversion, round-120 lesson): strcpy 0, freestr 1,
  float_release 0; stdout `"\n         1.5\n         2"`.
- p176-nomixed-str-str (run): Str vs Str -- iif_mixed false,
  StrOwn unification: all markers 0; stdout `"\na\nb"`.
- p176-nomixed-same-int (run): I64 vs I64 -- iif_mixed false,
  same-type path: all markers 0; stdout
  `"\n         1\n         2"`.
- p176-both-nil (run): NIL vs NIL does NOT reach iif_mixed --
  the checker's nil_arm/Dyn-Dyn path admits it first, and in
  cg_iif/expr_ty iif_mixed returns false (the both-Nil guard),
  so the generic path runs: liift 1, liife 1, strcpy 2,
  cvtsi2sd 2, freestr 3, float_release 1; stdout `"\nNIL"`.
  Documents the bypass; do not rename to reject.
- p176-reject-dynidx (reject): a raw array-cell arm
  (`local a := {NIL, 1}`, `? iif(.T., a[1], 1)`) stays
  excluded (tests/iif-dyn-scalar README): iif_mixed returns
  false because the Index disjunct needs shared_local active +
  current, which no tried shape admits (`{}` + `a[1] :=`
  needs AAdd pinning first; `{NIL, 1}` and `AAdd(a, NIL)`
  both reject with Dyn vs I64). The Index disjunct stays
  covered by the assembler-identity gate + manifest
  (iif-dyn-scalar/memory.prg, shared-cell-iif/* in the gate
  list). Compile rc 1, `branches must share a scalar type`.
- p176-reject-consumer (reject): the checker-site
  iif_mixed=true path in a disallowed consumer
  (`? 1 + iif(.T., "a", 1)`): compile rc 1, the long "an
  owned tagged value" message.
LESSON (176, probes): `?` of a Dyn NIL prints `NIL`;
`? iif(.F., 1.5, 2)` prints the I64 side as `         2`
(no `.0`); the checker reports the file line in rejects, so
probes match on the message text without the line number
(round-175 precedent).

Verification (all logs in `~/workspace/hr-gate176/`):
`cargo build --release` OK (9 warnings, as before, full
rebuild from touched sources); `cargo test --release`
142/142 before and after; hello (50 bytes) and
`t1711_dyn_cstr_collision_pos` byte-exact vs expectation in
both modes (`bytecheck176.sh`, `bytecheck176.log`).
Assembler-identity gate (`gate176.sh`, list of 650 programs
= the round-175 list of 604 plus 46 iif-cluster programs:
t782/t789/t790, t952/t953, t994, t1372, t1389, t1480/t1481,
t1489, t1653/t1654, t1687-t1705, t1706-t1709,
tests/iif-mixed/programs/*, tests/iif-dyn-scalar/memory.prg,
tests/shared-cell-iif/*, tests/fd1/builtins-probe/iif.prg):
0 differences in instrument mode (493 with `.s`) and in
normal mode (495 with `.s`). Full manifest, runner rebuilt
in the persistent workspace (`run-manifest176`, round-162
lesson): instrument 1993/1993 before and after
(`gen/linux-full-instrument-r176-before` / `-after`, header
`instrument\ttrue`, `results.tsv` 1998 lines = 5 header +
1993 rows, 1993 `pass=true`); normal 1992/1993 before and
after, the only failing row being t230 (`tests/
t230_registry_guard.prg`, the instrument-only guard -- the
known normal-mode ceiling, not a regression)
(`gen/linux-full-normal-r176-before` / `-after`, header
`instrument\tfalse`); before/after `results.tsv` diffs are
EMPTY in both modes (0 lines -- same compiler path, no
header drift). Label-collision audit
(`tools/audit_labels.py`, `audit-labels176-after.log`): 533
templates, 1564 occurrences, 0 collisions -- identical to
rounds 160-175; the moved fn emits no labels at all.

Accumulated unpushed patch: 13 modified files + 166 new
notes + 153 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,055 lines. Remote main unchanged: 1c7b37c
(TYPES-5b, verified by ls-remote at the close of this
round) -- the next push must rebase over 1c7b37c (not
bb98fa5, a6770a8, b229508, c61b28d, 72a9782 or 920a742).
Round 177 started (next candidate by position, post-splice:
`cg_iif_tagged` (comment L15727-L15730, fn L15731-L15752,
22 lines by brace count), the mixed-iif tagged-arm emitter
directly below the moved fn -- it has an early `return;`
in the Dyn branch plus a `match` with a StrOwn-var arm and
a cg_data_value fallback, so it needs its own study;
`cg_expr`/`cg_stmts` remain the known blocked cases;
follow-up fix (not a move): the missing Stmt::Try arm in
the three byref walks -- collect_byref_variants,
scan_byref_stmts, byref_names_in -- plus the missing
IdxCompound arm in scan_byref_expr).
