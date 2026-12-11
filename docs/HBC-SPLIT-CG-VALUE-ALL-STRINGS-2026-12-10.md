# HBC-SPLIT-CG-VALUE-ALL-STRINGS-2026-12-10

Round 152 (2026-12-10): the all-strings `ArrLit` block of `cg_value`
moved whole to new `src/cg_value_all_strings.rs` (68 lines) as one
helper call, same shape as rounds 54-151. No commit, no push.

Round 151 moved the I64-metadata `Var` arm of `cg_expr` and named
this block as the next candidate; this round studied it on its own
and moved it. The study's question -- whether the `return` inside
the block blocks a verbatim move -- answers itself from the
siblings: the block ends in `return;` and its four neighbours in
the same `if let` chain (darr3, darr2, darr1, darrdyn) already call
their helpers in exactly the `return helper(...)` form, so the
trailing return moves to the call site and the helper body is the
block verbatim minus that one line.

## What moved

- `cg_value` all-strings block L15907-L15926 (20 lines, body
  L15908-L15925, 18 lines) -> `cg_value_all_strings_literal`

The guard stays at the call site (it is a pure predicate over
`es`; its one-letter closure does not move). Post-splice, verified
by re-reading the written file (round-125 lesson): guard L15908,
dispatch call L15909, close L15910; `mod cg_value_all_strings;`
at L132 (after `mod cg_expr_i64_var;`).

hbc.rs: 29,029 -> 29,013 lines (-16 net: 20-line block -> 3
dispatch lines + 1 `mod` line).

## Why this block (audit before choosing)

- `cg_value` all-strings block (20 lines): guard hits once in the
  `cg_value` span; body braces 10/10 raw (format pairs plus the
  `{tag 2, owned copy}` pair in the first comment line), 2/2 on
  code lines with strings and comments stripped; return / break /
  continue 1/0/0 on code lines (word-boundary regex, comments
  stripped first -- the single return is the trailing one, which
  moves to the call site, so return-equivalence is by
  construction, not by the match-is-last-statement argument: this
  is an `if` block, not a match arm, and the function tail after
  it -- the darr1 and darrdyn arms, then the `Str` / `cg_expr`
  fall-through -- was re-read and is untouched); no vertical bar
  at all in the moved body; parameter use es 2, strs 2, out 6,
  env / sigs / target 0; the loop locals (index, element binding,
  length, string binding, string-table index) move with the body;
  the only free name beyond the parameters is the expression enum,
  imported by name. CHOSEN.
- `cg_expr` min/max head block: still not a verbatim arm move
  (mid-function return, round-148 note). `cg_stmts`: BLOCKED for
  verbatim moves (arms `continue` the `for` loop).
  `parse_stmts` / `check_stmts`: parser/checker, out of scope.

## Audit (~/workspace/hr-gate152/audit152.py, AUDIT152 OK)

- The guard pattern hits exactly once in the `cg_value` span;
  the block closes at L15926 by brace depth.
- Braces 10/10 raw, including format pairs and the comment pair;
  2/2 on code lines (strings/comments stripped).
- `return` / `break` / `continue` (word-boundary regex, counted
  on CODE lines): 1/0/0. The raw count is also 1 -- no `return`
  hides in a comment or a string.
- Closures (round-120 lesson): zero `|` in the moved body; the
  guard line itself holds the single `|x|` closure, which stays
  at the call site.
- Parameter use (script counts, comments stripped): es 2, strs 2,
  out 6; env/sigs/target 0. `e` occurs twice (the `for` binding
  plus its use); `i` 3x (binding + 2 cell offsets); `m` 4x
  (binding + alloc + header + trailing length); `s` 3x (binding
  + push + length); `idx` 2x.
- Free names beyond the parameters, all imported by name via
  `use super::{...}`: only `Expr` (the `Expr::Str` path in the
  loop; `Str` is its variant, not a separate name).
- No cg_*.rs holds the body chunk; the new names
  (`cg_value_all_strings`, `cg_value_all_strings_literal`) occur
  0 times in src/*.rs; `mod cg_value_all_strings;` was absent.
- Markers: the block emits NO fresh labels and NO label
  definitions (one string-table reference, defined elsewhere),
  so the label-collision audit totals cannot move. The new module
  header mentions NO label literal literally (round-120/148
  lesson; the move script asserts it) and its comment block holds
  no braces.
- The move script (move152.py) verified verbatim BEFORE writing
  hbc.rs (round-122 lesson), including the exact spacing of the
  cell-offset line (no space after the commas) and the plain-string
  stack-save line; the conditional dedent (strip 8 spaces only
  from lines starting with >= 8 spaces, round-148 lesson) passes
  its inverse check in the dedented domain (re-indent reproduces
  the original body lines).

## Coverage: which shapes reach the block (measured, not assumed)

Probes in ~/workspace/hr-gate152/probes/, all verified
mode-stable on the before binary (probe152.py, 0 failures) and
again 0 failures on the after binary:

- allstr_two: `LOCAL a := { "aa", "bb" }` / `? a[1]` / `? a[2]` /
  `? LEN(a)` -- tag-2 cells x2, owned-copy calls x2, alloc x1.
  Output `\naa\nbb\n         2`.
- allstr_one: single-element `{ "only" }` -- tag-2 cells x1.
  Output `\nonly\n         1`.
- allstr_ret: `RETURN { "xx", "yy" }` from `getarr()`, read in
  `Main` -- the block fires in `hbc_fn_getarr`, not main.
  Output `\nxx\nyy`.

Marker discipline (round-123 lesson): tag-2 cell stores are the
arm-specific shape -- the sibling darrdyn arm stores strings
with tag 4, so a tag-4 count pinned at 0 separates this arm from
its sibling; the owned-copy and alloc counts are pinned as
stability counts. Counts are taken only inside the firing
function's segment (round-134 lesson).

Dropped candidate: `? { "aa", "bb" }[2]` -- the parser rejects
indexing a literal directly ("expected `,` or `}` in the array
literal"), so it never reaches `cg_value` and has no probe.

## Verification

- Build OK release, 9 warnings identical to before
  (build152-before/after.log; before binary sha 49c520c9...,
  after 48640a95...), cargo test 142/142 (cargotest152.log),
  hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck152.log).
- Instrument manifest 1993/1993 row-audited (header instrument
  true; results.tsv 1998 lines = 5 header + 1993 rows, all pass
  true; 0 false), normal 1992/1993 (header instrument false;
  results.tsv 1998 lines; only FAIL t230_registry_guard), remote
  verified at start and end: 920a742, no changes; no rebase or
  merge. No commit, no push.
- Gate inputs and before binary in ~/workspace/hr-gate152/.
  Assembler gate 446/446 PASS in both modes (list152.txt =
  list151.txt 443 + 3 new probes; 329 .s instrument, 330 .s
  normal, 0 differences).
- New note docs/HBC-SPLIT-CG-VALUE-ALL-STRINGS-2026-12-10.md.
  Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical to
  round 151; the new module contributes no label templates.
- Accumulated unpushed patch: 10 modified files + 142 new
  notes + 127 new modules; real figure hbc.rs 52,081 (HEAD)
  -> 29,013 lines.
- Round 153 started (next candidate: `cg_darr1_literal`,
  hbc.rs L15931-L15947, 17 lines, single call site in `cg_value`
  -- a whole top-level fn move, not a dispatcher arm, needs its
  own study; its free name is the flat-emit helper. The sibling
  `cg_darrdyn_literal`, L15956-L15978, 23 lines, has 4 call sites
  -- `cg_value`, `cg_send.rs`, and two more in hbc.rs -- and comes
  after it).
