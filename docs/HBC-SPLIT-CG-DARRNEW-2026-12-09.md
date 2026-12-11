# HBC split: the `DArrNew` arm of `cg_expr_inner` — round 145 (2026-12-09)

The single `Expr::DArrNew` arm of `cg_expr_inner` moved whole to
new `src/cg_darrnew.rs` (94 lines) as one dispatch arm at the
position where it stood, same method as rounds 14-144. `hbc.rs`
29,370 -> 29,365 lines (-5 net: 8-line span -> 1 dispatch line +
1 catch-all + 1 `mod` line).

## What moved

Pre-move span L15720-L15727 (8 lines), immediately after the
Call / cg_bit_misc_builtins dispatch arm, before the HashLit
unreachable:

- `Expr::DArrNew => {` — 5 comment lines + 1 `vas::emit_flat`
  call emitting the 5-line sequence `mov $8, %rdi` /
  `call hbc_alloc` / `movq $0, (%rax)` / `add $8, %rax` /
  `xor %edx, %edx`: the empty dynamic array `{}` owns a
  header-only block (cap 0), so it is distinguishable from a
  NIL slot left by ASize growth (null, 0) — Harbour types `{}`
  as ARRAY and the grown casillas as NIL (oracles e4, n1, n2);
  `len({}) == 0` either way.

Post-splice (verified by re-reading the written file, round-125
lesson): dispatch arm L15721, catch-all L15722, next arm
(HashLit unreachable) L15723; `mod cg_darrnew;` at L125, after
`mod cg_var;`.

## Separability audit (before touching anything; audit145.py)

- Single contiguous 8-line run; the pattern hits exactly once
  inside the cg_expr_inner span.
- Braces 4/4 in the span: 1 arm open + THREE comment `{}` pairs
  (L15721 `// {} :`, L15723 `Harbour types {}`, L15725
  `len({})`). The first pass asserted 2/2 and was corrected to
  4/4 by the script — the script, not the estimate, is the
  authority (round-143/144 lesson).
- 0 `return` / 0 `break` / 0 `continue` (word-boundary regex,
  round-119 lesson); the match closes as the last statement of
  cg_expr_inner.
- 0 closures (round-120 lesson).
- Body uses: `out` 1, `vas` 1; no `env` / `sigs` / `strs` /
  `target` / `args` / `id` (no `e`: no whole-expression use).
- Free name beyond the parameters: `vas` — imported by name
  via `use super::{vas}` with precedent
  (cg_afill_array_builtins.rs:37, cg_len_builtins.rs:46,
  cg_generic_call_builtins.rs:67; round-126 lesson shape).
- The two other `Expr::DArrNew => {` hits in hbc.rs are in
  DIFFERENT functions, not this match: cg_darr3_literal
  (L15792) and cg_darr2_literal (L15813) — nested-literal
  emitters that emit the 4-line prefix WITHOUT the trailing
  `xor %edx, %edx`. L15481
  `shared_local::emit_literal(&Expr::DArrNew,...)` is a body
  line of the shared-optional arm, not an arm (round-142
  lesson).
- No other cg_* module holds the cg_expr_inner DArrNew arm:
  `movq $0, (%rax)` occurs in no cg_*.rs file, and the
  distinctive tail of the emit string occurs only here.
  (`hbc_alloc` alone is NOT distinctive:
  cg_generic_call_builtins.rs:231 and
  cg_threadstart_builtins.rs:79,82 call it for other
  allocations — recorded, not this arm.)

## Forced deviations

- (a) Exhaustivity (E0004, round-137 lesson): the dispatch arm
  carries a guard (always-true handles()), guards do not count,
  and after moving the arm NO later arm in cg_expr_inner
  matches DArrNew, so a catch-all `Expr::DArrNew =>
  unreachable!("darrnew handled by cg_darrnew"),` follows the
  dispatch arm. It is really unreachable (`handles()` always
  true) and emits nothing.
- (b) `handles()` takes no arguments and is always true (the
  original pattern is unguarded — cg_index_builtins / cg_lnot /
  cg_inc / cg_var precedent). The dispatcher takes
  `out: &mut String` only.
- Verbatim: 0 lines different (inverse check in move145.py,
  BEFORE writing hbc.rs — round-122 lesson); module brace
  balance 3/3.

## Coverage (covcheck145.py, FAILURES: 0 on both binaries)

