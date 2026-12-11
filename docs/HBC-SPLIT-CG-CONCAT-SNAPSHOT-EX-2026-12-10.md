# HBC-SPLIT-CG-CONCAT-SNAPSHOT-EX-2026-12-10

Round 187 (local, not pushed, 2026-12-10): the whole top-level
function `cg_concat_snapshot_ex` moved to new
`src/cg_concat_snapshot_ex.rs` (126 lines: 98-line header +
28-line body). The fn (L15741-L15768, 28 lines by brace
count) is the other still-inline helper of the concat/Dyn
cluster: the operand-snapshot core shared by
`cg_concat_snapshot` (round 181, `keep_int=false`) and
`cg_dyn_dyn_plus` (round 183, `keep_int=true`). Its emission
depends on the STATIC type of the operand (`expr_ty`) and on
`keep_int`. A static non-Dyn operand copies a StrOwn non-Var
via `hbc_strcpy` and retags the result Str (`mov $4, %eax`)
-- no snapshot labels. A Dyn operand with `keep_int=true`
passes an int payload (tag 0) and tag 9 through to
`.Lcsdone`, clones a borrowed float payload (tag 5) via
`hbc_float_clone` through `.Lcsnf`, then falls into the same
Str/owned/NIL tail as `keep_int=false`: a StrOwn/Str payload
is copied if borrowed, an owned non-string passes through
unchanged, a borrowed non-string becomes NIL (tag 1,
payload 0). The fn has NO own comment above it (the comment
block that precedes it belongs to `hash_cell_borrow` / the
Layout pass); the blank above the fn (L15740) is KEPT and
the trailing blank L15769 is SPLICED with the fn (29 lines
total), so exactly one blank remains between `fn
hash_cell_borrow` (closes L15739) and the comment "// Module
STATIC array cells..." (L15770, fn `const_array_init`
L15771). `mod cg_concat_snapshot_ex;` at hbc.rs L163, right
after `mod cg_concat_snapshot;`. hbc.rs: 27,883 -> 27,855
lines (-28 net: 29 removed, 1 mod line added).

Audit (`~/workspace/hr-gate187/audit187.py`, AUDIT187 OK, 72
checks): braces 20/20 raw (9 code + 11 `{k}` string pairs),
9/9 code; ZERO `return` / ZERO `break` / ZERO `continue`
(word-boundary regex, lesson 119), so no
return-equivalence argument is needed at all
(round-164/167 shape); no `match` / no `=>` in the span
(`matches!` is a macro, not a match); ZERO closures (the
`||` in the StrOwn guard is logical OR, not a closure -- 0
pipes once `||` is excluded); ZERO nested fn items; free
names exactly {`expr_ty`, `cg_value`, `dyn_expr_owned`,
`fresh_lbl`, `Ty`, `Expr`, `CgLocal`, `Sig`, `Target`} (the
three callees are already modules, their calls in the body
module-qualified; `fresh_lbl` is still a plain fn in
hbc.rs). Labels: exactly three fresh-label definitions in
the raw span (LcsCopy / Lcsdone / Lcsnf, one each), counted
as DEFINITIONS, not jumps (lesson 135) -- Lcsdone totals 6
(5 jumps + 1 def), Lcsnf totals 2 (1 jump + 1 def), LcsCopy
totals 3 (2 jumps + 1 def). The lesson-160 exact marker
`\\.Lcs[ifd]\\{k\\}` catches NONE of them (verified 0 in
the audit): it requires a single-letter suffix, while all
three suffixes here are multi-letter -- the per-label exact
regexes are the tool for this fn. A `keep_int=false` site
emits no Lcsnf at all. Raw span: `hbc_float_clone` 1,
`hbc_strcpy` 2, `hbc_type_error` 0, `hbc_strarg_error` 0,
`hbc_static_overflow` 0, `bigmul` 0. The fn gains
pub(crate): it is called from 3 sites --
cg_concat_snapshot.rs:77 (`keep_int=false`) and
cg_dyn_dyn_plus.rs:80,82 (`keep_int=true`); NO call site
lives in hbc.rs itself. The two modules with an explicit
`use super::{..., cg_concat_snapshot_ex, ...}` line
(cg_concat_snapshot.rs:71, cg_dyn_dyn_plus.rs:73) keep those
lines TEXTUALLY UNCHANGED (they now bind the module,
round-160 lesson (2)); the three call sites qualify to the
module path. FOUR live line pointers were rewritten WITHOUT
a line number (round-165 lesson (2), round-181 precedent):
cg_concat_snapshot.rs:8 and :10, cg_dyn_dyn_plus.rs:11,
cg_mul_snapshot.rs:10, and cg_concat_drop.rs:10 -- whose
"(closes L15763)" was already wrong before the move: L15763
is the interior `} else {` of the `dyn_expr_owned` if/else
(verified by brace count in the audit); the fn closes at
L15768. That fourth pointer was flagged by the
duplicate-WhatsApp-thread auditor (which re-ran audit187.py,
AUDIT187 OK, and did not touch the tree); the audit was
extended to 72 checks to cover it. The other mentions of
the name in module headers (cg_concat_snapshot.rs:24,29,31,
35,69, cg_dyn_dyn_plus.rs:30,40, cg_mul_snapshot.rs:5-7,
cg_string_dyn_concat.rs:40, cg_dyn_dyn_mul.rs:33) are
round-181/183/184/185/186 historical geometry prose, not
live pointers, and stay untouched, as do the historical
notes under docs/ (round-182 precedent).

