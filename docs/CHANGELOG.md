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

### `BEGIN SEQUENCE`: plain form catches `Break()` only; `WITH` accepts only `{|x| Break(x)}` (changes published behavior)

Two changes in the sequence handling. SEQRT1 touches `src/hbc.rs`, `src/bin_concat.rs`, `src/module_static.rs` and `src/shared_compare.s`. The Windows target changes only in the emitted code.

- A plain `BEGIN SEQUENCE` (no `WITH`) used to jump to `RECOVER` on any runtime error, including a zero divisor. It now catches `Break()` only. A runtime error inside it follows the error-block contract: it is fatal (exit code 1) unless an enclosing `BEGIN SEQUENCE WITH {|x| Break(x)}` or `TRY` is active. In that case `Break(x)` unwinds to the innermost sequence, plain or not. For `1/z` the fatal path is `hbc_div0_error` with no handler active.
- `BEGIN SEQUENCE WITH <block>` with any block other than `{|x| Break(x)}` is now a named rejection. Before, the handler block was silently dropped. The accepted form takes any identifier, repeated in the call (`{|e| Break(e)}`), with free spacing (`tests/seqwith1/sq_spaced`). `WITH` without `RECOVER` was already rejected and still is (`rej/w_norecover`).

#### Where this compiler is not equal to the oracle

- With the headless oracle build, an array index error (`a[5]`) inside a plain sequence opens an error dialog and hangs (exit code 124 under a timeout). This is recorded in `tests/seqrt1/neg/OBSERVATION.txt` and is an observation, not an expectation. This compiler exits 1 and prints a "Bound error" message. The two fixtures that check this are `neg/err_index` and `neg/err_index_func`. They check the exit code, that `rec` is not printed, and the "Bound error" text. Other runtime errors are not checked by the tests.
- The review reports the same dialog hang for `"a"+1`, `NIL:foo`, `Len(5)` and `Val(1)`. Only the array case has a record in the repo.
- `1/z` inside a plain sequence: a comment in `tests/seqrt1/check.sh` says the oracle prints 0 and continues. There is no capture for that in the repo. This compiler is now fatal there. With `WITH {|e| Break(e)}`, `1/z` reaches `RECOVER` and matches the oracle (`tests/seqwith1/sq_zerodiv`).

#### Evidence and its limits

Positive cases (`tests/seqrt1/sq_*`, `tests/seqwith1/sq_*`) equal oracle captures; the plain-sequence error cases have no oracle expectation. There is no test for leaked temporaries under `Break` when only plain sequences are active. The depth bookkeeping for plain sequences (`hbc_seq_edepth` against the pad stack) is tested only by `sq_balance` and `sq_plain_ok`. Nothing here was run natively on Windows or macOS.
