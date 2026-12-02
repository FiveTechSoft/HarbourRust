# Changelog

Short notes on changes that alter published behavior. Details and limits live in the test READMEs and `docs/`.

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

Names and `on`/`off` are case-insensitive. Spaces around `=` are accepted. Numbers may carry leading zeros and are read by value, up to 9 digits.

Still named rejections: `-b+`, `linenumber=off`, `-l-`, `ESCAPEDSTRINGS=on` (the oracle accepts all four, and they change output or debug mode), a bare `-b` or `-w`, and every value outside the ranges above.

#### Where this compiler is narrower than the oracle

These are rejections that the oracle build accepts. They are limits, not parity:

- `EXITSEVERITY` above 10 and `TEXTHIDDEN` above 10 (the oracle accepted 11, 100 and up to 1000 in the cases probed).
- `RECURSELEVEL` above 1000 (the oracle accepted 1001 and 10000 in the cases probed).
- Numbers longer than 9 characters.
- `-b+`, `linenumber=off`, `-l-` and `ESCAPEDSTRINGS=on`, listed above.

#### Evidence and its limits

Each accepted form was compared with the oracle build on the team's own fixtures (`tests/pragma1`, `tests/pragma2`). Inertness was measured with one program body (line numbers, string escapes, short-circuit operators, statics, arrays, privates). Leading zeros 5 to 9 digits long and upper-case `-W` forms have no oracle capture beyond the cases in `tests/pragma2`. Nothing here was run natively on Windows or macOS.
