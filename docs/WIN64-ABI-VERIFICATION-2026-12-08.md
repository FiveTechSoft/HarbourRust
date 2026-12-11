# WIN64-ABI verification — 2026-12-08

Verification of upstream `69fc839` ("Win64 ABI fixes: ALIAS() struct-return,
6 symbols, remove obsolete fieldpos", Antonio Linares, 2026-12-08 17:08 CET),
in a scratch worktree `~/workspace/harbourrust-win64` at `69fc839`, without
touching the accumulated unpushed patch (still on `45f6b8ca`). No commit, no
push, no rebase. Toolchain: rustc/cargo 1.100.1; local gcc 13.3.0 (the recorded
blob compiler is gcc 11.4.0-1ubuntu1~22.04.3 — see the STALE finding below).

## Commits ahead of 45f6b8ca (3)

- `fd9a909` tests: ManifestInventoryTests expects 1432 executable rows.
- `dfe1202` DEL-1 (verified in round 41, `docs/DEL-1-VERIFICATION-2026-12-08.md`).
- `69fc839` Win64 ABI fixes (this note).

## What 69fc839 claims

- Fix ALIAS() ACCESS VIOLATION: add `hrdbf_app_alias` define + Win64
  struct-return wrapper.
- Fix 6 simple symbols: `select`, `alias_area`, `select_alias`,
  `alias_enter`, `selected`, `used`.
- Remove obsolete `hrdbf_fieldpos.c` and `tests/generate_dbf_fieldpos_asm.py`.
- Add `tests/dbf/index-write/programs/i05_recall_seek.prg` (index-seek after
  dbDelete/dbRecall).
- Regenerate `generated/hrdbf_windows.s` with corrected wrappers.
- "All gates passing: delete-recall 8/8, index-write 7/7 (including new i05)".
- No CHANGELOG entry in this commit (unlike DEL-1).

## What the commit actually changes

- `src/hbc.rs` (9 lines): 2 one-word changes in `cg_expr_inner` —
  `hrdbf_app_alias_select` → `hrdbf_app_alias_enter` in the `dbffieldput`
  and `dbffieldref` arms guarded by `hb_rdd()` (the `--harbour-rdd` path);
  and the Windows blob-embedding branch no longer appends
  `generated/hrdbf_fieldpos.s` (deleted) when the emitted code calls
  `hrdbf_app_fieldpos` — it now only appends `MACRO_FAIL_WINDOWS`.
- `runtime/hrdbf_embedded_windows.c`: 2 new defines,
  `hrdbf_app_alias` → `hrdbfw_app_alias` and
  `hrdbf_app_fieldpos` → `hrdbfw_app_fieldpos`.
- `runtime/hrdbf_app.c`: comment-only rewording (delete/recall block now says
  the readonly rejection is raised "at runtime with its own line" and that
  "Writes with an open index are supported"), plus removal of the
  `#ifndef _WIN32` / `#endif` around `hrdbf_app_fieldpos`.
- `generated/hrdbf_windows.s` / `.raw.s` regenerated; `windows-recipe.json`
  hashes updated; `runtime/hrdbf_fieldpos.c`,
  `generated/hrdbf_fieldpos.s`, `tests/generate_dbf_fieldpos_asm.py` deleted.
- Test-side: `i05_recall_seek.prg` added; `check_delete_recall.py` now
  rebuilds the fixture before each program and before the hbc run, and drops
  the `r02_open_index` runtime row (writes with an open index are now
  supported, d04); READMEs updated accordingly.

## Verified in Linux (worktree at 69fc839)

- `cargo build --release`: OK, 1m33s, 0 errors, **18 warnings** (upstream
  count — our warnings-cleanup patch is not in this tree; not a regression).
- `cargo test --release`: **142 passed, 0 failed**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- `tests/dbf-del/check.sh ./target/release/hbc`: **ALL GREEN, 9/9** (DEL-1
  still green on top of this commit). First run failed 9/9 only because I
  omitted the binary path (the script defaults to `./hbc`); harness slip,
  re-run clean.
- Full Linux manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`/tmp/gate59-instrument/`); hello, t1523, t1534, t1711
  `exact channels`.
- Full Linux manifest normal (`--normal`, header `instrument false`):
  **1992/1993**; only failure `t230_registry_guard`, the known
  instrument-only guard (`/tmp/gate59-normal/`).
