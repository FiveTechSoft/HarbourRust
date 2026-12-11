# HarbourRust round 32 — factor_primary macro arm to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–31 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-2026-12-08.md).

## 1. Reconciling round 31's exit 127

Round 31's handoff recorded one exec with exit 127 (command not found)
that was never reconciled. This round tried to identify it:

- Searched every persisted agent record under
  `~/workspace/agents/*/tool-output/*.json` for `"exitCode": 127`: **no
  hit**. The only `127` hits in `exec-logs/` were substrings of program
  output text (`PASS: 1274`, `127 legacy pos trims`), not exit codes.
  The 127 therefore lives only in the compacted transcript, not in any
  recoverable log; the exact command cannot be identified from files.
- What CAN be established, and what settles whether it matters:
  - In this shell `cargo` / `rustc` are **not on PATH** (PATH has no
    `~/.cargo/bin`, where cargo 1.100.1 lives). A bare `cargo ...`
    here fails with exit 127, command not found — demonstrated in this
    round. The most plausible cause of the stray 127 is a bare
    toolchain invocation (or a mistyped command name) in a shell
    without the PATH export, i.e. a harness slip, not a repo failure.
  - It affected **no verified figure**: the binary in the tree when
    this round started hashed to
    `619cba79e879c2b169e379e749b9a28727c7d19d4ffe482c77fe46da70b27017`,
    exactly round 31's reported post-move binary, and this round
    re-verified every round-31 claim from the untouched tree before
    moving anything: build OK (9 warnings, binary already current),
    `cargo test` 142/142 (re-run below against the new binary), the
    round-31 gate outputs still present in `/tmp/gate31-before-out`
    and `/tmp/gate31-after-out`, and the manifest records in
    `gen/linux-full-instrument-r31` / `gen/linux-full-normal-r31`.
    Nothing claimed by round 31 depends on the unreconciled exec.
- Lesson recorded for future rounds: always export
  `PATH="$HOME/.cargo/bin:$PATH"` before any cargo/rustc call in this
  VM; a bare `cargo` failing 127 here means "PATH", not "repo".

## 2. What moved and why

`factor_primary` (~513 lines) was the big risky step left by rounds
27–31. It is NOT moved whole in this round, by design: it is one
`match self.bump()` whose arms share the parser cursor, so the
separable unit is one arm at a time.

- Moved: the whole `Tok::Macro` arm (lines 945–988 of the old hbc.rs,
  43 lines of body) to new `src/factor_primary.rs` (76 lines) as a
  fifth inherent `impl P` block, method `factor_primary_macro()`.
  The arm in hbc.rs is now one line:
  `Some(Tok::Macro) => self.factor_primary_macro(),`, plus the
  `mod factor_primary;` declaration.
- Why this arm first: it is the most self-contained arm of
  factor_primary. Its only free variables are the `MACRO_CONTEXT`
  thread-local, `macro_m1`, `check_ident` and the parser primitives
  (`bump`/`peek`/`pos`/`toks`/`n`, `expr()`); it touches no other
  thread-local and no other arm. It covers `&name`, `&(expr)` and
  literal-only macro text (closed-scalar gate + runtime evaluator
  fallback), including the `&name(...)` rejection.
- `src/hbc.rs`: 50,766 -> 50,724 lines (-42 net: -44 arm lines,
  +1 call line, +1 `mod` line). No call site was edited beyond the arm
  itself: `factor_primary` still calls `self.factor()` /
  `self.factor_primary()` (recursion for `IF(...)`) unchanged.
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31): the helper is `pub(crate)`, because an inherent
  method's visibility is fixed by the module holding its `impl` block
  and factor_primary in hbc.rs still calls it; and `use super::{...}`
  so the paths resolve from this child module. Body and comments are
  otherwise verbatim apart from a mechanical 8-space dedent (the arm
  body sat one match level deeper in hbc.rs) — asserted at extraction
  time: all 43 body lines were blank or 16-space indented.

## Deliberately NOT moved

The rest of factor_primary (~470 lines: literals, calls, arrays,
codeblocks, the giant `Tok::Ident` arm with call arguments and
`a[i]`/`a[i,j]` indexing) stays in hbc.rs. The `Tok::Ident` arm is
the next candidate — it shares the AIDX thread-locals through the
round-31 re-export, so no thread-local move is needed — but it is the
biggest and riskiest single arm and needs its own round, not a forced
move here. `dbf_scan_expand` + its thread-locals (`SCAN_SEQ`,
`LAST_LOCATE`, `SCAN_ST`) remains the other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 72-program sample (`/tmp/gate32.sh`,
before in `/tmp/gate32-before-out`, after in
`/tmp/gate32-after-out`): the first 30 non-AFill `pos2` manifest rows,
the round-31 cluster rows, t1523, t1534 and t1711, PLUS 16
macro-focused programs (macro-m1/contexts, literals;
macro/m0-memvars, m1-arg-err, m1-conditional-err,
m1-local-invisible, m1-precedence-err; t828, t1032, t1203–t1207,
t1212, t03). Result: 72/72 identical — 64 `.s` files byte-identical
(the 8 deliberate rejections have rc 1 with no `.s` in either tree),
stderr identical (72/72), rc identical (72/72, same md5). The only
excluded files were the hbc stdout echo lines, which embed the output
directory path (`gate32-before-out` vs `gate32-after-out`) and are not
compiler output. The pre-move binary sha256 was
`619cba79e879c2b169e379e749b9a28727c7d19d4ffe482c77fe46da70b27017`
(round 31's binary); the post-move binary is
`a6553f275092b18fd135bb3cf457afbf2f6e23a626edc1b9884914ccdd5c9d5c`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 2m13s, 9 warnings (unchanged from
  rounds 8–31).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r32/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".

## Next candidates

The `Tok::Ident` arm of factor_primary (call arguments + array
indexing, ~200 lines) as its own round, with a call/indexing-weighted
gate sample. Then the remaining literal arms (`Str` with its
`AMP_STRINGS` thread-local, codeblock/array-literal arms) if they
prove separable, or a note if they do not.
