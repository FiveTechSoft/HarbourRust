# HarbourRust round 14 — pilot split of src/hbc.rs: float-literal helpers to src/float_lit.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round.

## What moved and why

`src/hbc.rs` is 52,081 lines and the largest maintainability risk in the
repo. The pilot moved the smallest self-contained chunk that could leave
without changing behaviour:

- `src/float_lit.rs` (new, 96 lines): `P10` (exact powers-of-ten table),
  `harbour_parse_f64` (clean-room float-literal parse, oracles hk278–hk289)
  and `float_literal_width`, with their comments verbatim. All three are
  pure: their only dependency is each other, no `Expr`, no `Ty`, no
  compiler-global state.
- `src/hbc.rs`: 52,081 → 51,994 lines. Added `mod float_lit;` and qualified
  the 8 call sites as `float_lit::harbour_parse_f64` / `float_lit::float_literal_width`
  (repo convention, as in `timestamp::`, `cell_len::`).

Deliberately NOT moved: `f64_const` and the `F64_CONSTS` thread-local.
The table is also cleared (once per compilation unit) and read (rodata
emission) at sites in `hbc.rs`, so moving it would have widened the
surface for no benefit. A future round can move it together with its
emission site if that ever becomes self-contained.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target) compared byte-for-byte with `diff -r`
for a 63-program sample: the first 30 non-AFill `pos2` manifest rows,
all `pos2` float/decimal rows (t725–t756, t768, t798, t805, t851, t983,
t999, t1367, t1399, t1681, …), plus t1523, t1534 and t1711.
Result: 63/63 identical, 0 failures to compile.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK, 9 warnings (unchanged from rounds 8–13).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; compiled binary byte-identical to before.
- `t1711`: 41 bytes, byte-exact; compiled binary byte-identical to before.
- Full manifest, `--instrument` mode: **1993/1993** (`gen/linux-full-instrument-r14`).
- Full manifest, normal mode: **1992/1993** (`gen/linux-full-normal-r14`),
  sole failure t230, which is pre-existing and expected — see below.

## t230 in normal mode is not a regression

`t230_registry_guard.prg` is an instrument-only guard: it overflows the
instrument registry (>16384 live allocations) and its manifest row
expects the `Out of memory / Callstack: … at main (…:8)` text. In normal
mode there is no registry, so the program runs to completion and prints
`     17000` with exit 0. A compiler rebuilt from the pre-move tree
(reverse-applied the split in a scratch copy, same 9 warnings) does
exactly the same in normal mode. Note the earlier `gen/linux-full-r8`
record is also an instrument run (its header says `instrument true`),
so there is no earlier 1993/1993 normal-mode run to regress from; the
normal-mode ceiling with this row as written is 1992/1993. The row would
need an instrument-only kind (or a normal-mode expectation) to make a
normal run green — left alone in this round.

## Method (for the next split)

1. Pick a cluster whose free variables are only each other / std.
   Check with `grep` over the whole `src/` tree, not just `hbc.rs`.
2. Snapshot `.s` for a sample weighted toward the moved code's users
   (here: float programs) plus the usual identity anchors
   (hello, t1523/t1534, t1711) BEFORE touching anything.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- `fold_num_bin` + `num_lit` + `inkey_literal_ms` (numeric constant
  folding; depends only on `Expr` + `harbour_parse_f64`, now importable
  from `float_lit`).
- `block_bool_tail` / `bret_name` / `block_body_kind` (tiny, `BRet`-only).
- The `Tok` enum + `tokenize` is large (~380 lines) and a later, riskier
  step; do it only with the same byte-identity gate.
