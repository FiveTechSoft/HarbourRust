# HBC-SPLIT-CHECK-STR-NUM-ARGS-2026-12-10

Round 163 (2026-12-10): the whole top-level checker helper
`check_str_num_args` moved to new `src/check_str_num_args.rs`
(52 lines: 41-line header + `use super::{...}` + blank +
9-line function). No commit, no push.

Round 162's candidate named exactly this one next:
`check_str_num_args` (L15453-L15461 post-splice, 9 lines,
measured by brace count). The audit (audit163.py,
AUDIT163 OK) confirms `check_str_num_args` is separable
whole, so it moved in this round. `cg_expr` /
`cg_expr_inner` still offer nothing (re-audited in round
157: `cg_expr` keeps a mid-function `return;`); `cg_stmts`
stays BLOCKED.

## What moved

- `check_str_num_args` L15453-L15461 (9 lines, re-verified
  verbatim by audit163.py and move163.py -- the round-162
  figure was exact) -> `pub(crate) fn check_str_num_args`
  in `src/check_str_num_args.rs`. Signature
  `fn check_str_num_args(id: &str, args: &[Expr], env: &mut
  [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<(),
  String>`: it loops over the args typing each one
  (`dyn_num_arg_ty` for a `str` first argument, `type_expr`
  otherwise) and returns `Err(...)` on the first bad kind
  -- arg 0 must be I64|F64 (or Dyn for `str`, which sets
  the STR_DYN flag), width/dec must be I64 -- `Ok(())` at
  the end. The batch comment above it (L15447-L15452)
  STAYS in hbc.rs: it describes the whole Str batch
  (round-158 precedent). Post-splice it sits directly
  above `cg_str_f64`'s own comment (L15453-L15455).
  The fn gains `pub(crate)`: it is called from hbc.rs
  (the crate root).
- Its TWO call sites, both qualified with the module path
  and both already using `?`: the `strzero` branch
  (hbc.rs L7258 -> L7259 post-splice) and the `str`
  branch (hbc.rs L7592 -> L7593 post-splice).
- `mod check_str_num_args;` added at hbc.rs L50, right
  after `mod str_needs_f64;` (L49). hbc.rs: 28,786 ->
  28,778 lines (-8 net: 9 lines removed -- the function --
  1 mod line added).
- One prose line in `src/str_builtin_arity.rs` updated in
  the same edit (round-162 precedent): its header said
  the functions below the batch comment "(check_str_num_args,
  cg_str_dyn, ...) stay behind"; it now says cg_str_dyn
  stays behind and check_str_num_args is its own module
  since round 163. The bare line-number citations in
  cg_str_dyn.rs (L16046, L16048-16050) and
  cg_str_hbntos.rs (L16017) were already stale before this
  round (pre-157 line numbers) and are left untouched.

## Separability audit (audit163.py, before touching anything)

- Exactly ONE `return`, `return Err(...)`, INTERNAL to
  this fn -- it returns from check_str_num_args itself
  (Result<(), String>), NOT from a caller or dispatcher,
  so this is NOT the round-54-161 return case; 0 break /
  0 continue on code lines (word-boundary regex,
  comments and strings stripped first, round-119/149/153
  lessons). Both call sites already use `?`, so the
  internal return keeps its meaning after the move.
- Closures: exactly ONE closure form `|c|` in
  `STR_DYN.with(|c|c.set(true))`, capturing nothing --
  only its own parameter (round-120 lesson). Bars total
  5 (`||` + `I64|F64` on the ok-line, `|c|` on the
  dyn-line). Braces 10/10 on code lines (comments +
  strings stripped): the two `{"..."}` braces on the Err
  line survive string-stripping as `{""}` -- see Harness
  slips.
- Parameter use (signature + body): id 5, args 2, env 3,
  sigs 3, n 4 -- every parameter is used.
- Free names exactly {is_builtin, dyn_num_arg_ty,
  type_expr, STR_DYN, Ty, Expr, Local, Sig} -- so the new
  module needs exactly one `use super::{...}` statement
  with those 8 names (all visible to a child module:
  is_builtin is re-exported at the crate root, hbc.rs
  L171; dyn_num_arg_ty L395 and type_expr L5715 are
  private fns of hbc.rs; STR_DYN is the thread_local at
  L265, precedent BLOCK_CAPTURES/CUR_FN imported via
  super; Ty/Expr/Local/Sig are types of hbc.rs, Local
  the struct at L4382). The free-name set needs the fn's
  own name, the keywords `in`/`mut`, and the `Ok`
  variant in KNOWN (Err/Ok are the Result variants;
  Ty::I64/F64/Dyn are covered by importing Ty) -- caught
  by the audit's own exact-set check before the move
  (see Harness slips).
- TWO call sites in the whole src/ tree, searched by the
  FULL function name `check_str_num_args(` (round-158
  lesson (2): never a suffix; round-157 lesson (1):
  search ALL of src/). The prose mentions in
  cg_str_dyn.rs / cg_str_hbntos.rs / str_builtin_arity.rs
  are comments, not call sites. No other module holds a
  body chunk. No labels emitted: no `.L` template in the
  span.
- Module name `check_str_num_args` free (no such file, no
  such `mod` line yet) -- checked before naming,
  round-161 lesson (1). Module name == function name
  here, so both call sites are qualified (round-160
  lesson (2)).

