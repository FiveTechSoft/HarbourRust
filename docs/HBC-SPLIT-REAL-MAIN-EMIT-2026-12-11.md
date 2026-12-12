# HBC split, round 236 (2026-12-11): real_main_emit

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 235: `real_main` 1,420 lines
(L18889-L20308), the smallest remaining giant;
`parse_stmts` 2,494, `type_expr` 3,302, `check_stmts` 935
still blocked by its post-match observe. `real_main`
structure: CLI parsing and validation (~120 lines),
preprocessing and parsing (~100), FIELD/extern/class
preparation and AST lowering passes (~385), the `@x`
byref prescan (~75), Pass 1 semantic inference (~465),
post-inference guards (~90), and Pass 2 emission
(236 lines). The Pass-2 tail is the clean separable
phase: it is the literal tail of the function, its
inputs are 19 measured free locals, and it produces no
value the caller reads afterwards. Chose it over moving
`real_main` whole (1,420) and over the Pass-1 block
(~465, over the 200-450 target and entangled with
`sigs`/`has_main` production).

## Move

The Pass-2 emission tail (236 lines, L20072-L20307,
3 blank lines: LLVM emit branch, DATA INIT type
checks, late runtime guards, `emit_asm` plus the
appended `hbc_aclone_alloc` stub, EXIT-hook
fatal-notice guard, prune/peephole/loopreg, and every
output route — Harbour RDD link, explicit `.s`, Mach-O
ARM64/Intel, Windows PE64 external/internal, Linux
external as/ld, direct ELF) moved verbatim modulo a
4-space dedent to new `src/real_main_emit.rs`
(321 lines with header), `pub(crate) fn`, free names
via `super::`. The 10 multiline-string continuation
lines (the two `hbc_aclone_alloc` stub literals and
the `hrm_fail` format literal) keep their exact bytes.
Single call site where the span stood (L20073);
`mod real_main_emit;` at L212.

Return equivalence: the span is the tail of
`real_main` (nothing follows but the closing brace),
so each of its 10 code `return;` statements returns
from `real_main` exactly as returning from the
extracted function returns to `real_main`'s last
statement. No token rewritten. Audit: 0 break,
0 continue, braces 154/154, 31 `process::exit` calls
and 16 thread-local `.with` accesses unchanged
(thread-locals stay defined in hbc.rs); closures
capture only span parameters/locals. Parameters are
the 19 measured free locals; all read-only by
reference/Copy except `sigs`, mutated by the DATA
INIT `type_expr` calls and moved in by value as
`mut sigs` (no later use in the caller, so the body
stays verbatim); the caller's `let mut sigs`
declaration drops its now-unused `mut`, the only
token changed outside the span. The inverse check
(re-indent + continuation lines verbatim) compares
0 lines different before writing.

hbc.rs 20,842 -> 20,608 (-234 net); `real_main` now
L18890-L20074 (1,185 lines).

## Verification (gate in ~/workspace/hr-gate236/)

- Build release (full touch, cargo from ~/.cargo/bin):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 747 = 10 new p236 (plain, exit-hook,
  class-init, class-init-reject, array-loop, hash-str,
  switch-loop, try, f64-date, byref; markers are the
  tail-appended `hbc_aclone_alloc` stub definition and
  its `jmp hbc_alloc`, the EXIT-hook fatal-notice
  guard counts, exact raw stdout with 236-specific
  strings, measured on the before binary, mode-stable;
  the reject probe is rejected inside the tail itself,
  DATA INIT `type_expr` + `check_data_value`) + 737
  controls. PASS before and after, both modes, logs
  byte-identical.
- Assembler gate: 1,334 programs (1,324 + 10 new),
  0 differences in both modes (1,058 with .s
  instrument, 1,060 normal; .s absent on both sides
  counts identical, .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions, before and after;
  template multiset identical.
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (instrument=false, only
  t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r236.

The LLVM/Mach-O/Windows/external-as/RDD output
branches inside the moved tail are covered by the
verbatim move and the build, not by the Linux gate,
probes or manifests.

## Next

`real_main` 1,185 (L18890-L20074) still holds the
CLI/preprocess/lowering/byref-prescan/Pass-1 phases;
next separable candidates there are the byref prescan
or a Pass-1 sub-block, else `parse_stmts` 2,494
(L1270-L3763) and `type_expr` 3,302 (L6068-L9369);
`check_stmts` 935 (L10729-L11663) stays blocked by
its post-match observe.
