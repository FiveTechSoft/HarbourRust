# HBC-SPLIT-CG-F64-SEQ-CALLS-2026-12-10

Round 149 (2026-12-10): the two remaining small arms of
`cg_f64_load_inner` moved whole to new `src/cg_f64_seq_calls.rs`
(118 lines) as two dispatch arms, same shape as rounds
54-148. No commit, no push.

Round 148 moved Float/FloatV/Var to `src/cg_f64_scalars.rs`,
leaving `cg_f64_load_inner` with: Set (unreachable one-liner),
Seq (4 lines), the three scalar dispatchers, Bin (~110 lines,
nested, complex), Call|Send (7 lines, delegates to cg_expr),
catch-all unreachable. This round moves the two small arms;
the Bin arm is now the ONLY inline codegen arm left in
`cg_f64_load_inner`.

## What moved

- `Expr::Seq(es)` L574-L577 (4 lines) ->
  `cg_f64_seq_builtin`
- `Expr::Call(..) | Expr::Send(..)` L727-L733 (7 lines) ->
  `cg_f64_call_send_builtin`

The two arms are NOT contiguous -- the Bin arm L582-L726 sits
between them -- and they were NOT collapsed into one
dispatcher (rounds 144/146/147 precedent). Each dispatch arm
stays exactly where its arm stood (Seq after the Set
one-liner, before the Float dispatch arm; Call|Send after the
Bin arm, before the catch-all).

hbc.rs: 29,188 -> 29,180 lines (-8 net: 11-line span -> 2
dispatch lines + 1 `mod` line). Post-splice, verified by
re-reading the written file (round-125 lesson):
`cg_f64_load_inner` L571-L734 (the +1 vs the pre-move L570 is
the `mod` line at L129, inserted above the function), Seq
dispatch L575 (prev L574 Set, blank L576, next arm L577
Float), Call|Send dispatch L725 (prev L724 Bin close, next arm
L726 catch-all), `mod cg_f64_seq_calls;` at L129.

## Why this cluster (audit before choosing)

- `cg_f64_load_inner` Seq + Call|Send: both tiny, unguarded,
  pattern-disjoint from each other and from every neighbour,
  with no return/break/continue and no closures. Seq discards
  all but the last element via cg_seq_discard, then
  cg_f64_loads the last; Call|Send delegates the whole
  expression to cg_expr (the declared F64 return convention IS
  the cg_f64_load pair). CHOSEN.
- `cg_f64_load_inner` Bin (~110 lines): nested matches,
  fresh_lbl calls, multi-line format strings with `{}` braces
  and a `{core}` interpolation at column 0 -- separable in
  principle (no return/break/continue, no closures) but a
  bigger study; left as the next candidate after this round.
- `cg_expr` I64-metadata Var arm (~10 lines): separable in
  principle (closure `|v|` captures only the dispatcher
  parameter `id`), but it sits in a match whose other arms
  are guards, and the min/max head block of cg_expr still
  needs its own study. Left as a later candidate.
- `cg_value` all-strings ArrLit block (~22 lines): ends in
  `return;` inside an `if let` chain -- the call site would
  need the `return helper(...)` form, a wrinkle the f64 arms
  do not have. Left as a later candidate.
- `cg_stmts`: BLOCKED for verbatim moves (arms `continue` the
  `for` loop; round-148 note). `parse_stmts`/`check_stmts`:
  parser/checker, out of scope.

## Audit (~/workspace/hr-gate149/audit149.py, AUDIT149 OK)

- Each pattern hits exactly once in the `cg_f64_load_inner`
  span. `Expr::Seq` and `Expr::Call(..) | Expr::Send(..)`
  occur nowhere else in the span (round-142 lesson: assert on
  the arm, not on flat mentions).
- Braces 2/2 (Seq), 1/1 (Call|Send), raw counts including
  format `{}` pairs (neither body has a format string).
