# HBC-SPLIT-CG-DARRDYN-2026-12-10

Round 154 (2026-12-10): the whole top-level function
`cg_darrdyn_literal` moved to new `src/cg_darrdyn_literal.rs`
(77 lines) as four module-qualified calls, same shape as
rounds 54-153. No commit, no push.

Round 153 moved `cg_darr1_literal` and named this function as
the next candidate, flagging two study points: the stack-riding
base pointer (`hbc_strcpy` may clobber caller-saved registers)
and the mutation of the `strs` table. The study (audit154.py,
AUDIT154 OK) says it is separable entire: the function returns
`()`, has four call sites, and contains no `return` / `break` /
`continue`, so there is no return-equivalence argument to make
at all -- the `cg_value` call site keeps its `return
helper(...)` shape, only qualified with the module path, the
exact form the all-strings arm took in round 152 and darr1 in
round 153; the other three call sites are plain statements.

## What moved

- `cg_darrdyn_literal` L15936-L15958 (23 lines) + its 7-line
  header comment L15929-L15935 -> `pub(crate) fn
  cg_darrdyn_literal` in `src/cg_darrdyn_literal.rs`

The guards stay at the call sites (pure predicates over
`es`/`e2`, never part of the function). Post-splice, verified
by re-reading the written files (round-125 lesson): dispatch
call L15917 (`return
cg_darrdyn_literal::cg_darrdyn_literal(es, strs, out);`) with
the guard directly above it; the other two hbc.rs call sites
at L20461 (ArrLit match) and L20721 (Dyn slot); `mod
cg_darrdyn_literal;` at L127 (after `mod cg_darr1_literal;`);
the `cg_array_value` comment now at L15930, one blank line
after `cg_value`'s close. In `src/cg_send.rs` the call site
is now L263 (`cg_darrdyn_literal::cg_darrdyn_literal(match e2
{ ... }, strs, out)`); its `use super::{cg_darrdyn_literal,
...}` import line is UNTOUCHED -- it now imports the module,
the `method_results::send` idiom (import the module name,
call `module::fn`); its header comment was updated to list
`cg_darrdyn_literal` as a module instead of a fn.

hbc.rs: 28,993 -> 28,963 lines (-30 net: 7 comment + 23 fn
lines removed, 1 trailing blank removed, 1 `mod` line added).

## Why this function (audit before choosing)

- `cg_darrdyn_literal` (23 lines): fn at L15936, closes
  L15958; braces 21/21 raw (format `{}` pairs count), 6/6 on
  code lines with strings and comments stripped; return /
  break / continue 0/0/0 on code lines (word-boundary regex,
  comments stripped first -- raw return count also 0); no
  vertical bars (no closures); parameter use es 3 / strs 3 /
  out 10; locals m 4 / i 9 / e 2 / v 2 / b 2 / s 3 / idx 2 move
  with the body. Free names beyond parameters, locals and
  std: only `Expr` (enum), imported by name via `use super`.
  Four call sites (L15916 pre-move in `cg_value`, L20491,
  L20751, `src/cg_send.rs:262`). No `fresh_lbl`, no label
  definitions; the single `.L` reference is a `.Lstr{}`
  string-table reference in the Str arm (the shared table
  arrives via the `strs` parameter), so the label-collision
  audit totals cannot move; the new module's header mentions
  no label literal literally (round-120 lesson).
- Stack base, settled: the base pointer rides the stack
  because `hbc_strcpy` may clobber caller-saved registers --
  `sub $16, %rsp` / `mov %rax, (%rsp)` on entry, every element
  arm reloads the base with `mov (%rsp), %r11` (4x), the tail
  restores it with `mov (%rsp), %rax` / `add $16, %rsp`. All
  of it is inside the moved body; no caller cooperation, no
  register-carried base (`mov %rax, %r11` absent).
- `strs` mutation, settled: the Str arm appends only through
  the `&mut Vec<String>` parameter (`strs.len()` /
  `strs.push(s.clone())`); the emitted `.Lstr{}` reference
  indexes that same shared table. No other table state is
  touched.
