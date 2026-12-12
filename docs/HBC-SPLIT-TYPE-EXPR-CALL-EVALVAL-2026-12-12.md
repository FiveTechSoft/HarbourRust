# HBC split, round 254 (2026-12-12): type_expr_call_evalval

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 253: `type_expr` 1,820 lines,
almost all the single `Expr::Call` arm (1,784 lines). This
round takes the eval..val run, 294 lines (L4225-L4518,
between the hash dispatcher guard and the
`timestamp::family` dispatch): 20 if-blocks, every block
tail an unconditional return. This is the tramo deferred
in rounds 252-253 for its mixed conditions; the audit
below is what makes it clean.

## Condition audit

17 of the 20 conditions are pure `is_builtin` tests,
array-any of pure `is_builtin` tests, or plain id equality
(`__mvput`, `__mvexist`, `INTERNAL_MEMVAR_READ`, `&`).
Three are mixed: the Dyn string-consumer block
(lower/upper/alltrim/trim/ltrim/rtrim with
`args.len()==1` and a Dyn-var / hash-cell /
hb_defaultvalue-call shape test on `args[0]`), the Dyn
slice block (left/right with `args.len()==2` and the same
shape test), and the Dyn val block (val with
`args.len()==1` and a Dyn-var shape test). Their extra
tests are pure reads only: `args.len()`, `matches!` shape
tests, and `env.iter().rev().any(...)` predicates reading
name/ty/moved; the array-any closures capture only `id` by
reference and the `Expr::Call` shape's inner `id` binding
shadows the outer one exactly as before. `is_builtin` is
pure for a fixed id (reads the USER_FUNC_NAMES
thread-local, compares names, mutates nothing). Nothing
between the guard and the re-test mutates env, args, id or
USER_FUNC_NAMES, and short-circuit order inside each
condition is preserved verbatim (`args[0]` is only indexed
after the `args.len` test holds), so the duplicated tests
cannot change the outcome or any state, and cannot panic
where the original would not. Repeated names
(lower/upper/trim-family, left/right, val) appear in a
mixed block and again in a later pure block: the guard
disjoins both conditions verbatim and the helper re-tests
in original order, so a typed shape failing the mixed
condition falls through to the pure block exactly as
before and a Dyn shape still hits the mixed block first.
No block can fall out of the span (every tail is an
unconditional block-level return: eval's `return
Ok(match ...);`, iif's `return Err(...)`, the one-line
INTERNAL_MEMVAR_READ return, the apply_moves;return
pairs), so the helper's trailing `unreachable!` is dead by
construction and no handled-signal design is needed.

## Move

One dispatcher guard in the caller at the span's old
position (13 lines), disjoining the 20 verbatim block
conditions in original order, each parenthesised, then
`return type_expr_call_evalval::type_expr_call_evalval(e,
id, args, env, sigs, n);` (`e` passed whole: the iif block
reads it), so no-match falls to the `timestamp::family`
dispatch exactly as before and match order is untouched.
The 294 lines moved verbatim modulo a uniform 8-space
dedent to new `src/type_expr_call_evalval.rs` (408 lines
with header): `pub(crate) fn type_expr_call_evalval(e:
&Expr, id: &str, args: &Vec<Expr>, env: &mut [Local],
sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String>`.
`mod type_expr_call_evalval;` after `mod
type_expr_call_datearr;` (L207). hbc.rs 16,126 -> 15,846
(-280 net); type_expr 1,820 -> 1,539; Call arm 1,784 ->
1,503.

Audit: no blank lines, no multiline-string continuations
(min indent 12, 0 odd-quote lines); inverse check in
move254.py 0 of 294 lines different before writing. 81
`return`, 0 break, 3 continue (inside the
strdiff/atrepl/numtoken argument loops, move with their
loops); returns and `?` propagations equivalent because
the helper returns the same `Result<Ty, String>` and the
caller returns its value directly. Free names via
`super::`: types BRet, Expr, Local, Sig, Ty; fns
apply_moves, is_builtin, is_output_call, type_expr,
val_lowering_gap; modules check_str_num_args, iif_mixed,
macro_m1, optional_empty, str_builtin_arity,
str_builtin_kinds, str_builtin_ty; const
INTERNAL_MEMVAR_READ; thread-locals CURDIR_LINUX_NATIVE,
DECIMAL_LOCAL_PROFILE, EVAL_HINT, MACRO_CONTEXT,
MIXED_IIF_OK. Closures capture only pattern bindings /
locals by reference. Module header carries no hbc.rs line
numbers.

## Verification

- Coverage probes: 1,016 (24 new p254 + 992 controls),
  PASS before and after in both modes, logs
  byte-identical. New live both modes: Eval
  int/bool/extra-args, IIf int/str/float-absorb/bool;
  Dyn-var and hash-cell Dyn string consumers
  (Lower/Upper/AllTrim/Trim/LTrim/RTrim/Left/Right/Val,
  the mixed-condition blocks); typed shapes failing the
  mixed conditions and falling through to the pure
  ltrim/upper/left/val blocks, plus Sqrt falling past the
  whole span; StrDiff/AtRepl/NumToken/hb_At/At;
  PadC/Rat/Stuff/IsDigit/IsAlpha/IsUpper/IsLower/
  StrZero/PadL; macro memvar put/read; exact raw stdout
  with Chr(92) escapes, specific hbc_lower/upper/trim/
  left/right/val/at/atrepl_linux/numtoken_linux/
  strdiff_linux/padc/padl/rat/stuff/ischar/strzero_fix/
  macro_eval/math_sqrt call markers. 18 rejects inside
  the span, both modes (eval empty/nonblock/few, iif
  arity/cond/mixed-consumer, lower arity, upper type,
  alltrim arity, left arity/type, strdiff/atrepl/
  numtoken/hb_at/at/padl arity, padc type; the lower/left
  arity rejects also exercise mixed-condition
  fall-through: args.len fails the mixed block and the
  pure block rejects).
- Assembler gate: 1,603 programs (1,579 + 24 new), 0
  differences both modes (1,167 .s instrument, 1,177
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
  ~/workspace/hr-gate254/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 29 modules + 29
  notes (65 git status).

Next: type_expr Call arm 1,503 remaining — the
sqrt..hb_atokens run 240 lines (L4245-L4484) auditing its
substr mixed/repeated condition the same way, or the
pure sqrt..hb_cstr head (98 lines) first; check_stmts 935
still blocked by post-match observe.
