# HBC-SPLIT-CG-DBF-SCALAR-CONTAINER-2026-12-10

Round 192 (local, not pushed, 2026-12-10): the whole top-level
function `cg_dbf_scalar_container` moved to new
`src/cg_dbf_scalar_container.rs` (83 lines: 76-line header + 1
blank + 1 import line + the 5-line fn). The fn (L15986-L15990, 5 lines by
brace count) is the DBF scalar-container guard emitter: with
DBF_USED active and a Dyn-typed operand it emits `cmpb $2,
%al / je hbc_dbf_unsupported / cmpb $4, %al / je
hbc_dbf_unsupported`, rejecting a Dyn scalar that holds a
string (tag 2 borrowed, tag 4 owned) while a DBF is open; at
runtime the jump lands on `hbc_dbf_unsupported`, which calls
`hrdbf_app_unsupported` ("hbc: DBF-active dynamic scalar
consumer is outside the admitted subset", run rc 1). The
trailing blank L15991 is SPLICED with the fn, so 6 lines are
removed (fn 5 + blank 1) and 1 mod line added.
`mod cg_dbf_scalar_container;` at hbc.rs L168, right after
`mod cg_str_contains;`. hbc.rs: 27,774 -> 27,769 lines (-5
net).

COMMENT RELOCATION (lesson 190; this corrects the round-191
note, which said the 3-line comment above the fn "moves with
it"): the comment ("// Emits the comparison and jumps to
true_label when it holds. // rcx = lhs, rax = rhs; cmp
computes lhs - rhs. On Windows the lhs is kept // in a
16-byte slot so a call inside either operand keeps ABI
alignment.") does NOT document this fn -- it names
`true_label`, a parameter of `cg_cond_jump`, and an rcx/rax
comparison with a 16-byte Windows slot, none of which the
DBF fn has (it compares %al against immediates and jumps to
the runtime unsupported symbol). It documents `cg_cond_jump`.
So it was NOT moved into the module; it was RELOCATED to
directly above `fn cg_cond_jump` in hbc.rs in the same
splice (comment-only, net 0 lines; repair189 precedent).
After the move the comment sits directly above
`cg_cond_jump` (hbc.rs L16006-L16008 post-move), with
`cg_send_discard`'s closing `}` above it, and
`cg_send_discard` follows the blank after `layout_locals`.

Audit (`~/workspace/hr-gate192/audit192.py`, AUDIT192 OK, 54
checks): braces 2/2 code-only (strings stripped first,
lesson 190); ZERO `return` / ZERO `break` / ZERO
`continue` (word-boundary regex, lesson 119), so no
return-equivalence argument is needed at all (round-164/167
shape); the fn is a single `if` with one push_str -- ZERO
`match` expressions, ZERO `matches!`, ZERO nested fn items;
one closure `|v|v.get()` capturing NOTHING (v is its own
parameter; body is `v.get()` only), moves verbatim (lesson
120/135); free names {DBF_USED, expr_ty, Ty, Expr, CgLocal,
Sig}, so the module needs one import line:
`use super::{expr_ty, DBF_USED, CgLocal, Expr, Sig, Ty};`
(DBF_USED import precedent: cg_bin_expr.rs). Labels: the fn
EMITS no labels -- the emitted text jumps to the runtime
symbol `hbc_dbf_unsupported`, twice per emission (one jump
after the cmpb $2 test, one after cmpb $4); no counters, no
fresh_lbl calls, no dot-label patterns in the span. The fn
gains pub(crate). It is called from 12 sites, all qualified
to the module path (round-160 lesson (2)):
hbc.rs:17911 (Stmt::Local hash-literal value),
hbc.rs:19504 (Stmt::Assign hash-literal value),
hbc.rs:19827 (Stmt::AAdd scalar element), hbc.rs:20432
(Stmt::AAddSub scalar element), hbc.rs:20485 (Stmt::AAddSub2
scalar element), hbc.rs:20542 (Stmt::AAddSub3 scalar
element), hbc.rs:20701 (Stmt::HFill value), hbc.rs:20866
(Stmt::ArrSet Hash branch, `h[k] := v`), hbc.rs:20898
(Stmt::ArrSet DArr branch, `a[i] := v`), hbc.rs:21002
(Stmt::ArrSet2), hbc.rs:21052 (Stmt::ArrSet3), hbc.rs:21096
(Stmt::ArrSet4). No comment mentions of the name in hbc.rs.
ZERO live pointers to rewrite -- no other src file uses the
fn; the only docs mention is the round-191 note's "Next
candidate" paragraph, historical. MOVE192 OK first pass, 53
checks (move192.py); no repair script was needed.

Coverage (probes in `~/workspace/hr-gate192/probes/`,
verified on the before binary, PROBE192 OK on both
binaries, 208 probes x 2 modes -- 20 new + 188 round-191
controls, 416 probe runs per binary). The DBF preamble in
every DBF probe is dbCreate (2-arg literal form -- the
3-arg form in tests/dbf/fixtures.prg is rejected by the
current checker) + dbUseArea (DBFNTX) + dbCloseArea; the
Dyn operand is a LOCAL seeded NIL then assigned (round-191
admissibility). The guard marker is `je
hbc_dbf_unsupported` (whole .s, both modes identical) plus
one site-pinning call marker.
- p192-hashdecl-str: hash literal with a Dyn string value in
  a LOCAL decl (site 17911; hput 1) -- guard fires, run rc 1.
- p192-hashassign-str: same value in a reassignment (site
  19504; hput 2 -- the decl uses an I64 value so only the
  reassign emits) -- fires, rc 1.
- p192-aadd-str: `AAdd(arr, d)`, Dyn string (site 19827) --
  fires, rc 1.
- p192-aadd-fieldstr: `d := FieldGet(1)`, a DBF character
  field read (borrowed string, tag 2) -- fires, rc 1. This
  is the tag-2 arm.
- p192-hfill-str: `hb_HFill(h, d)` (site 20701) -- fires.
- p192-hset-str: `h["k"] := d` (site 20866) -- fires.
- p192-darrset-str: `AAdd(a, 1)` then `a[1] := d` (site
  20898) -- fires.
- p192-aadd-int / -float / -fieldnum: the guard EMITS (2)
  but the runtime value passes through -- Dyn int (tag 0),
  Dyn float, and a DBF numeric field read -- run rc 0,
  `Len(arr)` 1. The Dyn float boxes to tag 5
  (`hbc_float_new` returns 0x8000000000000005, measured in
  the .s), so `cmpb $2` never matches it; the "tag 2/4" in
  the AAdd comment is borrowed/owned STRING, not float
  (tag 2 = borrowed string, tag 4 = owned string).
- p192-aadd-nodbf / -lit: no guard (0) -- no DBF open, and a
  Str-literal (non-Dyn) operand with DBF open -- rc 0.
- p192-aaddsub-reject / -aaddsub2-reject / -aaddsub3-reject /
  p192-arrset2-reject / -arrset3-reject / -arrset4-reject: a
  Dyn value at the six nested sites is a COMPILE rejection
  (rc 1, "nested array elements must be integers in this
  increment"). The checker requires integer elements at
  AAddSub / AAddSub2 / AAddSub3 and ArrSet2 / ArrSet3 /
  ArrSet4 (and an array value for the DArr3 middle level),
  so the guard can NEVER emit at those six sites -- the
  call is dead code for emission there (lesson 184:
  document the branch without an admissible probe instead
  of forcing it). The nested arrays use `Array(2, 2[, 2,
  2])` (DArr2/3/4); a literal `{ {} }` nest is rejected
  earlier ("nested array elements must be integers" is the
  value check; `{ {{...}} }` deeper nests fail the literal
  check instead).
- p192-aaddsub-int / -arrset2-int: the same two nested
  sites with an I64 value and DBF open -- guard 0, run rc 0
  (`Len(a[1])` 3 / `a[1][2]` 9).

Verification (logs in `~/workspace/hr-gate192/`):
- Build OK after the move (1m 25s, 9 warnings -- same count
  as before; `touch` of the sources first, so the log is a
  real rebuild, lesson 129);
  `cargo test --release` 142/142; `git diff --check` clean
  (`build192-before.log`, `build192-after.log`,
  `cargotest192-after.log`).
- PROBE192 OK on the before binary and on the after binary
  (208 probes x 2 modes; `probe192-before.log`,
  `probe192-after.log`).
- Assembler-identity gate over 777 programs (757 from round
  191 + the 20 new probes): 0 differences in both modes --
  instrument 598 with `.s`, normal 600 with `.s`; hello and
  t1711 byte-identical in both modes, also checked
  explicitly with cmp (`gate192-instrument-after.log`,
  `gate192-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 191). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\\ttrue` /
  `instrument\\tfalse` verified; both files byte-identical to
  the round-191 `results.tsv` (`manifest192-instrument-after.log`,
  `manifest192-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 191
  (`audit-labels192-after.log`).
- Accumulated patch (local, not pushed): 15 files modified +
  182 untracked docs files (177 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 169
  new modules; hbc.rs 52,081 (HEAD) -> 27,769 lines.
  Remote HEAD did not move during the round: still cdcb3aa
  ("TYPES-12: create and read DBFNTX modification stamps
  without admitting record writes"), verified via ls-remote
  + fetch at the end of the round; next push must rebase
  over cdcb3aa.

Next candidate (round 193): `cg_send_discard`
(L15984-L16005 post-move, 22 lines) -- the fn directly
below the round-192 splice point (the discarded-send
codegen: cg_value then a match on expr_ty with a Dyn arm
that releases owned strings/objects, an Obj arm and a
StrOwn arm). Zero return/break/continue; one `match` (the
expr_ty match, the last statement of the fn); one closure
`|c| !c.borrow().is_empty()` on the CLASSES thread-local,
capturing nothing; free names {CLASSES, cg_value,
dyn_expr_owned, expr_ty, Ty, CgLocal, Expr, Sig, Target}.
One call site in hbc.rs (L17692, Stmt::SendStmt). LIVE
POINTER for round 193: src/cg_dynchain.rs already imports
`cg_send_discard` (`use super::{..., cg_send_discard,
...}`), so that import must be re-pointed at the module
path when the fn moves. The follow-up fixes (not moves)
from rounds 171/188 are still open: the three byref walks
lack a Stmt::Try arm and `scan_byref_expr` lacks
IdxCompound; and the dead `hash_cell_borrow` guards (round
188 finding) are a separate cleanup, not a move.
