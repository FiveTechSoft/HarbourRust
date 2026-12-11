# HBC-SPLIT-CG-EXPR-I64-VAR-2026-12-10

Round 151 (2026-12-10): the I64-metadata `Var` arm of `cg_expr`
moved whole to new `src/cg_expr_i64_var.rs` (90 lines) as one
dispatch arm, same shape as rounds 54-150. No commit, no push.

Round 150 moved the Bin arm of `cg_f64_load_inner`, leaving that
function with no inline codegen arm at all. The round-150 note
named this arm as the next candidate; this round studied it on
its own and moved it.

## What moved

- `Expr::Var(id)` L14971-L14980 (10 lines, body 8 lines) ->
  `cg_expr_i64_var_builtin`

The dispatch arm stays exactly where the arm stood (first arm of
the I64-metadata match, after the `match e {` line, before the
Inc|Set|Seq arm). Post-splice, verified by re-reading the
written file (round-125 lesson): Var dispatch L14972 (prev
L14971 `match e {`, next L14973 the routes comment),
`mod cg_expr_i64_var;` at L131 (after `mod cg_f64_bin;`).

hbc.rs: 29,037 -> 29,029 lines (-8 net: 10-line span -> 1
dispatch line + 1 `mod` line).

## Why this arm (audit before choosing)

- `cg_expr` I64-metadata Var arm (10 lines): a single `find`
  closure `|v| v.name == *id` capturing only the dispatcher
  parameter `id`; three sub-branches (plain I64 slot, byref
  metadata slot, else zero). No return/break/continue, no fresh
  labels, no other closures. CHOSEN.
- `cg_value` all-strings ArrLit block (~22 lines): ends in
  `return;` inside an `if let` chain -- the call site would need
  the `return helper(...)` form. Left as the next candidate.
- `cg_stmts`: BLOCKED for verbatim moves (arms `continue` the
  `for` loop; round-148 note). `parse_stmts`/`check_stmts`:
  parser/checker, out of scope.

## Audit (~/workspace/hr-gate151/audit151.py, AUDIT151 OK)

- The pattern hits exactly once in the `cg_expr` span;
  `Expr::Var` occurs nowhere else in the span (round-142
  lesson: assert on the arm, not on flat mentions).
- Braces 6/6, raw counts including format `{}` pairs (the two
  format strings hold one balanced pair each; the arm holds no
  comments at all).
- `return`/`break`/`continue` (word-boundary regex, counted on
  CODE lines): 0/0/0. The match closes as the last statement
  of `cg_expr` (re-verified from the function tail). The min/max
  head block's mid-function `return;` (L14956) is UPSTREAM of
  the match and untouched by the move -- return-equivalence was
  re-verified from scratch for `cg_expr`, not assumed from
  `cg_expr_inner` (the task note for this round): the moved arm
  contains no `return`, so the early return's behaviour cannot
  change.
- Closures (round-120 lesson): exactly ONE closure head, `|v|`
  on L14972 -- `env.iter().rev().find(|v| v.name == *id)` --
  `v` is the closure's own parameter, it captures only `id`, a
  dispatcher parameter, so it moves verbatim. No other `|` in
  the arm.
- Parameter use (script counts, comments stripped): id 1, env 1,
  out 3; sigs/strs/target/e 0. `v` (7) is a BODY local (the
  `let v` binding + closure parameter + its uses).
- Free names beyond the parameters, all imported by name via
  `use super::{...}`: i64_meta_ref (plain fn hbc.rs:14940),
  Ty (enum hbc.rs:297), CgLocal (struct hbc.rs:14887).
  Precedent: cg_var.rs already imports CgLocal and Ty by name.
- The dispatcher takes `id: &String` -- the exact binding type
  the match on `&Expr` gives the arm (match ergonomics).
