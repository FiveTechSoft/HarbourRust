# HBC-SPLIT-CG-F64-BIN-2026-12-10

Round 150 (2026-12-10): the `Bin` arm of `cg_f64_load_inner`
moved whole to new `src/cg_f64_bin.rs` (235 lines) as one
dispatch arm, same shape as rounds 54-149. No commit, no push.

Round 149 moved Seq + Call|Send, leaving `cg_f64_load_inner`
with the Set one-liner, the Seq dispatch, the three scalar
dispatchers, Bin, the Call|Send dispatch and the catch-all.
Bin was the ONLY inline codegen arm left in that function;
after this round the function holds no inline codegen arm at
all -- every arm is a one-liner dispatch or the unreachable
one-liner / catch-all.

## What moved

- `Expr::Bin(op, a, b)` L580-L724 (145 lines, body 143 lines) ->
  `cg_f64_bin_builtin`

The 145-line figure corrects the round-149 estimate of "~110
lines". The dispatch arm stays exactly where the arm stood
(after the Var dispatch, before the Call|Send dispatch).

hbc.rs: 29,180 -> 29,037 lines (-143 net: 145-line span -> 1
dispatch line + 1 `mod` line). Post-splice, verified by
re-reading the written file (round-125 lesson):
`cg_f64_load_inner` L572-L585, Bin dispatch L581 (prev L580
Var dispatch, next L582 Call|Send dispatch),
`mod cg_f64_bin;` at L130 (after `mod cg_f64_seq_calls;`).

## Why this arm (audit before choosing)

- `cg_f64_load_inner` Bin (145 lines): nested matches,
  fresh_lbl calls, multi-line format strings with `{}` braces
  and `{core}` interpolations, two closures on one line
  (filter + map over a parsed integer literal) that capture
  nothing -- separable whole. CHOSEN.
- `cg_expr` I64-metadata Var arm (~10 lines): separable in
  principle (closure `|v|` captures only the dispatcher
  parameter `id`), but it sits in a match whose other arms are
  guards, and the min/max head block of cg_expr still needs its
  own study. Left as a later candidate.
- `cg_value` all-strings ArrLit block (~22 lines): ends in
  `return;` inside an `if let` chain -- the call site would need
  the `return helper(...)` form, a wrinkle the f64 arms do not
  have. Left as a later candidate.
- `cg_stmts`: BLOCKED for verbatim moves (arms `continue` the
  `for` loop; round-148 note). `parse_stmts`/`check_stmts`:
  parser/checker, out of scope.

## Audit (~/workspace/hr-gate150/audit150.py, AUDIT150 OK)

- The pattern hits exactly once in the `cg_f64_load_inner`
  span; `Expr::Bin` occurs nowhere else in the span
  (round-142 lesson: assert on the arm, not on flat mentions).
- Braces 83/83, raw counts including format `{}` pairs
  (neither the pow `core` string nor any comment holds an
  unbalanced brace).
- `return`/`break`/`continue` (word-boundary regex, counted on
  CODE lines with `//` comments stripped): 0/0/0. NEW case for
  the round-119 lesson: the pow-block comment says
  "return-address stack layout", so a raw count gives 1. No
  string literal in the arm contains `//` (asserted: every
  `//` sits outside quotes), so the strip is safe. The match
  closes as the last statement of `cg_f64_load_inner`
  (re-verified from the function tail).
- Closures (round-120 lesson): exactly TWO closure heads, both
  `|x|` on one line -- `.filter(|x| *x != 0).map(|x| x as f64)`
  -- x is each closure's own parameter, they capture nothing,
  so they move verbatim. The first audit run caught this: the
  hand count said one closure, the script found two (the
  `.map` after the `.filter`). Every other `|` in the arm is
  `||` (logical OR) or match alternation between char literals
  / Ty variants.
- Parameter use (script counts, comments stripped): op 12,
  a 3, b 11, env 8, sigs 8, strs 5, out 29, target 5, e 0. The
  b=11 includes the SHADOWED pow-block local
  `let b = fresh_lbl()` plus its 3 `{b}` uses in the pow format
  string (per-line breakdown: L589/598/616/617/621 x1, L640 x2,
  L665 x1, L675 x3) -- same shadowing verbatim in the
  dispatcher, whose `b` parameter is the Bin rhs. `v` (2) is a
  BODY local (the inner `if let Expr::Int(v)` pattern
  variable); `x` (4) is the closure parameter (head + body in
  each of the two closures). The first audit run also caught
  the x count: hand count said 2, the script counts 4.
- Free names beyond the parameters, all imported by name via
  `use super::{...}`: cg_div_operand (plain fn hbc.rs:511),
  cg_f64_operand (plain fn hbc.rs:766), expr_ty (plain fn
  hbc.rs:16172), f64_const (plain fn hbc.rs:353),
  f64_intmul_guard (plain fn hbc.rs:18714), fresh_lbl (plain
  fn hbc.rs:901), Ty (enum hbc.rs:296), Expr (enum
  hbc.rs:905). Precedent: cg_f64_scalars.rs:94 already imports
  f64_const and Ty by name.
- The dispatcher takes the exact binding types the match on
  `&Expr` gives the arm: `op: &char, a: &Box<Expr>,
  b: &Box<Expr>`; the operand helpers take `&Expr` and a boxed
  reference coerces by deref, exactly as in the original arm.
