# HBC split: the `Inc` arm of `cg_expr_inner` → `src/cg_inc.rs` (round 143, 2026-12-09)

Split of `src/hbc.rs`, same method as rounds 14-142. No commit, no push
(local round; the accumulated patch still awaits a rebase onto remote
`920a742` before its push).

## What moved

The single unguarded `Expr::Inc(id, delta, prefix)` arm of
`cg_expr_inner`, pre-move L15639-L15660 (22 lines: 1 pattern, 20 body
lines, 1 closing line), immediately after the round-142 LAnd/LOr/Cmp
catch-all and before the `Var` arm. It moved whole to the new module
`src/cg_inc.rs` (114 lines, measured) as dispatcher + `handles()`:

- `pub(crate) fn handles() -> bool` — always true; the original
  pattern is unguarded (cg_index_builtins / cg_lnot precedent).
- `pub(crate) fn cg_inc_builtin(id: &String, delta: &i8, prefix: &bool,
  env: &[CgLocal], out: &mut String)` — the three payload bindings
  as references (`Expr::Inc(String, i8, bool)`, hbc.rs:941) plus
  (env, out); every parameter is used, none `_`-prefixed. No `sigs` /
  `strs` / `target` / `e`: the body uses id 1, delta 2, prefix 2,
  env 1, out 13, `fresh_lbl` 1, `i64_meta_ref` 2, `Ty` 4 (Dyn 1,
  RefI64 1, I64 2).
- `use super::{fresh_lbl, i64_meta_ref, CgLocal, Ty};` — `Ty` is
  needed for the guard comparisons (round-126 lesson).
- Catch-all REQUIRED (E0004, round-137 lesson): no later arm in
  `cg_expr_inner` matches Inc (next arm is Var), so
  `Expr::Inc(..) => unreachable!("inc handled by cg_inc"),`
  follows the dispatch arm. Really unreachable (`handles()`
  always true), emits nothing.

Post-splice (verified by re-reading, round-125 lesson): dispatch arm
L15640, catch-all L15641, `Var` arm L15642, `mod cg_inc;` L123 (after
`mod cg_land_lor_cmp;`). hbc.rs: 29,422 -> 29,403 lines (net -19:
22-line arm → dispatch + catch-all + mod line).

## Separability audit (`~/workspace/hr-gate143/audit143.py`, AUDIT143 OK)

- Single contiguous run, found by exact pattern text restricted to
  the cg_expr_inner span — the text occurs in many other functions,
  but within the span it hits ONCE (L15639).
- 0 `return` / 0 `break` / 0 `continue` (word-boundary regex,
  round-119 lesson); the match closes as the last statement of
  `cg_expr_inner`, so a return inside would be equivalent anyway.
- ONE closure `|v| v.name == *id` (round-120 lesson): it moves
  verbatim because it captures only `id`, a dispatcher parameter.
- Braces 19/19 in the span (round-139/142 lesson: the format
  braces count). The first pass asserted 18/18 and failed: the
  Dyn format string carries THREE brace pairs, not two — 1 `{}`
  for the offset plus 2 `{k}`. Full count: 1 arm + 1 Dyn `if` +
  3 Dyn-format + 2 `if *delta>0 {...} else {...}` + 1 `if *prefix`
  + 1 `} else {` + 1 typed `if RefI64` + 1 `{}` in the mov format
  + 1 `} else {` + 1 `{}` in the lea format + 2 in the
  `if I64||meta {...}else{...}` + 2 `if *delta > 0 {...} else
  {...}` + 1 `if I64||meta {...}` + 1 `if *prefix {...}`.
  The audit also caught two of my own miscounts first (out 12→13,
  Ty 5→4: `Ty::I64` occurs twice, not three times) — the script,
  not the estimate, is the authority.
- Two branches (round-142 warning, measured before deciding):
  Dyn (`Ty::Dyn`) vs typed (RefI64 `mov` vs `lea`, I64 /
  `i64_meta_ref` second-word handling), each with its own
  `if *prefix` tail (2 occurrences). Separable whole: no shared
  state between the branches beyond the locals `v`/`k`.
- No other cg_* module holds an `Expr::Inc` codegen arm. The only
  cg_* mention is cg_substr.rs:92, a `matches!()` predicate in
  snapshot suppression — not an arm (round-142 lesson: assert on
  match arms `... =>` only).
