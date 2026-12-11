# HBC-SPLIT-CG-DYN-DYN-PLUS-2026-12-10

Round 183 (local, not pushed, 2026-12-10): the whole top-level
function `cg_dyn_dyn_plus` moved to new
`src/cg_dyn_dyn_plus.rs` (97 lines: 74-line header + fn). The
fn (L15766-L15788, 23 lines by brace count -- the handoff's
"L15766-L15791, 26 lines" was stale, corrected by the audit)
is the Dyn+Dyn `+` arm: two `cg_concat_snapshot_ex` calls
framing a 64-byte two-snapshot frame with the TRY landing pad
(`cmpq $0, hbc_seq_edepth` / `je .Lcseval` / `lea .Lcscatch`
/ `call hbc_seq_push`), the str check (both slots tag 4 ->
strcat), the int check (both slots tag 0/9 -> integer `add`
with `jo .Lcsovf`, CHECKED_I64 set in `cg_func` so the
overflow arm is always emitted), the float/mixed path (`call
hbc_dyn_addf`, -1 -> error arm), and 8 `cg_concat_drop`
calls (success / int / error / catch x 2 slots). It has NO
own comment above it (the comment block that follows belongs
to `cg_mul_snapshot`); the two `//` lines inside the body move
with it. The blank L15765 above the fn is KEPT and the
trailing blank L15789 is removed with the splice (round-174
splice shape), so exactly one blank remains between `fn
cg_concat_snapshot_ex` (closes L15764) and the
`cg_mul_snapshot` comment. The splice removes fn + trailing
blank L15766-L15789 (24 lines). `mod cg_dyn_dyn_plus;` at
hbc.rs L164, right after `mod cg_concat_drop;`. hbc.rs:
27,968 -> 27,945 lines (-23 net: 24 removed, 1 mod line
added).

Audit (`~/workspace/hr-gate183/audit183.py`, AUDIT183 OK, 80
checks): braces 31/31 raw (the format strings carry `{k}` /
`{ovf}` / `{ovfl}` / `{}` placeholders -- round-163 lesson:
brace counts include the format-literal pairs), 5/5 code;
ZERO return / break / continue, so no return-equivalence
argument is needed at all (round-164/167 shape); TWO
closures `|c|` (the CG_ARENA_ROOT.with and CHECKED_I64.with
predicates), each capturing nothing -- `c` is its own
parameter, verified by exact-line match (round-176 lesson
(2)); ZERO nested fn items; free names exactly
{`fresh_lbl`, `CG_ARENA_ROOT`, `cg_concat_snapshot_ex`,
`cg_concat_drop`, `CHECKED_I64`, `Expr`, `CgLocal`, `Sig`,
`Target`} (the `Vec`/`String` std types of the signature are
not free names, round-159 lesson), so the module needs
exactly one `use super` statement. Labels: exactly ten
fresh-label definitions in the raw span (one per arm of the
Dyn+Dyn dispatch), counted as DEFINITIONS, not jumps (lesson
135) -- eval/catch/check/int/error/ovf/ia/ib/mix/end, totals
2/2/2/2/3/2/2/2/3/4 (the error label has 2 jumps + 1 def,
the end label 3 jumps + 1 def: the long int-arm line jumps
to the end label twice). The lesson-160 exact marker
`\.Lcs[ifd]\{k\}` catches NONE of them (verified 0 in the
audit): it requires a single-letter suffix, while every label
here has a multi-letter suffix -- the per-label exact
regexes are the tool for this fn. The snapshot labels
(`.Lcsdone` / `.Lcscopy` / `.Lcsnf`) come from
`cg_concat_snapshot_ex`, not from this fn (0 in this span).
The fn gains pub(crate): it is called from 1 site --
cg_bin_expr.rs:92, the Dyn+Dyn `+` arm of the Bin
dispatcher. The module with an explicit `use super::{...,
cg_dyn_dyn_plus, ...}` line (cg_bin_expr.rs:50) keeps it
TEXTUALLY UNCHANGED (it now binds the module, round-160
lesson (2)). No live line pointers anywhere name this fn's
lines (the L1576x/L1577x hits in src/ are stale notes about
other fns); the three prose mentions of the name in module
comments (cg_bin_expr.rs:7,24, cg_concat_snapshot.rs:69) are
not pointers and stay untouched (round-182 precedent).

The audit failed its first pass with 4 own-check bugs
(round-178 lesson (2)): there are TWO `|c|` closures, not
one (the CG_ARENA_ROOT.with predicate on the second body
line was missed); the error-label total is 3, not 2 (the
long int-arm line also jumps to the error label); the
end-label total is 4, not 3 (that same line jumps to the end
label twice); and the `.Lcs\w+\{k\}` total is 22, not 20.
All four were corrected against the real tree before the
move; AUDIT183 OK (80 checks) is saved in `audit183.log`.

