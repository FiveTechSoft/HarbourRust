# HBC-SPLIT-EXPR-TY-2026-12-10

Round 168 (local, not pushed, 2026-12-10): the whole top-level
function `expr_ty` moved to new `src/expr_ty.rs` (404 lines:
80-line header + 324-line fn). The fn (L15633-L15956, 324
lines by brace count) is the type-inference match over the
whole `Expr`, with two `shared_local` early exits returning
`Ty::Dyn` and recursive calls to itself. By far the largest
whole-fn move so far (previous max: `cg_str_builtin`, 64
lines, round 165). The round-168 audit decided explicitly
for a whole move: all 140 `return` are internal to the fn
(a whole-fn move -- the round-54-161 return hazard applies
to moving a FRAGMENT, not to a whole top-level fn), 0
break/continue, 41 single-param closures capturing only
params/pattern bindings/closure params, 0 labels, 0 nested
fn items, never taken as a value, and the 44 free names all
resolvable by `use super::{...}`. No fn-specific header
comment moves with it (none exists); the next fn,
`byref_names_in`, keeps its own 3-line comment and its
place directly after, separated by one blank line (the
round-166/167 splice shape: fn + trailing blank removed).

Audit (`~/workspace/hr-gate168/audit168.py`, AUDIT168 OK, 67
checks): braces 206/206 kept and stripped (no format-literal
`{}` pairs -- the fn returns `Ty` and emits no asm);
closures `|v|`x16, `|b|`x9, `|e|`x7, `|c|`x4, `|s|`x3,
`|m|`x1, `|x|`x1; bars 355 = 82 closure bars + 273
match-alternation bars; parameter use e 23 / env 35 /
sigs 35; free names exactly the 44-name set (5 types:
`BRet, CgLocal, Expr, Sig, Ty`; 8 modules: `block_ret,
expr_shape, method_results, module_static, optional_empty,
shared_local, str_builtin_ty, timestamp`; 14 fns defined
at the top level of hbc.rs: `class_find, data_lookup,
data_obj_get, dbf_result, dyn_live_cg, dynplus_marked,
hash_case_logical_profile, hkeys_result_ty, iif_mixed,
method_lookup, minmax_mixed_tys, mul_mixed_tys,
refeval_root, virtual_lookup`; 4 fns re-exported via the
`pub(crate) use builtin_names::{...}` at hbc.rs:176:
`is_bitindex, is_bitop, is_builtin, is_output_call`; 10
thread_local statics in hbc.rs: `CLASSES, CUR_METHOD_CLASS,
DBF_USED, DYN_SEND_LOWER, ENUM_END_EMIT, ENUM_INDEX_EMIT,
ENUM_KEY_EMIT, ENUM_OBJ_EMIT, ENUM_VALUE_EMIT, EXTERNS`; 3
consts re-exported via the same `pub(crate) use`:
`INTERNAL_CELL_INC, INTERNAL_MEMVAR_READ,
INTERNAL_STR_ARRAY`). Call-site map by full name over all
of `src/`: 484 bare calls -- 29 recursive inside the fn
(stay bare in the new module), 455 qualified: 199 in
hbc.rs + 256 in 66 modules; 64 files import it via
`use super::{..., expr_ty, ...}` (lines stay textually
identical, now binding the MODULE, round-160 lesson (2));
2 files call it under `use super::*;` (`bin_concat.rs`,
`timestamp.rs`) -- no import change, calls still
qualified (round-166 lesson (3)). `mod expr_ty;` at
hbc.rs L148, right after `mod cg_array_value;`.
hbc.rs: 28,641 -> 28,317 lines (-324 net: 324 fn + 1
trailing blank removed, 1 mod line added).

