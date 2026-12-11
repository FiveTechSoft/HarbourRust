# HBC-SPLIT-CG-MUL-SNAPSHOT-2026-12-10

Round 186 (local, not pushed, 2026-12-10): the whole top-level
function `cg_mul_snapshot` moved to new
`src/cg_mul_snapshot.rs` (122 lines: 99-line header + 23-line
body). The fn (L15772-L15791, 20 lines by brace count) is the
operand-snapshot helper of the concat/Dyn cluster: the
emission per call site depends on the STATIC type of the
operand (`expr_ty`), not on its tag at runtime. An I64
operand emits `cg_expr` + `mov %rax, %rdx` / `xor %eax,
%eax` (an integer cell, tag 0, nothing to own); an F64
operand emits `cg_data_value` (an owned heap float pair);
a Dyn operand emits `cg_value` + the tag check (tag 0 / 9
pass through to `.Lmsdone`, tag 5 borrows clone via
`hbc_float_clone` unless `dyn_expr_owned`, anything else
falls to `.Lmsnf` and becomes NIL tag 1, payload 0, unless
owned). The fn carries its own 3-line comment above it
(L15769-L15771), which moved with it; the blank above the
comment (L15768) is KEPT and the trailing blank L15792 is
SPLICED with comment+fn (24 lines total), so exactly one
blank remains between `cg_concat_snapshot_ex` (closing `}`
L15767) and the comment "// Module STATIC array cells..."
(L15793, fn `const_array_init` L15794).
`mod cg_mul_snapshot;` at hbc.rs L167, right after `mod
cg_string_dyn_concat;`. hbc.rs: 27,906 -> 27,883 lines
(-23 net: 24 removed, 1 mod line added).

Audit (`~/workspace/hr-gate186/audit186.py`, AUDIT186 OK, 77
checks): braces 11/11 raw, 5/5 code; TWO `return;`
statements, one at the end of each static arm (I64 arm
L15777, F64 arm L15782) -- both inside the fn BODY PROPER,
each the last statement of its own `if` block, which closes
on the very next line, NOT inside a dispatcher match (no
`match` and no `=>` in the span at all), so a verbatim
whole-fn move conserves them exactly (the round-185
warning; word-boundary regex, lesson 119); ZERO break /
continue; ZERO closures (0 pipes in the raw span); ZERO
nested fn items; free names exactly {`expr_ty`, `cg_value`,
`dyn_expr_owned`, `cg_expr`, `cg_data_value`, `fresh_lbl`,
`Ty`, `Expr`, `CgLocal`, `Sig`, `Target`} (`cg_value` and
`dyn_expr_owned` are already modules and `expr_ty` is a
module too; `cg_expr`, `cg_data_value` and `fresh_lbl` are
still plain fns in hbc.rs). Labels: exactly two fresh-label
definitions in the raw span (msdone / msnf, one per Dyn-arm
outcome), counted as DEFINITIONS, not jumps (lesson 135) --
msdone totals 4 (3 jumps + 1 def), msnf totals 2 (1 jump +
1 def). The lesson-160 exact marker `\\.Lms[ifd]\\{k\\}`
catches NONE of them (verified 0 in the audit): it requires
a single-letter suffix, while both suffixes here are
multi-letter -- the per-label exact regexes are the tool
for this fn. Raw span: `hbc_float_clone` 1,
`hbc_type_error` 0, `hbc_strarg_error` 0,
`hbc_static_overflow` 0, `bigmul` 0 -- unlike its siblings
`cg_dyn_dyn_plus` and `cg_dyn_dyn_mul`, this fn has NO
bigmul guard and NO overflow label: the static arms return
before the Dyn tail, and the Dyn tail emits only the two
snapshot labels. The fn gains pub(crate): it is called from
4 sites -- cg_dyn_dyn_mul.rs:92,94 (the two Dyn+Dyn
operand snapshots) and hbc.rs:27547 (`cg_dyn_abs`) / 27566
(`cg_minmax_snapshot`, the non-I64 arm). The module with an
explicit `use super::{..., cg_mul_snapshot, ...}` line
(cg_dyn_dyn_mul.rs:87) keeps it TEXTUALLY UNCHANGED (it
now binds the module, round-160 lesson (2)); the two hbc.rs
sites qualify in place, in memory BEFORE the splice
(round-179 precedent -- they sit after the splice point, so
pre-splice line numbers would be stale afterwards;
post-move they are hbc.rs:27524/27543). ONE live line
pointer was rewritten WITHOUT a line number (round-165
lesson (2), round-181 precedent):
src/cg_string_dyn_concat.rs:10-11 named the fn's closing
brace line ("(closing `}` L15790)"); it now names
src/cg_mul_snapshot.rs. The other mentions of the name in
module headers (cg_dyn_dyn_plus.rs:6,12,
cg_dyn_dyn_mul.rs:6,9,11, cg_string_dyn_concat.rs:6) are
round-183/184/185 historical geometry prose, not live
pointers, and stay untouched, as do the historical notes
under docs/ (round-182 precedent).

