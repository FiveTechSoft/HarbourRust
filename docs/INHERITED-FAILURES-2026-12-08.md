# Inherited failures t110, t385, t419, t592 — closed, 8 December 2026

This is a dated closure note. It does not rewrite
`docs/BASELINE-2026-11-13.md`, which is a dated record of the 13–14 November
2026 integration state. The four cases below were inherited failures in that
baseline — t110 (unexpected admission), t385/t419 (signal 11) and t592
(stdout mismatch) — and they all pass now on Linux.

## What was measured

Base: local checkout at `2a10dc2` (8 December 2026), the same source as
remote main `998d1c16` (README-only sync on top of `2a10dc2`). The compiler
was rebuilt from these sources with rustc 1.100.1 (newer than the documented
1.99.1) via `cargo build --release`; the build reports 18 warnings, 0 errors,
and the binary identifies as `hbc 0.11.5-dev`.

Each case was compiled with that binary to a Linux x86-64 ELF
(`--target=linux`) and executed, in normal mode and with `--instrument`.
All eight runs (4 cases × 2 modes) passed on 8 December 2026:

| Case | Manifest kind | Normal | `--instrument` | Evidence |
| --- | --- | --- | --- | --- |
| t110 `tests/t110_pp_include_angle_neg.prg` | `neg`, expects `cannot find include` | compile exit 1, `error: line 4: cannot find include t110_inc_angle_only.ch` | same, exit 1 | Angle-form `#include <...>` is not searched next to the source without `-I`; the `.ch` file sitting beside the test is correctly not found |
| t385 `tests/t385_asize3_root_zero.prg` | `pos2` | exit 0, stderr empty, stdout byte-exact vs `tests/expectations/qout/t385_asize3_root_zero.linux.out` | same, byte-exact | Shrinking a three-level root array to zero: prints `0`, `0`, `0` (`work()`, `len(a)`, `hb_memcheck()`), no leak |
| t419 `tests/t419_borrow3_shrink.prg` | `pos2` | exit 0, stderr empty, stdout byte-exact vs `tests/expectations/qout/t419_borrow3_shrink.linux.out` | same, byte-exact | Shrinking a borrowed nested array: prints `2`, `0`, `1`, `2`, `0`, `0` |
| t592 `tests/t592_hsetdef.prg` | `pos2` | exit 0, stderr empty, stdout byte-exact vs `tests/expectations/qout/t592_hsetdef.linux.out` | same, byte-exact | `hb_HSetDef` keep/add semantics: prints `1`, `1`, `5`, `2`, `.T.`, `5`, `5` |

No source change was needed to close these four: they were already passing
at `2a10dc2`. The fixes that resolved them (hash-default and nested-array
shrink fixes, recorded in the baseline) predate this note; this note only re-measures them and closes the record.

## Limits

- Linux x86-64 only: every run above was compiled and executed on
  Linux x86-64, in normal mode and with `--instrument`.
- The Windows expectations (`*.windows.out`) were not executed here.
  Wine is not installed in this environment, so no Wine run was made
  and no native Windows run is claimed for these four cases.
- No manifest expectation was changed or removed to close them; the
  four rows keep the expectations they already had.
- Closing four named inherited failures is not a claim of general
  Harbour parity, and it does not make the full battery green on
  other targets or modes.

## Note

- The baseline record in `docs/BASELINE-2026-11-13.md` is preserved
  as written; this note is an addition dated 8 December 2026, not a
  revision of it.
- If any of these four cases regresses, the baseline's inherited-
  failure entries are the place to re-open them, with a fresh dated
  measurement.
Closed 8 December 2026.
