# HBC split: the `valtype` Call arm of cg_expr_inner — round 78 (2026-12-08)

## What moved

The `valtype` giant of `cg_expr_inner` named in the round-77 handoff:
its single `Expr::Call` arm, old `hbc.rs` lines 16489–16819, **331
lines**, moved to a new module `src/cg_valtype.rs` (406 lines) as a
dispatcher: `pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "valtype")`) plus `pub(crate) fn
cg_valtype_builtin(_id, args, e, env, sigs, strs, out, target)` (the
moved arm, verbatim). The arm covers `ValType(x)` (hk88–hk92), a
one-character tag as a 1-byte string (rax=ptr, rdx=1): static types
classify at compile time; Dyn casillas at runtime (scalar casilla
{tag, payload} reads tag 0/1/2 as "N"/"U"/"C", hk92; child-array
casilla {ptr, len} reads ptr 0/nonzero as "U"/"A", hk90/hk91); index
arguments evaluate once, with their effects, before the walk (hk89);
borrows — never moves. It also carries the method-valtype early exit
(`method_valtype::active` / `emit`) and the two nested helpers
`vt_letter` and `vt_classify_scalar`, plus the full `match &args[0]`
walk: `Send`/`Call` Dyn paths, `atail`, user-call `Str`/`I64`/`Bool`
results, `INTERNAL_STOD` ("D"), literals, output calls, `asort`,
timestamp family, `dbf_result` Bool/I64/Dyn, `date`/`ctod`, `Var`
(all `Ty` cases incl. `Obj` nil-check and `Dyn`/`RefDyn` tag reads),
`Index` (Hash miss → bound error, `RefDyn`, `AView`, DArr/DArrS/
DArrDyn, DArrRef, DArrRef2, DArr2/DArr4, `Dyn` with the S4 shared-root
path), `Index2`, `Index3`, `Index4`.

`src/hbc.rs`: 31,236 → **30,907 lines** (−329 net: 331 lines out, 1
dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a single arm placed exactly where it stood (after
the `hb_isnumeric`/`hb_isarray` arm, before the `__defaultnil` arm):

```rust
Expr::Call(id, args) if cg_valtype::handles(id) => { cg_valtype::cg_valtype_builtin(id, args, e, env, sigs, strs, out, target); }
```

plus `mod cg_valtype;` next to `mod cg_bin_expr;`. No trailing
`unreachable!` arm is needed: the valtype arm was guarded, and the
match keeps its guardless trailing `Expr::Call(_, _)`
(round-75) arm, so exhaustivity is unchanged.

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15408–17640) is one `match e` with 123
  top-level arms. The `valtype` arm appears exactly once at top level
  (`~/workspace/hr-gate78/audit78.py`, stateful Rust scanner as in
  rounds 75–77), so one dispatch arm at its position preserves match
  order exactly. No guardless `Expr::Call` arm precedes it in the
  match, and no other dispatcher `handles` mentions "valtype".
- No `break`/`continue` in the span; brace balance 61/61. The 8
  `return`s are equivalent in the dispatcher: the match IS the last
  statement of `cg_expr_inner` (closes at old line 17639, function at
  17640, nothing after), so returning from the dispatcher ends the
  arm and returns from `cg_expr_inner` at the same point (round-74
  lesson). All 8 are plain statements, none inside a closure.
- The two nested `fn` items (`vt_letter`, `vt_classify_scalar`) move
  verbatim inside the dispatcher body (they take all state as
  parameters); the only other `vt_letter` in the tree (hbc.rs L11379)
  is an unrelated closure in another function.
