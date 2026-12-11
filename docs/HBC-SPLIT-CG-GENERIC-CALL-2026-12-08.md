# HBC split: generic `Call` arm of cg_expr_inner (round 75, 2026-12-08)

The generic `Call` arm of `cg_expr_inner` -- the catch-all for
ordinary calls -- WAS separable whole and moved to a new module
`src/cg_generic_call_builtins.rs` (461 lines) as dispatcher
`handles` + `cg_generic_call_builtin`, same shape as rounds 54-74.
One dispatch arm in `cg_expr_inner` placed exactly where it stood.
`hbc.rs`: **32,201 -> 31,819 lines** (-382 net: -385 arm + 1
dispatch line + 1 exhaustivity arm + 1 mod line).

## What moved

Old `hbc.rs` lines 17621-18005 (385 lines, 1 arm, no guard), the
last `Expr::Call` arm of the match (after it only `ArrLit`
(unreachable), `IdxCompound`, `Index`/`Index2`/`Index3`/`Index4`
and `Bin` remain), right after the round-74 INTERNAL_CELL_INC arm.
Three sub-paths inside, moving together:

- EXTERNAL bridge first (`cg_ext_call` decides and emits).
- Class instantiation (`class_find`: lazy child-first INIT template
  copy + owned-string clones, fresh reference, refc 1).
- Ordinary call: signature lookup (`psig`/`pborrowed`/`pcopied`),
  argument evaluation LEFT TO RIGHT into 16-byte slots (AView,
  `@`-ByRef, borrowed, Dyn/F64/I64/Bool/Str/Obj/Dyn-tag conversions,
  static-array materialisation, `moved_nulls`/`dd_checks`/`b2guards`
  deferred effects), omitted-trailing-parameter NIL padding, the
  defaulted-Dyn runtime screen, then the call itself (virtual send
  via the taken `DISPATCH_SLOT`, else `call hbc_fn_<lbl>` with the
  byref-mask label variant and the `PCOUNT_FUNCTIONS` `r11` count),
  and the stack restore.

## Separability audit (before touching anything)

- Run is a single contiguous arm, so one dispatch arm placed
  exactly where it stood preserves match order exactly.
  `handles` returns `true`: the arm is the catch-all, reached only
  after every other `Call` arm failed to match, so the predicate is
  unconditionally true *in this position* -- positional, not a
  property of the id; the dispatcher must stay exactly where the
  arm stood (checked by program over the 116 top-level arms;
  `~/workspace/hr-gate75/audit75.py`).
- No `return`/`break` in the span; the `continue`s are all inside
  the argument-evaluation `for` loop, which moves whole with the
  loop. No use of bare `e`: everything flows through the dispatcher
  parameters (`id`, `args`, `env`, `sigs`, `strs`, `out`, `target`).
- Free identifiers all resolve via `super::`: fns
  `aview_scratch`, `cg_aview_cell`, `cg_aview_whole`,
  `cg_dyn_clone_if_str`, `cg_dyn_stack_release`, `cg_expr`,
  `cg_ext_call`, `cg_f64_load`, `cg_i64_f64_format`, `cg_i64_tagged`,
  `cg_value`, `class_find`, `dyn_expr_owned`, `expr_ty`, `fresh_lbl`,
  `nullable_objs`, `obj_fresh`, `param_mutated`,
  `valtype_scalar_copy`; thread-locals `CLASSES`, `DEFAULT_DYN`,
  `DISPATCH_SLOT`, `PCOUNT_FUNCTIONS`, `TRACE_LINE`; modules
  `cell_len`, `method_arrays`, `method_results`, `module_static`,
  `optional_empty`, `timestamp`, `vas`; types `CgLocal`, `Expr`,
  `Sig`, `Target`, `Ty`. One exception: `process::exit` needs its
  own `use std::process;` -- hbc.rs imports it privately (line
  115), so it is not reachable via `super::`.
- Belt and braces: the match IS the last statement of
  `cg_expr_inner` (closes at old line 18604, function at 18605).
- Verbatim: reconstructing the arm from the dispatcher reproduces
  the original span with **0 lines different** (inverse check in
  `~/workspace/hr-gate75/move75.py`, before writing anything);
  brace balance 100 pairs (stateful scanner ignoring comments and
  string literals, round-68 lesson).

## Why whole-arm, not split by callee type