- No cg_*.rs holds the Var arm body (full-body chunk check);
  the new fn names (cg_expr_i64_var_builtin, handles_i64_var)
  occur 0 times in src/*.rs; `mod cg_expr_i64_var;` was absent.
- Exhaustivity (round-137 lesson, round-140 precedent): the
  pattern is unguarded in the original, so a plain dispatch arm
  keeps exhaustivity -- but the dispatcher shape carries
  `if cg_expr_i64_var::handles_i64_var()` (always true) on the
  dispatch arm, and guards do not count. NO explicit catch-all
  is added here, because the match already ends in an unguarded
  `_ =>` arm that covers Var.
- Markers: the arm emits NO fresh labels and NO label templates
  (no fresh_lbl call, no label literal in the arm text), so the
  label-collision audit totals cannot move. The new module
  header mentions NO label literal literally (round-120/148
  lesson; the move script asserts it).

## Coverage: which shapes reach the arm (measured, not assumed)

A temporary `eprintln!` probe in `cg_expr` (added, built,
measured, then REVERTED -- the tree was restored from the
pre-round copy and the rebuilt binary is byte-identical to the
before binary, sha e10d5e9d) showed the arm fires for a bare
I64 Var through `cg_expr` call sites such as array-literal
items (`cg_array_value`), `Str()` args, and array indices --
including shapes that do NOT reach it: `? n`, `RETURN n`,
`show(n)` and `PRIVATE d := n` all evaluate the Var through
`cg_value`, not `cg_expr`, so they never touch this arm.

Two readings corrected during the study (worth keeping, because
the first reading said the opposite):

- `cg_var`'s I64 group loads ONLY the value word
  (`mov -off(%rbp), %rax`, round-144 cg_var.rs). The
  `mov -N(%rbp), %rdx` line seen after it IS the metadata
  arm's branch-1 emission, not a duplicate load.
- `cg_var`'s RefI64 load is value-only through the pointer
  (`mov -off(%rbp), %r11; mov (%r11), %rax`). The
  `mov 8(%r11), %rdx` line seen after it IS the branch-2
  emission.

Probes in ~/workspace/hr-gate151/probes/, all verified
mode-stable on the before binary (probe151.py, 0 failures)
and again 0 failures on the after binary:

- var_i64: `LOCAL n := 2` / `? a[n]` -- branch 1 once
  (`hbc_fn_main` segment: `mov -8(%rbp), %rdx` x1).
- var_refmeta: `show(@x, a)` with `p := p + 1` / `? a[p]` --
  branch 2 twice, in the byref variant `hbc_fn_show__br10`
  (mask 10: param 0 byref): `mov 8(%r11), %rdx` x2. The plain
  `hbc_fn_show` variant is NOT counted (base variant, plain
  I64 materialization). Note: `show(@x)` with a read-only `p`
  is rejected by the checker ("argument 1 of `show` must be a
  dynamic value, got an integer"); the `p := p + 1` write is
  what makes the byref call admissible (t633 precedent).
- var_refplain: module `STATIC s := 2` / `? a[s]` in show --
  branch 2 once (`hbc_fn_show`: `mov 8(%r11), %rdx` x1).
  All three print 20 (`a[2]`).

Branch 3 (else, zeroed metadata word) has NO
checker-admitted probe and is documented as defensive: every
RefI64 source is in the `I64_META_REFS` set -- a byref I64
parameter (inserted when the sig parameter is I64), a module
STATIC (in the refs set of every function, measured:
`meta_ref=true` for `s` inside `show`), a persistent block
cap of a STATIC. The one route that would escape the set, a
byref Bool parameter (sig Bool maps to RefI64 but is only
inserted when the sig is I64), is rejected by the checker:
`@` on a Bool local fails with "must be a dynamic value, got
a boolean", and a function-local STATIC is not visible in
other functions ("undefined variable"). The else arm moves
verbatim and is covered by the byte-identical gate plus the
full manifest.

## Verification

- Build OK release, 9 warnings identical to before
  (build151-before/after.log; before binary sha e10d5e9d...,
  after 49c520c9...), cargo test 142/142 (cargotest151.log),
  hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck151.log). First bytecheck run DIFFed on all
  four: the script was launched from the wrong cwd, so its
  relative `tests/...` paths missed and no exe was built --
  harness slip, not a code difference; re-run from the repo
  root passes.
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header + 1993
  rows, all pass=true; 0 FAIL lines), normal 1992/1993
  (header instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard), remote verified at start and end:
  920a742, no changes; no rebase or merge. No commit, no push.
- Gate inputs and before binary in ~/workspace/hr-gate151/.
  Assembler gate 443/443 PASS in both modes (list151.txt =
  list150.txt 440 + 3 new probes; 326 .s instrument, 327 .s
  normal, 0 differences).
- New note docs/HBC-SPLIT-CG-EXPR-I64-VAR-2026-12-10.md.
  Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical to
  round 150; the new module contributes no label templates.
- Accumulated unpushed patch: 10 modified files + 141 new
  notes + 126 new modules; real figure hbc.rs 52,081 (HEAD)
  -> 29,029 lines.
- Round 152 started (next candidate: the `cg_value`
  all-strings ArrLit block, ~22 lines, with the `return
  helper(...)` call-site form).
