# HBC split, round 257 (2026-12-12): type_expr_call_replicateround

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 256: `type_expr` 1,120 lines,
almost all the single `Expr::Call` arm (1,084 lines). This
round takes the full replicate..round run, 154 lines
(L4270-L4423, between the jsoncurdir dispatcher guard and
the pcount block): 7 if-blocks. The shorter replicate..chr
head (81 lines) was not needed: the audit below makes the
whole run clean, including is_output_call.

## Condition audit

All 7 conditions are a single `is_builtin` test, except
the output block's `is_output_call(id)`. `is_builtin`
(builtin_names.rs) only reads the USER_FUNC_NAMES
thread-local (borrow + contains on the lowercased id) and
compares names case-insensitively, plus the
hb_bchar->chr and hb_bcode->asc aliases; `is_output_call`
is an any() of `is_builtin` over
qout/qqout/outstd/outerr. Neither mutates id, args, env
or USER_FUNC_NAMES, and nothing between the dispatcher
guard and the helper's re-test mutates them either, so
the duplicated tests cannot change the outcome or any
state and cannot panic. No name repeats among the seven
conditions, so no fall-through between blocks of the span
is possible: either the guard matches the same first
block the original chain would, or no block matches and
control falls to the pcount block. User functions named
replicate/qout/chr/space/asc/strtran/round are reserved
by the code generator (verified on the before binary:
each definition is rejected as reserved), so the
USER_FUNC_NAMES override path is unreachable for these
names anyway; the purity argument does not rely on that.
No block can fall out of the span (every block tail is an
unconditional return), so the helper's trailing
`unreachable!` is dead by construction and no
handled-signal design is needed.

## Move

One dispatcher guard in the caller at the span's old
position (4 lines), disjoining the 7 verbatim block
conditions in original order, each parenthesised, then
`return
type_expr_call_replicateround::type_expr_call_replicateround(id,
args, env, sigs, n);` (the span never reads the whole call
expression, so it is not passed), so no-match falls to the
pcount block exactly as before and match order is
untouched. The 154 lines moved verbatim modulo a uniform
8-space dedent to new `src/type_expr_call_replicateround.rs`
(249 lines with header): `pub(crate) fn
type_expr_call_replicateround(id: &str, args: &Vec<Expr>,
env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) ->
Result<Ty, String>` (env keeps the caller's slice type;
the output block clones it into item_env and merges moved
flags back, exactly as before). `mod
type_expr_call_replicateround;` after `mod
type_expr_call_jsoncurdir;` (L210). hbc.rs 15,429 ->
15,280 (-149 net); type_expr 1,120 -> 970; Call arm
1,084 -> 934.

Audit: no blank lines, no multiline-string continuations
(min indent 12, no backslash-ending line, no odd-quote
line); inverse check in move257.py 0 of 154 lines
different before writing. 27 `return`, 0 break, 1
continue (inside the output block's item loop, which
moves with it); returns and `?` propagations equivalent
because the helper returns the same `Result<Ty, String>`
and the caller returns its value directly. Free names via
`super::`: types Expr, Local, Sig, Ty; fns apply_moves,
check_iif_out_rawdyn, dyn_num_arg_ty, is_builtin,
is_output_call, mark_dynplus, round_lowering_gap,
type_expr; module method_results; thread-locals
DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT. Closures capture
only pattern bindings / locals by reference, plus env by
reference in the round_lowering_gap classifier closure.
Module header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,093 (22 new p257 + 1,071 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: Replicate var/count, zero count and
  nested Chr; QOut/QQOut/OutStd/OutErr as values
  (is_output_call block, NIL/U result, OutErr on stderr);
  Asc typed/empty/Dyn-var and Chr int/float plus
  hb_BCode/hb_BChar aliases; StrTran plain and start/count
  forms, Space int/float/zero; Round
  half-up/negative-dec/float-dec/extra-arg and Round()
  runtime Argument error caught by BEGIN SEQUENCE;
  PCount() falling past the whole span. Exact raw stdout
  with Chr(92) escapes, specific hbc_replicate, hbc_asc,
  hbc_chr, hbc_strtran, hbc_strtran_limit, hbc_space and
  hbc_round call markers. 16 rejects inside the span, both
  modes (replicate arity/type/count, output codeblock and
  temporary array, asc arity/type, strtran
  arity/type/count, space arity/type, chr arity/type,
  round Dyn dec and array-literal lowering gap).
- Assembler gate: 1,680 programs (1,658 + 22 new), 0
  differences both modes (1,188 .s instrument, 1,198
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
  ~/workspace/hr-gate257/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 32 modules + 32
  notes (71 git status).

Next: type_expr Call arm 934 remaining — the
__defaultnil..procname run (113 lines, L4040-L4152)
auditing is_bitindex/is_bitop purity the same way, or
the fread..dispbox run (66 lines, L4153-L4218) auditing
the EXTERNS mixed conditions; check_stmts 935 still
blocked by post-match observe.
