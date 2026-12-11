# HBC-SPLIT-STR-ORIGIN-ASM-2026-12-11

Round 204 (2026-12-11): `str_origin_asm` was separable whole and moved to a
new module `src/str_origin_asm.rs`, same shape as rounds 166-203 (one module
per fn, shared module/fn name, `pub(crate) fn`, free names via `super::`).

## Pre-move geometry (re-measured on the current tree)

On top of 1a92ed0 (tree identical to remote 544247a) + rounds 201-203
uncommitted, `hbc.rs` 27,741 lines:

- BI1 comment L17326-L17327 (2 lines) -- describes this fn's emitted asm.
- `thread_local! LIT_ORIGIN` L17328 -- stays in `hbc.rs` (it is filled by
  `lit_origin_names` and read by `lit_origin`, both already moved).
- `fn str_origin_asm(arg: &Expr) -> String` L17329-L17339 (11 lines).
- `fn ovf_label` L17340 -- next candidate, stays.
- The fn before it is the `bigmul_guard` wrapper (L17325, stays).

The BI1 comment moves WITH the fn (rounds 201/203 precedent: the comment
describing the fn moves with it). It is not contiguous with the fn -- the
`thread_local!` sits between them -- so the move removes the comment lines
and the fn lines and leaves the `thread_local!` in place. The header
comments in `lit_origin.rs` and `lit_origin_names.rs` that said the BI1
comment stays in `hbc.rs` were updated to point at the new module
(comment-only edits; otherwise they dangle).

Post-splice: `mod str_origin_asm;` after `mod lit_origin_names;` (L179).
`hbc.rs`: 27,741 -> **27,729 lines** (-12 net: 13 lines removed -- comment +
fn -- plus 1 mod line). New module `src/str_origin_asm.rs`: 42 lines
(29-line header + 2-line BI1 comment + 11-line fn). Verbatim: **0 lines
different** (inverse check in `move204.py`, BEFORE writing `hbc.rs` --
round-122 lesson).

## The fn

`str_origin_asm` picks the asm that sets the default-width mode of
`hbc_str_int_field` for a typed integer argument already in `%rdi`:

- `Expr::Int(_)` -> `xor %esi, %esi` (a literal needs no range check);
- `Expr::Bin(..)` -> `mov $-2, %rsi` (a direct arithmetic argument);
- `_ if lit_origin(arg)` -> `xor %esi, %esi` (a lit-origin Var needs no
  check);
- `_` -> `lea 999999999(%rdi), %r9 / cmp $1999999998, %r9 / ja
  hbc_str_origin_limit / xor %esi, %esi`, and sets `STR_ORIGIN_USED`
  (so the `hbc_str_origin_limit` helper is emitted).

## Audit (~/workspace/hr-gate204/audit204.py, AUDIT204 OK)

Single contiguous fn span (plus the BI1 comment above the `thread_local!`);
0 return/break/continue; braces 3/3; the one closure `|v|` in
`STR_ORIGIN_USED.with(|v| v.set(true))` captures nothing -- it is the
`with()` parameter -- so it moves verbatim (round-120 lesson); no `.L`
labels in the span; free names are `lit_origin` (sibling module),
`STR_ORIGIN_USED` (thread-local) and `Expr`, all via `super::`. Two call
sites, both in other modules, both already importing `str_origin_asm` via
`super::` (it now denotes the module -- round-200 precedent), qualified to
the module path: `src/cg_hb_cstr.rs:102` and `src/cg_str_hbntos.rs:161`.

## Coverage: PASS in both modes, before and after

`probe204.py`, PROBE204 OK on both binaries; `probe204-before/` vs
`probe204-after/` byte-identical excluding `.bin`/`.exe` (round-129
lesson): 340 probes (8 new p204 + 332 controls p203...p169).

New probes (`~/workspace/hr-gate204/probes/`, markers measured on the
before binary with `measure204.py`, mode-stable):

- p204-int: `? Str(42)` -- Int arm: ja 0, minus2 0 -- prints 42.
- p204-bin: `? Str(n + 1)` -- Bin arm: ja 0, minus2 1 -- prints 4.
- p204-lit: `LOCAL n := 12345`, `? Str(n)` -- lit-origin arm: ja 0 -- prints
  12345.
- p204-nonlit: `LOCAL n`, `n := 12346`, `? Str(n)` -- unknown-origin arm:
  ja 1 -- prints 12346.
- p204-two: lit n + nonlit m (two separate LOCAL lines): ja 1 -- prints
  12345, 678.
