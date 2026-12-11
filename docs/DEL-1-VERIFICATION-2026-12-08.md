# DEL-1 verification (upstream) — 2026-12-08

Round 41. Upstream commits on `origin/main` after our base `45f6b8ca`,
verified in a separate scratch worktree `~/workspace/harbourrust-del1`
(detached HEAD `dfe1202`). The accumulated patch in `~/workspace/harbourrust-push`
was NOT touched, rebased or merged in this round; only this note was added there.

## New upstream commits (2)

- `fd9a909` (2026-12-08 12:09:59 +0100, Instinct Agent):
  `tests: ManifestInventoryTests expects 1432 executable rows
  (t1711 row added in 45f6b8ca)`.
  One line in `tests/test_run_macho_arm64.py`: the inventory total
  `1431 -> 1432`.
- `dfe1202` (2026-12-08 12:15:20 +0100, Instinct Agent):
  `DEL-1: SET DELETED / Set(11) for DBF reads in physical order (Linux)`.
  20 files: `src/hbc.rs` (+25 lines), `runtime/hrdbf_app.c` (+45 lines),
  `docs/CHANGELOG.md` (+3), regenerated Linux blob
  (`generated/hrdbf_linux.*`, `recipe.json`, `relocations.txt`),
  new `tests/dbf-del/` (walk/goto/cmd programs, gen.py, check.sh,
  7 oracle-captured expectations).

## What DEL-1 claims (CHANGELOG)

`SET DELETED ON|OFF`, `Set(11)` and `Set(11, .T.|.F.|NIL)` now work in a
program that opens a DBF, on the Linux target only; `Set` returns the
previous setting. With the flag on, GoTop, GoBottom and every dbSkip step
land on the nearest record whose delete flag is blank; an explicit dbGoto
is never filtered. Running out forwards leaves Eof at LastRec+1; running
out backwards lands on the first visible record with Bof set; skip(0)
does not move; an all-deleted table gives recno LastRec+1 with Eof and
Bof set after GoTop/GoBottom, and Eof clear, Bof set after skip(-1).
Rejected by name: SET DELETED outside a DBF program, on the Windows
target, in a macro, with a non-literal value (compile time), and with an
active index order (run time). Programs that never use it compile to the
same bytes. Not covered: indexed traversal, Seek, Found, DELETED-aware
counts (RecCount stays unsupported), SET FILTER. 7 positives equal to
oracle captures, 2 named rejections.

## Verification done (worktree, rustc/cargo 1.100.1)

- `cargo build --release`: OK in 1m28s, 0 errors, 18 warnings
  (same warning count as our patched tree; upstream `hbc.rs` is
  52,206 lines at `dfe1202`).
- `bash tests/dbf-del/check.sh ./target/release/hbc`: **ALL GREEN** —
  walk over all five tables (dd, de, da, d1, dz), goto over dd and cmd
  over dd all byte-equal to the oracle captures, plus both named
  rejections (no DBF open; Windows target). 9/9 checks.
- `cargo test --release`: **142 passed, 0 failed**.
- `python3 -m unittest tests.test_run_macho_arm64.ManifestInventoryTests`:
  **7 tests OK** (includes the 1432 total).
- `python3 tests/dbf/oracle-cmd/verify_linux_blob.py`: exit 0, all
  runtime sources OK, `generated/hrdbf_linux.s` sha256 recorded,
  compiler recorded gcc 11.4.0.0-1ubuntu1~22.04.3 — matches the DEL-1
  commit message (second regeneration byte-identical, 0 STALE).
- `tests/samples/hello.prg`: compiled and ran byte-exact against
  `tests/expectations/qout/hello.linux.out` (50 bytes, stderr empty,
  rc 0).

No real bug found in DEL-1; nothing was fixed in the worktree.
One cosmetic slip, not a behaviour bug: the new code comments call
the feature "MEMO-2" (`src/hbc.rs` type-check arm and the
`hrdbf_app.c` header comment) while the feature, commit and CHANGELOG
call it DEL-1. Worth renaming if the upstream author touches those
lines again; it does not affect behaviour.

## Implications for the accumulated patch and the next push

- **The 1432 figure does NOT contradict our 1375.** `fd9a909` changes
  a different total: `len(manifest rows) + FILE_POSITIVES (6) +
  DBF_TESTS (4) + THREAD_PROGRAMS (38) + EXT_DEMOS (9) = 1375 + 57
  = 1432`. The manifest itself did not grow upstream: `origin/main`
  still has 1993 data rows, same as our patched tree, and
  `EXPECTED_MANIFEST_ROWS` is still 1375 there. Our README sync
  (2008/1375, done in `45f6b8ca`) stays correct.
- **No file our patch touches collides head-on with DEL-1 except
  `src/hbc.rs`.** Upstream touched 21 files; our patch touches
  10 modified files + 30 new notes + 17 new modules. Overlap:
  only `src/hbc.rs` (DEL-1: +25 lines in 5 small hunks).
  `runtime/hrdbf_app.c`, `generated/*`, `docs/CHANGELOG.md`,
  `tests/dbf-del/` and `tests/test_run_macho_arm64.py` are untouched
  by our patch, so a rebase should take those cleanly.
- **The 5 DEL-1 hunks in `hbc.rs` sit in functions we did NOT move:**
  `parse_stmts` (SET DELETED parsing), `type_expr`, `apply_moves`,
  `cg_expr_inner` and `expr_ty` are all still in `src/hbc.rs` in our
  patched tree (at shifted line numbers; our `hbc.rs` is 50,288
  lines vs 52,206 upstream). The clusters we extracted
  (tokenizer, expr levels/low/shape, factor/factor_primary, ident,
  builtin names, scan_line, parse_send/params, self_slot) do not
  overlap DEL-1's hunks. Expect at most small context conflicts in
  those 5 spots at rebase time; the DEL-1 logic (25 lines) can be
  re-applied by hand if the hunks do not apply cleanly.
- **Rebase is still NOT done.** The patch stays on `45f6b8ca`;
  `origin/main` is now `dfe1202`. The next push needs the rebase
  (or a fresh patch rebuild on `dfe1202`) plus a full re-verification
  of the manifest (1993 rows) and the DEL-1 suite on the rebased
  tree, because DEL-1 changed the DBF runtime and the Linux blob
  our programs link against.
- The upstream author is the same "Instinct Agent" as MEMO-1/BLOB-1;
  DEL-1 is stacked on MEMO-1 (same runtime files, same regenerated
  blob), as its commit message states.
