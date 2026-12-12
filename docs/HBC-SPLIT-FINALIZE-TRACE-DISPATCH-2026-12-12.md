# HBC split, round 264 (2026-12-12): finalize_trace_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 263: `finalize_trace` 291 lines
(body 289, two call sites: the Windows and the native
emit paths), `parse_stmts` 269, `parse_units` 245,
`layout_locals` 240, `real_main` 393, `check_stmts` 935.
Candidates studied: (1) `finalize_trace` whole body,
inputs `out`, `target` -> `String`, no recursion, no
return/break/continue of its own, thread-local reads only
(FRAME_UNWIND, CURDIR_LINUX_NATIVE, MACRO_CONTEXT,
DBF_USED, MACHO_MODE); (2) `parse_stmts` / `parse_units` /
`layout_locals` are whole-body candidates of the same
kind but smaller (`layout_locals` also recurses, which
would resolve to the wrapper); (3) `real_main` still needs
a non-self-referential span (`pos` borrows `args`/
`default_output`); (4) `check_stmts` still needs the
enum-observe design for its post-match observe. Chosen:
the whole `finalize_trace` body, one self-contained
finalization unit (frame-unwind sequence patching, SET
FIXED/DECIMALS print patching, operator-error and
Dyn-string failure helpers, macro-context sequence marks,
timestamp/date/time/seconds/milliseconds/descend/atokens/
asort/JSON/Transform/date-blob dependency closure, stderr
print-helper cloning, panic-exit routing, trace assembly
block); splitting the closure appends from the trace block
would scatter one ordering contract across two files.

## Move

The 289 body lines moved verbatim modulo a uniform
four-space dedent to new `src/finalize_trace_dispatch.rs`
(393 lines with header): `pub(crate) fn
finalize_trace_dispatch(mut out: String, target: Target)
-> String`. Ninety-one lines exempt from the dedent,
byte-exact: one blank line and the ninety lines from the
interior of the one raw string literal in the span (the
trace/pending/procname/procline/print_trace/panic_exit
assembly block) through its closing delimiter line, whose
leading spaces and column-0 labels are string content, not
indentation. No backslash-ending lines; the two odd-quote
lines are exactly the open/close lines of that raw
literal. Inverse check in move264.py 0 of 289 different
before writing. `hbc.rs` keeps the 3-line `finalize_trace`
wrapper delegating in one line; the wrapper drops the
parameter `mut` (not part of the type, binding not mutated
in the wrapper, so no unused-mut warning), the helper
keeps `mut out` exactly as the original. `mod
finalize_trace_dispatch;` after `mod cg_func_dispatch;`.
hbc.rs 13,594 -> 13,307 (-287 net); finalize_trace 291
-> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
moving the same String and the Copy `target`. Side
effects are thread-local reads only, each read exactly as
before inside the helper; the `lf_str!` include paths
resolve identically because the new module also lives in
`src/` and the macro is defined before the `mod`
declarations. Free names via `super::`: type Target; fns
f64_fmt_helper, macro_helpers, operr_enabled,
operr_helper, str_dyn_fail_helper; modules dyn_float,
timestamp; consts ATOKENS_HELPER, ASORT_BLOCK_HELPER,
DATE_PORT_HELPERS, DATE_TODAY_DARWIN, DATE_TODAY_LINUX,
DATE_TODAY_WINDOWS, DESCEND_HELPER, MILLISECONDS_LINUX,
SECONDS_DARWIN, SECONDS_LINUX, SECONDS_WINDOWS,
SEQ_MACRO_MARK, SEQ_MACRO_UNWIND, TIME_DARWIN, TIME_LINUX,
TIME_WINDOWS, TZ_LINUX; thread-locals CURDIR_LINUX_NATIVE,
DBF_USED, FRAME_UNWIND, MACHO_MODE, MACRO_CONTEXT.
Closures capture only span locals. Header carries no
hbc.rs line numbers.

## Verification

- Coverage probes: 1,202 (13 new p264 + 1,189 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: SET FIXED ON/OFF with SET DECIMALS
  (`.Lset_fixed`/`.Lset_decimals` live), division decimals
  without fixed, ProcName/ProcLine nested (procname/
  procline helpers live), OutStd with mixed values (stderr
  clone `hbc_eprint_str` live), SToD/DToS/Year/Month/Day/
  DToC/CToD, Seconds() range and type, hb_ATokens plus
  Descend, ASort (cmp-error helper live), Transform
  (tr_dims live), BEGIN SEQUENCE/RECOVER (frame-unwind
  `.Lfupropagate`/`hbc_frame_top` live), Dyn float/str/int
  with Str() and Dyn comparison, hb_jsonEncode/Decode,
  main-only. Exact raw stdout with Chr(92) escapes. (Study
  datum: `Time()` alone link-fails before the move with an
  undefined `hbc_time_str` symbol, pre-existing and out of
  scope; the time probe uses Seconds() instead.)
- Assembler gate: 1,789 programs (1,776 + 13 new), 0
  differences both modes (1,246 .s instrument, 1,256
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new module):
  9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate264/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified +
  39 modules + 39 notes (85 git status).

Next: a whole-body candidate among parse_stmts 269 /
parse_units 245 / layout_locals 240, or the real_main 393
non-self-referential span study; check_stmts 935 still
blocked by post-match observe (enum-observe design).
