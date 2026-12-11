# HBC split: the `Var` arms of `cg_expr_inner` — round 144 (2026-12-09)

The two adjacent `Expr::Var` arms of `cg_expr_inner` moved whole to
new `src/cg_var.rs` (166 lines) as two dispatch arms at the positions
where they stood, same method as rounds 14-143. `hbc.rs` 29,403 ->
29,370 lines (-33 net: 37-line span -> 2 dispatch lines + 1
catch-all + 1 `mod` line).

## What moved

Pre-move span L15642-L15678 (37 lines), immediately after the
round-143 Inc catch-all, before the Call/dbf_result dispatch arm:

- Memvar-guard arm, L15642-L15645 (4 lines): `Expr::Var(id) if
  env.iter().rev().any(|v|v.name==*id&&v.off==0)=>{` — registers the
  literal name, emits the memvar context, looks the name up at
  runtime with `hrmacro_lookup`.
- Plain arm, L15646-L15678 (33 lines): `Expr::Var(id) => {` —
  `let v = env.iter().rev().find(|v| v.name == *id).expect("checked");`
  then a nested `match v.ty` with 11 arms: RefI64; RefDyn|RefStrOwn;
  NumLocal (unreachable); F64 (unreachable); I64|Block|Bool|Date|
  AView; Dyn + S4 guard (shared module array: loads the canonical
  .data casilla fresh); Str|StrOwn|DArr|DArrU|DArr2|DArr3|DArr4|
  DArrS|Dyn|Hash|DArrDyn; DArrRef|DArrRef2; Arr (unreachable); Obj +
  module guard; Obj.

Post-splice (verified by re-reading the written file, round-125
lesson): memvar dispatch arm L15643, plain dispatch arm L15644,
catch-all L15645, next arm (Call/dbf_result) L15646; `mod cg_var;`
at L124, after `mod cg_inc;`.

## Separability audit (before touching anything; audit144.py)

- Single contiguous 37-line run; each pattern hits exactly once
  inside the cg_expr_inner span.
- Braces 18/18 combined: memvar 3/3 (1 arm open + 2 format `{}`s:
  `.Lstr{}` and `${}`), plain 15/15 (1 arm open + 1 `match` open +
  3 block-arm opens + 10 format `{}`s: RefI64 1, RefDyn 1, I64-group
  1, S4 2, Str-group 2, DArrRef 1, Obj-module 1, Obj-plain 1). The
  first pass counted `Ty::` 29 and was corrected to 27 by the script
  — the script, not the estimate, is the authority (round-143
  lesson).
- 0 `return` / 0 `break` / 0 `continue` (word-boundary regex,
  round-119 lesson); the match closes as the last statement of
  cg_expr_inner.
- Closures (round-120 lesson): `|v|v.name==*id&&v.off==0` (guard)
  and `|v| v.name == *id` (find) capture only `id`, a dispatcher
  parameter; `|c| c.borrow().clone()` twice (S4 + Obj branches)
  captures nothing. All move verbatim.
- Body uses: memvar body id 2 / strs 2 / out 2 /
  cg_memvar_context 1, no env (only its guard uses env); plain body
  id 6 / env 1 / out 9 / `Ty::` 27; no `sigs` / `strs` / `target` /
  `e` / `args`.
- Free names beyond the parameters: cg_memvar_context, is_sarr,
  module_static, CUR_FN, CgLocal, Ty — all imported by name via
  `use super::{...}` with precedent (cg_memvar_read.rs imports
  cg_memvar_context; cg_array_builtins.rs imports module_static,
  CUR_FN, CgLocal, Ty; cg_index_builtins.rs imports is_sarr;
  round-126 lesson for Ty).
- No other cg_* module holds the cg_expr_inner Var arm: the memvar
  guard text and the S4 format text occur in no cg_*.rs file;
  `hrmacro_lookup` occurs in cg_*.rs only at cg_memvar_read.rs:94,
  the memvar READ builtin's own format string (explicit `m->name`
  reads), a different arm. The two other `Expr::Var(` hits in the
  cg_expr_inner span are `matches!(e, Expr::Var(_))` predicates in
  another arm's body (L15503/L15505), not arms (round-142 lesson).