- New vs round 153: darrdyn emits the alloc as a raw format
  string, NOT through `vas::emit_flat`, so vas does NOT
  rewrite it -- the call stays `call hbc_alloc` in BOTH modes
  and `call hbc_valloc` is 0. The round-153 valloc marker
  belongs to the vas-emitting darr1 arm only; counting valloc
  here would be a harness error.
- Pre-existing mismatch, recorded not fixed: the moved header
  comment says "tag 0 = integer" but the code emits tag 9 for
  `Int` (Dyn integer literal provenance, asm_helpers.rs:8103)
  -- the same mismatch round 153 recorded for darr1. Verbatim
  move; the comment is not touched.

## Coverage

PASS in both modes, before and after (probe154.py, FAILURES:
0): 3 new probes in ~/workspace/hr-gate154/probes/ --
darrdyn_mix (`{ 1, "x", .T., NIL }`, tag-9 x1 + tag-3 x1 +
tag-4 x1, out "\n         1\nx\n.T.\nNIL\n         4"),
darrdyn_str (`{ 1, "ab" }`, tag-9 x1 + tag-4 x1, out
"\n         1\nab\n         2"), darrdyn_ret (`RETURN { 7,
"s", NIL }` from getarr(), arm fires in hbc_fn_getarr, out
"\n         7\ns\nNIL"). Markers counted only inside the
firing function's segment (round-134 lesson): tag9 / tag3 /
tag4 cell stores, `call hbc_alloc` 1 (see above), `mov %rax,
(%rsp)` (arm entry + the caller's spill of the new array for
the tag-8 install in main: 2; arm only in getarr: 1),
`sub $16, %rsp` (same split), `mov %rax, %r11` pinned at 0
(the darrdyn shape never rides the base in a register).
`tag1` (`movq $1, N(%r11)`) is COMPOSITE, not NIL-specific:
the NIL arm's tag store plus a Log-true payload store (`.T.`
writes 1 as the payload) -- mix 2, ret 1, str 0. `call
hbc_strcpy` is asserted only for darrdyn_ret (1, arm only in
getarr); in main the `?` prints of string values add further
calls (mix 5 total, str 3 total), so it is not arm-specific
there (round-123 lesson).

## Verification

- Build OK release, full rebuild (touch + rebuild,
  build154-after.log, 1m24s), 9 warnings identical to before
  (build154-before.log; before binary sha c684da55...,
  identical to round 153's after binary, confirming the tree
  is exactly the round-153 end state; after binary sha
  8997b3d8...).
- cargo test 142/142 (cargotest154.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck154.log).
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header + 1993
  rows, all pass true), normal 1992/1993 (header instrument
  false; results.tsv 1998 lines; only FAIL
  t230_registry_guard).
- Remote verified at start and end: 920a742, no changes; no
  rebase or merge. No commit, no push. Gate inputs and before
  binary in ~/workspace/hr-gate154/.
- Assembler gate 452/452 PASS in both modes (list154.txt =
  list153.txt 449 + 3 new probes; 335 .s instrument, 336 .s
  normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical to
  round 153; the new module contributes no label templates.
  (The 154-before log is the 153-after log: the tree was
  untouched between rounds, so it is the exact pre-move tree.)
- Harness slip this round: list154.txt briefly held 8
  garbage lines (a `cat >>` of a probe file instead of its
  path) -- caught and fixed before running the gate (452
  lines verified, no `PROCEDURE`/`LOCAL` lines left); and the
  move script's first draft indexed the body lines wrong
  (BODY[1]/[18]/[23]/[24] instead of [2]/[9]/[14]/[15]) --
  caught by reading the span, fixed before running, MOVE154
  OK on the first run.

Accumulated unpushed patch: 10 modified files + 144 new
notes + 129 new modules; real figure hbc.rs 52,081 (HEAD) ->
28,963 lines.

## Next candidate

`cg_darr2_literal` (hbc.rs L15468 post-splice, 23 lines
pre-move shape) and `cg_darr3_literal` (L15444) -- the
remaining literal helpers in the `cg_value` ArrLit chain;
darr3 calls darr2 for nested literals, so darr2 goes first
unless its study says otherwise. Both take the full
`(es, env, sigs, strs, out, target)` signature, unlike
darr1/darrdyn, so their study must settle the `env`/`sigs`/
`target` uses before moving.
