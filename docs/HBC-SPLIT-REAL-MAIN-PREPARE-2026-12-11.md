# HBC split, round 238 (2026-12-11): real_main_prepare

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 237: `real_main` 739 lines
(L18891-L19629); `parse_stmts` 2,494, `type_expr` 3,302,
`check_stmts` 935 still blocked by its post-match observe.
`real_main` structure: CLI parsing and validation (~120
lines), preprocessing and parsing (~100), FIELD/extern/class
preparation and AST lowering (348), the `@x` byref prescan
(~75), post-inference guards (~90), pass1/emit calls. The
preparation/lowering block is the next separable phase and
was taken whole, wider splice notwithstanding: its measured
free locals are `prog` (mutated and partly consumed —
`prog.funcs`/`prog.methods` move into `funcs`) and
`macho`/`macho_arm64`/`llvm`/`target`/`hash_case_mode`
(all Copy); its products are `funcs` and `externs`, declared
inside the span, plus the raw `prog.externs` emptiness the
caller still reads for `vas::classify`, returned explicitly
as a tuple. `field_decls` is declared and consumed entirely
inside the span (DBF field rewrite at its end), so it does
not cross the splice. `prog` is passed by value as
`mut prog` because the span mutates it and moves fields out
of it (`let mut funcs = prog.funcs; for m in prog.methods`),
which a `&mut` splice could not do verbatim; the returned
`!prog.externs.is_empty()` reads the one field not moved
out.

## Move

The whole preparation/lowering block (348 lines,
L19113-L19460 incl. trailing blank, 4 blank lines: FIELD
declaration stripping and validation, literal builtin-shadow
resolution, Select/Alias/Used renaming, variadic headers,
main nil locals, EXTERNAL dedup, root-param discovery,
persistent/STATIC-loop validation, class table build with
qualified parent-call rewriting and default-New synthesis,
method Self insertion, decimal/thread profile flags,
optional-block lowering, SToD normalisation, literal-Val
index proofs, switch-local propagation, known-string
copies, timestamp conversion, forward-block discard,
main-return discard, Token/PCount guards, borrow retry,
date narrowing, retyped-VAL/PCount/timestamp init, box
validation, thread-block lifting, DBF field rewrite) moved
verbatim modulo a 4-space dedent to new
`src/real_main_prepare.rs` (475 lines with header),
`pub(crate) fn`, free names via `super::`. No
multiline-string continuation lines (0 odd-quote lines), so
every line dedents cleanly. Single call site where the span
stood (L19114), destructuring the returned tuple;
`mod real_main_prepare;` at L214.

Audit: 0 `return` at `real_main` level (2 code `return`
hits are inside the nested `validate` fn and a
`visit_stmts_mut` closure, which move with the span; the
rest are comments), 0 break, 11 continue, all inside loops
contained in the span (FIELD strip, EXTERNAL dedup,
literal-Val proof), braces 175/175, 20 `process::exit`
calls and 41 thread-local `.with` accesses unchanged
(thread-locals stay defined in hbc.rs); closures capture
only span parameters/locals. The tuple return `(funcs,
externs, !prog.externs.is_empty())` after the span, the
call-site destructuring and the one caller token
`!prog.externs.is_empty()` -> `prog_has_externs` in the
`vas::classify` argument are the only added/changed code
outside the span; no token of the span is rewritten. The
inverse check (re-indent) compares 0 lines different before
writing.

hbc.rs 20,163 -> 19,818 (-345 net); `real_main` now
L18892-L19284 (393 lines).

## Verification (gate in ~/workspace/hr-gate238/)

- Build release (cargo from ~/.cargo/bin, full touch):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 771 = 12 new p238 (classnew,
  parentcall, externlocal, mainret, lowering, switchprop,
  fielduse, timestamp, reject-fielddup, reject-fieldafter,
  reject-staticloop, reject-pcount; markers are the
  synthesised `hbc_fn_t238__new`/`b238__new` symbol counts
  — default-New synthesis and qualified `::B238:Who()`
  parent dispatch — inert EXTERNAL of a locally defined
  symbol, discarded main return, literal-Val index /
  known-string copy / SToD normalisation / switch-local
  propagation / timestamp-to-date lowering outputs, FIELD
  accepted and stripped, plus exact raw stdout with
  238-specific strings including a Chr(92) backslash,
  measured on the before binary, mode-stable; the four
  reject probes are rejected inside the block: duplicate
  FIELD, FIELD after executable, STATIC loop counter,
  PCount arity) + 759 controls. PASS before and after,
  both modes, logs byte-identical.
- Assembler gate: 1,358 programs (1,346 + 12 new),
  0 differences in both modes (1,076 with .s instrument,
  1,078 normal; .s absent on both sides counts identical,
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
  gen/linux-full-{instrument,normal}-r238.

The `llvm`/`macho`/`target=windows` branches inside the
moved block (EXTERNAL-on-LLVM rejection, INIT-on-LLVM
rejection, profile-flag combinations) are covered by the
verbatim move and the build, not by the Linux gate, probes
or manifests.

## Next

`real_main` 393 (L18892-L19284) still holds the CLI/
preprocess/byref-prescan/guard phases; next separable
candidates there are the byref prescan (~75, nested fns)
or CLI+preprocess (~220, wider splice: many Copy flags and
`pos` borrows), else `parse_stmts` 2,494 (L1272-...) and
`type_expr` 3,302 (L6070-...); `check_stmts` 935
(L10731-...) stays blocked by its post-match observe.
