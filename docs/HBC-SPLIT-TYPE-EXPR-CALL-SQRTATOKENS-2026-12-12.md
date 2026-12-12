# HBC split, round 255 (2026-12-12): type_expr_call_sqrtatokens

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 254: `type_expr` 1,539 lines,
almost all the single `Expr::Call` arm (1,503 lines). This
round takes the full sqrt..hb_atokens run, 240 lines
(L4245-L4484, between the datearr dispatcher guard and the
hb_jsonencode block): 19 if-blocks. The pure head
sqrt..hb_cstr (98 lines) was not needed: the audit below
makes the whole run clean, including its one mixed /
repeated condition.

## Condition audit

18 of the 19 conditions are pure `is_builtin` tests or an
array-any of pure `is_builtin` tests (sqrt/exp/log). One is
mixed: the Dyn substr block (substr with
`(2..=3).contains(&args.len())` and a Dyn-var /
hb_defaultvalue-call shape test on `args[0]`). Its extra
tests are pure reads only: `args.len()`, the range
`contains`, a `matches!` shape test, and an
`env.iter().rev().any(...)` predicate reading name/ty; the
array-any closures capture only `id` by reference and the
`Expr::Call` shape's inner `id` binding shadows the outer
one exactly as before. `is_builtin` is pure for a fixed id
(reads the USER_FUNC_NAMES thread-local, compares names,
mutates nothing). Nothing between the guard and the re-test
mutates env, args, id or USER_FUNC_NAMES, and short-circuit
order inside the condition is preserved verbatim (`args[0]`
is only indexed after the args.len range test holds), so
the duplicated tests cannot change the outcome or any
state, and cannot panic where the original would not.
Repeated name: substr appears in the mixed block and again
in the next, pure block; the guard disjoins both conditions
verbatim and the helper re-tests in original order, so a
typed shape or a wrong arity failing the mixed condition
falls through to the pure block exactly as before and a Dyn
shape still hits the mixed block first. No block can fall
out of the span (16 block tails are unconditional returns,
int/abs end in `return match ...;`, descend ends in a match
whose every arm returns), so the helper's trailing
`unreachable!` is dead by construction and no
handled-signal design is needed.

## Move

One dispatcher guard in the caller at the span's old
position (9 lines), disjoining the 19 verbatim block
conditions in original order, each parenthesised, then
`return
type_expr_call_sqrtatokens::type_expr_call_sqrtatokens(id,
args, env, sigs, n);` (the span never reads the whole call
expression, so it is not passed), so no-match falls to the
hb_jsonencode block exactly as before and match order is
untouched. The 240 lines moved verbatim modulo a uniform
8-space dedent to new `src/type_expr_call_sqrtatokens.rs`
(341 lines with header): `pub(crate) fn
type_expr_call_sqrtatokens(id: &str, args: &Vec<Expr>, env:
&mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty,
String>`. `mod type_expr_call_sqrtatokens;` after `mod
type_expr_call_evalval;` (L208). hbc.rs 15,846 -> 15,616
(-230 net); type_expr 1,539 -> 1,308; Call arm 1,503 ->
1,272.

Audit: no blank lines, no multiline-string continuations
(min indent 12, 0 odd-quote lines); inverse check in
move255.py 0 of 240 lines different before writing. 62
`return`, 0 break, 0 continue; returns and `?`
propagations equivalent because the helper returns the same
`Result<Ty, String>` and the caller returns its value
directly. Free names via `super::`: types Expr, Local, Sig,
Ty; fns apply_moves, arg_consumes_var, dyn_num_arg_ty,
is_builtin, ty_name, type_expr, val_lowering_gap,
val_quiet_arg; module check_str_num_args; thread-locals
CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, ERRORLEVEL_USED,
MACRO_CONTEXT. Closures capture only pattern bindings /
locals by reference. Module header carries no hbc.rs line
numbers.

## Verification

- Coverage probes: 1,043 (27 new p255 + 1,016 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: Sqrt/Exp/Log/Mod/Int/Abs; Tone and
  hb_IdleSleep(0)/(); Str/hb_NToS/hb_CStr (typed and Dyn)
  and PadR; SubStr Dyn-var (mixed-condition block) and typed
  shapes failing the mixed condition and falling through to
  the pure substr block; Date/ErrorLevel setter+getter (exit
  code 3)/hb_MilliSeconds/Seconds; Descend str/bool/num/
  date; hb_ATokens default/comma/.T. separators plus
  hb_JsonEncode falling past the whole span. Time() live is
  a pre-existing link failure (undefined hbc_time_str) on
  the before binary, so the time block is covered by its
  arity reject and the gate. Exact raw stdout with Chr(92)
  escapes, specific hbc_math_sqrt/exp/log/mod,
  hbc_tone_linux, hbc_idlesleep, hbc_str_int_field,
  hbc_padr, hbc_substr, hbc_date_today, hbc_milliseconds,
  hbc_seconds, hbc_descend_str/num/date, hbc_atokens and
  hbc_json_encode call markers. 20 rejects inside the span,
  both modes (sqrt arity/type, tone arity, idlesleep arity,
  mod arity, int type, abs arity, str arity, hb_ntos type,
  hb_cstr type, substr arity/type/Dyn-pos, padr arity, date
  arity, errorlevel type, milliseconds args, seconds/time
  arity, hb_atokens Dyn; the substr arity reject also
  exercises mixed-condition fall-through: args.len fails the
  mixed block and the pure block rejects).
- Assembler gate: 1,630 programs (1,603 + 27 new), 0
  differences both modes (1,174 .s instrument, 1,184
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
  ~/workspace/hr-gate255/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 30 modules + 30
  notes (67 git status).

Next: type_expr Call arm 1,272 remaining — the
hb_jsonencode..curdir run (202 lines, L4255-L4456) auditing
its ctod mixed/repeated condition and the repeated `set`
mixed conditions the same way, or a shorter pure head
first; check_stmts 935 still blocked by post-match observe.
