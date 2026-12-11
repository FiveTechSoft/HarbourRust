# HBC-SPLIT-CG-F64-SCALARS-2026-12-10

Round 148 (2026-12-10): the three scalar-load arms of
`cg_f64_load_inner` moved whole to new `src/cg_f64_scalars.rs`
(159 lines) as three dispatch arms, same shape as rounds
54-147. No commit, no push.

Round 147 milestone: `cg_expr_inner` is FULLY split (130
top-level arms = 102 one-line dispatchers + 28 unreachable, 0
inline codegen arms). Round 148 audited the next functions that
still hold inline codegen (`cg_expr`, `cg_value`,
`cg_f64_load_inner`, `cg_stmts`, `parse_stmts`,
`check_stmts`) and picked the smallest separable cluster.

## What moved

- `Expr::Float(txt, dec)` L578-L586 (9 lines) ->
  `cg_float_builtin`
- `Expr::FloatV(bits, dec)` L587-L598 (12 lines) ->
  `cg_floatv_builtin`
- `Expr::Var(v)` L599-L607 (9 lines) -> `cg_f64_var_builtin`

The three arms are contiguous and in that order; a blank line
separates them from the Seq arm above; the next arm after Var
is the Bin arm. They were NOT collapsed into one dispatcher
(rounds 144/146/147 precedent).

hbc.rs: 29,214 -> 29,188 lines (-26 net: 30-line span -> 3
dispatch lines + 1 `mod` line). Post-splice, verified by
re-reading the written file (round-125 lesson):
`cg_f64_load_inner` L571-L736 (the +1 vs the pre-move L570 is
the `mod` line at L128, inserted above the function), dispatch
arms L579-L581, prev line L578 blank, next arm L582 Bin,
`mod cg_f64_scalars;` at L128.

## Why this cluster (audit before choosing)

- `cg_expr` L15123-L15176 (54 lines): a min/max if-block with
  a mid-function `return;` (NOT the last statement -- would
  need a bool-returning helper, not a verbatim arm move), an
  operr match of one-liners, and a trailing I64-metadata match
  whose Var arm (~10 lines) is separable. Small, but the
  min/max block is the head of the function, not a match arm.
- `cg_value` L16082-L16131 (50 lines): mostly dispatch to the
  cg_darr*_literal helpers; the one inline block is the
  all-strings ArrLit literal (~22 lines) ending in `return;`
  inside an `if let` chain -- the call site would need the
  `return helper(...)` form, a wrinkle the f64 arms do not
  have.
- `cg_f64_load_inner` L570-L762 (200 lines): match with arms
  Set (unreachable one-liner), Seq (5 lines), Float, FloatV,
  Var, Bin (~110 lines, nested, complex), Call|Send (6 lines,
  delegates to cg_expr), catch-all unreachable. The three
  scalar arms are contiguous, unguarded, pattern-disjoint from
  each other and from every neighbour, with no
  return/break/continue and (Var) one closure capturing only a
  dispatcher parameter. Smallest clean cluster. CHOSEN.
- `cg_stmts` L19121-L22578 (3,458 lines): the statement match
  sits inside a `for` loop and its arms `continue` the loop --
  a `continue` inside a moved arm is a compile error in the
  dispatcher, so the arms are NOT verbatim-separable (same
  shape as the round-120/122 `return` lesson, but with no
  equivalent position: the match is not the last statement of
  anything, it is inside a loop body). 12 parameters. NOT a
  candidate for a verbatim round; needs its own restructuring
  study. Left intact.
- `parse_stmts` (2,417 lines) / `check_stmts` (2,258 lines):
  parser/checker, no codegen emission; out of the roadmap's
  codegen-split scope, and far too big for one round.

## Audit (~/workspace/hr-gate148/audit148.py, AUDIT148 OK)

- Each pattern hits exactly once in the `cg_f64_load_inner`
  span. `Expr::Var(v) => {` alone also occurs at
  cg_generic_call_builtins.rs:124 in a different match, so the
  cross-module check uses the FULL body as a contiguous chunk,
  not the bare pattern text (round-142 lesson).
- Braces 3/3 (Float), 5/5 (FloatV), 7/7 (Var), raw counts
  including format `{}` pairs.
- `return`/`break`/`continue` (word-boundary regex): 0/0/0 in
  all three arms. The match closes as the last statement of
  `cg_f64_load_inner` (re-verified from the function tail).
