# HBC-SPLIT-CG-IIF-2026-12-09

Round 120 (2026-12-09): the `iif` arm of `cg_expr_inner` was
separable whole and moved to new `src/cg_iif.rs` (211 lines) as
dispatcher `handles` + `cg_iif_builtin`, same shape as rounds 54-119.

## The arm

Old `hbc.rs` lines 15720-15807 (88 lines, 1 arm, 1 name — the
round-119 note gave only the start line, L15720; the end was
re-measured here: the arm closes at L15807 with 8 spaces, L15806 at
12 spaces closes the if/else — the first audit pass ended the span
one line early and the brace count caught it). Single arm in
`cg_expr_inner` placed exactly where `iif` was (after the
`cg_dbf_result` dispatcher, before the `cg_hb_isstring` dispatcher);
`mod cg_iif;` after `mod cg_dbf_result;`.

- `iif(cond, a, b)` (oracle hk321): LAZY branch selection. The false
  side falls through, the true side sits behind the conditional jump;
  both leave the result on the same channel (rax/rdx, or xmm0/rdi
  when a side is F64 — an I64 side converts like the 63zd call
  boundary: cvtsi2sd, dec 0, provenance length).
- Dyn condition: tag 3 is the logical payload; anything else is the
  catchable type error (`cmp $3, %al`, `jne hbc_type_error`).
- Mixed scalar branches go through `cg_iif_tagged` (owned tagged
  cells, `.Liift`/`.Liife` labels, `fresh_lbl`).
- An F64 side converts the other side via the `f64side` closure
  (`cg_f64_load` or `cg_expr` + `cg_i64_f64_format`).
- Scalar sides go through the `scalar_side` closure: string literals
  intern like every other emitter; Dyn/Dyn sides clone a borrowed
  string (`cg_dyn_clone_if_str`); owned-string unification (63zf):
  a borrowed side is cloned on its own taken path
  (`call hbc_strcpy`), and an owned-variable side MOVES on its taken
  path (its frame slot is nulled so the epilogue does not free the
  buffer the result consumer already owns).
- A NIL/empty-array selection for an AView parameter takes the
  `optional_empty` early path (`optional_empty::active(e, env)` +
  `emit_select`, then `return`).

## Audit (~/workspace/hr-gate120/audit120.py, before touching anything)

- Single contiguous arm, match order preserved; `is_builtin(id,
  "iif")` hits exactly one top-level guard of `cg_expr_inner` (74
  arms, checked programmatically by the exact guard text). The other
  `is_builtin(id, "iif")` mentions in `hbc.rs` (L174
  `allow_mixed_iif`, L1208 `check_iif_out_rawdyn`, L5509, L7211,
  L7578, L14009, L14209 in `apply_moves`, L15136, L16897, L18494,
  L28428) are in other functions, not this match. No previous
  dispatcher's `handles` mentions the name (checked programmatically
  over every `src/*.rs`; the `iif` mention in `cg_asc_dyn.rs` is a
  comment about the arm's inner `if`, not a guard).
- TWO `return;` in the body (L15721 optional_empty early path, L15744
  iif_mixed branch); 0 `break` / 0 `continue` (word-boundary check on
  comment-stripped text, round-119 lesson). The returns are
  equivalent from the dispatcher because the `cg_expr_inner` match
  closes as the last statement of the function (match L16035, fn
  L16036) — the round-61 precedent (generic `val` arm), re-verified
  by move120.py from the function tail before writing anything.
- TWO closures in the body (`f64side`, `scalar_side`) — the first arm
  with closures in rounds 54-120. Both move verbatim: they capture
  only dispatcher parameters (`env`, `sigs`, `strs`, `target`) and
  body locals (`ta`, `tb`, `to_strown`); `out` is a closure parameter
  in both, never a capture. Nothing reaches outside the moved body.
- Braces 31/31 in the body; body indent histogram {12: 20, 16: 24,
  20: 30, 24: 9, 28: 2, 32: 1}, dedent 8.
- The body uses `id` 0 times → dispatcher WITHOUT `id`, `handles` in
  the plain one-parameter form (round-115 precedent). The body uses
  bare `e` once (`optional_empty::active(e, env)`), so the
  dispatcher takes an extra `e: &Expr` parameter — the `cg_valtype`
  precedent. All other parameters used, no `_` prefix; `args` keeps
  `&Vec<Expr>`.
