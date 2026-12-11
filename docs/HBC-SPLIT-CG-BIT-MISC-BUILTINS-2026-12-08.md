# HBC split: bit / min-max / empty / procname / hb_eol / hb_memcheck arms of cg_expr_inner (round 72, 2026-12-08)

The `is_bitindex` / `is_bitop` / `min`/`max` / `empty` /
`procname`/`procline` / `hb_eol` / `hb_memcheck` arms of
`cg_expr_inner` were separable whole and moved to a new module
`src/cg_bit_misc_builtins.rs` (163 lines) as dispatcher `handles` +
`cg_bit_misc_builtin`, same shape as rounds 54-71. One arm in
`cg_expr_inner` placed exactly where `is_bitindex` was. `hbc.rs`:
**32,412 -> 32,301 lines** (-111 net).

## What moved

Old `hbc.rs` lines 17579-17691 (113 lines, 7 arms, 14 names), the
contiguous run right after the round-71 afill/array run:

- `is_bitindex` (23 lines): `hb_bittest` / `hb_bitset` /
  `hb_bitreset`. Int bit index goes straight to `bt`/`bts`/`btr
  $bit, %rax`; a non-Int index spills `%rax`, evaluates the index,
  checks the Dyn tag (`.Lbidxok{k}`) and finishes with the op in
  `%rcx`. `hb_bittest` adds the `setc`/`movzbq` logical result.
- `is_bitop` (12 lines): `hb_bitand` / `hb_bitor` / `hb_bitxor` /
  `hb_bitnot`. `hb_bitnot` is a bare `not %rax`; the binary ops fold
  each extra argument over the accumulator through a 16-byte spill.
- `min`/`max` (19 lines): F64 path via `cg_f64_load` with
  `.Lmm_first{k}` / `.Lmm_done{k}` (ordered ties choose the FIRST
  item); integer path via `cmp`/`jle`/`jge`.
- `empty` (45 lines): per-type match -- F64 zero test, Str/StrOwn
  whitespace-only scan (`.Lempty_loop{k}` family, frees an owned
  temporary), fixed `Ty::Arr(k)` constant, DArr/Hash length test,
  Dyn branch (timestamp scalar / known / DBF `hrdbf_app_empty` /
  default `mov $1, %eax`), BlockLit, I64/Bool/Date zero test.
- `procname`/`procline` (5 lines): optional level argument, then
  `call hbc_procname` / `call hbc_procline`.
- `hb_eol` (5 lines): `"\r\n"` on Windows, `"\n"` elsewhere, as a
  string-table entry.
- `hb_memcheck` (4 lines): `hbc_mem_allocs - hbc_mem_frees`
  (test harness only).

## Separability audit (before touching anything)

