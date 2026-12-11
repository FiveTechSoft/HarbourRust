# HBC-SPLIT-CG-DYN-DYN-MUL-2026-12-10

Round 184 (local, not pushed, 2026-12-10): the whole top-level
function `cg_dyn_dyn_mul` moved to new
`src/cg_dyn_dyn_mul.rs` (104 lines: 88-line header + fn). The
fn (L15790-L15805, 16 lines by brace count) is the Dyn+Dyn
`*`/`-` arm (and the Dyn/mixed `*`/`+`/`-` arm via
`mul_mixed_tys`): two `cg_mul_snapshot` calls framing a
64-byte two-snapshot frame with the TRY landing pad (`cmpq
$0, hbc_seq_edepth` / `je .Lcseval` / `lea .Lcscatch` /
`call hbc_seq_push`), the int check (both slots tag 0/9 ->
integer `imul` / `sub` / `add` with `jo .Lcsovf`,
CHECKED_I64 set in `cg_func` so the overflow arm is always
emitted), the bigmul guard (`jae` / `ja .Lcsbm`, emitted
ONLY when op == `*`), the float/mixed path (`call
hbc_dyn_mulf/subf/addf`, -1 -> error arm -> `jmp
hbc_type_error`), and 3 `cg_concat_drop` lines (mix-result /
error / catch x 2 slots = 6 calls; the int path jumps
straight to the end label with nothing owned to free). It
has NO own comment above it (the comment block L15767-L15769
belongs to `cg_mul_snapshot`, fn L15770) and NO blank above
it (L15789 is the `}` closing `cg_mul_snapshot`); the
trailing blank L15806 is KEPT and the splice removes the fn
ONLY (16 lines), so exactly one blank remains between
`cg_mul_snapshot` and `cg_string_dyn_concat` (fn L15807).
`mod cg_dyn_dyn_mul;` at hbc.rs L165, right after
`mod cg_dyn_dyn_plus;`. hbc.rs: 27,945 -> 27,930 lines
(-15 net: 16 removed, 1 mod line added).

Audit (`~/workspace/hr-gate184/audit184.py`, AUDIT184 OK, 76
checks): braces 34/34 raw (the format strings carry `{k}` /
`{}` placeholders -- round-163 lesson: brace counts
include the format-literal pairs), 6/6 code; ZERO return /
break / continue, so no return-equivalence argument is
needed at all (round-164/167 shape); ONE closure `|c|` (the
CHECKED_I64.with predicate), capturing nothing -- `c` is its
own parameter, verified by exact-line match (round-176
lesson (2)); ZERO nested fn items; free names exactly
{`fresh_lbl`, `cg_mul_snapshot`, `bigmul_guard`,
`CHECKED_I64`, `cg_concat_drop`, `Expr`, `CgLocal`, `Sig`,
`Target`} (`cg_mul_snapshot` and `bigmul_guard` are still
plain fns in hbc.rs, imported through `use super` exactly
like `cg_concat_snapshot_ex` was in round 183; the `Vec` /
`String` std types of the signature are not free names,
round-159 lesson; the match wildcard `_` is not a free name
either). Labels: exactly ten fresh-label definitions in the
raw span (one per arm of the Dyn+Dyn dispatch), counted as
DEFINITIONS, not jumps (lesson 135) -- eval/catch/check/ia/
ib/error/mix/end totals 2/2/2/2/2/3/3 (the mix label has 2
jumps + 1 def, the end label 2 jumps + 1 def) and bm/ovf
totals 2/2 with `{}` placeholders. The lesson-160 exact
marker `\\.Lcs[ifd]\\{k\\}` catches NONE of them (verified
0 in the audit): it requires a single-letter suffix, while
every label here has a multi-letter suffix -- the per-label
exact regexes are the tool for this fn. The snapshot labels
(`.Lmsdone` / `.Lmsnf`) come from `cg_mul_snapshot`, not
from this fn (0 in this span); the `.Lcscopy` / `.Lcsdone` /
`.Lcsnf` labels of `cg_concat_snapshot_ex` are likewise 0.
Raw span: `hbc_type_error` 1, `hbc_seq_unwind` 1,
`hbc_static_overflow` 2 (both traps), `hbc_strarg_error` 0,
`hbc_strcat` 0 -- unlike its sibling `cg_dyn_dyn_plus`,
this fn has NO str arm, NO int-split label, and jumps to
`hbc_type_error`, not `hbc_strarg_error`. The fn gains
pub(crate): it is called from 1 site --
cg_bin_expr.rs:96, the Dyn+Dyn `*`/`-` arm (and the
Dyn/mixed `*`/`+`/`-` arm via `mul_mixed_tys`) of the Bin
dispatcher. The module with an explicit `use super::{...,
cg_dyn_dyn_mul, ...}` line (cg_bin_expr.rs:50) keeps it
TEXTUALLY UNCHANGED (it now binds the module, round-160
lesson (2)). No live line pointers name this fn's lines:
the L1579x/L1580x hits in src/ are stale pre-move notes
about other fns (cg_descend, cg_ext_call, cg_darrnew,
cg_iif, cg_hb_cstr, cg_dyn_clone_if_str).