- Free vars only via `super::` (`cg_cond_jump`,
  `cg_dyn_clone_if_str`, `cg_expr`, `cg_f64_load`,
  `cg_i64_f64_format`, `cg_iif_tagged`, `dyn_expr_owned`, `expr_ty`,
  `fresh_lbl`, `iif_mixed`, and the `optional_empty` MODULE —
  precedent: `cg_array_builtins` imports the `module_static` module
  the same way).
- Verbatim: 0 lines different (inverse check in move120.py, before
  writing anything).

## Reachability

`type_expr` at `hbc.rs` L7211 admits `iif` with exactly 3 arguments;
the condition must type Bool or Dyn (a Dyn NIL condition stays the
static rejection, oracle t994); branches unify when identical
scalars, F64 absorbs an I64 side, Str|StrOwn unify to StrOwn (63zf),
NIL arms use the Dyn pair, and a mixed result is admitted only
through `iif_mixed` at a supported use site (MIXED_IIF_OK: last item
of an output statement, assignment/initializer of a dynamic
variable, return) — otherwise the named error "branches must share a
scalar type". The `optional_empty::selected` shape
(`iif(p == NIL, {}, p)`) is admitted as Ty::AView when the parameter
is registered. `expr_ty` returns the unified type.

## Coverage (before binary, before the move, both modes: PASS)

`~/workspace/hr-gate120/probes/`, `covcheck120.py`,
`cov-before/` — re-verified identical on the after binary
(`cov-after/` byte-identical to `cov-before/`, including the `.run`
files). One probe per dimension, classified by markers INSIDE the
arm segment (from the jump to `.Liift{k}` through `.Liife{k}:`):

- Bool cond: `LOCAL c := .T.`, `iif(c, 1, 2)` → `1`, `iif(.F., 1, 2)`
  → `2` (scalar, no Dyn-cond check, no tagged emission).
- Dyn cond: `PRIVATE c := .T.`, `iif(c, 10, 20)` → `10`
  (`cmp $3, %al` + `jne hbc_type_error` in the segment).
- Dyn-bad-tag: `PRIVATE n := 42`, `iif(n, 1, 2)` → `Type error` in
  runtime, rc 1.
- Mixed: `iif(c, 1, "x")` → `1` / `x` (tagged cells, `imul $9` in
  the segment).
- F64: `iif(.T., 1.5, 2)` → `1.5`, `iif(.F., 1.5, 2)` → `2`,
  `iif(.T., 2, 1.5)` → `2` (`cvtsi2sd` in the segment).
- StrOwn temp: `iif(.T., "a"+"b", s1)` → `ab` (`call hbc_strcpy`
  in the segment); Var/Var and literal/Var sites have no strcpy
  (both sides Str, `to_strown` false).
- StrOwn var move: `LOCAL t := "a"+"b"`, `iif(.T., t, s1)` → `ab`
  (strcpy AND `movq $0, -off(%rbp)` move-null in the segment; a
  second use of `t` is a compile error, "use of moved value `t`").
- Dyn/Dyn vars: `PRIVATE a := "hi", b := "yo"`, `iif(.T., a, b)` →
  `hi` (mixed via `cg_iif_tagged`, `.Liifscalar` in the segment);
  same shape with an untyped procedure parameter `x`.
- Scalar Dyn/Dyn clone: `iif(n != NIL, QOut("not NIL"), NIL)` →
  `NIL` (`call hbc_float_clone` in the segment — the nil_arm
  admission; the checker rejects Dyn/Dyn with non-Var sides,
  "branches must share a scalar type", e.g. a hash-index side).
- Nil arm: `iif(.F., NIL, 7)` → `7`, `iif(.T., NIL, 7)` → `NIL`
  (mixed, `imul $9`).
- optional_empty: `tests/array-alias-a/exception.prg` and
  `memory.prg`, the `iif(p == NIL,{},p)` shape → `.Lmutopt` in the
  `.s` in both modes.
- Negative control: `iif(42, 1, 2)` rejected at compile time with
  "`iif` condition must be logical".
- Plus the existing fixtures `c2-iif` (1 site), `t982` (4 sites),
  `atsay5/t_m3`, `atsay5/t_m5` (1 site each), all compiling with an
  iif arm in the `.s` in both modes.

Corrections against the `.s`:

