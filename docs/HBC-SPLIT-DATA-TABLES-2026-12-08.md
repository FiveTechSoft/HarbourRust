# HBC split: data tables RTL_HB_NAMES + OPERR_TABLE — round 49 (2026-12-08)

## What moved

The other pure-data family left out of round 48 (`asm_helpers.rs`): the two
static data tables in `src/hbc.rs`, moved verbatim to a new module
`src/data_tables.rs` (931 lines: 7-line header + 918 + 5):

- `RTL_HB_NAMES` (comment 4 lines + `const` 914 lines): sorted list of the
  `hb_` runtime function names from the libraries the oracle links by
  default (evidence/rtl_hb_names.sh). Used once, at the no-Main clash check
  (`binary_search` on the lowercased first-function name; the `n_hbrtl` /
  `n_hbrtlupper` rejections in `tests/nomain1/` exercise it).
- `OPERR_TABLE` (comment 3 lines + `const` 2 lines): `&[(u32, &str)]`
  mapping BASE/&lt;code&gt; operator argument errors to their operator text.
  Used once, in `operr_code_for_expr`.

Separability audit before moving: both are pure `const` data — zero free
variables, zero thread-locals, zero logic. The only use sites are inside
`hbc.rs` itself (no other `src/*.rs` file references either name), so the
move needed zero call-site edits: `pub(crate) const` in the new module,
re-exported from `hbc.rs` with one `pub(crate) use` line, plus `mod
data_tables;`. Verified programmatically that both blocks are byte-identical
to the committed HEAD versions modulo `pub(crate)`.

Not moved on purpose: `HBC_VERSION` (version, stays in `hbc.rs`) and the 4
`HROBJ_BLOB*` consts (`lf_str!`/`include_str!` based, live with that macro),
as in round 48.

## Size

- `src/hbc.rs`: 37,085 → **36,164 lines** (−921 net: 923 moved out, 2 added
  for `mod` + re-export). `git diff --stat` will read larger numbers than
  this because the two deletions are scattered; the ground truth is the line
  count above (HEAD: 52,081 → 36,164).
- New module `src/data_tables.rs` is the 25th new module of the split.

## Assembler-identity gate: PASS, 61/61

The "before" binary was rebuilt mechanically in a scratch copy
(`~/workspace/hr-before-r49`): the move reversed there (blocks re-appended
at the end of `hbc.rs`, `data_tables.rs` deleted). Its sha256 differs from
the post-round-48 binary, as in round 48, because the re-appended layout
changes embedded Rust source line numbers; behaviour is identical, which is
exactly what the gate checks. Sample (`/tmp/gate49.sh`,
`/tmp/gate49-list.txt`): first 30 `pos2` rows + all manifest rows with
"Argument error" (24, exercising OPERR_TABLE) + the 4 `tests/nomain1/`
hb-name programs (exercising RTL_HB_NAMES) + t1523/t1534/t1711. `.s`
byte-for-byte, rc and stderr identical before/after (59 `.s` per side; the
other 2 are the expected compile rejections `n_hbrtl` / `n_hbrtlupper`,
both rejected by name via the moved RTL_HB_NAMES table; `*.stdout`
excluded as in round 34 — it embeds the output dir path). `diff -r` exit 0,
empty.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK, **9 warnings** (unchanged).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- hello byte-exact (50 bytes, stderr empty) in `--instrument` and normal
  modes; t1711 byte-exact in `--instrument` mode; t1523/t1534 pass in both
  manifests.
- Full manifest `--instrument`: **1993/1993**, header `instrument true`,
  row audit 1993/1993 `pass true` (`gen/linux-full-instrument-r49/`).
- Full manifest normal (`--normal`, header `instrument false` verified):
  **1992/1993**; only failure `tests/t230_registry_guard.prg`, the known
  instrument-only guard — not a regression, not touched.

## State

Local only, no commit, no push. Remote still at `dfe1202` (DEL-1); no rebase
or merge, as instructed. README and `docs/BASELINE-2026-11-13.md` untouched.

Next candidates (from the round-48 study): the file-level declaration
branches of `parse()` (MEMVAR / REQUEST / EXTERNAL / STATIC) + the implicit
main body; a per-arm study of `pin_params` (1,295 lines); then the
codegen/checker giants arm by arm (`cg_expr_inner`, `type_expr`,
`cg_stmts`, `parse_stmts`, `check_stmts`).