Coverage (probes in `~/workspace/hr-gate187/probes/`,
verified on the before binary, PROBE187 OK on both
binaries, 147 probes x 2 modes -- 3 new + 144 round-186
controls, 294 probe runs per binary):
- p187-floatloc: Dyn+Dyn float concat via NIL-initialised
  locals (`keep_int=true`, both operands borrowed floats),
  LcsCopy/Lcsdone/Lcsnf defs 2 each (two snapshots),
  float_clone 4 (2 snapshot clones in the Lcsnf arms + 2
  background from the `d1 := 2.5` / `d2 := 1.5` assignment
  path). stdout '4.0'.
- p187-boolbool: Dyn+Dyn bool concat via NIL-initialised
  locals (`keep_int=true`), same snapshot labels (2 each),
  float_clone 4; the plus dispatch rejects bools at runtime
  (run rc 1, BASE/1081) -- the tag-9 guard in the snapshot
  keeps the payload, `hbc_dyn_addf` refuses it.
- p187-dynfloat-str: Dyn float + Str literal
  (`keep_int=false`), ONE snapshot, LcsCopy/Lcsdone defs 1,
  Lcsnf def 0 (the `keep_int` guards emit nothing at all),
  float_clone 1 (background assignment path only); the owned
  Dyn float passes through and the concat dispatch rejects
  it after both operands evaluated (run rc 1, BASE/1081).

Probe-design findings, measured on the before binary:
(1) An array-index Dyn operand has no admissible probe:
float array literals are a compile reject ("array elements
must be integers or logicals in this increment"), and
string-index operands are statically typed Str -- `a[1] +
a[2]` over a string array emits no snapshot labels at all
(0 LcsCopy/Lcsdone/Lcsnf defs) and prints 'abcd' through
the static Str path. The p187-floatidx / p187-stridx /
p187-seq fixtures were measured and discarded. (2) The
`float_clone` counts need attribution before they are
quoted: in p187-floatloc 2 of the 4 are the snapshot clones
(inside the Lcsnf arms, verified by line), the other 2 come
from the `d1 := 2.5` / `d2 := 1.5` assignment path (a NIL
cell followed by `call hbc_float_clone` and the `cmp $2` /
`cmp $4` tag check); in p187-dynfloat-str the single
float_clone is that same background shape -- the
`keep_int=false` snapshot emits none. (3) The StrOwn-Var
arm (`matches!(e, Expr::Var(_))`) has no new probe; it is
covered by the p181-strown-dyn control. (4) Dyn bool + Dyn
bool is a runtime type error in this increment (BASE/1081),
not an integer addition: the snapshot's tag-9 guard keeps
the payload, but the plus int arm never fires for it --
`hbc_dyn_addf` returns -1 into the error arm.

Verification (logs in `~/workspace/hr-gate187/`):
- Build OK after the move (1m 35s, 9 warnings -- same count
  as before); `cargo test --release` 142/142.
- PROBE187 OK on the before binary and on the after binary
  (147 probes x 2 modes; `probe187-before.log`,
  `probe187-after.log`; the p187 lines are identical
  between the two logs).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck187.log`). First run from the wrong directory
  reported DIFF on all 4 lines (lesson 185: relative
  `tests/...` paths unresolved, no .exe produced); re-run
  from the repo root: all byte-exact.
- Assembler-identity gate over 720 programs (same list as
  round 186): 0 differences in both modes -- instrument 551
  with `.s`, normal 553 with `.s`
  (`gate187-instrument-after.log`,
  `gate187-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 186). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; both files byte-identical to
  the round-186 `results.tsv` (`manifest187-instrument-after.log`,
  `manifest187-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 186
  (`audit-labels187-after.log`).
- Accumulated patch (local, not pushed): 14 files modified
  + 177 untracked docs files (172 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 164
  new modules; hbc.rs 52,081 (HEAD) -> 27,855 lines. Remote
  HEAD has moved again since round 186: 17063e7 -> 63200f0
  ("TYPES-10: native INDEX ON...", 2 commits ahead of
  17063e7, the other being 3ad5e81 "Fix Date battery
  expectations and manifest inventory"), verified this round
  via ls-remote + fetch; next push must rebase over
  63200f0, not 17063e7.

Next candidate (round 188): `hash_cell_borrow`
(L15738-L15740 post-move, 3 lines) -- the tiny whole fn
directly above the splice point, called from exactly 1 site
(hbc.rs:16750, inside the `dyn_cell_borrow` closure; free
names {`Expr`, `CgLocal`, `Ty`}). The cg_expr_inner
dispatch arms themselves (Int, Nil, Log, LNot, LAnd/LOr/
Cmp, Inc, Var, ...) already delegate to modules
(cg_int, cg_nil, cg_log, cg_lnot, cg_land_lor_cmp, cg_inc,
cg_var, ...), so the next moves continue with the
still-inline helpers those arms call. The follow-up fix
(not a move) from round 171 is still open: the three byref
walks lack a Stmt::Try arm and `scan_byref_expr` lacks
IdxCompound.
