# HBC split round 306: cg_round_discard_arg whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-305 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e
and is the last of this batch: Antonio
ordered "haz push de HarbourRust" during
the round, so no round 307 starts here;
push preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens separately.

## Census and choice

Re-measured on the current tree (after
round 305, hbc.rs 10,638 lines): the
pending giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 407. Below
them the largest whole body is
cg_round_discard_arg at 39 lines, then
fd1_floaty 38 (census306.py /
census306.log in ~/workspace/hr-gate306/;
real_main measured by brace span, the
census script's string handling skips
it).

Took cg_round_discard_arg whole-body,
deferred in round 305 behind the tied
cg_hb_at as the less clean body and now
the largest remaining. It is separable:
the signature returns unit, so its three
early returns (literal no-op, F64 load,
Dyn-owned release) return from the
dispatch fn equivalently; no break or
continue, no nested fn, no recursion.
The two CLASSES thread-local reads stay
in the same order and number, via super::
(declaration stays in hbc.rs); the only
closures are the two CLASSES accessors,
unchanged. fresh_lbl keeps its atomic
counter in hbc.rs, called once per
Dyn-owned discard, in the same order.
hbc.rs keeps a 3-line wrapper with the
signature intact, so the 3 external call
sites (the invalid-args and extras arms
in cg_mod_chr_round_builtins, and
cg_val_discard_arg in hbc.rs) keep
calling the wrapper unchanged. Free
names via super::: types Expr, Ty,
CgLocal, Sig and Target, fns cg_f64_load,
cg_expr and fresh_lbl, thread-local
CLASSES, and modules cg_value,
dyn_expr_owned and vas.

The effect is directly probeable:
evaluate a discarded argument for its
effects and release any owned temporary
-- literals do nothing, F64 loads, an
owned Dyn temporary goes through the
full-kind protocol (heap float, tag-4
string, tag-8 Dyn array, tag-13 object
only when classes are in the program,
the .Lrdisca/b/z label shape), and raw
owned temporaries of every other
admitted type get their per-type release
(StrOwn, DArrU, DArr, DArrDyn, DArrS,
DArr2, DArr3, DArr4, Hash, Obj), while
borrowed Vars never release. The
uncatchable Round Argument error is
pinned by rc and markers, with its
path-bearing stdout excluded.

## Move

Whole body (37 lines; span 39) to new
src/cg_round_discard_arg_dispatch.rs (126
lines incl. header); hbc.rs keeps the
3-line wrapper with signature intact
plus one mod line. hbc.rs 10,638 ->
10,603 (-35 net); cg_round_discard_arg
39 -> 3. Verbatim modulo uniform 4-space
dedent, 0 exempt lines (no blank,
column-0, backslash-ending, odd-quote or
raw-string lines), inverse check 0/37
different before writing hbc.rs
(move306.py / move306.log in
~/workspace/hr-gate306/).

## Verification (all measured, gate in ~/workspace/hr-gate306/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic) before and after; template
  multiset before/after identical (554
  templates, 1,592 occurrences by the
  labels306.py count; the .Lrdisc
  templates moved with the body, so no
  count change).
- Coverage PASS before and after in both
  modes, logs byte-identical (7,045 lines;
  the first before run was killed by a
  runtime restart mid-log and re-run from
  scratch): 2,059 probes = 26 new p306
  probes (22 run lit-extras, f64-extra,
  strown-extra, dyn-owned, dyn-class,
  obj-extra, int-call, hash-extra,
  arr-extra, strarr-extra, dynarr-extra,
  arr2d-extra, arr3d-extra,
  atokens-extras, asort-invalid,
  round-invalid, round-count, dyn-first,
  seq-extra, var-borrowed, multi-order,
  val-nested; 4 reject arrlit, hashlit,
  static-arr, round-type; markers are the
  .Lrdisca/b/z label counts and the call
  hbc_float_release / hbc_freestr /
  hbc_dfree / hrobj_release / hbc_sfree /
  hbc_hfree / hbc_free2 / hbc_rfree /
  hbc_round / hbc_round_arg_error /
  hbc_atokens counts, hbc_float_cells_release
  and mov $16, %esi, plus exact stdout
  and rc) + 2,033 controls.
- Assembler-identity gate 2,925 programs
  (the round-305 list of 2,899 + 26 p306
  absolute paths), 0 differences in both
  modes (2,012 .s instrument, 2,024 normal,
  +22 / +22 exactly for the new run probes
  over round 305's 1,990 / 2,002; gate trees
  7,862 / 7,874 files per side excluding
  .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  0 rows false); normal 2009/2010 (header
  false, 2,015 lines, only
  t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 8d9efdd at round
start (remote-start.log) and 9b2487d at
round end (remote-end.log) -- it moved
during this round. No rebase/merge in the
round; nothing upstream was reverted. The
push preparation must transplant the
accumulated patch onto the then-current
remote main and re-verify in full,
repeating the transplant if the remote
moves touching patch files.

Accumulated patch on 1ae914e after round
306: 21 git status entries = 1 modified
(src/hbc.rs, 10,603 lines; diff 20
insertions, 392 deletions) + 10 new
dispatch modules
(src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs,
src/foreach_string_body_safe_m_dispatch.rs,
src/gtstd_terminal_boundaries_dispatch.rs,
src/discard_main_return_values_dispatch.rs,
src/cg_expr_dispatch.rs,
src/emit_sarr_desc_dispatch.rs,
src/cg_hb_at_dispatch.rs,
src/cg_round_discard_arg_dispatch.rs) +
10 notes (rounds 297, 298, 299, 300, 301,
302, 303, 304, 305 and this one). No
commit, no push in this round; Antonio
ordered the push in chat during the
round and its preparation is separate.

## Next

Stop after this round (push ordered).
Re-measure first when the chain resumes.
The pending spans re-measured after this
round: real_main 407, check_stmts 970
(enum-observe) and emit_asm_inner 3,379.
The next whole body below them is
fd1_floaty at 38 lines, then
rewrite_field_expr and cg_stmts at 37.