- No cg_*.rs holds the Bin arm body (full-body chunk check);
  the new fn names (cg_f64_bin_builtin, handles_f64_bin)
  occur 0 times in src/*.rs; `mod cg_f64_bin;` was absent.
- Exhaustivity (round-137 lesson, round-140 precedent): the
  pattern is unguarded, so a plain dispatch arm keeps
  exhaustivity -- but the dispatcher shape carries
  `if cg_f64_bin::handles_f64_bin()` (always true) on the
  dispatch arm, and guards do not count. NO explicit catch-all
  is added here, because the match already ends in an
  unguarded `_ => unreachable!` arm that covers Bin.
- Markers: the float-constant rodata template occurs 11
  times in src/*.rs -- hbc.rs 8 (comment L347 x1, Bin L639 x1
  / L675 x3 / L723 x2, emit_f64_consts L26967 x1),
  cg_f64_scalars.rs 3 (header comment L79 x1, code bodies x2).
  The Bin body holds 6 of them; after the move the total is
  still 11 (6 now in src/cg_f64_bin.rs, 2 in src/hbc.rs: the
  comment + emit_f64_consts), because the new module header
  mentions NO label literal and NO rodata marker literally
  (round-120 lesson: header comments count; the move script
  asserts the header holds none of them). It is NOT
  arm-specific (round-123 lesson), so Bin probes pin the arm
  with Bin-only markers instead: addsd/subsd/mulsd/divsd, the
  nt label, the pow labels, the fmod labels, the div0/divarg/
  type-error/f64range-error calls.
- Dedent: every body line is blank or 12-space indented (0 odd
  lines) -- no multi-line format-string continuation lines at
  4-space indent or column 0, despite the long single-line
  format strings. The move script still uses the CONDITIONAL
  dedent (round-148 lesson) and compares in the dedented
  domain; the inverse check passed with 0 lines different
  (143 body lines), and the module brace balance is 85/85.

## Coverage: PASS in both modes, before and after (probe150.py, FAILURES: 0)

11 new probes in ~/workspace/hr-gate150/probes/ -- every
sub-branch of the arm is covered:

- bin_add (`? x + y`, 1.5 + 2.5) -- shuffle `+` path:
  addsd=2, lf64nt=2, varload=3, out 4.0. The varload=3 is lhs
  + shuffle rhs + the generic-path rhs load that is still
  emitted (dead at runtime, jumped over) after the shuffle
  block.
- bin_add_lit (`? x + 2.5`) -- generic `+` path (literal rhs):
  addsd=1, lf64nt=1, varload=1, out 4.0.
- bin_sub (`? x - y`, 5.5 - 2.5) -- shuffle `-` path:
  subsd=3 (shuffle + generic + the width tail's negation),
  lf64nt=2, out 3.0.
- bin_mul (`? x * y`, 2.5 * 4.0) -- shuffle `*` path +
  dec-sum guard: mulsd=2, f64range=2, out 10.00.
- bin_div (`? x / y`, 7.5 / 2.5) -- generic `/` path +
  div0 check: divsd=1, div0=1, out 3.00.
- bin_div_lit (`? x / 2`) -- immediate-rhs path: divsd=1,
  div0=0 (the check folds away), packed=[655361] only (the
  imm const loads with dec 0, no packed mov), out 3.75.
- bin_pow (`? x ^ y`, 2.0 ^ 3.0) -- pow path: lf64c=7
  (2 assignment literals + 1.0/+Inf/quiet-NaN consts + 2
  width consts), pow labels 3/7, subsd=3 (two pow-block
  negations + width tail), out 8.00.
- bin_mod (`? x % y`, 7.5 % 2.0) -- fmod path: fmod labels
  2/5, out 1.50.
- bin_dyn_div (`PRIVATE n := 7.5` / `? n / 2`) -- Dyn `/`
  path: divarg=1, div0=1, varload=0 (PRIVATE memvar loads use
  another mechanism), out 3.75.
- bin_dyn_mod (`PRIVATE n := 7.5` / `? n % 2`) -- Dyn `%`
  path: typeerr=1 (the `jmp hbc_type_error` form, distinct
  from the `/` form's `call hbc_divarg_error`), fmod labels
  2/5, out 1.50.
- bin_big (`? x * y`, 2.0 * 20000000000.0) -- width-20
  branch: packed=[655361, 720897] (11<<16|1 for the long
  literal), mulsd=2, f64range=2, out 40000000000.00 -- 23
  bytes after the newline vs 12-13 for the small-value probes
  (+10, exactly the 10 -> 20 width jump). The `mov $20` /
  `mov $10` counts are 1/1 in EVERY probe (both are always
  emitted; the branch is decided at runtime), so the width pin
  is the output, not the counts.

All 11 probes are mode-stable (identical markers and stdout
in instrument and normal mode). Literal-literal Bin
expressions are NOT probed: the compiler folds them at
compile time, so they never reach this arm -- every probe
uses variables (or a PRIVATE memvar) for at least one operand.

## Verification

- Build OK release, 9 warnings identical to before
  (build150-before/after.log; before binary sha a0bddf98...,
  after binary sha e10d5e9d...).
- cargo test 142/142 (cargotest150.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck150.log).
- Assembler gate 440/440 PASS in both modes (list150.txt =
  list149.txt 429 + 11 new probes; 323 .s instrument, 324 .s
  normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical to
  round 149; the new module contributes no new template.
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header + 1993
  rows, all pass=true; 0 FAIL lines), normal 1992/1993
  (header instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard), remote verified at start and end:
  920a742, no changes; no rebase or merge. No commit, no push.
- Gate inputs and before binary in ~/workspace/hr-gate150/.

Accumulated unpushed patch: 10 modified files + 140 new
notes + 125 new modules; real figure hbc.rs 52,081 (HEAD) ->
29,037 lines. Round 151 started (next candidates: the
`cg_expr` I64-metadata Var arm, or the `cg_value` all-strings
block -- each needs its own study; `cg_f64_load_inner` now
holds no inline codegen arm at all).