- p204-cstr-lit: `? HB_CStr(n)` lit n -- via the `cg_hb_cstr` call site:
  ja 0 -- prints 12345.
- p204-cstr-nonlit: `? HB_CStr(n)` nonlit n -- via the `cg_hb_cstr` call
  site: ja 1 -- prints 12346.
- p204-dyn: CONTROL -- `PRIVATE n := 12345`, `? Str(n)`: a Dyn argument
  does NOT reach `str_origin_asm` (it goes through `cg_str_dyn` /
  `cg_str_dyn_helper`, which emits its own identical `ja
  hbc_str_origin_limit` check): ja 1 -- prints 12345. The marker is
  shared with the sibling Dyn path (round-123 lesson); it pins the
  behaviour, not the fn, for Dyn args.

Markers: `ja hbc_str_origin_limit` (1 per checked Str()/CStr() call, 0
when the check is skipped; `lea 999999999(%rdi), %r9` counts identically,
cross-checked in `measure204.py`) and `mov $-2, %rsi` (1 per Bin-argument
call, 0 otherwise).

Correction against my own expectation, not against the code: the first
`p204-two` used a `LOCAL n := 12345, m` two-name declaration, which does
NOT put `n` in the set (round-203 lesson), so it measured ja 2, not ja 1.
The probe was rewritten with two separate LOCAL lines and re-measured:
ja 1, mode-stable.

Incident: the first `probe204.py` run failed only on the 8 new probes'
`want_raw` strings -- the transform script that generated `probe204.py`
from `probe203.py` double-escaped the `\n` in the want strings
(`'\\n ...'` in the file instead of `'\n ...'`). Fixed with `sed` on the
generated file (the old probes were untouched and all passed); the
checker itself was then re-run clean on the before binary: PROBE204 OK.

Incident: a runtime restart killed the second before-probe run midway
(1617 files written, no final line). The tree was verified intact
(`git status` 10 entries, `hbc.rs` 27,741 lines, before-binary sha
unchanged) and the probe run was re-executed from scratch: PROBE204 OK.

## Assembler gate: 827/827 PASS in both modes

`gate204.sh` / `list204.txt` (same 827-program list as rounds 201-203):
643 with `.s` in `--instrument`, 645 in normal, 0 differences; before
binary `9bfd9981...` (same sha as the round-203 after binary -- the tree
was unchanged between rounds), after binary `ada0a2ca...`.

## Verification

- Build OK 1m51s rustc 1.100.1, 9 warnings (`build204-after.log`; full
  rebuild via `touch src/*.rs`, round-129 lesson; the before binary was
  built the same way in 2m32s). The incremental post-move build also
  passed first try in 2m21s with 9 warnings.
- `cargo test --release`: **142/142** (`cargotest204.log`).
- Hello byte-exact (50 bytes), t1711 (41 bytes), t1523 (73 bytes), t1534
  (26 bytes), before vs after identical in both modes (`bytecheck204.log`).
- Label audit 0 collisions (539 templates, 1593 occurrences, unchanged vs
  rounds 201-203).
- Instrument manifest **2010/2010** row-audited (header `instrument true`;
  `results.tsv` 2015 lines = 5 header + 2010 data rows, all `pass=true`).
- Normal manifest **2009/2010** (header `instrument false`; 2015 lines;
  only FAIL `t230_registry_guard`).
- Remote verified at start and end: 544247a, no changes; no rebase or
  merge. No commit, no push. Gate inputs and before binary in
  `~/workspace/hr-gate204/`.

On top of 1a92ed0 (tree identical to remote 544247a), uncommitted: 6
modified files (`src/hbc.rs`, `src/cg_bin_expr.rs`, `src/cg_cstr_dyn.rs`,
`src/cg_str_dyn_helper.rs`, `src/cg_hb_cstr.rs`, `src/cg_str_hbntos.rs`) +
4 new modules + 4 new notes (14 `git status` entries; `gen/` ignored).
Rounds keep accumulating locally; the next push is prepared with another
rebase over remote main.

Next candidate: the next codegen fn after `str_origin_asm` in `hbc.rs`
order: `ovf_label` (L17328 post-splice), then `ovf_jump` (L17331
post-splice).

## Lesson of this round

A transform script that generates a probe file from the previous round's
file can silently double-escape string literals (`\\n` for `\n`) -- the
generated file parses fine and the markers still pass, so only the
`want_raw` comparisons fail. After generating a probe file, grep the new
entries for doubled escapes before running the full suite.