6 new probes in ~/workspace/hr-gate145/probes/, all verified
mode-stable on the before binary (instrument == normal marker
counts and outputs). The classifier counts the 5-line sequence
with either call spelling (`hbc_alloc` or `hbc_valloc`):
`vas::emit_flat` rewrites `call hbc_alloc` to `call hbc_valloc`
when VAS is active (vas.rs:61-67) — a first count with a literal
`hbc_alloc` needle was 0 everywhere, and the rewrite, not a
missing arm, was the cause.

- darrnew_local: `LOCAL a := {}` + `? len(a)` + `? a` -> 1
  sequence, `"\n         0\n"` (`? a` prints just `"\n"`: an
  empty array renders as an empty string).
- darrnew_two_locals: two `{}` inits -> 2 sequences,
  `"\n         0\n         0"`.
- darrnew_return: `RETURN {}` inside F -> 1 sequence,
  `"\n         0"`.
- darrnew_valtype: `LOCAL a := {}` + `? ValType(a)` -> 1
  sequence, `"\nA"`.
- darrnew_len_arg: `? len({})` -> 0 sequences, `"\n         0"`
  (negative control: len folds/intercepts before the arm).
- darrnew_nested3: `LOCAL a := {{1,2},{3,4}}` -> 0 sequences,
  `"\n         2"` (negative control: the nested literal goes
  through cg_darr3_literal, no DArrNew child).

Plus 3 compile rejections with the named error (rc=1, both
modes): `? {}` ("cannot print a temporary array or hash
directly in this increment"), `LOCAL a := {1,2}` + `a := {}`
("type mismatch in assignment to `a`"), `? F({})` ("the
element type of the argument is unknown until its first
`AAdd` (pin it first)").

Plus the 8 round-144 Var probes, the 9 round-143 Inc probes,
the 12 round-142 logic probes, the 6 round-141 LNot probes +
negative control, the 5 round-140 Dyn LNot probes, the 5
round-139 log probes, the 4 round-138 nil probes, the 4
round-137 int probes, the 5 round-135/136 dyn probes, and the
dyndisp check.sh ALL GREEN on both binaries. cov-before/
byte-identical to cov-after/ (excluding .exe/.bin per the
round-129 lesson).

## Findings (pre-existing, not regressions)

- `? {}` is a compile rejection, not a codegen path: a
  temporary array cannot be printed directly (assign it to a
  variable first). Likewise `F({})` is rejected (the element
  type is unknown until the first `AAdd`), and `a := {}` is
  rejected for an Arr-typed local (`LOCAL a := {1,2}`) and
  for an uninitialized `LOCAL a` alike — the `{}` literal
  only lands in the arm from a `LOCAL` initializer, a
  `RETURN`, or a same-typed variable context.
- `? len({})` never reaches the arm (len folds/intercepts
  before it), and `{{1,2},{3,4}}` goes through
  cg_darr3_literal — both are negative controls, not pins.
- The 5-line sequence is unique to this arm in src/*.rs: the
  cg_darr2/3_literal emitters emit the first 4 lines without
  the trailing xor, and the other `emit_flat` alloc sites
  (cg_generic_call_builtins.rs:231, hbc.rs:16290/19670) emit
  only the 2-line `mov $N, %rdi` / `call hbc_alloc` prefix.
  `xor %edx, %edx` ALONE is not specific (Nil arm, AFill,
  main epilogue — rounds 134/138).
- The bytecheck script must run from the repo root: run from
  elsewhere its relative `tests/...` paths fail silently
  (output discarded) and every check reports DIFF with no
  .exe files — a harness slip, not a code change.

## Verification

- Build OK 1m23s, rustc 1.100.1, 9 warnings
  (build145-after.log; before binary sha 72759dd2…).
- cargo test 142/142 (cargotest145.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs its Linux
  expectation, both modes (bytecheck145.log).
- Assembler gate 148/148 programs, 130 with .s, 0 differences,
  both modes (gate145.sh, list145.txt = round-144 list + 9
  DArrNew probes).
- Full manifest: --instrument 1993/1993 (results.tsv: 1993 data
  rows, 1993 pass, header instrument true);
  normal 1992/1993 (1993 rows, only FAIL
  t230_registry_guard — the known instrument-only guard, not a
  regression; header instrument false).
- Remote verified at start and end: 920a742, no changes; no
  rebase or merge. No commit, no push. Gate inputs and before
  binary in ~/workspace/hr-gate145/.

## Next candidate

The two `BlockLit` arms of cg_expr_inner (L15724 CLOSURE-1
guarded, L15747 plain post-splice). The `Seq` (L15485), `Set`
(L15518), `SelfObj` (L15597) and `SelfGet` (L15601) arms remain
inline at the top of the function. Each with its own study, no
forcing.
