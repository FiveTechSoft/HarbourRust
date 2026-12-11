# HBC split: the two `BlockLit` arms of `cg_expr_inner` — round 146 (2026-12-09)

The two adjacent `Expr::BlockLit` arms of `cg_expr_inner` moved
whole to new `src/cg_blocklit.rs` (128 lines) as two dispatch arms
at the position where they stood, same method as rounds 14-145.
`hbc.rs` 29,365 -> 29,342 lines (-23 net: 27-line span -> 2
dispatch lines + 1 catch-all + 1 `mod` line). The two arms were
NOT collapsed into one dispatcher (round-144 precedent):
collapsing would restructure the guard into an if/else and break
the purely-verbatim inverse check.

## What moved

Pre-move spans L15724-L15746 (guarded CLOSURE-1, 23 lines) and
L15747-L15750 (plain, 4 lines), immediately after the HashLit
unreachable, before the Call / cg_eval_pcount_builtins dispatch
arm:

- `Expr::BlockLit(id, _, _) if ESCAPE_BLOCKS.with(|set|set.borrow().contains(id)) && BLOCK_CAPTURES.with(|m|m.borrow().get(id).map_or(false,|v|!v.is_empty())) => {` —
  CLOSURE-1: a heap environment {code, S, slots}; the value is
  the object pointer with bit 0 set. Slot offsets mirror the
  owner's frame relative to r10 = base+16+S, so the block
  prologue reads them unchanged. Strings are copied; the object
  is never freed (program lifetime).
- `Expr::BlockLit(id, _, _) => {` — the block's value is its
  code pointer (8 bytes, Copy): one `lea hbc_blk_{id}(%rip),
  %rax`.

Post-splice (verified by re-reading the written file, round-125
lesson): dispatch arm 1 (guarded) L15725, dispatch arm 2 (plain)
L15726, catch-all L15727, next arm (Call / cg_eval_pcount_builtins
dispatch) L15728; `mod cg_blocklit;` at L126, after
`mod cg_darrnew;`.

## Separability audit (before touching anything; audit146.py)

- Both arms are single contiguous runs; the guarded pattern hits
  exactly once inside the cg_expr_inner span, the plain pattern
  exactly once, the plain arm starting on the line after the
  guarded arm ends.
- Braces 18/18 (guarded: 1 arm open + 1 comment `{}` pair +
  1 for + 3 format `{}` + 1 for + 1 if + 5 format `{}` + 1 else
  + 4 format `{}`; round-139 lesson: format-string braces
  count) and 2/2 (plain: 1 arm open + 1 format `{}`). The
  script's counts, not estimates, are the authority.
- 0 `return` / 0 `break` / 0 `continue` (word-boundary regex,
  round-119 lesson); the match closes as the last statement of
  cg_expr_inner.