- hello: 50 bytes, byte-exact.
- Alias probe (own program, `dd.dbf` fixture from `tests/dbf-del/gen.py`):
  `T->TAG := "zz"` then `? T->TAG, Alias()` compiles, links and runs on
  Linux with both the 69fc839 binary and the pre-commit binary, output
  `zz T`. The native-Linux arms already used `alias_enter`, so this path
  is unchanged by the rename — the rename only affects the `--harbour-rdd`
  arms. Emitted `--target=windows --harbour-rdd` asm shows
  `2× call hrdbf_app_alias_enter`, `0× alias_select`.
- Windows `.s` emitted for the same probe (`--target=windows`): embeds the
  new blob, contains the `hrdbfw_app_alias` wrapper, `0` references to
  `hrdbf_fieldpos.s` or `alias_select`.
- Windows blob wrapper set (old vs new): **8 new wrappers, none removed** —
  `hrdbfw_app_alias`, `hrdbfw_app_alias_area`, `hrdbfw_app_alias_enter`,
  `hrdbfw_app_fieldpos`, `hrdbfw_app_select`, `hrdbfw_app_select_alias`,
  `hrdbfw_app_selected`, `hrdbfw_app_used`. The `hrdbfw_app_alias` wrapper
  takes the Win64 hidden struct-return pointer in `%rcx`, saves it in
  `%rbx`, calls the SysV body, writes tag+payload through it and returns
  the pointer in `%rax` — the Win64 struct-return convention.
- `hrdbf_app_alias_enter` is defined in `runtime/hrdbf_app.c` (D6b) and
  already present in the Linux blob (5 occurrences in
  `generated/hrdbf_linux.s`); `hrdbf_app_alias_select` survives only in
  `runtime/hrharbour_rdd.c:296` (the Harbour-side adapter, a different
  path).

## NOT verified here: the Windows gates

`delete-recall 8/8` and `index-write 7/7` need official Harbour 3.2 mingw64
+ MinGW gcc + native Windows: both check scripts build with
`harbour.exe`/`gcc.exe` and run the `.exe` directly. None of `hbmk2`,
`harbour`, `wine`, `x86_64-w64-mingw32-gcc` exists in this VM. The commit's
"All gates passing" is taken from the commit message, **not measured**.
What was measured instead is the static side: the new wrappers exist in the
regenerated blob, the emitted Windows code calls them, and the Linux side
is fully green.

## Finding: Linux blob now reports STALE (hash only, no behaviour change)

`tests/dbf/oracle-cmd/verify_linux_blob.py` at `69fc839` reports
**STALE `runtime/hrdbf_app.c`** (exit 1); the Linux blob was not regenerated
in this commit. The change to `hrdbf_app.c` is comment-only plus the removal
of `#ifndef _WIN32` around `hrdbf_app_fieldpos` — on Linux that guard was
already true, so the compiled function is identical. Checked directly:
comment-stripped preprocessed `hrdbf_app.c` is identical between `dfe1202`
and `69fc839`. The Linux object code is therefore unaffected; only the
recorded source hash is stale. Regeneration with the local gcc 13.3.0 is
not comparable (recorded compiler is 11.4.0); the repo needs a regeneration
with the recorded compiler to clear the flag. Not a behaviour bug, but the
repo's own gate now fails at this commit — worth clearing on the next
upstream pass or at rebase time.

Cosmetic slip (same as round 41): the new code comments in
`runtime/hrdbf_app.c` still call SET DELETED "MEMO-2" while the commit and
CHANGELOG say DEL-1.

No real bug found in `69fc839`; nothing was fixed in the worktree.

## Implications for the accumulated patch and the next push

- Overlap with our patch is only `src/hbc.rs`, and it is clean by content:
  the two `alias_select` lines in our tree (`src/hbc.rs:16115`, `16165`,
  shifted by our moves) are byte-identical to `dfe1202`'s (`22189`,
  `22239`), and the Windows blob-embedding block in our tree is
  byte-identical to `dfe1202`'s. The 3 hunks of `69fc839` apply by content;
  only line numbers shifted. No new module of ours contains the changed
  arms (the DBF put/field arms were not among the `cg_expr_inner` runs
  moved in rounds 54–58, which sit around old lines 17473–17659).
- Rebase NOT done; the patch stays intact on `45f6b8ca`. The next push must
  rebase onto **`69fc839`** (not `dfe1202`) and re-verify the full manifest
  + DEL-1 suite on the rebased tree, and re-run `verify_linux_blob.py`
  (ideally after regenerating the Linux blob with the recorded compiler so
  the STALE flag clears).
- Verifying `69fc839`'s Windows gates themselves (delete-recall 8/8,
  index-write 7/7) remains work for a Windows machine, as in round 41 for
  DEL-1.
