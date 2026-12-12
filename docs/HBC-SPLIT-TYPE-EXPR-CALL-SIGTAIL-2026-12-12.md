# HBC split, round 260 (2026-12-12): type_expr_call_sigtail

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 259: `type_expr` 699 lines, almost
all the single `Expr::Call` arm (663 lines). The candidate
was the sig/extern tail of the arm, 535 lines from the
`let si = match sigs.iter().position(...)` binding to the
arm end (the final return-type match). The `si` binding
crosses into the rest of the arm, so the handled-signal
split of just the None arms (EXTERNAL Extend-System
marshalling, class instantiation, unknown-function
rejection; 58 lines) would still leave the Some(si) body
behind and need `si` plus the cloned sig fields as extra
inputs to any later extraction of that body. Instead the
whole tail moves as one helper, because its inputs and
output are already exactly the caller's: `id`, `args`,
`env`, `sigs`, `n` in, `Result<Ty, String>` out. The
17-line INTERNAL_CELL_INC + method_results head was left
alone (too small on its own).

## Move

The 535 lines moved verbatim modulo a uniform eight-space
dedent to new `src/type_expr_call_sigtail.rs` (631 lines
with header): `pub(crate) fn type_expr_call_sigtail(id:
&String, args: &Vec<Expr>, env: &mut [Local], sigs: &mut
Vec<Sig>, n: usize) -> Result<Ty, String>`. Two lines are
exempt from the dedent and move byte-exact: one blank line
and one comment line that sat at column 0 inside the span.
The caller keeps one line at the exact position the tail
occupied, after the last dispatcher guard
(hb_mutexnotify..hb_pvalue):

    return type_expr_call_sigtail::type_expr_call_sigtail(id, args, env, sigs, n);

`mod type_expr_call_sigtail;` after
`mod type_expr_call_dbfresult;`. hbc.rs 15,011 -> 14,478
(-533 net); type_expr 699 -> 165; Call arm 663 -> 129.

Equivalence: handled vs fall-through does not arise: the
tail was the end of the arm and every path through it
returned or fell into the final return-type match, whose
value was the arm value; now the helper returns that same
value and the caller returns it directly. Every earlier
guard still runs first, in order, exactly once. The span
never reads the whole call expression (its only `e`
bindings are locals), so `e` is not passed. 66 `return`,
11 `continue` (all inside their loops), 0 break; `?`
propagations from the recursive type_expr calls unchanged.
Side effects (thread-local reads/writes, recursive
type_expr on arguments in original order, sig evidence
mutation) run exactly once, inside the helper. Match/arm
order untouched.

Audit: no backslash-ending line (no multiline-string
continuation can be touched); the only odd-quote lines are
a comment pair quoting a diagnostic; inverse check in
move260.py 0 of 535 lines different before writing. Free
names via `super::`: types BRet, Expr, Local, Sig, Ty;
fns aview_mentions, class_find, class_is_a, expr_mentions,
has_dyn_string_concat, is_sarr, mark_dynplus,
root_position, static_dyn, ty_name, type_expr,
valtype_scalar_copy; modules block_ret, dyn_float,
method_arrays, method_results, method_valtype,
module_static, optional_empty, shared_local, timestamp;
thread-locals CALL_STMT_CTX, CLASSES, CUR_FN,
DECIMAL_LOCAL_PROFILE, DEFAULT_DYN, EXTERNS, FD1_FLOATY,
MACRO_CONTEXT, METHOD_CLASS, RETYPED_VAL_FUNCTIONS,
SETGET_SEND, SYNTH_NEW, VALTYPE_SCALAR_COPY,
VARIADIC_HEADERS. Closures capture only locals of the span
itself. Module header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,159 (13 new p260 + 1,146 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: user functions (typed int/string/
  logical args, omitted and explicit-NIL arguments), byref
  bump + array argument, EXTERNAL call (link failure,
  hbc_fn_ext260 marker), class instantiation Animal260()
  with :Name(), statement-position no-return call,
  PCount/Min/Len/Empty falling past the whole span. Exact
  raw stdout with Chr(92) escapes. 7 rejects inside the
  span, both modes (unknown function; class with
  arguments; too many arguments; argument type mismatch;
  EXTERNAL hash/date argument; EXTERNAL byref of a typed
  local).
- Assembler gate: 1,746 programs (1,733 + 13 new), 0
  differences both modes (1,208 .s instrument, 1,218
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
  ~/workspace/hr-gate260/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 35 modules + 35
  notes (77 git status).

Next: type_expr 165 / Call arm 129 remaining — the
17-line INTERNAL_CELL_INC + method_results head combined
with the dbf_result/mixed-numeric/dispatcher-guard block
as one handled helper, or real_main (393); check_stmts
935 still blocked by post-match observe.
