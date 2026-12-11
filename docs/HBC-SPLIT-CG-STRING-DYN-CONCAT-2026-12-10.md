# HBC-SPLIT-CG-STRING-DYN-CONCAT-2026-12-10

Round 185 (local, not pushed, 2026-12-10): the whole top-level
function `cg_string_dyn_concat` moved to new
`src/cg_string_dyn_concat.rs` (114 lines: 90-line header + fn).
The fn (L15792-L15815, 24 lines by brace count) is the Dyn+Str /
Str+Dyn `+` arm: two `cg_concat_snapshot` calls framing a
64-byte two-snapshot frame with the TRY landing pad (`cmpq
$0, hbc_seq_edepth` / `je .Lcseval` / `lea .Lcscatch` /
`call hbc_seq_push`), the tag check (both slots tag 4 ->
owned string, else the error arm jumps to `hbc_strarg_error`,
BASE/1081, NOT `hbc_type_error`), `call hbc_strcat`, and 3
`cg_concat_drop` lines (result / error / catch x 2 slots = 6
calls). The result is a plain Str (rax=ptr, rdx=len), not a Dyn
cell. It has NO own comment above it (the comment block
L15768-L15770 belongs to `cg_mul_snapshot`, fn L15771); the
blank above (L15791) is KEPT and the trailing blank L15816 is
SPLICED with the fn (25 lines total), so exactly one blank
remains between `cg_mul_snapshot` (closing `}` L15790) and the
comment "// Module STATIC array cells..." (L15817, fn
`const_array_init` L15818). `mod cg_string_dyn_concat;` at
hbc.rs L166, right after `mod cg_dyn_dyn_mul;`. hbc.rs:
27,930 -> 27,906 lines (-24 net: 25 removed, 1 mod line
added).

Audit (`~/workspace/hr-gate185/audit185.py`, AUDIT185 OK, 78
checks): braces 15/15 raw (the format strings carry 11 `{k}`
placeholders plus `{kind,payload}` in the body comment --
round-163 lesson: brace counts include the format-literal
pairs), 3/3 code; ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); ONE closure `|c|` (the CG_ARENA_ROOT.with predicate),
capturing nothing -- `c` is its own parameter, verified by
exact-line match (round-176 lesson (2)); ZERO nested fn items;
free names exactly {`fresh_lbl`, `CG_ARENA_ROOT`,
`cg_concat_snapshot`, `cg_concat_drop`, `Expr`, `CgLocal`,
`Sig`, `Target`} (the snapshot and drop calls are already
module-qualified in the body; the `Vec` / `String` std types
of the signature are not free names, round-159 lesson).
Labels: exactly five fresh-label definitions in the raw span
(one per arm), counted as DEFINITIONS, not jumps (lesson 135)
-- eval/catch/check/error/end totals 2/2/2/3/2 (the error
label has 2 jumps + 1 def, the rest 1 jump + 1 def). The
lesson-160 exact marker `\\.Lcs[ifd]\\{k\\}` catches NONE of
them (verified 0 in the audit): it requires a single-letter
suffix, while every label here has a multi-letter suffix --
the per-label exact regexes are the tool for this fn. The
snapshot labels (`.Lmsdone` / `.Lmsnf`) come from
`cg_concat_snapshot`, not from this fn (0 in this span); the
`.Lcscopy` / `.Lcsdone` / `.Lcsnf` labels of
`cg_concat_snapshot_ex` are likewise 0 in this span's text.
Raw span: `hbc_strcat` 1, `hbc_strarg_error` 1,
`hbc_type_error` 0, `hbc_seq_unwind` 1,
`hbc_static_overflow` 0 -- unlike its siblings
`cg_dyn_dyn_plus` and `cg_dyn_dyn_mul`, this fn has NO int
arm, NO float/mixed arm, NO overflow/bigmul guard, and jumps
to `hbc_strarg_error`, not `hbc_type_error`. The fn gains
pub(crate): it is called from 1 site --
cg_bin_expr.rs:100, the Dyn+Str / Str+Dyn `+` arm of the Bin
dispatcher. The module with an explicit `use super::{...,
cg_string_dyn_concat, ...}` line (cg_bin_expr.rs:50) keeps it
TEXTUALLY UNCHANGED (it now binds the module, round-160
lesson (2)). Two live line pointers, both ALREADY STALE, were
rewritten WITHOUT line numbers (round-165 lesson (2),
round-181 precedent): src/cg_concat_snapshot.rs:37 named the
two snapshot call sites "(L15851, L15857)" (true lines now
L15797/L15803; after the move they live in
src/cg_string_dyn_concat.rs) and src/cg_dyn_dyn_mul.rs:12
named the fn "(fn L15807)" (the pre-move number; true
post-184 line L15792). The prose mention of the name in
cg_bin_expr.rs:24 is not a pointer and stays untouched, as do
the historical notes under docs/ (round-182 precedent).

