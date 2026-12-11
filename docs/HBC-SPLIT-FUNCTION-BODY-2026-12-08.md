# HBC-SPLIT-FUNCTION-BODY-2026-12-08

Round 47 of the incremental `src/hbc.rs` split (2026-12-08). The FUNCTION
body branch of `parse()` was the last big cluster of `parse()`: header
parsing (variadic `...`, INIT/EXIT hooks), the statement body, the boundary
/ BREAK-tail closing rules and the INIT/EXIT post-checks. It moved whole and
verbatim to a new module `src/function_body.rs` (142 lines) as
`parse_function_body(lines, &mut i, toks, n, init, exit_hook, funcs)
-> Result<(), String>`; the `parse()` call site is now one line.

`src/hbc.rs`: 49,873 -> **49,777 lines** (-96). No other file changed.

## What moved

The contiguous branch at old lines 5016-5113 (98 lines):

1. Header parse: `toks.to_vec()`, variadic `...` handling (ellipsis must be
   the final parameter, removed with its preceding comma when present;
   variadic INIT/EXIT headers rejected, variadic `main` rejected), the
   `function name(...)` match (empty params / comma-separated params with
   `check_global_ident` + `check_ident` and duplicate-parameter rejection),
   `VARIADIC_HEADERS` registration, EXIT/INIT parameter rejections.
2. Body: `i += 1`, clear PARSE_MEMVARS, build the `Func` (name suffixed
   `$` for INIT, `$exit` for EXIT), `parse_stmts` to the closing return.
3. Closing: `explicit_return` (closing return via `method_body::closing_ret`,
   round 46) vs `boundary` (EOF, next `function` / `init function` /
   `exit function` / `static function` header) with the BREAK-tail rule
   (unconditional BREAK -> closing NIL return, else "function without
   closing return").
4. INIT/EXIT post-checks: the inner `check_init` (only Static / bare-or-NIL
   returns / control-flow nesting of those), the EXIT LLVM guard, the
   ordinary-Linux-without-macros platform guards, and the STATIC NIL /
   STATIC rules.

## Separability audit (before touching anything)

The branch's only shared state with the rest of `parse()` is `lines`
(read-only), `i` (cursor, advanced past the closing return line), `funcs`
(the finished Func is pushed) and the values `toks`/`n`/`init`/`exit_hook`
— all passed as parameters, so no struct or signature change was needed.
The thread-locals VARIADIC_HEADERS, PARSE_MEMVARS, EXIT_LLVM_MODE,
CURDIR_LINUX_NATIVE and MACRO_CONTEXT stay in `hbc.rs` and are accessed via
`super::`, same pattern as SCOPES in class_body.rs (round 44) and the
thread-locals in dbf_scan.rs (round 45). `parse_stmts`, `stmt_line`,
`check_ident` and `check_global_ident` resolve via `super::`; the closing
return reuses `method_body::closing_ret`. The branch is entered only when
`toks[0] == Tok::KwFunction`: the preceding `if toks[0] != Tok::KwFunction`
block in `parse()` either continues (implicit main) or returns Err, so the
call site needs no guard.

Mechanical changes, all forced by the move and verified programmatically
(98 lines, identical modulo indent + these changes + the trailing
`Ok(())`): 8-space dedent; `i` arrives as `&mut usize`, so `i += 1` ->
`*i += 1` (2 sites), `i < lines.len()` -> `*i < lines.len()` (2 sites),
`lines[i]` -> `lines[*i]` (2 sites), `parse_stmts(&lines, &mut i, ...)` ->
`parse_stmts(lines, i, ...)`; `method_body::` and the thread-locals gain a
`super::` prefix.

Deliberately NOT moved with it: the implicit-main body (only its
closing-return match is shared via `closing_ret`) and the file-scope
declaration branches above it (MEMVAR / REQUEST / EXTERNAL / STATIC /
CLASS / METHOD), which stay in `parse()`. With this round, `parse()` keeps
only dispatch + the implicit-main body + the file-scope declarations; the
class, method and function bodies all live in their own modules.

## Assembler-identity gate: PASS, 913/913

Sample (`/tmp/gate47.sh`, based on the round 42-46 811-program sample plus
FUNCTION-specific rows): first 30 `pos2` rows + all class/member/method/oop/
self/send/peer manifest rows + every program whose source declares a class
or a METHOD implementation + programs with INIT/EXIT procedures (2),
variadic `...` (63) and STATIC FUNCTION (41) + t1523/t1534/t1711. `.s`
byte-for-byte, rc and stderr identical before/after (520 `.s` per side; the
other 393 are expected compile rejections). The raw `diff -r` excludes
`*.stdout`, which embeds the output path (round-34 lesson). Before binary
sha256 `36a22bc1…` (identical to the post-round-46 binary: tree intact
between rounds); after binary `b50e3d5e…`.

## Verification (rustc 1.100.1, PATH exported)

- `cargo build --release`: OK in 1m32s, **9 warnings** (unchanged).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument true`,
  row audit 1993 `pass true` (`gen/linux-full-instrument-r47/`).
- Full manifest normal (`--normal`): **1992/1993**, header `instrument
  false`; only failure `tests/t230_registry_guard.prg`, the known
  instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r47/`).
- hello, t1523, t1534, t1711: `exact channels` in both manifests.

## Incidents

- `/tmp` is a 512M tmpfs and filled to 100% during the first "before" gate
  run: old gate outputs from rounds 42-46 (61M each) had accumulated there.
  The run was killed, the stale gate outputs from completed rounds
  (gate39/40/42/43/45/46, `hbc-before/after-r43`, `run-manifest*`) were
  deleted — they are disposable intermediate evidence, the figures live in
  the round notes — and the gate was re-run cleanly. Lesson for later
  rounds: `/tmp` holds ~5 rounds of gate outputs at most; delete the stale
  ones before a big gate, or the run dies on "No space left on device".

## State

Local only, no commit, no push. Accumulated unpushed patch on `45f6b8ca`:
10 modified files (119 insertions / 2614 deletions) + 37 new notes + 23 new
modules. Remote `main` is `dfe1202` (DEL-1, verified in round 41); no rebase
or merge, as instructed — the next push must rebase onto `dfe1202` and
re-verify the full manifest + DEL-1 suite on the rebased tree. README and
`docs/BASELINE-2026-11-13.md` untouched.

Next candidate: a fresh survey of what remains in `hbc.rs` (49,777 lines)
to prioritise the next separable chunk — the file-scope declaration
branches (MEMVAR / REQUEST / EXTERNAL / STATIC) and the implicit-main body
are the remaining pieces of `parse()`; beyond `parse()`, the next targets
need measuring.