No prose update: the only other mentions are the "Free
identifiers" prose in module headers (still true --
`expr_ty` still via `super::`, now the module) and FOUR
stale line pointers, all verified stale by reading the
current lines (they predate the drift; none points at
what it describes any more, so updating one would be
wrong): `cg_fread.rs:47` "(L15938)" (L15938 is now a DArr
arm inside expr_ty; the described Dyn marker lives in
`cg_fread.rs:126` itself), `cg_asc_dyn.rs:16` "mention at
L15725" (L15725 is now an `__enumvalue` line inside
expr_ty; the `expr_ty(&args[0], ...) == Ty::Dyn` text
occurs nowhere in expr_ty -- it is the asc Dyn guard, now
in `cg_asc_dyn.rs`), `cg_is_output_call.rs:99`
"`expr_ty` at L16862" (L16862 is `Ty::Dyn => {` in
another fn's match), `cg_is_output_call.rs:123`
"L15957-15967" (L15957 is now the blank after expr_ty).
The `cg_lnot.rs` L15633 mentions are about
cg_expr_inner's LNot arm, not this fn -- untouched.
Non-code occurrences of `expr_ty(`: 25 lines, all in
`//` or `///` comments, 0 inside string literals -- the
move script substitutes code occurrences only (see below).

Coverage: PASS in both modes, before and after
(`probe168.py`, FAILURES: 0): 10 new probes in
`~/workspace/hr-gate168/probes/` -- one per type family
(i64 / f64 / str / dyn / bool / date / hash / iif / block /
numdiv), exact stdout in both modes with measured `.s`
markers: i64 `print_i64` 2 / `print_i64c` 2 / `movsd` 0;
f64 `print_f64` 2 / `movsd` 16 / `divsd` 1 / `addsd` 2;
str `strcat` 1 / `alloc` 2; dyn `dyn_addf` 1 /
`dyn_mulf` 1; bool NO numeric print helper, `print_nl`
2, stdout `"\n.T.\n.T."`; date `ctod` 1 / `date_add` 1 /
`date_render` 1 (CTOD("20260101") parses to an empty date
under the default mask -- stdout `"\n  /  /"` -- but the
VALUE is still a Date and `d + 1` goes through the Date
arm, as the markers prove); hash `hhash` 3; iif
`print_i64` 2 / `print_i64c` 2; block `print_i64` 1 /
`print_i64c` 1 / `print_nl` 1 (EVAL returns the block's
I64); numdiv `movsd` 7 / `divsd` 2 (a NumLocal dividend
forces `Ty::F64`: stdout `"\n         2.50"`) + the 4
round-167 probes as controls (exact stdout, store/load
totals unchanged); probe directories byte-identical
before vs after (excl .bin).

Verified: build OK release, before (touch src/hbc.rs
only, build168-before.log 1m28s) and after
(build168-after.log 1m24s), 9 warnings identical in
substance in both (same warnings, line numbers shifted
by exactly -324), before binary sha e6ae491c...,
identical to the round-167 after binary since the tree
was unchanged; after binary sha 0198d85a..., cargo test
142/142 (cargotest168.log), hello byte-exact (50 bytes)
and t1711 byte-exact in both modes (bytecheck168.log),
instrument manifest 1993/1993 before and after (header
instrument true; results.tsv 1998 lines = 5 header +
1993 rows), normal 1992/1993 before and after (header
instrument false; results.tsv 1998 lines; only FAIL
t230_registry_guard; before/after results.tsv
byte-identical), remote verified at end: 920a742, no
changes; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate168/.
Assembler gate 540/540 PASS in both modes (list168.txt =
list167.txt 530 + 10 probe168 probes; 409 .s instrument,
410 .s normal, 0 differences). New note
docs/HBC-SPLIT-EXPR-TY-2026-12-10.md. Label-collision
audit (tools/audit_labels.py): 533 templates, 1564
occurrences, 0 collisions -- identical to rounds 160-167;
the moved fn emits no labels. Harness slips: (1) the
runtime restarted mid-way through the normal before-
manifest, truncating it at 1696 rows -- the tree was
verified intact (hbc.rs 28,641 lines, before binary sha
unchanged) and the full normal manifest was re-run from
scratch (round-115 lesson: count the rows); (2) the
first bytecheck run reported DIFF on all four checks
because it was run from the gate directory instead of
the repo root (round-157 lesson (3)) -- re-run from the
repo root, all four byte-exact; (3) move168.py aborted
pre-write on its own `recursive-inside-29` check: the
span slice included the signature line, whose `expr_ty(`
the tokenizer also counts (30 = 29 recursive + 1 def)
-- fixed to count the body without the signature line
before re-running, no writes had happened; (4)
move168.py's post-splice checks failed on two bugs in
the verification regexes themselves (the bare-count
regex matched the tail of `expr_ty::expr_ty(`, and the
comment-only count is 26 post-move, not 25, because the
new module's header itself mentions `expr_ty(` once at
expr_ty.rs:65) -- the tree was correct (0
double-qualifications, 455 qualified, bare code matches
only in expr_ty.rs: 30); fixed with a `(?<!:)`
lookbehind in the tokenizer and the corrected count, and
the full post-splice verification re-run as
verify168.py (VERIFY168 OK, 24 checks); move168.py was
NOT re-run (its pre-checks no longer apply). The
substitution tokenizer is code-only: it skips raw
strings (`r#"..."#`, present in asm_helpers.rs),
regular strings (which may span lines), `//` comments
and `/* */` comments, replacing only code-state
`\bexpr_ty\s*\(`; its code-match count (485 = 484 bare
+ 1 def) cross-checks the audit's per-line census, which
rules out a multi-line-string hazard for this name.
Accumulated unpushed patch: 13 modified files + 158 new
notes + 144 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,317 lines. Round 169 started (next
candidates by position: `byref_names_in` (L15961
post-splice -- measured in round 167 as 46 lines, 0/0/0,
no closures, 2 call sites, but it carries a NESTED fn
item `ex` that moves with the body), then
`concat_assigned_in` (30 lines, 2 nested fns) and
`collect_byref_variants` (48 lines, 4 closures, 1 call
site); the twins `dyn_live_ck`/`dyn_live_cg` (3 lines
each) remain the smallest fallbacks; `cg_expr`/`cg_stmts`
remain the known blocked cases).
