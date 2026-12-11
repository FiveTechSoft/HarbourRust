# HBC split: implicit-main body of parse() — round 51 (2026-12-08)

## What moved

The implicit-main body, the last piece of `parse()` in `src/hbc.rs`
(lines 4020–4041 pre-move), moved verbatim to a new module
`src/implicit_main.rs` (65 lines) as one `pub(crate)` function:

- `parse_implicit_main(lines, &mut i, n, &mut funcs, classes, methods) -> Result<(), String>` —
  the FIRST group of top-level statements as the module entry when the
  file declares no explicit `main` and no class/method yet (oracle
  hk247a): clears PARSE_MEMVARS, builds the synthetic `main` Func,
  parses the statements via `parse_stmts` up to the closing `return`
  (shared `method_body::closing_ret`, round 46), appends the return
  (default `Stmt::Ret(n, None)` when there is none) and pushes the Func.
  When a class, method or function already exists, top-level statements
  are the named rejection instead (Harbour silently drops them —
  hk247c/hk247f; an explicit `function main()` after an implicit group
  trips the duplicate-function check, hk247e). The call site in
  `parse()` is now three lines (`if toks[0] != Tok::KwFunction {
  implicit_main::parse_implicit_main(...)?; continue; }`).

Separability audit before moving: the branch's only shared state with
the rest of `parse()` is `lines` (read-only), `i` (cursor, advanced past
the closing return line), `n` (the line number, used for the default
return), `funcs` (the finished Func is pushed) and `classes` /
`methods` (read-only, only for the first-group guard) — all passed as
parameters, so no struct or signature change was needed. The
PARSE_MEMVARS thread-local stays in `hbc.rs` and is accessed via
`super::`, same pattern as SCOPES in `class_body.rs` (round 44) and
AMP_STRINGS in `factor_primary.rs` (round 34); `parse_stmts` resolves
via `super::` and the closing return reuses
`method_body::closing_ret` (round 46). The only mechanical changes:
8-space dedent; `i` arrives as `&mut usize`, so `i += 1` -> `*i += 1`
(1 site), `i < lines.len()` -> `*i < lines.len()` (1 site),
`lines[i]` -> `lines[*i]` (2 sites), and `parse_stmts(&lines, &mut i,
...)` -> `parse_stmts(lines, i, ...)`; the `continue` at the end of the
branch becomes `return Ok(())` and the named `return Err(...)` (code
outside a function) now returns from the helper instead of from
`parse()` — same effect, same message, propagated by `?` at the call
site. Verified by reading the moved body against the pre-move block
(the HEAD copy at 45f6b8ca still has the pre-round-46 inline closing
`match`, so the comparison was done against the working-tree block,
which uses `closing_ret`).

With this round, `parse()` keeps only the dispatch loop (file-scope
declaration branches, THREAD STATIC / module STATIC branches, CLASS /
METHOD dispatch) and the post-parse checks; the class, method,
function and implicit-main bodies all live in their own modules.

Not moved on purpose: the THREAD STATIC / module STATIC branches
(they share `module_slots`, `funcs`, `methods` and call `parse_stmts`
before the dispatch reaches this branch).

## Assembler-identity gate: PASS, 204/204

Sample (`/tmp/gate51.sh`, `/tmp/gate51-list.txt`): first 150 `pos2`
rows + first 50 `neg` rows + `tests/t683_second_group_neg.prg` (the
only manifest row for the "code outside a function" rejection, which
exercises the error arm of the moved code) + t1523/t1534/t1711.
`.s` byte-for-byte, rc and stderr identical before/after (154 `.s`
per side; the other 50 are expected compile rejections). The raw
`diff -r` excludes `*.stdout`, which embeds the output path (round-34
lesson); the one stdout diff checked differs only in the output path.
Before binary sha256 `8653af56…` (identical to the post-round-50
binary: tree intact between rounds); after binary `a6957b46…`.

## Verification (rustc 1.100.1, PATH exported)

- `cargo build --release`: OK in 1m29s, **9 warnings** (unchanged).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument true`,
  row audit 1993 `pass true` (`gen/linux-full-instrument-r51/`).
- Full manifest normal (`--normal`): **1992/1993**, header `instrument
  false`; only failure `tests/t230_registry_guard.prg`, the known
  instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r51/`).
- hello, t1523, t1534, t1711: `exact channels` in both manifests.

## Incidents

None. `/tmp` was at 1% before the gate (round-47 lesson already
applied by earlier rounds); the before/after gate outputs are the only
new files there.

## Next candidates

- The THREAD STATIC / module STATIC branches of `parse()` (share
  `module_slots`, `funcs`, `methods`, call `parse_stmts`).
- The `pin_params` arm-by-arm study (1,295 lines, round-48
  prioritization).
- Then the codegen/checker giants (`cg_expr_inner` 5,789 lines,
  `type_expr` 4,331, `cg_stmts` 3,458, `parse_stmts` 2,381,
  `check_stmts` 2,258), arm by arm.