- Free identifiers, all resolved via `super::`: fns
  `cg_aview_cell`, `cg_concat_drop`, `cg_dyn_stack_release`,
  `cg_expr`, `cg_f64_load`, `cg_hash_key`, `cg_sarr_root`, `cg_value`,
  `dbf_result`, `dyn_live_cg`, `expr_ty`, `fresh_lbl`, `is_sarr`
  (private fns of hbc.rs, visible to its child modules); modules
  `method_results`, `method_valtype`, `module_static`, `shared_local`,
  `timestamp` (whose `family`/`result`/`scalar_empty` are
  `pub(super)`, i.e. visible throughout hbc's subtree — precedent:
  cg_generic_call_builtins, cg_bit_misc_builtins, cg_pad_val_builtins
  already call them the same way); re-exports `INTERNAL_STOD`,
  `is_builtin`, `is_output_call`; thread-locals `CLASSES`, `CUR_FN`,
  `DECIMAL_LOCAL_PROFILE`, `ENUM_ARRBASE_USED`, `ENUM_VALUE_EMIT`,
  `MACRO_CONTEXT`, `THREADS`; struct `ValtypeScalarCopy` (its private
  `enter()` is visible to hbc's children, same module-privacy rule);
  types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim check (programmatic, in `~/workspace/hr-gate78/move78.py`
  before writing anything): reversing the dispatcher back to the
  match arm reproduces the original span, **0 lines differ**. The
  module's brace balance was verified ignoring braces inside comments
  and string literals (round-68 lesson): 63 pairs.

## Mechanical changes, all forced by the move

- (a) The guard moves into `handles(id: &str)` (round-71 afill
  shape): `is_builtin(id, "valtype")`. The dispatch arm sits exactly
  where the valtype arm stood, so guard order is unchanged.
- (b) The dispatcher takes the bindings with EXACTLY the types the
  match binds (`id: &String`, `args: &Vec<Expr>`), not `&str` /
  `&[Expr]`: the body uses `*id`, `id==INTERNAL_STOD`,
  `dbf_result(id)` and `&args[0]`, which only typecheck through the
  bound types (round-75 and round-76 lessons). With the exact bound
  types the body stays 100% verbatim.
- (c) The body uses bare `e` twice (`method_valtype::active(...,
  e)` and `method_valtype::emit(e, ...)`, old line 16491), so the
  dispatcher takes an extra `e: &Expr` parameter passed through from
  the arm (round-77 lesson); the body itself is untouched.
- (d) The body uses `id` 23 times, but every use is an inner
  `Expr::Call(id, ...)` binding of the nested `match &args[0]`,
  which shadows the parameter — so the parameter itself is unused
  and the first build raised warnings 9 → 10 (`unused variable:
  id`). Fixed idiomatically by renaming the parameter to `_id`
  (same signature, no extra line in the body; round-74 lesson). The
  dispatch call site still passes `id`.
- The `_scalar_copy` guard (`ValtypeScalarCopy::enter()`) drops at the
  end of the dispatcher or at any of the 8 early returns, exactly as
  it dropped at the end of the arm or at the returns from
  `cg_expr_inner` before the move.

The first build compiled but with the one extra warning above; after
the `_id` rename the build is clean at 9 warnings, no revert needed.

## Verification

- Build OK 1m29s, rustc 1.100.1, **9 warnings** (same as before).
  AFTER binary sha
  `2f97db51cef43cadc9490afd6182743ed8844fcc8afcd1df5e59ddcfa067f453`;
  BEFORE binary (round-77 tree) sha
  `39fcb85eda1a28d467130fc52ef271b96a1ad13689f67f7946ef9658ef56aafd`
  (== round 77's AFTER sha, as expected), saved at
  `~/workspace/hr-gate78/hbc-before` with gate inputs/outputs in the
  persistent workspace (round-64 lesson), not `/tmp`.
- `cargo test --release`: **142/142**.
- Assembler-identity gate (`~/workspace/hr-gate78/gate78.sh`,
  `--instrument` mode): **1862 programs, 1259 with `.s`, 0
  differences** (`.s` byte-identical, rc and stderr identical; a `.s`
  absent on both sides counts as identical, round-56 lesson). List =
  round-77 list (1788) + valtype clusters (74): `*valtype*` dirs and
  files (70+4), incl. comparison-valtype, float/integer/logical
  valtype, method-valtype, scalar/shared valtype, t409–t415, t480,
  t615, t1091/t1660, dynstr/valtype_refstr.
- Same gate in **normal** mode over the valtype cluster only (132
  programs: the 128 valtype-matching + hello/t1523/t1534/t1711;
  round-67 lesson): **132 programs, 105 with `.s`, 0 differences**.
- Valtype branches exercised in the gate (`.s` counts in
  `before-out-instrument`): timestamp/date branches (`.Lnot_ts` /
  `.Ldbfnotdate`) 93, class branch (`.Lvto`) 2, index bound-error
  walks (`call hbc_bound_error`) 418, classify-scalar (`cmp $6,
  %r10`) 98, hash branch (`call hbc_hget`) 73. The `Obj` branch was
  not in the list, so it was run separately over both binaries in
  both modes: `tests/module-static-objects/programs/borrowed_null`,
  `nil_dyn_boundary`, `nil_observable` — all identical (`.s`, rc,
  stderr), rc 0 throughout, `.Lvtobjnil` emitted in 4 of the 6 `.s`
  files (`~/workspace/hr-gate78/objbranch/`).
- `tools/audit_labels.py`: 0 collisions.
- hello byte-exact (50 bytes) and t1711 byte-exact ("1.75 0.25 1.5"),
  compiled and run directly with the new binary (linked with `gcc
  -nostdlib`, since the emitted `.s` defines its own `_start`); their
  `.s` are byte-identical before/after in both modes. (The hbc stdout
  `.out` files differ only in the embedded output path `before.s` vs
  `after.s` — round-34 lesson, not a difference.) t1523/t1534
  compile rc 0 in normal and `--instrument` modes, before and after.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r78/results.tsv`):
  1993 rows, all `pass=true` (1249 exact channels + 616 expected
  compile rejections + 127 legacy pos trims + 1 cli), 0 false.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard — not a regression, not touched. Record:
  `gen/linux-full-normal-r78/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 68 new notes +
53 new modules** (`git diff --stat` reads alignment noise as in
rounds 48–49 — the real figure is `hbc.rs` 52,081 (HEAD) ->
30,907). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote unchanged during this round: origin/main is still `ea61271`
(verified by `ls-remote`, "Exclude test evidence and scratch build
artifacts from version control", touches only `.gitignore`). No
rebase done; the next push must rebase onto `ea61271`, not `fd228c1`
(and not `69fc839`).

## Next candidates

Remaining giants of `cg_expr_inner`, each with its own separability
study, no forcing (line numbers unchanged by this round — both arms
sit before the valtype arm): `Expr::Send` (312 lines, L15582–15893)
and the `Call` dbf-result arm (236 lines, L15987–16222). After those,
the next largest arm is the `hb_isnumeric`/`hb_isarray` `Call` arm
(167 lines, L16322–16488).