- The `hrmacro_lookup` sites in all of src/*.rs are:
  cg_memvar_read.rs:23/65/73/90 (comments), :94 (READ builtin),
  cg_ntos_dyn.rs:97, cg_str_hbntos.rs:66/91 (comments), hbc.rs:13508
  /18840 (memvar comments), hbc.rs:15644 (this arm).

## Forced deviations

- (a) The two arms move TOGETHER into one module as two dispatch
  arms in the original order (memvar first, plain second). The
  round-133 collapse into a single arm with an internal if/else was
  NOT used: keeping the two-arm shape keeps the inverse check
  purely verbatim, same as round 143 applied twice.
- (b) Exhaustivity (E0004, round-137 lesson): BOTH dispatch arms
  carry guards (handles_memvar / always-true handles), guards do
  not count, and after moving the arms NO later arm in cg_expr_inner
  matches Var, so a catch-all `Expr::Var(_) => unreachable!("var
  handled by cg_var"),` follows the plain dispatch arm. It is really
  unreachable (`handles()` always true) and emits nothing.
- (c) The guard text is reproduced EXACTLY in `handles_memvar`,
  spacing included (`|v|v.name==*id&&v.off==0`, no spaces —
  round-122 lesson: the exact spacing of the original line must be
  reproduced as-is in the module; verified at cg_var.rs:104).
- (d) `handles()` takes no arguments and is always true (the plain
  pattern is unguarded — cg_index_builtins / cg_lnot / cg_inc
  precedent). Both dispatchers take `id: &String` (round-136
  lesson: `id.clone()` / `id.len()` and `is_sarr(id)` /
  `is_module_binding(id)` / `storage(..., id)` need `&String`,
  not `&str`).
- Verbatim: 0 lines different for both bodies (inverse checks in
  move144.py, BEFORE writing hbc.rs — round-122 lesson); module
  brace balance 21/21.

## Coverage (covcheck144.py, FAILURES: 0 on both binaries)

8 new probes in ~/workspace/hr-gate144/probes/, all verified
mode-stable on the before binary (instrument == normal marker
counts and outputs):

- var_memvar: `PRIVATE x := 10`, `? x` -> `call hrmacro_lookup`
  x1, `"\n        10"`.
- var_s4_alias: `STATIC a := {1,2,3}`, callee rebuild
  `a := {9,9,9}`, `LOCAL b := a`, `? b[1]` -> exactly one S4
  pair `mov hbc_module_i64_0(%rip), %rax` +
  `mov hbc_module_i64_0+8(%rip), %rdx`, `"\n         9"`.
- var_s4_len: `? len(a)` after rebuild -> markers all 0,
  `"\n         3"` (output-only regression probe; see finding).
- var_refi64: `? Get(@n)`, `RETURN n + 1` -> r11 pair x1,
  3-line form x0, `"\n         6"`.
- var_i64: `LOCAL n := 5`, `? n` -> `mov -N(%rbp), %rax` x1,
  `"\n         5"`.
- var_str: `LOCAL s := "ab"`, `? s` -> rax-mov x1 + rdx-mov x1,
  `"\nab"`.
- var_dyn: TRY/Break(42)/CATCH e, `? e` -> `"\n        42"`
  (output-only; the Dyn pair cannot be pinned by plain counts
  inside TRY/CATCH machinery: rax-mov 6, rdx-mov 3 as measured).
- var_obj_module: `STATIC o := NIL` + `local a := o` ->
  r11 3-line pairs x2, `"\nNIL U NIL U"` (regression probe;
  see finding).

Plus the 9 round-143 Inc probes, the 12 round-142 logic probes,
the 6 round-141 LNot probes + negative control, the 5 round-140
Dyn LNot probes, the 5 round-139 log probes, the 4 round-138 nil
probes, the 4 round-137 int probes, the 5 round-135/136 dyn
probes, and the dyndisp check.sh ALL GREEN on both binaries.
cov-before/ byte-identical to cov-after/ (excluding .exe/.bin
per the round-129 lesson).

## Findings (pre-existing, not regressions)

- The S4 branch fires only after a callee rebuild: without the
  rebuild, `LOCAL b := a` types the name DArr and the Str-group
  arm fires instead (the label is `hbc_module_i64_0`, the ALIASES
  path of `module_static::storage`, not `hbc_static_4_MAIN_a`).
- `len(a)` NEVER reaches the Var arm: cg_len_builtins intercepts
  it with its own S4 check (cg_len_builtins.rs:116), so the
  arm comment's `len(a)` probe is not a Var-arm pin — the
  `LOCAL b := a` after a callee rebuild is. The comment text
  moved verbatim; only this note records the correction.
- The Obj-module branch does not fire for a NIL-typed static
  (`STATIC o := NIL` + `local a := o` reads through other
  paths); it is covered by the assembler gate over
  tests/module-static-objects/programs/*.prg (5 manifest rows).
- A bare `RETURN n` does not fix a ByRef parameter's type
  ("cannot infer the type of parameter `n` ... returning or
  copying it is not enough"); the RefI64 probe uses
  `RETURN n + 1`.

## Verification

- Build OK 1m32s, rustc 1.100.1, 9 warnings
  (build144-after.log; before binary sha cd8f8792… — identical
  to the round-143 after binary: no tree change since).
- cargo test 142/142 (cargotest144.log).
- hello byte-exact (50 bytes) and t1711 byte-exact vs its Linux
  expectation, both modes (bytecheck144.log).
- Assembler gate 139/139 programs, 124 with .s, 0 differences,
  both modes (gate144.sh, list144.txt = round-143 list + 36
  Var-cluster rows: module-static-array 16, module-static-objects
  7, module-static-object-args 2, m0-memvars, memvar-read 6,
  catch-memvar control 3, limit-memvar 1).
- Full manifest: --instrument 1993/1993 (results.tsv: 1993 data
  rows, 1993 pass, header instrument true);
  normal 1992/1993 (1993 rows, only FAIL
  t230_registry_guard — the known instrument-only guard, not a
  regression; header instrument false).
- Remote verified at start and end: 920a742, no changes; no
  rebase or merge. No commit, no push. Gate inputs and before
  binary in ~/workspace/hr-gate144/.

## Next candidate

The `DArrNew` arm of cg_expr_inner (L15720 post-splice, 8 lines:
`Expr::DArrNew => {` with the `vas::emit_flat` empty-array
header block), then the two `BlockLit` arms (L15729 CLOSURE-1
guarded, L15752 plain). The `Seq` (L15484), `Set` (L15517),
`SelfObj` (L15596) and `SelfGet` (L15600) arms remain inline at
the top of the function. Each with its own study, no forcing.
