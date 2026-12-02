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

### Console screen model: `@ SAY`, `@ TO`, `@ BOX`, cursor calls (new; relaxes published rejections)

New module `src/atsay.rs` (about 960 lines), called from `src/hbc.rs` before parsing. It emulates the gtstd console of the oracle build: a 24-row by 80-column buffer, one logical cursor shared by `?`, `??`, `@ SAY`, boxes and the cursor calls, and the oracle's repaint and exit-newline behavior. Before this, these forms were named rejections. Each accepted form is checked against fresh oracle captures in `tests/atsay1` to `tests/atsay5`, `tests/atpic1`, `tests/cursor1` and `tests/announce1`.

Now accepted:

- `ANNOUNCE <name>` at file scope. It has no runtime effect.
- `@ r,c SAY expr` with strings, integers, floats and logicals, with `PICTURE` (lowered to `Transform` behind a typed guard) and `COLOR "literal"` (ignored, as the oracle prints the same bytes).
- `?` and `??` share the cursor with `@ SAY`. Long text wraps at column 80 and scrolls at row 23.
- `Row()`, `Col()`, `MaxRow()`, `MaxCol()`, `SetPos()`, `DevPos()`, `DevOut()`, `DispOut()`, `DispOutAt()`, `PRow()`, `PCol()`. `SetPos` and `DevPos` beyond row 23 or column 79 clamp as the oracle does.
- `@ r,c TO r2,c2 [DOUBLE]`, `@ r,c CLEAR TO r2,c2` and `@ r,c,r2,c2 BOX s`.

Still named rejections (the message is pinned in the tests):

- `@ ... TO ... BOX` (the oracle rejects it too), `@ SAY` with a date value, `COLOR` with a non-literal, a repeated clause, `VALID`, the `PICT` abbreviation, and a value of dynamic type behind `PICTURE`.
- `PICTURE` on a logical value, and on a character value with the flags `E`, `Z`, `S`, `A`, `N`, `D` or digits (the published `Transform` differs from the oracle there). A numeric `PICTURE` with `S` is refused as well. These stop at run time with a pinned message.
- Rows 24 and above in `@ TO` and `@ BOX` (the oracle scrolls), and literal rows above 23 or negative literals.
- `?` or `??` with more than one item in a program that draws boxes (the oracle repaints a damaged row once per item).
- A literal `Chr()` below 32 in `@ SAY`, `?` or `??` text.
- `QUIT` that is not a statement on its own line, in a program that uses the screen model.
- `PUBLIC`, `PRIVATE` or a macro (`&`) in a program that also uses the screen model. The oracle accepts these. This compiler cannot yet combine its memvar and macro runtime with the screen emulation.
- A user `FUNCTION` or `PROCEDURE` named like a cursor or output call, as the oracle rejects or fails to link it. A `METHOD` with such a name is fine. An `INIT` or `EXIT PROCEDURE` with such a name is also rejected here, which the oracle accepts.
- `ANNOUNCE` inside a procedure body (the oracle accepts it).

Runtime stops without an oracle expectation: `SetPos` or `DevPos` with a negative row or column prints a message and quits with exit code 0. An integer wider than 999999999 in `?`, `??` or `@ SAY` stops with a `Str()` limit failure (exit code 1; the oracle prints the number). Rows outside 0 to 23 and negative columns in `@ SAY` stop with a message and exit code 0.

#### Declared divergences from the oracle

- `Row()` and `Col()` inside the expression of an `@ SAY` read the old cursor. The oracle evaluates them after positioning.
- `@ 0,78 SAY "ABCD"` followed by a native `?? "q"` in a program that uses only `@ SAY`: the oracle repaints the next row, this compiler prints `q` on a fresh line.
- `??` text that starts with a blank, after an `@ SAY` that ends at column 79 or 80: the oracle does not emit the blank repaint row, this compiler may. Package notes list these as not asserted by any test.
- Programs that change the screen outside this model (native `QOut`/`OutStd` mixed with `@ SAY`) stay rejected.

#### Evidence and its limits

All positives equal fresh Linux oracle captures; the rejections and runtime stops have no oracle expectation. A randomized comparison harness was used during development; its programs and seeds are not in the repo, so it is not reproducible from here. Net change in `src/hbc.rs` is 11 added lines. Nothing here was run natively on Windows or macOS. This note did not pass C2 review. The wording for `PICTURE` limits, repaint rules and the "not asserted" items comes from test headers, `tests/atsay5/README.md` and rejection messages in `src/atsay.rs`.
