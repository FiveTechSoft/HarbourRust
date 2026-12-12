# HBC split, round 248 (2026-12-11): type_expr_call_hash

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 247: `type_expr` 3,302 lines
(L3854-L7155), of which the prologue guards are about 26
lines and the already-extracted dispatch arms
(Seq..Var, Bin..Cmp, ArrLit..Index4, BlockLit..HashLit,
rounds 221-224) about 10; almost everything left inline
is the single `Expr::Call` arm (3,266 lines, L3883-L7148).
Inside it: INTERNAL_CELL_INC, the method-results Dyn
screen, the dbf_result block (124), then a long ordered
run of `is_builtin` if-blocks each ending in a return
(default/bit/min-max/empty/procname/file/string/hash/
eval/iif/string-trim/left-right/val/date/array/asort/
math/str/substr/atokens/json/transform/set/inkey/
output/asc/round/pcount/threads/mutex/pvalue), then the
user-call tail (about 535 lines, splice-wide).
`real_main` 393 and `check_stmts` 935 (still blocked by
its post-match observe) were the alternatives; type_expr
is not entangled, so the contiguous hash-builtin run
(hb_HKeys, hb_HHasKey, hb_HPos, hb_HKeyAt, hb_HValueAt,
hb_HScan, hb_HCaseMatch, hb_HGet, hb_HGetDef,
hb_HSetDef, hb_HClone, hb_HValues; 240 lines,
L4879-L5118, between the len block and the eval block)
is the clean tramo: one theme, every block tail an
unconditional `return Ok(..)`.

## Move

One dispatcher guard in the caller at the span's old
position, disjoining the twelve verbatim `is_builtin`
conditions in original order (6 lines with the dispatch
`return type_expr_call_hash::type_expr_call_hash(id,
args, env, sigs, n);`), so no-match falls to eval exactly
as before and match order is untouched. The 240 lines
moved verbatim modulo a uniform 8-space dedent to new
`src/type_expr_call_hash.rs` (317 lines with header):
`pub(crate) fn type_expr_call_hash(id: &str, args:
&[Expr], env: &mut [Local], sigs: &mut Vec<Sig>, n:
usize) -> Result<Ty, String>`. `mod type_expr_call_hash;`
after `mod type_expr_blocklit_hashlit;`. hbc.rs
17,602 -> 17,369 (-233 net); type_expr 3,302 -> 3,068;
Call arm 3,266 -> 3,032.

Audit: no blank lines, no multiline-string continuations
(min indent 12, 0 odd-quote lines); inverse check in
move248.py 0 of 240 lines different before writing.
50 `return`, 0 break, 0 continue; returns and `?`
propagations equivalent because the helper returns the
same `Result<Ty, String>` and the caller returns its
value directly. Every block ends in an unconditional
block-level `return Ok(..)`, so the helper's trailing
`unreachable!` is dead by construction (the guard held,
so one re-tested condition holds and its block returns),
not a new failure mode. `is_builtin` is pure for a fixed
id (reads the USER_FUNC_NAMES thread-local, compares
names, mutates nothing; nothing between guard and
re-test mutates it), so the duplicated tests cannot
change outcome or state. No direct thread-local access
in the span (HASH_I64_LITERAL is touched only inside
hash_i64_literal / hkeys_result_ty, unchanged); one
closure (env position scan in hb_HCaseMatch) captures
only a pattern binding. Free names via `super::`:
apply_moves, hash_case_logical_profile, hash_i64_literal,
hkeys_result_ty, is_builtin, type_expr, Expr, Local, Sig,
Ty. Module header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 902 (14 new p248 + 888 controls),
  PASS before and after in both modes, logs
  byte-identical. New live: hb_HKeys/HValues,
  HHasKey/HPos, HKeyAt/HValueAt, HScan (incl. start),
  HCaseMatch (incl. logical flag), HGet (incl.
  default/NIL), HGetDef/HSetDef, HClone; exact raw
  stdout with Chr(92) escapes. 6 rejects inside the span
  (HKeys arity, HHasKey non-string key, HPos non-hash,
  HScan string value, HGet string default, HClone arity).
- Assembler gate: 1,489 programs (1,475 + 14 new), 0
  differences both modes (1,143 .s instrument, 1,145
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (full touch): 9 warnings before and after.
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
  ~/workspace/hr-gate248/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 23 modules + 23
  notes (53 git status).

Next: type_expr Call arm 3,032 remaining — another
is_builtin run with the same guard design (e.g. the
dispbox..hb_memcheck string/file run, about 337, or the
threads/mutex/pvalue run, about 414, or valtype+len
about 236 with len's match tail to audit), else
real_main 393; check_stmts 935 still blocked by
post-match observe.