- The arms DO contain closures (round-120 lesson), all
  single-line, all capturing only dispatcher parameters or body
  locals, so they move verbatim: guard `|set|` free
  {BLOCK_CAPTURES, id}, `|m|` free {id}, `|v|` free {}; body
  `|m|` free {id}, `|x|` free {cname} (loop var, body local),
  `|(o, _)|` free {}. The audit checks this mechanically:
  every identifier a closure uses that is not a method/field
  name and not a parameter bound anywhere on the same line
  (the guard line holds three nested closures, so a later
  closure's parameters are not a capture of an earlier one)
  must be a dispatcher parameter (`id`), a body local, or
  `env`/`out`/`Ty`/a thread-local.
- Guarded body uses `id` 2, `env` 1, `out` 4, `Ty` 2; plain body
  uses `id` 1, `out` 1; neither uses `sigs` / `strs` / `target` /
  `args` / whole `e`.
- Free names beyond the parameters: `ESCAPE_BLOCKS`,
  `BLOCK_CAPTURES` — thread-locals imported by name via
  `use super::{...}` (precedent cg_array_builtins.rs:45 imports
  BLOCK_CAPTURES the same way) — and `Ty` (round-126 lesson:
  the body compares against `Ty::Str`, so `Ty` must be in the
  use list). `CgLocal` types the `env` parameter.
- No cg_* module holds either moved arm (exact pattern text).
  Other `Expr::BlockLit` hits in hbc.rs are in DIFFERENT
  functions (round-142 lesson); cg_array_builtins.rs has an
  `if let Some(Expr::BlockLit(id,..))` for the ASort callback
  and a `match &args[3] { Expr::BlockLit(bid, _, _) => *bid }`
  id extractor, neither of which is a cg_expr_inner arm.
- Markers: `lea hbc_blk_` with `%rcx` occurs once in src/*.rs
  (the closure arm), with `%rax` once (the plain arm), with
  `%r8` once (ASort, cg_array_builtins.rs:115). `or $1, %rax`
  occurs 4 times in src/*.rs, so it is NOT arm-specific — the
  closure marker is the lea %rcx line.

## Forced deviations

- The guarded dispatch arm needs NO catch-all of its own — the
  plain arm that follows immediately covers the variant
  (round-140 LNot precedent). The plain dispatch arm carries
  `if cg_blocklit::handles()` (always true), guards do not count
  for exhaustivity (E0004, round-137 lesson), and no later arm
  matches BlockLit, so a catch-all `Expr::BlockLit(_, _, _) =>
  unreachable!("blocklit handled by cg_blocklit"),` follows it
  (DArrNew shape, round 145). Really unreachable: handles() is
  always true and comes first.
- `handles_closure(id: &usize)` reproduces the guard verbatim;
  `id` binds as `&usize` by match ergonomics, so
  `.contains(id)` / `.get(id)` / `format!("{}", id)` typecheck
  unchanged.

## Coverage (before and after; covcheck146.py, FAILURES: 0)

Probes in `~/workspace/hr-gate146/probes/`, all mode-stable on
the before binary (probe146.py), markers `lea hbc_blk_N(%rip),
%rcx` (closure) / `%rax` (plain):

- blocklit_plain_local (`LOCAL f := {|c| Len(c)}` + Eval):
  plain=1, closure=0, "4 0\n".
- blocklit_plain_assign (`LOCAL cb`, `cb := {|| 99}` + Eval):
  plain=1, closure=0, "99\n".
- blocklit_plain_direct (`Eval({|| 99})`): plain=1, closure=0,
  "99\n" — the direct literal does NOT inline away the lea.
- blocklit_closure_factory (`Mk(nK) RETURN {|| nK * 2 }` + Eval):
  closure=1, plain=0, "8\n".
- blocklit_closure_str (`Greet(cName) RETURN {|| Len(cName)*10 }`):
  closure=1, plain=0, "30\n" (Str-copy path).
- blocklit_closure_two (two AddTo instances): closure=1 (one
  literal, one lea), plain=0, "35 105\n".
- blocklit_factory_nocap (`MakeConst() RETURN {|| 97 }`):
  closure=0, plain=1, "97\n" — the guard is false when the
  capture list is empty.
- blocklit_value_neg (`? {|| 99}`): compile rc=1, "cannot print
  a codeblock in this increment", both modes.

Neighbor regression: the 6 round-145 DArrNew probes (sequences
1/2/1/1/0/0, outputs as in round 145) and the closure1 (6/6),
closure2 (6/6), blockret1 (2/2) and dyndisp (ALL GREEN) fixture
check.sh scripts, all on both binaries. cov-before/ and
cov-after/ byte-identical, excluding .exe/.bin per the round-129
lesson.

## Verification

- Build OK 1m27s rustc 1.100.1, 9 warnings
  (build146-after.log; before binary sha 010e2bae…).
- `cargo test --release` 142/142 (cargotest146.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both modes
  (bytecheck146.log). Harness slip, not a code change: the first
  bytecheck run reported DIFF everywhere because the script was
  run from outside the repo root, so hbc never produced the .exe
  files (relative `tests/...` paths); re-run from the repo root,
  all four green.
- Assembler gate 189/189 PASS in both modes (gate146.sh;
  162 with .s per side in each mode; the other 27 are the
  expected compile rejections): the 148 programs of round 145
  + the 8 new BlockLit probes + closure1 cl1-cl4, closure2
  ev1-ev4, blockret1 br1-br2 + block manifest rows (t33, t444,
  t445, t818, t830, t842, t848, t150, t151, t156, t1385, t1386,
  t1412, t870, t872, t446, t447, t621, t921, t936, t160, t162)
  + asort-block/programs/asort_block.prg.
- Instrument manifest 1993/1993 (header instrument true; 1993
  rows, all pass=true; manifest-instrument.log,
  gen/linux-full-instrument-r146/results.tsv).
- Normal manifest 1992/1993 (header instrument false; 1993 rows;
  only FAIL t230_registry_guard; manifest-normal.log,
  gen/linux-full-normal-r146/results.tsv).
- Remote verified at start and end: 920a742, no changes; no
  rebase or merge. No commit, no push. Gate inputs and before
  binary in `~/workspace/hr-gate146/`. Accumulated unpushed
  patch: 10 modified files + 136 new notes + 121 new modules;
  real figure hbc.rs 52,081 (HEAD) -> 29,342 lines.

Next candidate: the `Seq` (L15486), `Set` (L15519), `SelfObj`
(L15598) and `SelfGet` (L15602) arms that remain inline at the
top of cg_expr_inner — each with its own study, no forcing.