## Harness slips (audit / move-script miscounts, fixed before or at the move)

1. The audit's first run failed two of its own checks --
   audit-script miscounts, fixed before the move
   (round-159/162 lesson): braces 8/8 vs the real 10/10
   (the first count missed the two `{"..."}` braces on
   the Err line, which survive string-stripping as
   `{""}`), and free-names missed the keywords `in`
   (for loop) and `mut` (`&mut [Local]`, `&mut Vec<Sig]`)
   plus the `Ok` variant of `Ok(())`. AUDIT163 OK on the
   re-run.
2. The first bytecheck run reported DIFF on all four
   checks because it was run from the gate directory
   instead of the repo root -- the script uses relative
   tests/... paths (round-157 lesson (3)); re-run from
   the repo root, all four byte-exact.
3. The before-build command ran `touch src/hbc.rs
   src/lib.rs`, which CREATED an empty untracked
   src/lib.rs (the file did not exist). It was removed
   (0 bytes, never compiled: every build log shows a
   single "Compiling hbc" unit and Cargo.toml has an
   explicit [[bin]] with no lib target). The after
   binary was rebuilt without it -- its sha changed
   (8a279550... -> 48cf1096...), an incremental-build
   hash difference, not a code difference -- and every
   fast gate plus both after-manifests were re-run with
   the fresh binary and re-verified (probe-after2,
   bytecheck163b.log, gate re-runs, manifest after-logs).
   Lesson for the next round: touch only files that
   exist -- `touch src/hbc.rs` alone, never a
   possibly-nonexistent path.

## Verification (all logs in ~/workspace/hr-gate163/)

- Build OK release, full rebuild (touch + rebuild 1m25s,
  build163-before.log), 9 warnings; before binary sha
  3a53f703...; after binary sha 48cf1096... (rebuilt
  without the accidental lib.rs, build163-after2.log
  1m29s, 9 warnings identical).
- cargo test 142/142 (cargotest163.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck163.log; re-run bytecheck163b.log with
  the fresh binary).
- Coverage: PASS in both modes, before and after
  (probe163.py, FAILURES: 0): 1 new Dyn probe --
  `Str(d)` with PRIVATE d := 5 -> "\n         5", 1
  `call hbc_str_dyn_fail` (the cg_str_dyn arm; the
  Dyn-admission branch of check_str_num_args, `str`
  call site L7592); 6 round-162 int/f64 controls
  through both call sites (sz3int/szf64/szint,
  str3int/strf64/strint, same (f64, intfield) pair);
  all SEVEN rejection arms -- StrZero("hi") and
  StrZero(d) with PRIVATE d ("`strzero` argument 1 must
  be an integer or a float"; the StrZero Dyn rejection
  proves Dyn admission is `str`-only, since
  is_builtin(id,"str") is false for strzero),
  StrZero(1,"x") / StrZero(1,2,"x"), Str("x"),
  Str(1,"x"), Str(1,2,"x") (arg-2/3: "must be an
  integer"); plus 2 fixtures (strfmt.prg 86
  `call hbc_str_f64`; the round-157 kinds_batch probe,
  exact stdout). The checker emits no code, so coverage
  is the run + the rejections. Probe directories
  byte-identical before vs after (diff -r
  --exclude='*.bin' probe-before probe-after2: no
  differences).
- Assembler gate 524/524 PASS in both modes
  (list163.txt = list162.txt 523 + probe163-strdyn;
  gate163-instrument.log: 524 programs, 393 with .s,
  0 differences; gate163-normal.log: 524 programs,
  394 with .s, 0 differences). Re-run with the fresh
  binary: same counts, 0 differences.
- Full manifest --instrument: 1993/1993 (header
  instrument true; results.tsv 1998 lines = 5 header +
  1993 rows, 0 pass=false). Full manifest normal:
  1992/1993 (header instrument false; results.tsv 1998
  lines; only FAIL t230_registry_guard, the
  instrument-only guard -- the known ceiling, not a
  regression). results.tsv rows identical before vs
  after in both modes (diff ignoring the compiler header
  line). Runner rebuilt into
  ~/workspace/hr-gate163/run-manifest163 (persistent,
  round-162 lesson (1)).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to rounds 160-162; the moved checker emits
  no labels.
- Remote verified at start and end: 920a742, no changes;
  no rebase or merge.

## Accumulated patch

10 modified files + 153 new notes + 139 new modules; real
figure hbc.rs 52,081 (HEAD) -> 28,778 lines.

## Next candidate

`cg_str_f64` (L15456-L15470 post-splice, 15 lines by
brace count). FOUR call sites (round-162 audit):
hbc.rs:15654 (post-splice; was 15662), cg_str_f64.rs:124,
cg_hb_cstr.rs:95, cg_hb_ntos_f64.rs:118 -- and a module
named `cg_str_f64` already exists, so it needs the
`_helper` name (round-161 precedent). After that one,
`cg_str_builtin` (L15651-L15714 post-splice, 64 lines,
ONE call site in hbc.rs:15397 via the dispatcher module
-- whose own `pub(crate) fn cg_str_builtin`
(cg_str_builtins.rs:66) calls the hbc.rs one, so the
round-164+ audit must map that name sharing before
moving it).