Coverage (probes in `~/workspace/hr-gate185/probes/`,
verified on the before binary with `measure185.py`,
PROBE185 OK on both binaries, 136 probes x 2 modes --
8 new + 128 round-184 controls, 272 probe runs per binary):
- p185-dynstr: Dyn str + Str literal, all 5 label defs 1,
  `call hbc_strcat` 1, cscopy/csdone 1 (the Dyn side emits
  one snapshot; the static Str side takes the no-snapshot
  arm, so msdone/msnf 0). stdout 'abcd'.
- p185-strdyn: Str literal + Dyn str, same markers (the
  check is symmetric). stdout 'abcd'.
- p185-memvar: PRIVATE memvar Dyn + Str, float_clone 0 (the
  memvar is owned, round-180 finding), type_error 2,
  seq_unwind 4, float_new 2, cvtsi2sd 34 (memvar machinery
  background). stdout 'abcd'.
- p185-dynint: Dyn int + Str, the tag check fails into the
  error arm: run rc 1, stderr 'Error BASE/1081  Argument
  error: +' (rc only asserted).
- p185-dynnil: Dyn nil + Str, same error arm (rc 1,
  BASE/1081).
- p185-dynfloat: Dyn float + Str, same error arm (rc 1,
  BASE/1081; float_new 1 from the literal).
- p185-seq: Dyn str + Str inside a plain BEGIN SEQUENCE, the
  TRY pad registers at runtime (seq_pop 2, seq_unwind 4,
  dfree 11): stdout 'abcd' / 'after'.
- p185-seqerr: Dyn int + Str inside BEGIN SEQUENCE WITH
  {|e| Break(e)}, the error unwinds through the catch pad
  into RECOVER (seq_push 2): stdout 'caught' / 'after'.

Probe-design findings, measured on the before binary:
(1) the Dyn+Dyn `+` case does NOT reach this fn: the plus
arm in cg_bin_expr.rs fires first, so no int/float arm
exists here at all -- verified 0 Lcsint/Lcsia/Lcsib/Lcsmix
markers in the p185 .s files; documented, not probed.
(2) The static Str side of each snapshot emits no snapshot
labels (cscopy/csdone 1, not 2; msdone/msnf 0) -- the
snapshot fn takes its no-snapshot arm for a static Str
operand, the same shape as the static-I64 arm of
cg_mul_snapshot in round 184. (3) The memvar probe carries
memvar-machinery background (float_new 2, cvtsi2sd 34) that
is not from the concat itself -- asserted as measured, not
as fn counts.

Harness note (own slip, not a code finding): the first
bytecheck run reported DIFF on all four lines because it
was launched from `~/workspace/hr-gate185` instead of the
repo root, so the relative `tests/...` paths did not
resolve and no .exe was produced (the .out files held the
shell "No such file" text, which differs before/after only
in path length). Re-run from the repo root: all byte-exact.
The .s files were byte-identical throughout.

Verification (logs in `~/workspace/hr-gate185/`):
- Build OK after the move (1m 30s, 9 warnings -- same count
  as before); `cargo test --release` 142/142.
- PROBE185 OK on the before binary and on the after binary
  (136 probes x 2 modes; `probe185-before.log`,
  `probe185-after.log`).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck185.log`).
- Assembler-identity gate over 712 programs (704 from
  list184 + the 8 new p185 fixtures): 0 differences in both
  modes -- instrument 543 with `.s`, normal 545 with `.s`
  (`gate185-instrument-after.log`,
  `gate185-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed).
  Both `results.tsv` have 1998 lines (5 header + 1993
  rows); headers `instrument\ttrue` / `instrument\tfalse`
  verified (`manifest185-instrument-after.log`,
  `manifest185-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 184
  (`audit-labels185-after.log`).
- Accumulated patch (local, not pushed): 14 files modified
  + 175 untracked docs files (170 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 162
  new modules; hbc.rs 52,081 (HEAD) -> 27,906 lines. Remote
  HEAD still 17063e7, verified this round; next push must
  rebase over 17063e7.

Next candidate (round 186): `cg_mul_snapshot`
(L15772-L15791 post-move, 20 lines) -- the remaining
snapshot helper in the same concat/Dyn cluster, called from
2 sites in cg_dyn_dyn_mul.rs and 2 sites in hbc.rs
(L27547/L27566). Note it carries TWO `return;` statements
in its static I64/F64 arms, so its audit needs the
return-equivalence check (the returns are inside the fn
body proper, returning from `cg_mul_snapshot` itself, not
from a dispatcher match -- a verbatim whole-fn move keeps
them). The other still-inline helper in the cluster is
`cg_concat_snapshot_ex` (L15740). The cg_expr_inner
dispatch arms themselves (Int, Nil, Log, LNot, LAnd/LOr/
Cmp, Inc, Var, ...) already delegate to modules
(cg_int, cg_nil, cg_log, cg_lnot, cg_land_lor_cmp, cg_inc,
cg_var, ...), so the next moves continue with the
still-inline helpers those arms call. The follow-up fix
(not a move) from round 171 is still open: the three byref
walks lack a Stmt::Try arm and `scan_byref_expr` lacks
IdxCompound.
