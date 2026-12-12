# HBC split, round 250 (2026-12-11): type_expr_call_arrtype

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 249: `type_expr` 2,752 lines,
almost all the single `Expr::Call` arm (2,716 lines), an
ordered run of `is_builtin` if-blocks each ending in a
return plus the user-call tail. Candidates re-measured:
the afill..len run 354 lines (L4211-L4564, between the
string/file dispatcher guard and the hash dispatcher
guard), valtype+len 236 (a subset of that span; len's
match tail audited below), and the threads/mutex/pvalue
run 472 (over the 200-450 tramo, to split in two). The
afill..len run is the clean tramo: one theme (array
construction and type/length queries), 6 blocks covering
7 names, every block tail an unconditional return.

## Move

One dispatcher guard in the caller at the span's old
position (4 lines), disjoining the 6 verbatim
`is_builtin` conditions (7 names) in original order,
then `return type_expr_call_arrtype::type_expr_call_arrtype(e,
id, args, env, sigs, n);`, so no-match falls to the hash
guard exactly as before and match order is untouched.
The whole call expression `e` is passed because the
valtype block reads it (`method_valtype::active/check`),
and `args` keeps the caller's `&Vec<Expr>` type because
hb_isstring clones it into a synthetic ValType call. The
354 lines moved verbatim modulo a uniform 8-space dedent
to new `src/type_expr_call_arrtype.rs` (449 lines with
header): `pub(crate) fn type_expr_call_arrtype(e: &Expr,
id: &str, args: &Vec<Expr>, env: &mut [Local], sigs:
&mut Vec<Sig>, n: usize) -> Result<Ty, String>`. `mod
type_expr_call_arrtype;` after `mod
type_expr_call_strfile;`. hbc.rs 17,054 -> 16,705 (-349
net); type_expr 2,752 -> 2,402; Call arm 2,716 -> 2,366.

Audit: no blank lines, no multiline-string continuations
(min indent 12, 0 odd-quote lines); inverse check in
move250.py 0 of 354 lines different before writing.
59 `return`, 0 break, 0 continue; returns and `?`
propagations equivalent because the helper returns the
same `Result<Ty, String>` and the caller returns its
value directly. Block tails: afill, array, hb_isstring,
hb_isnumeric/hb_isarray and valtype end in an
unconditional block-level return; len ends in `return
match type_expr(...) { ... _ => return Err(...) };`,
also unconditional, so the helper's trailing
`unreachable!` is dead by construction (the guard held,
so one re-tested condition holds and its block returns),
not a new failure mode. `is_builtin` is pure for a fixed
id (reads the USER_FUNC_NAMES thread-local, compares
names, mutates nothing; nothing between guard and
re-test mutates it), so the duplicated tests cannot
change outcome or state. Thread-locals via `super::`:
CURDIR_LINUX_NATIVE, CUR_FN, DECIMAL_LOCAL_PROFILE,
ENUM_VALUE_CHECK, MACRO_CONTEXT, THREADS. Free names via
`super::`: dbf_result, fd2c_ix, is_builtin,
is_output_call, is_sarr, static_dyn, type_expr,
valtype_float_arithmetic, modules dyn_live_ck,
method_arrays, method_results, method_valtype,
shared_local, timestamp, types Expr, Local, Sig, Ty,
ValtypeScalarCopy, constants INTERNAL_STOD,
INTERNAL_STR_ARRAY, INTERNAL_VALTYPE. Closures capture
only pattern bindings / locals by reference (thread-local
`.with` readers, iterator find/any/map predicates, the
hb_IsString map_err). Module header carries no hbc.rs
line numbers.

## Verification

- Coverage probes: 930 (13 new p250 + 917 controls),
  PASS before and after in both modes, logs
  byte-identical. New live: AFill(Array(n),7) + Array
  dims + Len/ValType, AFill .T. fill + 3-dim Array,
  hb_IsString/hb_IsNumeric/hb_IsArray, ValType over
  int/str/logical/NIL/array/index, Len over string/
  array/subarray/hash/hash cell; exact raw stdout with
  Chr(92) escapes. 8 rejects inside the span (AFill
  shape, Array arity, Array dims, hb_IsString arity,
  hb_IsNumeric arity, ValType arity, Len arity, Len
  type).
- Assembler gate: 1,517 programs (1,504 + 13 new), 0
  differences both modes (1,156 .s instrument, 1,158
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
  ~/workspace/hr-gate250/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 25 modules + 25
  notes (57 git status).

Next: type_expr Call arm 2,366 remaining — the
threads/mutex/pvalue run split in two (472 total:
hb_threadstart..hb_mutexeval 227, or
hb_mutexnotify..hb_pvalue 245), or the eval..val run
294 auditing its mixed conditions (args.len()/shape
guards and repeated names); check_stmts 935 still
blocked by post-match observe.
