# HBC split: pin_params (parameter-type inference) — round 53 (2026-12-08)

## What moved

The whole `pin_params` cluster moved to a new module `src/pin_params.rs`
(1,337 lines): `pub(crate) fn pin_params` plus its 12 nested helpers
(`is_param`, `str_ret_builtin`, `str_evidence`, `f64_typed`,
`str_typed`, `date_typed`, `setpin`, `pin_dateish`, `pin_vars`, `walk`,
`walk_stmts`, `any_nil_ret`) and the local `ParamUse` struct. This is
the first move out of the codegen/checker giants named in the round-48
study (`pin_params` 1,295 lines); it is also the largest single-function
move so far, and the first one whose body is a whole nested-function
family rather than one function or one loop.

`src/hbc.rs`: 36,052 → **34,762 lines** (−1,290 net). `pin_params` is
called from one site (the per-function analysis loop), which needed no
edit: `hbc.rs` re-exports it with `pub(crate) use
pin_params::pin_params;`.

## Separability audit (before touching anything)

- The block (old `hbc.rs` lines 4940–6231, 1,295 lines) is one free
  function whose 12 helpers are nested `fn`s: they take no captures
  and call each other by unqualified name, so at module level they
  keep working unchanged. `ParamUse` (with its `#[derive(Clone,
  Default)]`) is a struct local to the `pin_params` body.
- Free identifiers, all resolved via `super::` (same pattern as
  SCOPES in round 44, AMP_STRINGS in round 34):
  - AST types: `Func`, `Sig`, `Ty`, `Expr`, `Stmt`, `BRet`.
  - Nine free fns of `hbc.rs`: `byref_param`,
    `enum_protocol_method`, `foreach_string_asc_evidence`,
    `receiver_pin_class`, `retyped_val_param`, `root_param`,
    `str_builtin_kinds`, `string_iterator_observer`, `ty_name`.
  - Three re-exported helpers: `is_builtin` (52 uses),
    `is_output_call` (1), `visit_stmts_ref` (2).
  - Six thread-locals, all staying in `hbc.rs`:
    `DECIMAL_LOCAL_PROFILE`, `DEFAULT_DYN`, `DEFAULT_ENABLED`,
    `MACRO_CONTEXT`, `METHOD_CLASS`, `THREAD_RUNTIME_NAMES`
    (`DEFAULT_DYN` is written here as well as read).
  - Eight sibling modules used qualified: `cell_len`,
    `expr_shape`, `method_arrays`, `method_results`,
    `method_valtype`, `optional_empty`, `shared_local`,
    `timestamp`.
  - Two constants the first build caught that the audit missed:
    `INTERNAL_CELL_INC` and `INTERNAL_MEMVAR_READ` (defined in
    `builtin_names.rs`, re-exported by `hbc.rs`). Added to the
    `use super::{...}` line; the build then passed with no other
    change. Lesson: an audit that only collects names defined in
    `hbc.rs` itself misses re-exported names — check the
    `pub(crate) use` lines too.
- No `crate::` or `std::` paths and no std collections in the
  region; no multi-line string literal spans the dedent range
  (checked programmatically before moving).

## Mechanical changes, all forced by the move

- The 12 nested helpers are dedented 4 spaces to module level
  (their bodies follow); the `ParamUse` struct + derive move out
  of the `pin_params` body to module level; `pin_params` itself is
  `pub(crate)` and re-exported from `hbc.rs`.
- The nested `tname` fn stays nested inside `setpin`, which is
  legal at module level too.
- Verbatim check (programmatic, against the pre-move block):
  1,290 lines, **0 differing lines**.

## Assembler-identity gate: PASS, 204/204

Sample: first 150 `pos2` + first 50 `neg` rows (the round-51
sample) + t1523/t1534/t1711. `pin_params` runs for every function
with parameters, so this sample exercises it broadly; the full
manifests below are the exhaustive check. `.s` byte-for-byte, rc
and stderr identical before/after (154 `.s` per side, 154×rc 0 /
50×rc 1); `stdout.txt` identical modulo the embedded output-dir
path (round-34 lesson). The "before" tree was reconstructed
mechanically in `~/workspace/hr-before-r53` (move reversed from
the saved pre-move block); its rebuilt binary sha256 is
`8f045803d7…`, exactly the post-round-52 binary — the
reconstruction is exact, so the gate compares against the true
pre-round tree.

## Incidents (honest)

- My first move script had a wrong relative index (170/171
  instead of 1170/1171) in a bounds assert; it failed before
  writing anything, so no file was touched, and the corrected
  script ran clean.
- A `tar` copy of the repo to the scratch dir failed on
  ownership (`Cannot change ownership to uid 0`) and the `&&`
  chain stopped, so the following `rm -f src/pin_params.rs`
  ran in the main repo instead of the scratch and deleted the
  just-created module file. Recovered byte-identically from the
  scratch copy (verbatim check 0 differing lines, same
  `INTERNAL_*` imports) and rebuilt clean. Lesson: never chain
  a destructive command after a fallible copy in the same line;
  use `cp -a`/`rsync` (which preserve nothing by default here)
  or check the copy's exit code first, and keep the new module
  file out of any `rm` aimed at the scratch.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m30s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- Full manifest `--instrument`: **1993/1993**, header
  `instrument true`, row-audited
  (`gen/linux-full-instrument-r53/`); hello, t1523, t1534, t1711
  `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`):
  **1992/1993**; only failure `t230_registry_guard`, the known
  instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r53/`).

## State of the accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 43 new notes
+ 29 new modules** (82 entries in `git status`). Remote still
`dfe1202` (DEL-1); no rebase, no merge. README and
`docs/BASELINE-2026-11-13.md` untouched. No commit, no push.

## Next candidates

The remaining giants from the round-48 study, arm by arm:
`cg_expr_inner` (5,789 lines), `type_expr` (4,331),
`cg_stmts` (3,458), `parse_stmts` (2,381), `check_stmts`
(2,258). Each needs its own arm study like this one; `walk`
(462 lines) inside `pin_params` is the shape of the work —
a big function is moved one separable arm at a time, never
forced.
