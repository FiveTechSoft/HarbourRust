# HBC-SPLIT-CG-DARR2-2026-12-10

Round 155 (2026-12-10): the whole top-level function
`cg_darr2_literal` moved to new `src/cg_darr2_literal.rs`
(98 lines) as two module-qualified calls, same shape as
rounds 54-154. No commit, no push.

Round 154 moved `cg_darrdyn_literal` and named this function
as the next candidate (darr3 calls darr2 for nested literals,
so darr2 goes first unless its study says otherwise),
flagging the study point that both darr2 and darr3 take the
full `(es, env, sigs, strs, out, target)` signature, unlike
darr1/darrdyn -- the study had to settle the `env`/`sigs`/
`target` uses before moving. The study (audit155.py,
AUDIT155 OK) says it is separable entire: the function
returns `()`, has two call sites, and contains no `return` /
`break` / `continue`, so there is no return-equivalence
argument to make at all -- the `cg_value` call site keeps
its `return helper(...)` shape, only qualified with the
module path, the exact form the all-strings arm took in
round 152 and darr1 in round 153, darrdyn in round 154; the
darr3 call site is a plain statement.

## What moved

- `cg_darr2_literal` L15468-L15502 (35 lines), no header
  comment of its own (the comment above `cg_darr3_literal`
  describes the 3-level literal) -> `pub(crate) fn
  cg_darr2_literal` in `src/cg_darr2_literal.rs`

