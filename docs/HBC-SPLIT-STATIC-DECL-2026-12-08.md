# HBC split: THREAD STATIC / module STATIC branches of parse() — round 52 (2026-12-08)

## What moved

The THREAD STATIC / module STATIC branches of `parse()` were separable
clean and moved to a new module `src/static_decl.rs` (101 lines), as two
`pub(crate)` free functions. This closes the STATIC cluster of `parse()`;
the STATIC FUNCTION visibility strip (3 lines) stays in `parse()`.

- `strip_thread_static_prefix(toks, &mut init_header, n)` — the
  `thread static` prefix strip: records the line in THREADSTATIC_LINES
  and removes the `thread` token so the line rides the plain module
  STATIC route (TSTATIC-2, probes u1/u2). The check reads the original
  line tokens, exactly as `parse()` did.
- `parse_module_static(toks, n, &funcs, &methods, &mut module_slots)`
  — the module STATIC declaration branch: rewrites the line as `LOCAL`,
  parses it with `parse_stmts`, validates each initializer through the
  restricted constant route (folded i64, logical or string scalar, NIL,
  or a constant array initializer) and records it in `module_slots`.
  Module STATIC declarations must precede all functions and methods.

`src/hbc.rs`: 36.086 → **36.052 lines** (−34). The call sites in
`parse()` are one line each (`strip_thread_static_prefix` above the
`let toks = &init_header` rebind; `parse_module_static` in the `else`
arm of the `static` match, followed by the existing `i += 1; continue;`).

## Separability audit (before touching anything)

- `strip_thread_static_prefix`: only shared state is the
  THREADSTATIC_LINES thread-local, which stays in `hbc.rs` (the
  post-parse `ts_lines` guard reads it too) and is accessed via
  `super::`, same pattern as SCOPES in class_body.rs (round 44).
  Checking `toks` (the original line) rather than `init_header` is
  exactly equivalent here: for INIT/EXIT lines `toks[0]` is
  KwInit/KwExit so the condition is false either way, and for ordinary
  lines `init_header` is `toks.to_vec()`.
- `parse_module_static`: only shared state with the rest of `parse()`
  is `funcs`/`methods` (read-only `is_empty()` position check) and
  `module_slots` (duplicate check + push, passed as `&mut`);
  `parse_stmts` and `const_array_init` resolve via `super::`, and the
  thread-locals CURDIR_LINUX_NATIVE, MACRO_CONTEXT and AMP_MEMVARS stay
  in `hbc.rs` via `super::`. No other shared state, no calls into the
  parser beyond `parse_stmts` on the single rewritten declaration line.
- The branch always either handles the line or returns Err, so the
  helper returns `Result<(), String>` and the call site does the
  `i += 1; continue;` itself, like the file_decls call site (round 50).

Mechanical changes, all forced by the move: 8-space dedent; the
`i += 1; continue;` tail of the module STATIC branch is dropped (the
caller does it); the two named `return Err(...)` now return from the
helper instead of from `parse()` — same effect, same messages.
Deliberately NOT moved: the STATIC FUNCTION visibility strip (it only
records `funcs.len()` in STATIC_FN_IDX and returns the `&toks[1..]`
slice as part of the `let toks = if ...` expression — no body to move)
and the post-parse `module_slots` uses
(`module_static::discover_objects` / `bind`), which belong to the
post-parse checks, not to the declaration branch.

## Assembler-identity gate: PASS, 167/167

Sample (`/tmp/gate52.sh`, `/tmp/gate52-list.txt`): first 30 `pos2`
rows + every manifest row with `static` in the program path (85
module-static rows: 54 pos2 + 31 neg; plus t409, t424–t432, t477–t479,
t492, t678, t682, t687, t976–t979, t1530, t1613) + every
module-nil-scalar row + t1523/t1534/t1711 + all 15 `.prg` files under
`tests/threadstatic/`, `tests/tstatic1/` and `tests/tstatic2/`
(including the rej/neg ones). `.s` byte-for-byte, rc and stderr
identical before/after — including `*.stdout`, which is identical too
in this gate (120 `.s` per side; the other 47 are expected compile
rejections). Before binary sha256 `a6957b46…` (identical to the
post-round-51 binary: tree intact between rounds); after binary
`8f045803…`.

Extra end-to-end checks on the moved code: `tests/tstatic1/check.sh`
5 fixtures, fail=0 (m1–m4 EQUAL to oracle captures, n1 REJECTED) and
`tests/tstatic2/check.sh` 4 fixtures, fail=0, both with the new binary.

## Pre-existing finding (not a regression): `tests/threadstatic/check.sh`

That script fails identically with the before and the after binary
(same 4 FAILs: `reject module`, `module_lower`, `in_function`,
`mixed_case_list`, all rc=0; the 2 positives pass, byte-equal to the
oracle captures). Root cause, checked in the tree: the script predates
TSTATIC-2. Its header still says "THREAD STATIC is a named rejection"
and it greps for the message "THREAD STATIC is not supported", which
does not exist anywhere in `src/`; the current design accepts a
module-scope THREAD STATIC in a thread-free program through the plain
module STATIC route (probes u1/u2) and only rejects when the program
also starts a thread (post-parse `ts_lines` guard). The script was
left untouched: fixing its expectations is a separate change from this
split, and the gate proves the move changed no behaviour.

## Verification (rustc 1.100.1, PATH exported)

- `cargo build --release`: OK in 1m31s, **9 warnings** (unchanged).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument true`,
  row audit 1993 `pass true` (`gen/linux-full-instrument-r52/`).
- Full manifest normal (`--normal`): **1992/1993**, header `instrument
  false` verified; only failure `tests/t230_registry_guard.prg`, the
  known instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r52/`).
- hello byte-exact (50 bytes) and t1711/t1523/t1534 `exact channels` in
  both manifests.

## Next candidates

- `pin_params` study (1,295 lines), then the codegen/checker giants
  arm by arm (`cg_expr_inner` 5.789, `type_expr` 4.331, `cg_stmts`
  3.458, `parse_stmts` 2.381, `check_stmts` 2.258). With this round,
  `parse()` keeps only the dispatch loop and the post-parse checks.