- Run contiguous, match order preserved.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` AFTER the span, and no earlier
  dispatcher `handles` disjunction includes any of them (checked by
  program over the 93 top-level arms; `~/workspace/hr-gate72/
  audit72.py`). One caveat, order-preserving: `min`/`max` ALSO
  have an earlier Dyn guard at line 16819 (`(is_builtin(id,"min")
  || is_builtin(id,"max")) && args.len()==2 &&
  expr_ty(e,env,sigs)==Ty::Dyn`, via `cg_dyn_minmax`), which sits
  BEFORE the span and still wins first for Dyn args -- the
  dispatcher sits exactly where the old 17614 arm stood, so nothing
  changes for Dyn or non-Dyn min/max. All other quoted occurrences
  of the names inside the function are inside the span (arm bodies).
- No `return`/`break`/`continue` in the span, so no
  dispatcher-return equivalence argument is needed.
- Free identifiers: `cg_concat_drop`, `cg_dyn_int_trunc`,
  `cg_dyn_stack_release`, `cg_expr`, `cg_f64_load`, `cg_value`,
  `dyn_expr_owned`, `expr_ty`, `fresh_lbl`, `is_bitindex`,
  `is_bitop`, `is_builtin`, `timestamp::{known, scalar_empty}`
  (all via `super::`), plus the thread-locals
  `CURDIR_LINUX_NATIVE`, `DBF_USED`, `DECIMAL_LOCAL_PROFILE`,
  `MACRO_CONTEXT` and the AST/codegen types `CgLocal`, `Expr`,
  `Sig`, `Target`, `Ty`.
- Verbatim: reconstructing the arms from the dispatcher reproduces
  the original span with **0 lines different** (inverse check in
  `~/workspace/hr-gate72/move72.py`, before writing anything).

## Mechanical changes, all forced by the move

Each arm `Expr::Call(id,args) if <guard> => { ... }` becomes a
branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
if/else chain; the bodies stay byte-identical (12-space indent
kept). No guard was parenthesised, so no `unused_parens` tweak was
needed (unlike round 55), and every chain line is on its own line
with its own trailing newline (round-60 lesson). The chain and the
function are both closed (round-67 lesson: brace balance verified
on code lines only, comments and string literals excluded, before
compiling -- round-68 lesson).

## Incidents

- Harness, none touching the tree: a runtime restart killed the
  gate mid-run after 784 of 785 programs (only the slow
  `atokens_spec_adapted.prg` was still in flight); the before/after
  outputs already on disk were intact in the persistent workspace
  (round-64 lesson), the missing program was re-run for both sides,
  and the comparison loop then ran over the full 785. Separately,
  the re-launched after-run for atokens never started (its nohup
  died with the launching shell); relaunched detached with setsid
  and confirmed running before waiting.

## Assembler-identity gate: PASS, 785/785

Sample (`~/workspace/hr-gate72/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows + the 754 `tests/` `.prg` mentioning any of the 14
names as a word (case-insensitive) + t1523/t1534/t1711. `.s` byte
for byte, rc and stderr identical; `*.stdout` excluded (round-34
lesson); a `.s` absent on both sides counts as identical (round-56
lesson). **785 programs, 632 with `.s`, 0 differences**, in
`--instrument` mode. `atokens_spec_adapted.prg` is in the sample
and its 24,272,980-byte `.s` is identical on both sides --
pre-existing symmetric slowness, not a regression. Arms exercised
(name mentions in the sample / emitted markers in the after `.s`):
bit names 4-11 programs each (`bt`/`bts`/`btr` in 89 `.s`, `not
%rax` in 8, `and`/`or`/`xor (%rsp)` in 8), min 20 / max 22
(`.Lmm_` in 16 `.s`), empty 171 (`.Lempty_` in 19 `.s`),
procname 98 / procline 103 (`hbc_procname` in 73 `.s`,
`hbc_procline` in 95), hb_eol 72, hb_memcheck 341. The bitindex
Dyn-index path (`.Lbidxok`) has no sample program reaching it;
the arm's other paths are exercised and the move is verbatim.

Before binary `375f2755...` (post-round-71, same sha as the
round-71 after binary, confirming the tree intact), saved as
`~/workspace/hr-gate72/hbc-before`; after binary `77994c69...`.

## Verification (rustc 1.100.1)

- Build OK in 1m33s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions.
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes, "1.75 0.25 1.5"), compiled and run
  directly with the new binary (linked with `gcc -nostdlib`,
  since the emitted `.s` defines its own `_start`); t1523/t1534
  compile rc 0 in normal and `--instrument` modes.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r72/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. Record:
  `gen/linux-full-normal-r72/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 62 new notes +
47 new modules** (`git diff --stat` reads alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
32,301). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote is `fd228c1` ("Add runtime support files and d04
delete-with-index test"). It touches nothing in our patch. No
rebase done; the next push must rebase onto `fd228c1`, not
`69fc839`.

## Next candidates

The arms right after this run are `eval`, `pcount`,
`hb_pvalue`, and the following arms, then the big arms
(`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236, generic
`Call` 385, `Bin` 263), each with its own study, no forcing.