- Closures (round-120 lesson): Float/FloatV have none (the
  `||` on FloatV L593 is the logical-OR operator, not a
  closure head -- the audit asserts exactly that); Var has
  `|x|` in `env.iter().rev().find(|x| x.name == *v)` (free
  {v}, a dispatcher parameter) and `|c|` in
  `CUR_FN.with(|c| c.borrow().clone())` (the line-remainder
  check also sees the `v` argument of the enclosing
  `module_static::storage(...)` call -- a dispatcher parameter
  either way). All move verbatim. Two audit-script fixes
  during the round: the parameter-use counts strip `//`
  comments (the Float body comments say "high bits" / "low 16
  bits", the word `bits` there is not a use of the FloatV
  pattern variable), and the closure checker skips an empty
  `||` group (logical OR, not an empty-param closure).
- Parameter use (script counts, comments stripped): Float txt
  2, dec 1, out 1 (its `let v: f64` is a BODY local, not the
  Var pattern variable); FloatV bits 2, dec 1, out 1; Var v 3,
  env 1, out 2.
- Free names beyond the parameters, all imported by name via
  `use super::{...}` (cg_array_builtins.rs:45 already imports
  module_static, CUR_FN and the module name `shared_local`;
  f64_const is a plain fn in hbc.rs:351; float_lit is a
  sibling module, `mod float_lit;` hbc.rs:25): Float:
  float_lit, f64_const. FloatV: f64_const. Var:
  module_static, CUR_FN, Ty.
