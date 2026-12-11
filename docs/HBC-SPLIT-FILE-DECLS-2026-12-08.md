# HBC split: file-level declaration branches of parse() — round 50 (2026-12-08)

## What moved

The four file-level declaration branches at the top of the dispatch loop
of `parse()` in `src/hbc.rs` (lines 3933–3995 pre-move), moved verbatim to
a new module `src/file_decls.rs` (91 lines) as one `pub(crate)` function:

- `parse_file_decl(toks, n, requests, externs) -> Result<bool, String>` —
  MEMVAR (declaration only, no storage), ANNOUNCE `<name>` (link-time
  name, no runtime effect), REQUEST (comma list of symbols, validated
  after the whole file is parsed), EXTERNAL (comma-separated symbol list
  for the Extend-System bridge). Returns `Ok(true)` when the line was a
  declaration and the caller should advance past it, `Ok(false)` when it
  is not a declaration line, `Err` on a malformed REQUEST / EXTERNAL list
  (the named rejection, unchanged). The call site in `parse()` is now
  four lines (`if file_decls::parse_file_decl(...)? { i += 1; continue; }`).

Separability audit before moving: the four branches are pure line parsing
— free variables are only `Tok` and the two output vectors `requests` /
`externs`; no thread-locals, no calls into the parser, no other shared
state. The only mechanical change: `i += 1; continue;` becomes
`return Ok(true);` and the two named `return Err(...)` now return from
the helper instead of from `parse()` — same effect, same messages.

Not moved on purpose: the THREAD STATIC / module STATIC branches (they
share `module_slots`, `funcs`, `methods` and call `parse_stmts`) and the
implicit-main body (shares `funcs`, `classes`, `methods`, `lines` and `i`
with the rest of `parse()`); each is a bigger step for a later round.

## Size

- `src/hbc.rs`: 36,164 → **36,106 lines** (−58 net: 63 moved out, 4 added
  for the call site, 1 for `mod file_decls;`). Ground truth is the line
  count (HEAD: 52,081 → 36,106); `git diff --stat` reads larger numbers
  because of diff-alignment noise from the scattered deletions of rounds
  48–49.
- New module `src/file_decls.rs` is the 26th new module of the split.

## Assembler-identity gate: PASS, 115/115

The "before" binary was the post-round-49 binary, copied intact to
`~/workspace/hr-before-r50/hbc` (sha256 `d142b8cb…`, verified before the
move). Sample (`/tmp/gate50.sh`, `/tmp/gate50-list.txt`): first 30 `pos2`
rows + every `.prg` under `tests/` whose source has a line starting with
MEMVAR / REQUEST / EXTERNAL / ANNOUNCE (announce1, memvar, memvar-decl,
memvar-read, request/EXTERNAL probes incl. D3 `d3_request_list` /
`d3_request_rdd`, `tests/dbf/oracle-cmd/negative/request_unknown.prg`,
`field_memvar.prg`) + t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr
identical before/after (75 `.s` per side; the other 40 are expected
compile rejections; `*.stdout` excluded as in round 34 — it embeds the
output dir path). `diff -r` exit 0, empty. New binary sha256 `8653af56…`.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m32s, **9 warnings** (unchanged).
- `cargo test --release`: **142/142**. (One run was interrupted by a
  service restart mid-command; the tree was re-checked intact and the run
  was repeated cleanly — no figure depends on the interrupted run.)
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- hello byte-exact (50 bytes, stderr empty) and t1523/t1534/t1711 `exact
  channels` in both manifests.
- Full manifest `--instrument`: **1993/1993**, header `instrument true`,
  row audit 1993/1993 `pass true` (`gen/linux-full-instrument-r50/`).
- Full manifest normal (`--normal`, header `instrument false` verified):
  **1992/1993**; only failure `tests/t230_registry_guard.prg`, the known
  instrument-only guard — not a regression, not touched.

## State

Local only, no commit, no push. Remote still at `dfe1202` (DEL-1); no rebase
or merge, as instructed. README and `docs/BASELINE-2026-11-13.md` untouched.

Next candidates (from the round-48 study): the implicit-main body of
`parse()` (the last `parse()` piece after the STATIC branches); the THREAD
STATIC / module STATIC branches; a per-arm study of `pin_params` (1,295
lines); then the codegen/checker giants arm by arm (`cg_expr_inner`,
`type_expr`, `cg_stmts`, `parse_stmts`, `check_stmts`).
