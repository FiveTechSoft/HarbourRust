# hbc.rs split, round 48: emitted helper-text blobs -> src/asm_helpers.rs (2026-12-08)

## Study: what was left in hbc.rs (49,777 lines at the start of this round)

Top-level size map (distance to the next top-level item):

| Item | Lines | Kind |
|---|---|---|
| `cg_expr_inner` | 5,789 | codegen, the giant |
| `type_expr` | 4,331 | type checker |
| `HASH_HELPERS` | 4,060 | emitted asm text |
| `cg_stmts` | 3,458 | codegen |
| `WIN_HELPERS` | 2,392 | emitted asm text |
| `parse_stmts` | 2,381 | parser |
| `check_stmts` | 2,258 | checker |
| `real_main` | 1,350 | entry |
| `pin_params` | 1,295 | analysis |
| `RTL_HB_NAMES` | 916 | name table (data, not emitted text) |
| `F64_HELPER` | 806 | emitted asm text |
| `DATE_PORT_HELPERS` | 731 | emitted asm text |
| `cg_cond_jump` | 620 | codegen |
| `cg_print_items` | 495 | codegen |
| `apply_moves` | 407 | analysis |
| `cg_func` | 358 | codegen |
| `parse` | 333 | parser entry (dispatch + implicit main + file-level decl branches) |
| `SARR_HELPERS` | 329 | emitted asm text |
| `expr_ty` | 328 | type query |

Plus a long tail of smaller `const NAME: &str` blobs (thread/mutex, macro,
main-arg, arena, date/time, atokens, asort, descend, seconds, curdir, ...).

Prioritisation: the emitted-text family is the most separable chunk in the
file — pure data, zero free variables, zero thread-locals, zero logic — and
also the largest single family (~12.6k lines). The giant code functions
(`cg_expr_inner`, `type_expr`, `cg_stmts`, `parse_stmts`, `check_stmts`,
`pin_params`) need per-arm separability studies of their own; none of them
was attempted here. `parse()`'s remainder (file-level MEMVAR / REQUEST /
EXTERNAL / STATIC branches + implicit main body) is the next parser
candidate, and `RTL_HB_NAMES` + `OPERR_TABLE` are a separate data-table
candidate.

## What moved

All 53 top-level literal `const NAME: &str` blobs (12,694 lines including
their contiguous `//` header comment blocks) moved verbatim to a new module
`src/asm_helpers.rs` (12,759 lines: header comment + blocks + blank
separators), as `pub(crate) const`, re-exported from `hbc.rs` with one
`pub(crate) use asm_helpers::{...};` line, so every use site — including
`use super::*` in sibling modules such as `method_results.rs` — keeps
working unchanged. Zero call sites edited. `hbc.rs`: 49,777 -> **37,085
lines** (-12,692 net: 12,694 removed, `mod` + `use` lines added).

Largest blobs moved: `HASH_HELPERS` (4,060), `WIN_HELPERS` (2,392),
`F64_HELPER` (806), `DATE_PORT_HELPERS` (731),
`THREAD_HELPERS_LINUX` (517), `MUTEX_HELPERS_LINUX` (390),
`WIN_THREAD_EMU` (344), `SARR_HELPERS` (329), `TZ_LINUX` (308), `ARENA_WINDOWS` (240),
`ARENA_LINUX` (220), `ATOKENS_HELPER` (221), `STR_F64_HELPER` (193),
`ASORT_BLOCK_HELPER` (148), `MACRO_SHIMS` (147), `MACRO_FAIL_WINDOWS`
(120), `MAIN_ARG_WINDOWS` (111), `MACRO_FAIL_LINUX` (108),
`ARRAY3_HELPER` (105), `MILLISECONDS_LINUX` (110), plus 33 smaller ones
(`MAIN_ARG_LINUX`, `REG_*`, `CTOR_HELPERS`, `FEDATAWB_HELPER_*`,
`SEQ_MACRO_*`, `IDLESLEEP_*`, `CONSOLE_NUL_HELPER`, `CURDIR_*_HELPER`,
`DATE_TODAY_*`, `SECONDS_*`, `DESCEND_HELPER`, `TIME_*`,
`OS_UNAME_LINUX_HELPER`, `OPERR_LINE_PARSE`, ...).