- No cg_*.rs holds any moved arm body; the new fn names
  (cg_float_builtin, cg_floatv_builtin, cg_f64_var_builtin,
  handles_float, handles_floatv, handles_f64_var) occur 0
  times in src/*.rs.
- Exhaustivity (round-137 lesson, round-140 precedent): all
  three patterns are unguarded, so a plain dispatch arm keeps
  exhaustivity -- but the dispatcher shape carries `if
  cg_x::handles_*()` (always true) on the dispatch arm, and
  guards do not count. NO explicit catch-all is added here,
  because the match already ends in an unguarded `_ =>
  unreachable!` arm that covers Float/FloatV/Var (round-140
  precedent: the LNot dispatcher has NO catch-all because the
  unguarded sibling right after it covers the variant).
- Markers: `.Lf64c` occurs 10 times in src/*.rs -- comment
  L345, Float L583, FloatV L595, Bin L667x1/L703x3/L751x2,
  emit_f64_consts L27001 -- NOT arm-specific (round-123
  lesson), so Float/FloatV probes contain NO Bin sites.
  `movsd -{}(%rbp), %xmm0` occurs ONCE in all of src/*.rs --
  the Var arm, L604 -- arm-specific.
- CONDITIONAL DEDENT (round-136 lesson + NEW): the
  Float/FloatV bodies contain multi-line format strings whose
  continuation lines sit at 4-space indent
  (`    mov ${}, %rdi`) and the Var arm's else-branch
  continuation line sits at column 0
  (`", var.off, var.off - 8));}`). A blanket `l[8:]` dedent
  would CORRUPT those lines (it would eat string content, and
  the emitted .s would change). The move script strips 8
  spaces ONLY from lines starting with >= 8 spaces and keeps
  the rest verbatim; the inverse check compares in the
  DEDENTED domain (dedent(original body) == module body)
  instead of re-indenting, because re-indenting cannot tell
  which lines were stripped. Inverse checks: 0 lines
  different (7 + 10 + 7 body lines), verified BEFORE writing
  hbc.rs (round-122 lesson). Module brace balance 19/19
  (comments stripped).

## Coverage (~/workspace/hr-gate148/probe148.py, 0 failures)

7 new probes in ~/workspace/hr-gate148/probes/, all verified
mode-stable on the before binary (probe148.py, 0 failures)
and byte-identical after (cov .s byte-identical 14/14, both
modes; probe148 after: 0 failures). Markers are counted ONLY
inside the `hbc_fn_main:` ... `.Lret_main:` segment
(round-134 lesson: the runtime helpers appended to the .s
also contain divsd/addsd and `movsd 0(%rsp), %xmm0`).

- float_lit (`? 1.5`): Float arm, Lf64c=1, packed 655361 =
  (10<<16)|1, out "\n         1.5".
- floatv_add (`? 1.5 + 2.5`): folded to FloatV(4.0), Lf64c=1,
  packed 655361, no addsd, out "\n         4.0".
- floatv_ovf (`? 9223372036854775807 + 1`): i64 overflow folds
  to FloatV, Lf64c=1, packed 1310720 = (20<<16)|0, out
  "\n 9223372036854776000".
- floatv_pow (`? 2 ^ 10`): folds to FloatV(1024.0), Lf64c=1,
  packed 655362 = (10<<16)|2, out "\n      1024.00".
- float_var (`LOCAL x := 1.5` / `? x`): Float arm (init) +
  Var arm local branch, varload=1, out "\n         1.5".
- float_static (`STATIC s := 1.5` / `? s`): Var arm
  module_static branch, staticload=1, Lf64c=0 in main (the
  static initializer is emitted at module init, outside
  main), out "\n         1.5".
- float_bin (neighbor, Bin arm NOT moved): `LOCAL x := 1.5` /
  `? x + 2.5`: Float x2 + Var (the `x` load) + Bin (addsd=1,
  lf64nt=1, lf64c=4: two literal loads + the Bin width
  constants kc/kn), out "\n         4.0".

NOT covered: `LOCAL x` / `x := 2.5` / `? x` -- the local
without initializer is Dyn, so `? x` takes the Dyn print path
and never reaches the Var arm (verified on the before binary:
varload=0 in the main segment). `? 10.0 / 4.0` does NOT fold
(the inexact division fold defers to runtime, num_fold.rs) --
it runs the Bin arm (divsd=1, lf64nt=1), so it is not a
FloatV probe. `FloatV` is produced by `fold_num_bin`
(num_fold.rs): int overflow (+,-,*), `^`, and double-operand
folds.

## Verification

- Build OK (debug + release), 9 warnings, identical to the
  before build (build148-before.log, build148-after.log,
  build148-release.log). Before binary sha 191720b3...
- cargo test 142/142 (cargotest148.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck148.log). First
  bytecheck run reported DIFF everywhere because the script
  was run from outside the repo root (round-145/146 lesson:
  relative `tests/...` paths fail silently); re-run from the
  repo root, all four green.
- Assembler gate 424/424 PASS in both modes (gate148.sh,
  list148.txt = list147.txt 241 + 7 new probes + 22 float
  manifest rows t725-t743/t750/t1073/t1366 + float fixture
  dirs; 307 .s instrument, 308 .s normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions. Templates
  unchanged vs rounds 107-147; the occurrence count drifted
  1548 -> 1564 across rounds 133-148 from slotted template
  mentions in module header comments (round-120 lesson: 21
  such mentions found in cg_*.rs headers, e.g.
  cg_dynchain.rs 6, cg_lnot_dyn.rs 5, cg_dispbox.rs 3); the
  new module itself contributes only its 2 moved
  `.Lf64c{}` bodies, which were already counted in hbc.rs
  before the move.
- Full manifest --instrument: 1993/1993 (header instrument
  true; results.tsv 1993 rows, all pass=true, 0 FAIL lines;
  gen/linux-full-instrument-r148, manifest-instrument.log).
- Full manifest normal: 1992/1993 (header instrument false;
  results.tsv 1993 rows, 1992 pass=true; the only FAIL is the
  expected t230_registry_guard instrument-only guard;
  gen/linux-full-normal-r148, manifest-normal.log).

## Next candidate

The next function that still holds inline codegen in
`cg_f64_load_inner` is the Bin arm (~110 lines, L582
post-splice): nested, complex (dyn_div, imm_rhs_f64 fold,
float_var_rhs fast path, `^` pow and `%` fmod sequences,
dec metadata, asymmetric width rule) -- a bigger study, not
a one-round verbatim move of the same shape; the Seq arm
(5 lines, L574) and the Call|Send arm (6 lines, delegates to
cg_expr) are the remaining small arms. Beyond
`cg_f64_load_inner`: `cg_expr`'s trailing I64-metadata match
(Var arm ~10 lines) and `cg_value`'s all-strings ArrLit block
(~22 lines, needs the `return helper(...)` call-site form).
`cg_stmts` stays blocked for verbatim moves (arms `continue`
the loop; needs a restructuring study).