Move (`~/workspace/hr-gate183/move183.py`): MOVE183 OK first
pass (59 checks), no repair script needed.

Probes (`~/workspace/hr-gate183/probe183.py`, PROBE183 OK,
120 probes x 2 modes on the before binary and again on the
after binary): 7 new probes, all marker counts identical in
normal and instrument modes. The discriminating markers are
the ten label definitions (1 each per site) and the jumps /
calls of the dispatch (`call hbc_strcat` 1, `call
hbc_dyn_addf` 1, `call hbc_seq_push` 1, `call hbc_seq_pop` 1,
`jo .Lcsovf` 1). `hbc_strarg_error` counts 2 and
`hbc_seq_unwind` 3 whole-file (one is the fn's own jump; the
rest is print-path / runtime background, asserted as
measured, not as fn counts); `hbc_static_overflow` counts 2
for the same reason. The 8 drops per site carry the
round-182 markers (obj/drop defs 8/8).
- p183-strstr: Dyn+Dyn string concat, stdout 'abcd'.
- p183-intint: Dyn+Dyn int concat, stdout 7.
- p183-float: Dyn+Dyn float concat, float_new 3 (two
  literals + the addf result), stdout '4.0'.
- p183-mixfail: Dyn str + Dyn int, the mixed path returns -1
  into the error arm: run rc 1, stderr 'Error BASE/1081
  Argument error: +' (rc only asserted; stderr text verified
  in the measure log).
- p183-ovf: Dyn int overflow (max i64 + 1), the overflow arm
  fires: run rc 1, stdout 'Limit: integer overflow needs
  numeric promotion' + callstack (rc only asserted; stdout
  embeds the absolute .prg path).
- p183-seq: Dyn+Dyn string concat inside a plain BEGIN
  SEQUENCE, the TRY pad registers at runtime (seq_pop 2,
  seq_unwind 4, dfree 16 -- one extra each from the sequence
  frame): stdout 'abcd' / 'after'.
- p183-seqerr: Dyn str + Dyn int inside BEGIN SEQUENCE WITH
  {|e| Break(e)}, the error unwinds through the catch pad
  into RECOVER (seq_push 2): stdout 'caught' / 'after'.

Two probe-design findings, measured on the before binary:
(1) the parenthesised comma form `("q", d1 + d2)` does NOT
reach this fn: the Bin inside a Seq is not dynplus-marked,
so it takes the numeric-conversion path (`hbc_dyn_to_i64` +
integer `add`, no plus labels at all; the string case fails
at runtime with 'Type error: NIL used as a number') --
documented, not probed. The sequence probes use BEGIN
SEQUENCE instead. (2) The first seq fixtures failed to
compile ('type mismatch in assignment to `s`'): a Str local
cannot take a Dyn seq result; declaring `s` Dyn fixed it
(the p170-concat-seq twin keeps `s` Str because its seq
yields a Str).

Surgery note (probe183.py generation): the `re.sub`
replacement string interprets `\b` as backspace (0x08), so
the seq/seqerr override keys for patterns ending in `\b`
were written with a literal backspace and matched 0; fixed
with a lambda replacement in surgery183.py and a byte-level
repair in fix183.py, verified by `ast` before the re-run.
The stdout expectations were also double-escaped once
(`'\\\\nabcd'` in the file); fixed the same way.

Verification (logs in `~/workspace/hr-gate183/`):
- Build OK after the move (1m 28s, 9 warnings -- same count
  as before); `cargo test --release` 142/142.
- PROBE183 OK on the after binary too (120 probes x 2 modes;
  `probe183-after.log`). Note: the round-182 note's "120
  probes" was a 1-off miscount -- probe182.py actually holds
  119 entries (113 controls + 6 new); probe183.py holds 120
  (113 controls + 7 new), verified by counting the log.
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck183.log`).
- Assembler-identity gate over 696 programs (689 from
  list182 + the 7 new p183 fixtures): 0 differences in both
  modes -- instrument 531 with `.s`, normal 533 with `.s`
  (`gate183-instrument-after.log`,
  `gate183-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed).
  Both `results.tsv` have 1998 lines (5 header + 1993
  rows); headers `instrument\ttrue` / `instrument\tfalse`
  verified (`manifest183-instrument-after.log`,
  `manifest183-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 182
  (`audit-labels183-after.log`).
- Accumulated patch (local, not pushed): 14 files modified
  + 173 untracked docs files (168 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 160
  new modules; hbc.rs 52,081 (HEAD) -> 27,945 lines. Remote
  HEAD still 17063e7, verified this round; next push must
  rebase over 17063e7.