Deliberately NOT moved:
- `HBC_VERSION` (1 line, the version string; stays with the binary entry).
- `HROBJ_BLOB*` (4 consts): `lf_str!`/`include_str!` based, they live with
  that macro at the top of `hbc.rs`. (`HROBJ_BLOB` is also used from
  `method_results.rs` via `use super::*`; it stays reachable.)
- `RTL_HB_NAMES` (916-line `&[&str]` name table) and `OPERR_TABLE`: data
  tables, a different family — later candidate, not mixed into this move.
- All statics, thread-locals, and code.

External-use audit before moving: the only references to the moved names
outside `hbc.rs` were a comment in `src/prune.rs` (`HASH_HELPERS`, comment
only) and `@REG_FREE_L@` placeholders inside string literals in
`method_results.rs` (pattern-patched at emit time, not Rust identifiers).

LF note: these blobs are split on `"\n"` at compile time; the new file is
covered by `.gitattributes` (`*.rs text eol=lf`), same as `hbc.rs`.

## Assembler-identity gate: PASS, 832/832

The "before" binary was rebuilt mechanically in a scratch copy
(`~/workspace/hr-before-r48`): the move reversed there (blocks re-appended
at the end of `hbc.rs`, `asm_helpers.rs` deleted). Its sha256 differs from
the post-round-47 binary (`b50e3d5e...` vs `7e385f53...`) because the
re-appended layout changes embedded Rust source line numbers; behaviour is
identical, which is exactly what the gate checks. Sample
(`/tmp/gate48.sh`, `/tmp/gate48-list.txt`): first 30 `pos2` rows + all
manifest rows matching helper families (hash/sarr/shared/float/f64/date/
time/thread/mutex/macro/atokens/asort/descend/milli/second/curdir/tz/idle/
console/arena/dyn/array/str/val/chr/transform/json/win/arg/class/method/
send/peer/object/oop/memvar/dbf/scan/locate/count/sum/seek/skip/goto/set)
+ t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical
before/after (579 `.s` per side; the other 253 are expected compile
rejections; `*.stdout` excluded as in round 34 — it embeds the output dir
path). `diff -r` exit 0, empty.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m29s, **9 warnings** (unchanged).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- hello byte-exact (50 bytes, stderr empty) and t1711 byte-exact in
  `--instrument` mode; hello byte-exact in normal mode; t1523/t1534 rc 0.
- Full manifest `--instrument`: **1993/1993**, header `instrument true`,
  row audit 1993/1993 `pass true` (`gen/linux-full-instrument-r48/`).
- Full manifest normal (`--normal`, header `instrument false` verified):
  **1992/1993**; only failure `tests/t230_registry_guard.prg`, the known
  instrument-only guard — not a regression, not touched.

## State

Local only, no commit, no push. Accumulated unpushed patch on `45f6b8ca`:
10 modified files + 38 new notes + 24 new modules (`asm_helpers.rs` is the
24th). `git diff --stat` for the tracked files reads 3,969 insertions /
19,156 deletions, but that is diff-alignment noise from 53 scattered
removals; the ground truth is `hbc.rs` 52,081 (HEAD) -> 37,085 lines.
Remote `main` is `dfe1202` (DEL-1, verified in round 41); no rebase or
merge. README and `docs/BASELINE-2026-11-13.md` untouched.

Next candidates: `RTL_HB_NAMES` + `OPERR_TABLE` data tables as one move;
`parse()`'s file-level declaration branches + implicit main body; a
per-arm study of `pin_params` (1,295 lines); then the giant codegen/checker
functions arm by arm.