The three sub-paths share locals (`dslot`,
`psig`/`pborrowed`/`pcopied`, `moved_nulls`, `dd_checks`,
`b2guards`, `total`) that cannot cross the fixed dispatcher
signature, and the argument loop feeds the emission; `cg_ext_call`
decides AND emits, so no pure id predicate re-expresses its branch
without duplicating logic. The whole arm is the clean separable
unit; the class branch alone (12 lines) was not worth a second
coordinated edit.

## Two forced deviations, found by the first build

The first move (verbatim body, `id: &str`, guarded dispatch arm
only) failed to compile with 3 errors, so the move was reverted
(`~/workspace/hr-gate75/revert75.py`) and re-run with the fixes;
the revert was verified end-to-end (rebuild of the restored tree
reproduced the round-74 after binary sha `34957e69...` exactly,
so the tree was provably intact before the second attempt):

- (a) E0004 non-exhaustive patterns: the moved arm was the match's
  ONLY guardless `Call` arm, so guarding it made the match
  non-exhaustive (guards do not count towards exhaustivity). A
  trailing guardless arm `Expr::Call(_, _) =>
  unreachable!("generic call handled by cg_generic_call_builtins")`
  right after the dispatcher restores exhaustivity; it can only
  fire if `handles` ever returned false, which it cannot (literal
  `true`). This is the first guardless arm moved in rounds 14-75;
  every earlier moved arm already had a guard.
- (b) E0308 mismatched types (x2): in the match `id` binds as
  `&String`, and the body clones it into owned `String`s (the
  `DEFAULT_DYN` key and the `call_lbl` else branch), so `&str`
  would have forced two `to_string()` edits inside the moved body.
  The dispatcher therefore takes `id: &String`, not `&str`; the
  body stays 100% verbatim. (`handles` still takes `&str` -- it
  ignores its argument.)

## Assembler-identity gate: PASS, 831/831

Sample (`~/workspace/hr-gate75/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows (same set as round 74) + t1523/t1534/t1711 + all 157
`.prg` in `tests/classes/programs/` + `tests/pcount/`,
`tests/chain-send-linux/`, `tests/atokens-func/programs/`,
`tests/dyn-heap/programs/` and top-level dyn-heap programs
(incl. the two `EXTERNAL` programs) + byref/aview/pcount
`t`-files + a systematic sweep (every 3rd `tests/t*.prg`).
`.s` byte for byte, rc and stderr identical; `*.stdout` excluded
(round-34 lesson); a `.s` absent on both sides counts as identical
(round-56 lesson). **831 programs, 559 with `.s`, 0 differences**,
in `--instrument` mode. rc identical both sides (559 rc 0, 272 rc 1
expected rejections, **0 rc 127**). Before binary `34957e69...`
(the round-74 after binary = the exact pre-move tree), saved as
`~/workspace/hr-gate75/hbc-before`; after binary `7b51ee15...`.
Arm exercised in the emitted code: `call hbc_fn_` in all 559
`.s` (957 calls), `hrobj_new` (class path) in 100 `.s`,
`hbc_aux_push` (B2 guard path) in 3 `.s`.
`tests/atokens-bb/programs/atokens_spec_adapted.prg` ran
separately (pre-existing symmetric slowness, ~5 min a side):
`.s` of 24,272,980 bytes identical both sides, rc 0, stderr
identical.

## Verification (rustc 1.100.1)

- Build OK in 1m29s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions.
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes, "1.75 0.25 1.5"), compiled and run
  directly with the new binary (linked with `gcc -nostdlib`,
  since the emitted `.s` defines its own `_start`); their `.s`
  are byte-identical before/after in both modes. (The hbc stdout
  `.out` files differ only in the embedded output path
  `before.s` vs `after.s` -- round-34 lesson, not a difference.)
  t1523/t1534 compile rc 0 in normal and `--instrument` modes.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r75/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. Record:
  `gen/linux-full-normal-r75/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 65 new notes +
50 new modules** (`git diff --stat` reads alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
31,819). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote unchanged during this round: origin/main is still `ea61271`
("Exclude test evidence and scratch build artifacts from version
control", touches only `.gitignore`). No rebase done; the next push
must rebase onto `ea61271`, not `fd228c1` (and not `69fc839`).

## Next candidates

Next in match order after the generic arm is the Index family
(`IdxCompound` 48, `Index` 143, `Index2` 59, `Index3` 42,
`Index4` 49 lines, pre-round-75 numbering) -- a coherent family
run, then the remaining giants, each with its own study, no
forcing: `Expr::Send` (312), `valtype` (331), `Call` dbf-result
(236), `Bin` (263).