- `return`/`break`/`continue` (word-boundary regex, counted
  on CODE lines with `//` comments stripped): 0/0/0 in both
  arms. NEW lesson: the Call|Send comment itself contains the
  bare word "return" ("the declared F64 return convention"),
  so a raw count gives 1 -- the round-119 lesson extends: a
  comment can hold the bare word, not just "returns". The
  match closes as the last statement of `cg_f64_load_inner`
  (re-verified from the function tail).
- Closures (round-120 lesson): neither arm has any `|...|`
  head. All move verbatim.
- Parameter use (script counts, comments stripped): Seq es 3,
  env 2, sigs 2, strs 2, out 2, target 2 (its `for e in ...`
  loop variable is a BODY local, not the function parameter
  `e` -- the dispatcher takes `es`, not `e`); Call|Send e 1,
  env 1, sigs 1, strs 1, out 1, target 1.
- Free names beyond the parameters, all imported by name via
  `use super::{...}` (cg_seq_set_self.rs:94 already imports
  cg_f64_load and cg_expr, and Expr, Sig, Target):
  Seq: cg_seq_discard (plain fn hbc.rs:529), cg_f64_load
  (plain fn hbc.rs:563). Call|Send: cg_expr (plain fn
  hbc.rs:15097).
- No cg_*.rs holds any moved arm body; the new fn names
  (cg_f64_seq_builtin, cg_f64_call_send_builtin,
  handles_f64_seq, handles_f64_call_send) occur 0 times in
  src/*.rs. `handles_seq` is TAKEN (cg_seq_set_self.rs), so
  the Seq dispatcher uses `handles_f64_seq` (round-147
  lesson: distinct names per arm in one module).
- Exhaustivity (round-137 lesson, round-140 precedent): both
  patterns are unguarded, so a plain dispatch arm keeps
  exhaustivity -- but the dispatcher shape carries `if
  cg_x::handles_*()` (always true) on the dispatch arm, and
  guards do not count. NO explicit catch-all is added here,
  because the match already ends in an unguarded `_ =>
  unreachable!` arm that covers Seq/Call/Send.
- Markers: the float-constant rodata template occurs 11
  times in src/*.rs -- the round-148 audit counted 10
  PRE-move; post-move it is 11 because the cg_f64_scalars.rs
  header comment mentions the marker once (L79, round-120
  lesson: header comments count). Breakdown: hbc.rs comment
  L345 (1), Bin L667x1/L703x3/L751x2 (6),
  emit_f64_consts (1), cg_f64_scalars code bodies Float+FloatV
  (2), cg_f64_scalars header comment (1). The moved arms
  contain none, and the new module header must NOT mention
  the marker literally, or the count moves to 12. It is NOT
  arm-specific (round-123 lesson), so Seq probes contain NO
  Bin sites. `call hbc_fn_f` in call_chr's main segment pins
  the Call arm: Chr(F()) with F returning 65.0 reaches
  cg_f64_load ONLY through the Call arm (no float literal
  anywhere in that program, lf64c=0).
- CONDITIONAL DEDENT (round-148 lesson): both bodies are
  plain 12-space-indented code and comment lines -- no
  multi-line format strings, so no string-continuation lines
  at 4-space indent or column 0. The move script still strips
  8 spaces ONLY from lines starting with >= 8 spaces and
  compares the inverse check in the DEDENTED domain.
  Inverse checks: 0 lines different (2 + 5 body lines),
  verified BEFORE writing hbc.rs (round-122 lesson). Module
  brace balance 6/6 (comments stripped).

## Coverage (~/workspace/hr-gate149/probe149.py, 0 failures)

5 new probes in ~/workspace/hr-gate149/probes/, all verified
mode-stable on the before binary (probe149.py, 0 failures)
and byte-identical after (probe149 after: 0 failures).
Markers are counted ONLY inside the `hbc_fn_main:` ...
`.Lret_main:` segment (round-134 lesson).

- seq_float (`? (1.5, 2.5)`): Seq arm, discard 1.5 + load
  2.5, lf64c=2, packed [655361, 655361], no Bin markers, out
  "\n         2.5".
- seq_var (`LOCAL x := 1.5` / `? (x, 2.5)`): Seq arm with a
  Var discard (varload=1 via cg_seq_discard -> F64 -> Var
  arm) + load 2.5, lf64c=2, packed [655361, 655361], out
  "\n         2.5".
- call_f64 (`PROCEDURE Main()` / `? 1.5 + F()` /
  `FUNCTION F()` / `RETURN 2.5`): Call arm as the Bin rhs
  operand (cg_f64_operand -> F64 -> cg_f64_load -> Call arm),
  lf64c=3 (1.5 load + Bin width constants kc/kn), addsd=1,
  lf64nt=1, callF=1, packed [655361], out "\n         4.0".
- call_chr (`? Chr(F())` / `FUNCTION F()` / `RETURN 65.0`):
  Call arm as Chr's F64 argument -- cleanest probe: no float
  literal at all, lf64c=0, callF=1, callchr=1, out "\nA".
- call_round (`? Round(1.234, F())` / `FUNCTION F()` /
  `RETURN 2.0`): Call arm as Round's F64 second argument,
  lf64c=1, packed [655363] = (10<<16)|3, callF=1,
  callround=1, out "\n         1.23".

NOT covered: the Send variant of the Call|Send arm (a method
call returning F64 in a float context needs a class with a
float-returning method; no small probe). The dispatcher body
is identical for Call and Send (same `cg_expr(e, ...)` call
-- the only difference is the pattern), and the
full-manifest gate covers any Send-through-f64-load site in
its 1993 programs. `expr_ty(Seq)` is the type of the last
element, and `inline_ret_seed` infers F64 for a user
function with a single `RETURN <float>` -- that is how the
Call probes get a float-typed call.

## Verification

- Build OK (release), 9 warnings, identical to the before
  build (build149-before.log, build149-after.log). Before
  binary sha 614b09b7...
- cargo test 142/142 (cargotest149.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck149.log). First
  bytecheck run reported DIFF everywhere because the script
  was run from outside the repo root (round-145/146/148
  lesson, repeated: `-I tests` is relative, so hbc produced
  no .exe at all -- harness slip, not a code change);
  re-run from the repo root, all four green.
- Assembler gate 429/429 PASS in both modes (gate149.sh,
  list149.txt = list148.txt 424 + 5 new probes; 312 .s
  instrument, 313 .s normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical to
  round 148. The new module contributes no label templates
  (neither moved body emits one).
- Full manifest --instrument: 1993/1993 (header instrument
  true; results.tsv 1998 lines = 5 header + 1993 rows, all
  pass=true, 0 FAIL lines; gen/linux-full-instrument-r149,
  manifest-instrument.log).
- Full manifest normal: 1992/1993 (header instrument false;
  results.tsv 1998 lines, 1992 pass=true; the only FAIL is
  the expected t230_registry_guard instrument-only guard;
  gen/linux-full-normal-r149, manifest-normal.log).

## Next candidate

`cg_f64_load_inner` now holds exactly ONE inline codegen arm:
the Bin arm (~110 lines, L580 post-splice): nested, complex
(dyn_div, imm_rhs_f64 fold, float_var_rhs fast path, `^` pow
and `%` fmod sequences, dec metadata, asymmetric width rule)
-- a bigger study, not a one-round verbatim move of the same
shape. Beyond `cg_f64_load_inner`: `cg_expr`'s trailing
I64-metadata match (Var arm ~10 lines) and `cg_value`'s
all-strings ArrLit block (~22 lines, needs the `return
helper(...)` call-site form). `cg_stmts` stays blocked for
verbatim moves (arms `continue` the loop; needs a
restructuring study).