- Global marker counts are useless here — the `?` output path also
  emits `cvtsi2sd`, `hbc_strcpy` and `movq $0`, so markers are
  counted ONLY inside the arm segment (round-118 lesson). The first
  covcheck pass used global counts and looked right only by luck on
  some probes.
- Dyn-side mixed arms have NO `imul $9` — `cg_iif_tagged`'s Dyn path
  uses the scalar check (`cmpb $5, %al` + `.Liifscalar`), not
  `cg_data_value`, so the Dyn/Dyn mixed marker is `.Liifscalar`
  (the first covcheck run flagged dyndyn/dynparam on this).
- `tests/fd1/builtins-probe/iif.prg` is NOT coverage: it is rejected
  before reaching iif (`{ 1 => 2 }`, "hash keys are strings in this
  increment"); it stays in the gate, rejected identically on both
  sides.
- The first ownedvar probe used `t` twice and was rejected at
  compile time ("use of moved value `t`") — that rejection itself
  confirms `t` is StrOwn; the probe uses `t` once.

## Assembler gate: PASS, 147/147 in both modes

`~/workspace/hr-gate120/gate120.sh` (4 workers, inputs and outputs in
the persistent workspace): 30 first `pos2` + all 102 `.prg` files
mentioning `iif(` + array-alias-a fixtures + c2-iif/t982/t_m3/t_m5 +
12 probes + t1523/t1534/t1711. `.s` byte for byte, rc and stderr
identical (104 `.s` per side in each mode; the other 43 are expected
compile rejections; `*.stdout` excluded as in round 34). Before
binary `9df3e87b…` (post-round-119), after `decae6ba…`.

## Verification (rustc 1.100.1)

- Build OK 1m41s, **9 warnings**, 0 errors (`build120.log`).
- `cargo test --release`: **142/142** (`cargotest120.log`).
- `tools/audit_labels.py`: **0 collisions** (533 templates, 1548
  occurrences) (`audit120.log`). The +2 occurrences vs rounds
  107-119 (1546) are the `.Liift{k}` / `.Liife{k}:` mentions in the
  new module's header comment — the audit counts comment text too;
  no new template, no collision.
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in normal and `--instrument` modes
  (`bytecheck120.sh`, `bytecheck120.log`). The 4 `.out` diffs are
  only the embedded before/after `.s` path, round-34 lesson,
  verified normalizing (`.s`, `.err`, `.rc` and execution output
  identical).
- Instrument manifest **1993/1993**, header `instrument true`,
  row-audited: 1993 data rows in `results.tsv`, all `pass=true`
  (`gen/linux-full-instrument-r120/`).
- Normal manifest **1992/1993**, header `instrument false`,
  row-audited: **1993 data rows counted** (round-115 lesson: count
  the rows before affirming the figure); only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only
  guard (`gen/linux-full-normal-r120/`; the runner exits 1 for that
  single expected failure).
- hello, t1523, t1534, t1711: `exact channels` in both manifests.
- Remote verified at the start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push.

## State

- `hbc.rs` 29,632 → **29,546 lines** (-86 net: 88-line arm →
  one-liner + `mod` line).
- Accumulated unpushed patch: 10 modified files + 110 new notes +
  95 new modules; `git diff --stat` reads insertions/deletions in
  the thousands, diff-alignment noise as in rounds 48-49 — the real
  figure is `hbc.rs` 52,081 (HEAD) → 29,546 lines.
- README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate

The `iif` arm was the first of the 13 remaining inline `Call` arms
listed in round 119. The next ones in match order, lines as of this
round's tree: `__defaultnil`/`hb_default` (L15725, one-liner,
`cg_default_setter`), `hb_defaultvalue` (L15726, one-liner,
`cg_default_value`), `abs` Dyn (L15727), `min`/`max` Dyn (L15730),
`str` Dyn (L15733), `str` f64 (L15736), `hb_ntos` F64 (L15739),
`hb_ntos` Dyn (L15745), `str`/`hb_ntos` (L15749), `errorlevel`
(L15781), `descend` (L15794) and `hbc_main_arg` (L15843) — plus the
non-`Call` tail arms (`DArrNew`, …). Each with its own study, no
forcing. The two one-liners (`__defaultnil`/`hb_default`,
`hb_defaultvalue`) look like the cheapest next step, but verify
their guards and coverage first — a one-liner can still hide a
shared helper worth keeping in place.
