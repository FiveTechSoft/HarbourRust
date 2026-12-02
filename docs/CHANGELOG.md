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

New module `src/atsay.rs` (about 960 lines). Its `desugar` runs on the token lines inside `parse()` in `src/hbc.rs`. It emulates the gtstd console of the oracle build: a 24-row by 80-column buffer, one logical cursor shared by `?`, `??`, `@ SAY`, boxes and the cursor calls, and the oracle's repaint and exit-newline behavior. Before this, these forms were named rejections. Each accepted form is checked against fresh oracle captures in `tests/atsay1` to `tests/atsay5`, `tests/atpic1`, `tests/cursor1` and `tests/announce1`.

Now accepted:

- `ANNOUNCE <name>` at file scope. It has no runtime effect.
- `@ r,c SAY expr` with strings, integers, floats and logicals, with `PICTURE` and `COLOR "literal"` (ignored, as the oracle prints the same bytes with and without it).
- `?` and `??` share the cursor with `@ SAY`. Long text wraps at column 80 and scrolls at row 23.
- `Row()`, `Col()`, `MaxRow()`, `MaxCol()`, `SetPos()`, `DevPos()`, `DevOut()`, `DispOut()`, `DispOutAt()`, `PRow()`, `PCol()`. `SetPos` and `DevPos` beyond row 23 or column 79 clamp as the oracle does.
- `@ r,c TO r2,c2 [DOUBLE]`, `@ r,c CLEAR TO r2,c2` and `@ r,c,r2,c2 BOX s`.
- `RETURN <expr>` in Main is rewritten so the exit newline flush runs before the value is returned.
- `@ r,c SAY expr` now positions the cursor before it evaluates `expr`, so `Row()`, `Col()` and a nested `@ SAY` inside the expression see the new position, as in the oracle (`tests/atsay5/v_c10`, `v_c11`). A `BREAK` out of the expression no longer leaks the cursor state (ATPIC2o). ATPIC2p removes the static variables from the `@ SAY` lowering: a nested `@ SAY` is detected with a counter, `hbc_at_gen`, a new global state that is never reset (the author calls the risk theoretical). A variable row outside 0..23 or a negative variable column stops the program at run time, with a message on stderr, before the expression is evaluated (`tests/atsay5/rt/v_r1`, `v_r3`). This is not parity: the oracle evaluates the expression and prints "inout" for `@ r,c SAY f()` where `f()` runs `@ 5,5 SAY "in"`. Column 90 with a nested `@ SAY` equals the oracle (`tests/atsay5/v_r2`).
- WRAP23b: a `?` or `??` row that reaches column 80 on the bottom row (23), with no earlier output or with earlier output only on row 0, is now emitted one line earlier, as the oracle does, because the wrap scrolls before the row is flushed. `tests/atsay5/v_d2`, `v_d3` and `v_d5` move from known mismatches to positives equal to the oracle capture; `tests/wrap23` adds the new fixtures. Declared and not fixed: a `?` on row 23 after earlier output on row 1 (`w_g4`) or after an earlier `?` (`w_f4`) is still emitted one line late, as before. After output that fills column 80 (80 or 160 columns), the oracle prints a final raw newline and hbc does not (probes `e0_80`, `a80`, `b80`, `e23_80`, `c160`); the checks strip trailing newlines, so they do not see it. This is an open gap and it corrects the ATPIC2c claim that this newline is fixed. The rule that applies only when the output row is 0 is empirical and has no model. The fixtures have no byte-for-byte probe, and the raw captures come from the same team as the oracle captures. The package's census was empty (no program unblocked), and no run-time cost was measurable.
- FUZZ68 fixes a silent wrong output found by the author's fuzz run (seeds 68 and 44, `SAY` at 0,78 and `TO` at 0,79), present since ATPIC2k: hbc emitted an extra first row "a" in programs that already compiled. The output column of the stdout console is now the last non-blank emitted cell, and a write that repeats the line's unchanged prefix continues the line (`tests/fuzz68`, 26 fixtures; the package's own census found no program blocked or unblocked by it). Declared limits: 5 of the 26 fixtures (`f_c1` to `f_c4`, `f_v3`) have no oracle capture in the package, according to the package notes, which C2 could not verify; the package's claim that 17 fixtures fail on the previous base was not verified; one corner has no fixture (a write that starts before the output column, has the same prefix, and whose tail is only blanks); coverage is the tested forms plus 400 fuzz programs.
- Run-time cost of FUZZ68, declared by the author and not reproduced here: `@ SAY` costs more because of a repeated `RTrim`. `chk_bsay3` goes from 59 to 68-69 ms (about 15%) and the box benchmark by 6 to 20% with noise, against 37-40 ms for the oracle. Programs without `@ SAY` have no added cost. The cost was accepted for correctness, with a follow-up optimization planned.
- OPT1 caches the `RTrim` of the written text and of the row in the `@ SAY` row-put helper, and copies the old row only when needed (`tests/opt1`, 13 corner fixtures `o_y1` to `o_y8` and `o_z1` to `o_z5`). It does not recover the cost that FUZZ68 added: the author's `bsay3` figures are noise (63 to 73 ms against 65 to 68 ms), the box benchmark improves from 108 to 99 ms with 4 samples on 2 CPUs, and nothing was measured against the code before FUZZ68. These are the author's numbers and were not reproduced here. Equivalence was checked on raw stdout over 700 programs: 699 are identical. The one that differs is `tests/atsay4/rt/q7`, where an intentional error prints an internal prelude line number in its stack trace (`:900301` became `:900308`). The 13 new fixtures are pins: the code before OPT1 also passes them. The captures come from the same team as the oracle captures. The open gaps are unchanged: `w_f4` and `w_g4` still print one line late, and the final raw newline after 80 or 160 columns is still missing. The package's census was empty (no program unblocked). Nothing here was run natively on Windows or macOS. This note did not pass C2 review.
- WRAP80: a `?` whose first row is exactly 80 columns now leaves the cursor wrapped on the next row, as the oracle does. Before, a following `?`, `??` or bare `?` printed one newline too few (a missing blank line, or `??` text overwriting column 79), and the exit flush lacked the final newline. `tests/wrap80` has 119 programs (7 start positions, from `SetPos(0,0)` to `SetPos(23,0)`, times 17 follow-ups), each with a fresh oracle capture, stripped and raw. Before the change 42 of them differed from the oracle even after the usual strip and 65 differed raw; after it 0 and 0. The captures come from the same team as the oracle captures. This closes the raw trailing newline gap only for a `?` of exactly 80 columns. `??` and `@ SAY` of 80 or 160 columns have no dedicated fixture in this tree, so the earlier open gap for 80 and 160 columns is not shown closed for them. Open and declared: `w_f4` and `w_g4` still print one line late. The flag `hbc_at_pw` is not cleared by `SetPos`, boxes, `CLS` or `Scroll`: an empty `?` after a wrap on row 23, followed by `SetPos`, a box or a clear, can add one scroll too many. There is no fixture and no oracle capture for it. The rule that a row on row 23 moves to row-1 also when text is left over comes from the author's 160-column matrix; it is empirical and not shown in general. The equivalence check (698 of 700 programs identical; the 2 that differ differ only in a prelude line number in an error stack), the fuzz run and the benchmark are the author's logs and were not reproduced here; the fuzz run almost never produces exactly 80 columns. There is no measurable run-time cost, and this does not recover the cost added by FUZZ68. Nothing here was run natively on Windows or macOS. This note did not pass C2 review.
- SPEED1 skips the per-character control-character scan of the `@ SAY` prelude where it cannot fail: a SAY text that is one string literal without control characters, and numeric values. All other texts are scanned as before, and a bad text is refused before any output with the same message (`tests/speed1`: 16 positive programs with oracle captures, stripped and raw, and 3 refusals). The author measured the `bsay3` benchmark (40000 SAYs) at 62.1 ms before and 51.1 ms after (minimum of 15 interleaved rounds, 2 CPUs; the build before FUZZ68 gives 56.7 ms), and `bbox` unchanged (97.6 and 96.3 ms). These are the author's numbers and were not reproduced here. The oracle runs `bsay3` in about 35 ms. Raw stdout was identical on 700 programs except the internal prelude line number in two intentional error stack traces (698 of 700 identical). The speed gain is measured on one machine, by the author, and has not been reproduced. The `bbox` benchmark does not change. Declared limits: there is no fixture for the case where a stale flag could matter (a number, then a `SAY` with a control character; `DevOut` or `DispOutAt`, then a `SAY` with a control character); this was argued by reading the code and is not pinned by a test. The new flag `hbc_at_fm` is a global `STATIC` that depends on the order of evaluation, as `hbc_at_pw` does. The 3 refusal fixtures remain a known lack of parity that already existed (the oracle prints a dot where hbc refuses). A per-row cache was deliberately not done, because of the risk of a silent bug. The oracle fixtures come from the same team as the oracle captures, and the equivalence, fuzz and gate logs are the author's. Nothing was run natively on Windows or macOS. This note did not pass C2 review.
- When a character wrap scrolls at the bottom row (`SAY` or `??` past row 23), the output-row mark drops by one, so the exit flush now emits the newline the oracle emits. The fixtures `tests/atsay5/p_u_*` (including `p_u_u6`, `p_u_u6c`, `p_u_w2`, `p_u_x7`) equal fresh oracle captures. Not covered: no fixture has a `?` with text longer than 80 characters that starts on row 23.

`PICTURE` is lowered to `Transform(expr, p)` behind a guard. A template without a leading `@` goes to `Transform` unchecked. After an `@`, the flags up to the first space must be among `! R B C X ( L` for a character value. Any other flag stops the program at run time. A numeric value with an `S` flag and a logical value with any `PICTURE` also stop at run time. The published `Transform` differs from the oracle in those cases.

Named compile rejections (the message is pinned in the tests):

- `@ ... TO ... BOX` (the oracle rejects it too), a date value in `@ SAY`, `COLOR` with a non-literal, a repeated clause, `VALID`, the `PICT` abbreviation, and a dynamic-typed value behind `PICTURE`.
- A literal first row of 23 or more in `@ TO` and `@ BOX` (the oracle scrolls), and literal rows above 23 or negative literals elsewhere. `@ CLEAR TO` rejects a first row above 23.
- `?` or `??` with more than one item in a program that draws boxes (the oracle repaints a damaged row once per item).
- A literal `Chr()` below 32 in `@ SAY`, `?` or `??` text.
- `QUIT` that is not a statement on its own line, in a program that uses the screen model.
- `PUBLIC`, `PRIVATE` or a macro (`&`) in a program that also uses the screen model. The oracle accepts these. This compiler cannot yet combine its memvar and macro runtime with the screen emulation.
- A user `FUNCTION` or `PROCEDURE` named like a cursor or output call (the oracle rejects it or fails to link it). A `METHOD` with such a name is fine. An `INIT` or `EXIT PROCEDURE` with such a name is rejected here; the oracle accepts it.
- `ANNOUNCE` inside a procedure body (the oracle accepts it).
- `ErrorLevel()` in a program that uses the screen model (`tests/atsay5/neg/x_z8`).
- A Main procedure without a closing `RETURN`.
- `QOut`, `QQOut`, `OutStd` or `OutErr` mixed with `@ SAY`.
- Three more named rejections of things the oracle accepts: `Break()` called as a function (`tests/atsay5/neg/v_b3`), `FIELD` before `PROCEDURE` (`v_f1`, which replaces the earlier "duplicate function main" message), and a dynamic `PICTURE` with `Transform` (`v_c13`).

Stops at run time. The message goes to stderr (through `OutErr`) and the program quits with exit code 0, so stdout is empty in the `tests/atsay5/rt` fixtures (`q_q25`, `q_q26`); no other fixture pins this, and output already written through `OutStd` would stay. There is no oracle expectation for these cases (`.msg` and `.prg` only, no capture): `SetPos` or `DevPos` with a negative row or column; a negative variable coordinate or a variable first row of 23 or more in `@ TO`, `@ BOX` and `@ CLEAR TO` (`tests/atsay5/rt/q_q25`, `q_q26`); `@ CLEAR TO` with a negative coordinate; `@ BOX` with a non-character string; a control character in dynamic text; a row outside 0..23 or a negative column in `@ SAY`. An integer item that is too wide (the only fixture is 12 digits, `tests/atsay4/rt/q7`) stops with a `Str()` limit failure and exit code 1; the oracle prints the number.

Execution cost: the package author measured about 2.4 times the oracle's run time for the box benchmark (94 ms against 39 ms) and about 1.4 times for `bsay3`. After ATPIC2n and 2o the author reports about 10% more time in `@ SAY` than after 2m (`bsay3` about 53 to about 60, the box benchmark 2.4 times the oracle). These figures come from the author's benchmark notes, not from a review, and were not reproduced in this tree.

#### Known gaps, declared by the author, not pinned by a test in this tree

- `achoice2` and `dbedit`: the only trace is the first-rejection scan in `experiments/original-by-one/20261031/first-rejection-scan-20261031-74e914b.txt`. There is no evidence of masking.
- `BREAK` and runtime errors do not run the exit newline flush. There is no test.
- Not tested: a nested `@ SAY` with a column of 80 or more inside a `@ SAY` that also has a column of 80 or more would use the old position. No fixture.
- Not tested: a run-time error inside the `SAY` expression. The oracle does not trap it (it shows an error dialog). hbc traps it in `BEGIN SEQUENCE` and continues; that is the generic `BEGIN SEQUENCE` behavior, not specific to `@ SAY`. `QUIT` inside the expression is also untested.

#### Evidence and its limits

All positives equal fresh Linux oracle captures; the rejections and run-time stops have no oracle expectation. Blank-start `??` after an `@ SAY` at column 79 or 80 is pinned by `p_k_u3` and `p_k_v12`. A randomized comparison harness was used during development; its programs and seeds are not in the repo. Net change in `src/hbc.rs` is 11 added lines. Nothing here was run natively on Windows or macOS. This note did not pass C2 review. The wording comes from test headers, `tests/atsay5/README.md`, and rejection messages in `src/atsay.rs`.

### `SET` user-interface switches accepted as no-ops (new; relaxes a published rejection)

`SET WRAP`, `SET SCOREBOARD`, `SET CONFIRM`, `SET DELIMITERS`, `SET BELL`, `SET INTENSITY`, `SET ESCAPE` and `SET CURSOR`, each followed by a literal `ON` or `OFF`, compile to nothing. The only readers of these switches (`Set()`, menus, GETs and cursor functions) are rejected by this compiler, and in the oracle they write nothing to the stdout stream.

Still rejected with the message "SET commands are not in this increment": `SET EXACT`, `SET COLOR`, `SET MESSAGE`, `SET PRINTER`, `SET DEVICE`, `SET ... TO <n>` and any operand that is not a literal `ON` or `OFF` (a variable, a macro). Only two of these are pinned by a test: a variable operand (`tests/setui1/neg/u_n1`) and `SET CURSOR TO 1` (`u_n2`). The other rejections come from the existing code path and have no fixture.

#### Evidence and its limits

The positives (`tests/setui1/u_v1` to `u_v7`) equal fresh Linux oracle captures of the program output. The no-op is verified only against headless stdout. In a real terminal, `DELIMITERS`, `INTENSITY`, `CURSOR`, `BELL` and `CONFIRM` would have a visible effect in classic Harbour; this compiler does not reproduce it. The author measured that 3 of 237 programs in the corpus advance past their first error with this change, and none is unblocked. Nothing here was run natively on Windows or macOS. This note did not pass C2 review.

### `SetColor( cString )` as colour state on the stdout console (new; relaxes a published rejection)

`SetColor( cString )` is accepted. It is state only: the console of this compiler writes no colour codes, as in the oracle's stdout console (oracle probe a6). The call lowers to a small function in the compiler's own subset (`src/setcolor.rs`, 196 lines; two added lines in `src/hbc.rs`). The string is a list of up to five entries (enhanced, standard, border, background, unselected). Each entry is normalized to `FG[+]/BG[*]`: a `+` anywhere in an entry is foreground intensity, a `*` anywhere is background blink, spaces are ignored, letters are upper-cased, `RB`, `GB` and `RG` become `BR`, `BG` and `GR`, and an empty foreground or background is `N`. An empty string resets the five slots to `W/N`, `N/W`, `N/N`, `N/N`, `N/W`. An empty or blank entry keeps the slot's value. Slot 5 takes the new slot 2 when entry 5 is empty and entry 2 is not. `SetColor()` and `SetColor( <non-string> )` return the current string and change nothing. The helper is added only to programs that call `SetColor`, so programs without a call have no run-time cost.

Stops at run time with a pinned message (not at compile time): more than five entries, a second slash, a colour name outside `N B G BG R BR GR W`, a character other than `N B G R W`, and letters split by `+` or `*`. The oracle accepts several of these (more than five slots, `BGR`, `WB`, a double slash, `WW`, `BB`, `GG`, and garbage). This is a declared lack of parity.

A user `FUNCTION` or `PROCEDURE` named `SetColor` (not `STATIC`) is a named compile rejection (`tests/setcolor1/neg`).

#### Where this compiler is narrower than the oracle

- `SetColor` is state only. A real terminal driver would emit colours; this compiler does not.
- Only 2 of the 20 fixtures are byte-for-byte an oracle probe, and 35 of 64 literals in the package have no probe.
- Not covered: `SET COLOR TO`, `ColorSelect`, `SetBlink`, the `COLOR` clause of `@ SAY`.
- Not tested: `SetColor` with more than one argument, with a macro or an alias, and with threads.
- The value measured by the package author: 12 rows (9 units) advance past their first error, none is unblocked. With the Windows console driver, only the rejection message changes.
- Nothing here was run natively on Windows or macOS. This note did not pass C2 review.
- CLS (WRAP80b): in programs that use the screen emulation CLS now homes the cursor and clears the screen model like @ 0,0 CLEAR TO 23,79 (it was a no-op, so a later bare ?, ?? or @ SAY printed wrong newlines). In programs whose output is plain ? / ?? / QOut / QQOut / OutStd / OutErr nothing is added (they still compile on every target): CLS stays a no-op when the oracle prints the same bytes and is refused at compile time, on every target, when it may not (a bare ? / ? "" / QOut() / ?? / QQOut() is the first ?-form after it, a call (other than a builtin that prints nothing) runs before the first ?, an IF branch whose first ?-form is not text, a RETURN with a user call after the CLS, more than one CLS, a CLS inside a loop, a loop of bare ? before the CLS, a CLS outside Main, an EXIT PROCEDURE in the file). Cost, declared: such programs compiled before and may print the right or the wrong bytes; 0 of the 98 compiling census units change (tests/seconds.prg, whose Main has a loop and an IF after the CLS, still compiles). A CLS that is the first statement of Main is untouched. Declared mismatches, not fixed: `? x` with x empty at run time right after CLS; with the first output on row 22 or 23, a write on row 23 (??, DevOut, @ 23,0 SAY) then a bare ? prints one newline fewer than the oracle (same family as w_f4 / w_g4). The mixed-output refusal no longer says `@ r,c SAY` when the program has none. Declared limits, from the package notes and figures relayed by the reviewer (not reproduced here): the 98-unit equivalence run was redone against base 0fdb1632 with raw output, giving 98 programs, 9 rejected by both builds and 3 different (seconds, sound, ticktime, which depend on the clock and differ even between two runs of the same compiler); everything else is byte-identical, with 0 return-code differences. The fuzz run (seeds 161 to 168) is partial: about 366 of 400 programs executed, cut by a 105 s limit, with 0 failures; the generator emits no CLS, so it covers only regression of the rest of the compiler. `RETURN &macro` and code blocks that print are not detected by the refusal rule. The rule is conservative for programs with plain output: in the author's matrices a late CLS is refused in 66 of 584, 1284 of 1944 and 39 of 70 cases, some of which the oracle would have printed identically. The oracle captures come from the same team as the oracle. The author did not run anything natively on Windows or macOS; this change was compiled for all four targets (`cls_altd_quit` compiles for linux, windows, macho and macho-arm64 here). Run-time cost: none expected, since the only new effect on programs with plain output is a refusal at compile time. In the SPEED1 stale-flag reserve, the refusal fixtures added to `tests/speed1/neg` are 11 (not 12). This note did not pass C2 review.