The guards stay at the call sites (pure predicates over
`es`, never part of the function). Post-splice, verified by
re-reading the written files (round-125 lesson): the darr3
call site is now L15460
(`cg_darr2_literal::cg_darr2_literal(inner, env, sigs, strs,
out, target);`); the cg_value dispatch call is now L15873
(`return cg_darr2_literal::cg_darr2_literal(es, env, sigs,
strs, out, target);`) with its guard directly above it and
the darr3 guard + return + `}` above that; `mod
cg_darr2_literal;` at L128 (after `mod cg_darrdyn_literal;`);
the next function's comment ("Evaluate any expression whose
value might be a Str") now at L15469, one blank line after
darr3's close. The prose comment mentions of
`cg_darr2_literal` in hbc.rs L21540 (now L21540), in
`src/cg_darrnew.rs:35` and in
`src/cg_generic_call_builtins.rs:226` ("same shape as
cg_darr2_literal's inner block") are left untouched: they
refer to the function by name, which still identifies it
(they are not `use super` import lists, the only comments
round 154 updated).

## Study points (the round-154 demands, all settled)

- ENV: passed to `cg_expr` (1x) and `expr_ty` (2x) per inner
  element -- it resolves locals and types of each inner
  element expression. Proved by the darr2_param probe: a
  function parameter is read from its env slot
  (`mov -16(%rbp), %rax` / `mov -8(%rbp), %rdx`).
- SIGS: the same -- passed to `cg_expr` (1x) and `expr_ty`
  (2x) per inner element (callee signatures for inner
  calls).
- TARGET: passed to `cg_expr` (1x) per inner element
  (target platform affects inner codegen), plus the trailing
  `let _ = target;` no-op use, which moves verbatim (the
  parameter is already used by the `cg_expr` call, so the
  `let _` is redundant but kept).
- STRS: passed to `cg_expr` only -- inner Str literals
  would register in the shared string table, but the checker
  rejects Str inner elements, so darr2 itself never pushes
  to `strs`.
- STACK BASE: both pointers ride the stack because the
  `cg_expr` calls inside the inner loop may clobber
  caller-saved registers: `sub $48, %rsp` on entry,
  `(%rsp)` = outer ptr, `8(%rsp)` = current child ptr;
  every inner-element store reloads with
  `mov 8(%rsp), %r11`, every child install reloads with
  `mov (%rsp), %r11`; tail restores with
  `mov (%rsp), %rax` / `mov $k, %edx` / `add $48, %rsp`.
  No register-carried base (`mov %rax, %r11` absent from
  the body -- the occurrences in emitted code are
  `cg_i64_tagged`'s own prologue, one per I64 element).
- ALLOC: raw format strings, NOT via `vas`, so all three
  allocs stay `call hbc_alloc` in both modes (no valloc
  rewrite -- round-154 lesson (1), same as darrdyn).
- INNER TAGGING: I64 elements go through `cg_i64_tagged`;
  Bool elements get tag 3 inline
  (`mov %rax, %rdx` / `mov $3, %eax`); every other type
  relies on `cg_expr` leaving (tag, payload) in (rax, rdx)
  itself. `cg_i64_tagged` computes the tag as 9 * rdx, so
  the stored tag is 9 for literals (`cg_expr` leaves rdx=1)
  and 0 for index reads (`cg_expr` leaves rdx=0) -- the
  header comment's "tag 0 = integer" (darr1/darrdyn notes)
  is the index-read shape; the literal shape is tag 9.
  The darr2_idx probe pins the tag-0 shape.
- The `Ty::Bool` branch is DEFENSIVE and unreachable
  through the checker: hbc.rs L9515 (the DArr2 check in
  `type_expr`) requires every inner element to type as
  `Ty::I64 | Ty::Dyn` and rejects anything else with
  "nested array elements are tagged scalars (integer or
  NIL)". Verified directly on the before binary: a Bool
  inner element (`{{.T., 2}, {3, 4}}`) and a Str inner
  element (`{{"x", 2}, {3, 4}}`) are both compile rejections
  (round-151 lesson: document the defensive branch, do not
  force a probe). The `_ => unreachable!("checked")` arm is
  pre-checked the same way, by the `cg_value` guard (only
  ArrLit/DArrNew reach here) and by darr3's own match.
  Admissible inner-element shapes are therefore: Int
  literals, NIL (takes neither tagging branch -- `cg_expr`
  leaves (1, 0) itself), I64-typed variables/reads
  (parameters, index reads of static arrays), and Dyn-typed
  values in principle (no admissible Dyn-typed probe was
  found: parameters and index reads both type as I64 here).

## Coverage

PASS in both modes, before and after (probe155.py,
FAILURES: 0): 5 new probes in
~/workspace/hr-gate155/probes/ -- darr2_int
({{1, 2}, {3, 4}}, reads + LEN, out "\n         1\n
         2\n         3\n         4\n         2"),
darr2_nil ({{1, NIL}, {NIL, 4}}, out "\n         1\nNIL
\nNIL\n         4\n         2"), darr2_param (show(x)
builds {{x, 2}, {3, 4}}, arm fires in hbc_fn_show, out
"\n         5\n         4\n         2"), darr2_idx (static
array {10, 20} in frame slots, no alloc, then {{b[1], 2},
{3, 4}}, out "\n        10\n         4"), darr2_ret
(RETURN {{7, NIL}, {NIL, 9}} from getarr(), arm fires in
hbc_fn_getarr, out "\n         7\nNIL\nNIL\n         9");
markers counted only in the firing fn segment: alloc 3
(outer + 2 children), valloc 0 (pinned), imul9 = I64
elements (4/2/4/4/2), tag3 0 (pinned -- the Bool branch
never fires), sub48 1 / add48 1, childptr 4 (one per inner
element), outerptr 2 (one per child), stackbase 2 in main
and show (arm entry + caller spill on assignment to a
local) / 1 in getarr (direct RETURN, no spill), r11base =
imul9 in every probe (cg_i64_tagged's prologue, not a
register-carried base). `call hbc_strcpy` is NOT asserted
anywhere: darr2 never emits it (Str elements are
checker-rejected); the counts in main/show segments come
from the `?` prints (hbc_float_clone path).

## Verification

- Build OK release, full rebuild (touch + rebuild 1m27s,
  build155-after.log), 9 warnings identical to before
  (build155-before.log, 1m26s; before binary sha
  8997b3d8..., identical to round 154's after binary,
  confirming the tree is exactly the round-154 end state;
  after binary sha 6c4a102e...).
- cargo test 142/142 (cargotest155.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs
  expectation in both modes (bytecheck155.log).
- Instrument manifest 1993/1993 row-audited (header
  instrument true; results.tsv 1998 lines = 5 header +
  1993 rows, all pass true), normal 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard), remote verified at start and end:
  920a742, no changes; no rebase or merge. No commit, no
  push. Gate inputs and before binary in
  ~/workspace/hr-gate155/.
- Assembler gate 463/463 PASS in both modes
  (list155.txt = list154.txt 452 + 5 new probes + 6
  existing darr2 fixtures -- t183_md_lit_read,
  t1465_aview_children, t1474_aview_idxconsume,
  t1493_stepd_recur, t186_md_len, t187_md_aadd_sub;
  344 .s instrument, 345 .s normal, 0 differences).
- Label-collision audit (tools/audit_labels.py): 533
  templates, 1564 occurrences, 0 collisions -- identical
  to round 154; the new module contributes no label
  templates (the 155-before log is the 154-after log: the
  tree was untouched between rounds).
- Harness slips this round: (1) the move script's
  post-splice assert indexed the darr3 guard two lines
  above the cg_value call site, but the darr3 `return` and
  its closing `}` sit between the two guards -- the assert
  was wrong, the splice was right (verified by direct
  re-read; the script was fixed to check ci-4/ci-3/ci-2
  and the verification re-run standalone, MOVE155 OK).
  (2) bytecheck155.sh run from $HOME reported DIFF on all
  four checks -- it uses relative `tests/...` paths and
  must run from the repo root (the gate script cds to
  $ROOT itself, bytecheck does not); re-run from the repo
  root, all four byte-exact. The first DIFF was a harness
  artifact (missing .exe files, "No such file" on stderr),
  not a regression.

Accumulated unpushed patch: 10 modified files + 145 new
notes + 130 new modules; real figure hbc.rs 52,081 (HEAD)
-> 28,928 lines.

## Next candidate

`cg_darr3_literal` (hbc.rs L15445 post-splice) -- the last
remaining literal helper in the `cg_value` ArrLit chain.
It takes the same full `(es, env, sigs, strs, out, target)`
signature; its study must settle the same env/sigs/target
uses (its children go through `cg_darr2_literal`, now
module-qualified, for the 2-level case) and its own stack
shape (`sub $16, %rsp`, one slot: the outer ptr only).