Coverage (probes in `~/workspace/hr-gate184/probes/`,
verified on the before binary with `measure184.py`,
PROBE184 OK on both binaries, 128 probes x 2 modes --
8 new + 120 round-183 controls, 256 probe runs per binary):
- p184-intmul: Dyn int * Dyn int, all 10 label defs 1,
  `imul 24(%rsp), %rdx` 1, `call hbc_dyn_mulf` 1, `hbc_type_error`
  7 whole-file, `hbc_static_overflow` 3 (2 traps +
  background), `hbc_seq_unwind` 3. stdout 12.
- p184-intsub: Dyn int - Dyn int, 9 defs (no bm def: the
  guard is emitted only for `*`), `sub 24(%rsp), %rdx` 1,
  `call hbc_dyn_subf` 1, `hbc_static_overflow` 2.
  stdout 5.
- p184-floatmul: Dyn float * Dyn float, same plus markers,
  `float_new` 3 (two literals + the mulf result).
  stdout '4.00' (the mul result prints with two decimals;
  the plus twin printed '4.0').
- p184-mixed: Dyn * I64 literal via `mul_mixed_tys`, one
  snapshot only (msdone/msnf 1, strcpy 1, float_clone 2,
  cmp8 9, dfree 10, `hbc_type_error` 6). stdout 6.
- p184-mixfail: Dyn str * Dyn int, the mixed path returns -1
  into the error arm: run rc 1, stderr 'Error BASE/1083
  Argument error: *' (rc only asserted; BASE/1083, not the
  plus twin's BASE/1081, because the error is a type error,
  not a strarg error).
- p184-ovf: Dyn int overflow (max i64 * 2), the overflow arm
  fires: run rc 1, stdout 'Limit: integer overflow needs
  numeric promotion' + callstack (rc only asserted; stdout
  embeds the absolute .prg path).
- p184-seq: Dyn int * Dyn int inside a plain BEGIN SEQUENCE,
  the TRY pad registers at runtime (seq_pop 2, seq_unwind 4,
  dfree 14 -- one extra each from the sequence frame):
  stdout 12 / 'after'.
- p184-seqerr: Dyn str * Dyn int inside BEGIN SEQUENCE WITH
  {|e| Break(e)}, the error unwinds through the catch pad
  into RECOVER (seq_push 2): stdout 'caught' / 'after'.

Probe-design findings, measured on the before binary:
(1) the `+` Dyn+Dyn case does NOT reach this fn: the plus
arm in cg_bin_expr.rs fires first, so the `+` arm of the
`match op` here is reachable only via `mul_mixed_tys`
(mixed Dyn/numeric) -- documented, not probed separately.
(2) The bigmul guard is emitted only when op == `*`: the
`-` probe has no bm def and no `jae`/`ja` to it, while every
`*` probe has bm def 1 and both guard jumps 1. (3) The
mixed probe (`? d1 * 2`) takes the static-int arm of
`cg_mul_snapshot` for the literal operand: no snapshot
labels for that side, msdone/msnf 1 each.

Verification (logs in `~/workspace/hr-gate184/`):
- Build OK after the move (1m 27s, 9 warnings -- same count
  as before); `cargo test --release` 142/142.
- PROBE184 OK on the before binary and on the after binary
  (128 probes x 2 modes; `probe184-before.log`,
  `probe184-after.log`).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck184.log`).
- Assembler-identity gate over 704 programs (696 from
  list183 + the 8 new p184 fixtures): 0 differences in both
  modes -- instrument 535 with `.s`, normal 537 with `.s`
  (`gate184-instrument-after.log`,
  `gate184-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed).
  Both `results.tsv` have 1998 lines (5 header + 1993
  rows); headers `instrument\ttrue` / `instrument\tfalse`
  verified (`manifest184-instrument-after.log`,
  `manifest184-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 183
  (`audit-labels184-after.log`).
- Accumulated patch (local, not pushed): 14 files modified
  + 174 untracked docs files (169 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 161
  new modules; hbc.rs 52,081 (HEAD) -> 27,930 lines. Remote
  HEAD still 17063e7, verified this round; next push must
  rebase over 17063e7.

Next candidate (round 185): `cg_string_dyn_concat`
(L15792-L15815 post-move, 24 lines) -- the string-Dyn
concat arm called from cg_bin_expr.rs for Dyn+Str/Str+Dyn
`+`; it shares the two-snapshot frame with the Dyn+Dyn
arms just moved, so its study starts from the
cg_dyn_dyn_plus / cg_dyn_dyn_mul pattern. The follow-up
fix (not a move) from round 171 is still open: the three
byref walks lack a Stmt::Try arm and `scan_byref_expr`
lacks IdxCompound.
