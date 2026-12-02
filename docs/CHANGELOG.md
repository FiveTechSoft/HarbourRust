# Changelog

Short notes on changes that alter published behavior. The tests have no README. Their limits are in the comments of `tests/pragma1/check.sh` and `tests/pragma2/check.sh`.

## Unreleased

### `#pragma`: more switches accepted as inert (relaxes published rejections)

Before this change, every `#pragma` other than `-es<N>` was a named rejection. The preprocessor (`src/pp.rs`) now also accepts the following as inert, meaning the generated program is unchanged and only the pragma line itself counts as a source line:

- `-b-` and `linenumber=on`
- `-w0` to `-w3`, `-v-`, `-a-`, `-z-`
- `DYNAMICMEMVAR`, `DEBUGINFO`, `TRACEPRAGMAS`, `PREPROCESSING` set to `on` or `off`
- `EXITSEVERITY` and `TEXTHIDDEN` set to 0 to 10
- `RECURSELEVEL` set to 1 to 1000
- `WARNINGLEVEL` set to 0 to 3
- `ESCAPEDSTRINGS=off`

Names and `on`/`off` are case-insensitive. Spaces around `=` are accepted. Numbers may carry leading zeros and are read by value, up to 9 digits (this length cap is a limit of this compiler, not something the oracle was measured on). `-b-`, `-w`, `-v-`, `-a-` and `-z-` accept leading and inner spaces; `linenumber` does not.

Still named rejections: `-b+`, `linenumber=off`, `-l-`, `ESCAPEDSTRINGS=on` (the oracle accepts all four, and they change output or debug mode), a bare `-b` or `-w`, and every value outside the ranges above.

#### Where this compiler is narrower than the oracle

These are rejections that the oracle build accepts. They are limits, not parity:

- `EXITSEVERITY` above 10 and `TEXTHIDDEN` above 10, and `RECURSELEVEL` above 1000. The worker reports that the oracle accepted 11, 100 and up to 1000 for the first two, and 1001 and 10000 for `RECURSELEVEL`. That claim exists only as a comment in `tests/pragma2/check.sh`; there is no capture or fixture for it in the repo.
- `-b+`, `linenumber=off`, `-l-` and `ESCAPEDSTRINGS=on`, listed above.

#### Evidence and its limits

The accepted forms are compared with oracle captures in the team's own fixtures (`tests/pragma1`, `tests/pragma2`), except the wider ranges named above, which have no capture in the repo. Inertness is checked only with the small program bodies in those fixtures (`ProcLine()` values, string escapes, short-circuit operators, a `STATIC`, a runtime error trace, and a `#define` under `PREPROCESSING=off`). There is no `PRIVATE` and no array literal in them. Leading zeros 5 to 9 digits long and upper-case `-W` forms have no oracle capture beyond the cases in `tests/pragma2`. Nothing here was run natively on Windows or macOS.

Every `#pragma` not listed here is still rejected, and for those there is no oracle capture. `-es<N>` has no digit cap (unchanged).