Coverage (probes in `~/workspace/hr-gate186/probes/`,
verified on the before binary with `measure186.py`,
PROBE186 OK on both binaries, 144 probes x 2 modes --
8 new + 136 round-185 controls, 288 probe runs per binary):
- p186-mul-f64: Dyn int * F64 literal via `mul_mixed_tys`,
  the F64 operand takes the static F64 arm (`cg_data_value`,
  float_new 2), the Dyn operand the Dyn arm (msdone/msnf 1).
  stdout '6.0'.
- p186-mul-i64-left: I64 literal * Dyn, the I64 operand
  takes the static I64 arm (no snapshot labels, float_new 1),
  the Dyn operand the Dyn arm. stdout '6'.
- p186-min-f64: min(Dyn int, 2.5), `cg_minmax_snapshot` on
  the F64 literal takes the F64 arm, on the Dyn the Dyn arm;
  all 15 Lmm defs 1. stdout '2.5'.
- p186-max-f64: max(Dyn int, 1.5), same shape.
  stdout '3'.
- p186-abs-dynint: abs(Dyn -7), `cg_dyn_abs` -> Dyn arm,
  int payload, all 5 Lab defs 1. stdout '7'.
- p186-abs-dynfloat: abs(Dyn -2.5), Dyn arm, float payload
  (float_clone 2, float_new 2). stdout '2.5'.
- p186-abs-dynstr: abs(Dyn "ab"), Dyn arm, non-number ->
  NIL -> the abs error arm (run rc 1, BASE/1089).
- p186-seq: Dyn int * F64 literal inside a plain BEGIN
  SEQUENCE, the mul TRY pad registers at runtime (seq_pop 2,
  seq_unwind 4, dfree 11). stdout '6.0' / 'after'.

Probe-design findings, measured on the before binary:
(1) The static arms emit NO snapshot labels: every p186
probe shows exactly msdone/msnf 1 -- the single Dyn
operand. The I64/F64 distinction is by static type
(`expr_ty`), so a mixed Dyn*F64 or Dyn*I64 site exercises
one static arm + one Dyn arm. (2) The F64 arm is reachable
two ways: via `mul_mixed_tys` (Dyn * F64 literal) and via
`cg_minmax_snapshot` (min/max with a Dyn and an F64
literal). The I64 arm is reachable via `mul_mixed_tys`
only: `cg_minmax_snapshot` guards I64 out to its own typed
path (`cg_expr` + `cg_i64_tagged`), so no min/max probe can
exercise the I64 arm of `cg_mul_snapshot`; documented, not
forced. (3) The Dyn+Dyn `+` case does NOT reach this fn
through `cg_dyn_dyn_plus` (the plus arm in cg_bin_expr.rs
fires first); the Dyn+Dyn `*`/`-` case reaches it through
`cg_dyn_dyn_mul`, covered by the p184 controls (intmul,
intsub, floatmul, mixed, mixfail, ovf, seq, seqerr).

Verification (logs in `~/workspace/hr-gate186/`):
- Build OK after the move (1m 25s, 9 warnings -- same count
  as before); `cargo test --release` 142/142.
- PROBE186 OK on the before binary and on the after binary
  (144 probes x 2 modes; `probe186-before.log`,
  `probe186-after.log`; the p186 lines are identical
  between the two logs).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck186.log`).
- Assembler-identity gate over 720 programs (712 from
  list185 + the 8 new p186 fixtures): 0 differences in both
  modes -- instrument 551 with `.s`, normal 553 with `.s`
  (`gate186-instrument-after.log`,
  `gate186-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 185). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; both files byte-identical to
  the round-185 `results.tsv` (`manifest186-instrument-after.log`,
  `manifest186-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 185
  (`audit-labels186-after.log`).
- Accumulated patch (local, not pushed): 14 files modified
  + 176 untracked docs files (171 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 163
  new modules; hbc.rs 52,081 (HEAD) -> 27,883 lines. Remote
  HEAD still 17063e7, verified this round via ls-remote;
  next push must rebase over 17063e7.

Next candidate (round 187): `cg_concat_snapshot_ex`
(L15741-L15768 post-move, 28 lines) -- the other
still-inline helper in the same concat/Dyn cluster, called
from `cg_concat_snapshot` (round 181, `keep_int=false`) and
twice from `cg_dyn_dyn_plus` (round 183,
`keep_int=true`); it takes a `keep_int: bool` parameter and
emits the `.Lcscopy` / `.Lcsdone` / `.Lcsnf` snapshot labels. The cg_expr_inner
dispatch arms themselves (Int, Nil, Log, LNot, LAnd/LOr/
Cmp, Inc, Var, ...) already delegate to modules
(cg_int, cg_nil, cg_log, cg_lnot, cg_land_lor_cmp, cg_inc,
cg_var, ...), so the next moves continue with the
still-inline helpers those arms call. The follow-up fix
(not a move) from round 171 is still open: the three byref
walks lack a Stmt::Try arm and `scan_byref_expr` lacks
IdxCompound.