- Marker specificity (round-123/134 lessons): the Dyn branch
  emits, per Dyn inc site, exactly one `.Ldyninc{k}:` label
  definition. `.Ldyninc` occurs only in this arm in all of
  src/*.rs (hbc.rs:15643, twice on one line: the `je` jump and
  the definition), so counting `^\.Ldyninc\d+:` DEFINITIONS in a
  .s is arm-specific. `jo hbc_inc_overflow` is NOT a marker:
  both branches emit it, and asm_helpers.rs defines the handler.
  The typed branch emits no label; its RefI64 sub-branch loads
  the address with `mov -off(%rbp), %r10` instead of
  `lea -off(%rbp), %r10` — that `mov -N(%rbp), %r10` line occurs
  exactly once in each RefI64 probe .s and zero times in the
  others, so the covcheck asserts it as a secondary classifier.

## Reachability — what actually reaches this arm (learned writing the probes)

- Statement `n++` NEVER reaches the arm: it is rewritten to an
  assignment (`n := n + 1`, hbc.rs:3307) before codegen. ALL
  probes use value position (`? n++` / `? ++n` / `RETURN n++`).
- A Dyn frame local with ordinary storage is the TRY/CATCH
  variable (a fresh 16-byte Dyn slot, layout_locals hbc.rs:17476
  / codegen hbc.rs:20632). `LOCAL n := Id(5)`, `LOCAL n := a[1]`
  and untyped parameters all type as I64 here — they take the
  typed branch, not the Dyn one.
- PRIVATE value-position inc is a compile rejection, not a
  codegen path: "Dyn expression ++/-- requires ordinary Linux
  non-macro local storage; PRIVATE/PUBLIC, static, shared and
  byref storage are outside this increment" (hbc.rs:5998).
  `CATCH USING e` is also rejected; the form is plain `CATCH e`.
- Prefix returns the new value (`mov %r11, %rax` /
  `xor %edx, %edx` tail); postfix leaves the old value in rax.

## Coverage (`~/workspace/hr-gate143/covcheck143.py`, FAILURES: 0)

9 new probes in `~/workspace/hr-gate143/probes/`, all verified
mode-stable on the before binary; cov-after/ byte-identical to
cov-before/ (excluding .exe, round-129 lesson):

- inc_dyn_post: TRY/Break(5)/CATCH e, `? e++` + `? e` ->
  1 def, "\n         5\n         6".
- inc_dyn_prefix: CATCH e, `? ++e` -> 1 def, "\n         6".
- inc_dyn_dec: CATCH e, `? e--` + `? e` -> 1 def,
  "\n         5\n         4".
- inc_dyn_two_sites: CATCH e, `? e++` twice + `? e` ->
  2 defs, "\n         5\n         6\n         7".
- inc_typed_post_value: LOCAL n := 5, `? n++` + `? n` ->
  0 defs, "\n         5\n         6".
- inc_typed_prefix: LOCAL n := 5, `? ++n` -> 0 defs,
  "\n         6".
- inc_typed_dec: LOCAL n := 5, `? n--` + `? n` -> 0 defs,
  "\n         5\n         4".
- inc_refi64_prefix: `? Inc(@n)` with `RETURN ++n` inside Inc
  -> 0 defs, 1 mov-r10 line, "\n         6\n         6".
- inc_refi64_post: `? Inc(@n)` with `RETURN n++` inside Inc
  -> 0 defs, 1 mov-r10 line, "\n         5\n         6".

Plus the 12 round-142 logic probes, the 6 round-141 LNot probes +
negative control, the 5 round-140 Dyn LNot probes, the 5 round-139
log probes, the 4 round-138 nil probes, the 4 round-137 int probes,
the 5 round-135/136 dyn probes as neighbor regression, and the
dyndisp check.sh ALL GREEN on both binaries.

## Verification

- Build OK 1m29s, rustc 1.100.1, 9 warnings (build143-after.log;
  after binary sha cd8f8792…; before binary sha bab93e61… —
  identical to the round-142 after binary: no tree change since).
- cargo test 142/142 (cargotest143.log).
- hello byte-exact and t1711 byte-exact in both modes
  (bytecheck143.log; the .out diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).
- Assembler gate 103/103 programs (94 from round 142 + 9 new
  Inc probes), 92 with .s, 0 differences in BOTH modes
  (gate-instrument.log, gate-normal.log).
- Instrument manifest 1993/1993 row-audited (header instrument
  true; 1993 rows, all pass=true; 0 FAIL lines).
- Normal manifest 1992/1993 (header instrument false; 1993
  rows; only FAIL t230_registry_guard), the known ceiling:
  t230 is an instrument-only guard (round-8 correction), not a
  regression.
- Remote verified at start and end: 920a742, no changes; no
  rebase or merge. No commit, no push. Gate inputs and before
  binary in ~/workspace/hr-gate143/.

## Accumulated patch

11 modified files + 133 new notes + 118 new modules; real figure
hbc.rs 52,081 (HEAD) -> 29,403 lines. Round 144 started (Var arm
of cg_expr_inner).

## Next candidate: the `Var` arm of cg_expr_inner (L15642 post-splice)

Note for the `Var` study: the arm is LARGE — a nested `match v.ty`
with ~15 arms (RefI64, RefDyn/RefStrOwn, NumLocal/F64 unreachable
arms, I64/Block/Bool/Date/AView, the Dyn S4 shared-module-array
sub-branch with its own header comment, the Str/DArr…/Dyn/Hash
arm, DArrRef/DArrRef2, Arr unreachable, Obj module-binding /
plain). Measure the span and the brace count (including the `{}`s
in the many format strings and the `{k}`-style pairs, if any)
before deciding separability; check return/break/continue with
the word-boundary regex; check whether the `is_sarr` /
`module_static` free names need importing; and check whether any
of its sub-arms is shared with another cg_* module (the S4
comment mentions a probe: len(a)/LOCAL b:=a after a callee
rebuild). The two `Var` arms are adjacent (the memvar-guard arm
first, then the plain arm) — study whether they move together or
separately, and whether the guard arm's `cg_memvar_context`
call constrains the split.
