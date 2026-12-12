# HBC split, round 237 (2026-12-11): real_main_pass1

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 236: `real_main` 1,185 lines
(L18890-L20074); `parse_stmts` 2,494, `type_expr` 3,302,
`check_stmts` 935 still blocked by its post-match observe.
`real_main` structure: CLI parsing and validation (~120
lines), preprocessing and parsing (~100), FIELD/extern/class
preparation and AST lowering passes (~385), the `@x` byref
prescan (~75), Pass 1 semantic inference (447), and
post-inference guards (~90), the Pass-2 tail having moved
in round 236. The Pass-1 block is the clean separable phase
inside the 200-450 target: its measured free locals are only
`funcs` (mutated via `pin_params`), `byref_params` /
`byref_locals` (read-only) and `llvm` (Copy), and its only
products are `sigs` and `has_main`, declared inside the span
and returned explicitly. Chose it over the preparation/
lowering block (~385, produces `funcs`/`externs`/
`field_decls` while `prog` is still read afterwards, a wider
splice) and over prescan+guards (not contiguous).

## Move

The whole Pass 1 (447 lines, L19536-L19982, 0 blank lines:
method_arrays/shared_local/optional_empty/cell_len/
method_results/method_valtype pre-passes, the inline-IIf
return seed and all-returns-nil nested helpers, the seeded
signature view, and the order-independent inference fixpoint
loop with its convergence cap, override-compatibility checks
and converged-round error emission) moved verbatim modulo a
4-space dedent to new `src/real_main_pass1.rs` (554 lines
with header), `pub(crate) fn`, free names via `super::`.
No multiline-string continuation lines (the only odd-quote
lines are a comment), so every line dedents cleanly. Single
call site where the span stood (L19537), destructuring the
returned tuple; `mod real_main_pass1;` at L213.

Audit: 0 `return` at `real_main` level (code `return` hits
are inside the nested `all_returns_nil`/`inline_ret_seed`
fns, which move with the span; the rest are comments/
strings), 3 break and 6 continue, all inside loops contained
in the span, braces 171/171, 10 `process::exit` calls and 27
thread-local `.with` accesses unchanged (thread-locals stay
defined in hbc.rs); closures capture only span
parameters/locals. The tuple return `(sigs, has_main)` after
the span and the call-site destructuring are the only added
code; no token of the span is rewritten. `funcs` is passed
by `&mut` because the fixpoint loop mutates it via
`pin_params` (`funcs.iter_mut()`), so the caller sees the
same mutations; `byref_params`/`byref_locals` by reference,
`llvm` by Copy. The inverse check (re-indent) compares 0
lines different before writing.

hbc.rs 20,608 -> 20,163 (-445 net); `real_main` now
L18891-L19629 (739 lines).

## Verification (gate in ~/workspace/hr-gate237/)

- Build release (cargo from ~/.cargo/bin): OK, 9 warnings,
  before and after.
- cargo test --release: 142/142.
- Coverage probes: 759 = 12 new p237 (fwd, mutual, recur,
  iifseed, nilproc, byref, dynparam, arrret, floatret,
  classmethod, reject-widen, reject-arrstr; markers are the
  inferred `hbc_fn_*` symbol counts in the .s — forward
  references, mutual/self recursion, inline-IIf seed,
  nil-only procedures, byref variants, Dyn param, array/
  float returns, methods — plus exact raw stdout with
  237-specific strings including a Chr(92) backslash,
  measured on the before binary, mode-stable; the two
  reject probes are rejected by check_stmts inside the
  Pass-1 rounds, errors emitted by the converged round)
  + 747 controls. PASS before and after, both modes, logs
  byte-identical.
- Assembler gate: 1,346 programs (1,334 + 12 new),
  0 differences in both modes (1,068 with .s instrument,
  1,070 normal; .s absent on both sides counts identical,
  .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions, before and after;
  template multiset identical.
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (instrument=false, only
  t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r237.

The `llvm` branches inside the moved block (shared_local /
method_results rejection, ESCAPE_BLOCKS seeding) are covered
by the verbatim move and the build, not by the Linux gate,
probes or manifests.

## Next

`real_main` 739 (L18891-L19629) still holds the CLI/
preprocess/preparation-lowering/byref-prescan/guard phases;
next separable candidate there is the preparation/lowering
block (~385, wider splice: `funcs`/`externs` out, `prog`
still read later), else `parse_stmts` 2,494 (L1271-L3764)
and `type_expr` 3,302 (L6069-L9370); `check_stmts` 935
(L10730-L11664) stays blocked by its post-match observe.
