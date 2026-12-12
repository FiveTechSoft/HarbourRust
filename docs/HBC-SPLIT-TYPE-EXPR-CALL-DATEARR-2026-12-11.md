# HBC split, round 253 (2026-12-11): type_expr_call_datearr

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 252: `type_expr` 1,999 lines,
almost all the single `Expr::Call` arm (1,963 lines), an
ordered run of `is_builtin` if-blocks each ending in a
return plus the user-call tail. This round takes the
dtos..ascan run, 184 lines (L4519-L4702, between the
`timestamp::family` dispatch and the sqrt/exp/log block).
It is the clean tramo: 9 blocks covering 14 names
(stod/hb_stod share one two-name block; day/month/dow and
cdow/cmonth/dtoc are array-any blocks), every condition a
pure `is_builtin` test or an array-any of pure
`is_builtin` tests (no mixed args.len/shape guards; those
checks live inside the blocks), every block tail an
unconditional return. The alternative, the eval..val run
(294 lines), has mixed conditions (args.len/shape guards,
repeated names) to audit, so it waits.

## Move

One dispatcher guard in the caller at the span's old
position (5 lines), disjoining the 9 verbatim block
conditions in original order (the two-name and array-any
conditions kept verbatim), then `return
type_expr_call_datearr::type_expr_call_datearr(id, args,
env, sigs, n);`, so no-match falls to sqrt/exp/log
exactly as before and match order is untouched. The 184
lines moved verbatim modulo a uniform 8-space dedent to
new `src/type_expr_call_datearr.rs` (266 lines with
header): `pub(crate) fn type_expr_call_datearr(id: &str,
args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>,
n: usize) -> Result<Ty, String>`. `mod
type_expr_call_datearr;` after `mod
type_expr_call_mutex2;` (L206). hbc.rs 16,304 -> 16,126
(-178 net); type_expr 1,999 -> 1,820; Call arm 1,963 ->
1,784.

Audit: one blank line (kept blank), no multiline-string
continuations (min nonblank indent 12, 0 odd-quote
lines); inverse check in move253.py 0 of 184 lines
different before writing. 48 `return`, 0 break, 1
continue (inside the asort argument loop, moves with its
loop); returns and `?` propagations equivalent because
the helper returns the same `Result<Ty, String>` and the
caller returns its value directly. Every block tail is an
unconditional block-level return (aclone's is a `return
match ...;`), so the helper's trailing `unreachable!` is
dead by construction (the guard held, so one re-tested
condition holds and its block returns), not a new failure
mode. `is_builtin` is pure for a fixed id (reads the
USER_FUNC_NAMES thread-local, compares names, mutates
nothing; nothing between guard and re-test mutates it;
the array-any closures only capture id by reference), so
the duplicated tests cannot change outcome or state.
Free names via `super::`: types BRet, Expr, Local, Sig,
Ty; fns is_builtin, is_sarr, type_expr; module
shared_local; const INTERNAL_STOD; thread-locals
CAPTURE_MODE, COMPARATOR_MODE, DECIMAL_LOCAL_PROFILE,
MACRO_CONTEXT, SHARED_CALLBACK_IDS. Closures capture
only pattern bindings / locals by reference; the nested
fn items safe/atom inside the asort block capture
nothing. Module header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 992 (24 new p253 + 968 controls),
  PASS before and after in both modes, logs
  byte-identical. New live both modes: DToS/SToD/hb_SToD
  (incl. empty/invalid), Year/Month/Day/DoW,
  CDoW/CMonth/DToC; AClone int/str independence + ATail;
  ASort int/str/partial/descending block; AScan
  int/str/block/miss; exact raw stdout with Chr(92)
  escapes, specific hbc_dtos/stod/year/day/dow/cdow/
  cmonth/dtoc, aclone, asort and ascan call markers.
  20 rejects inside the span, both modes (dtos/stod
  arity+type, year/cdow type, day arity, aclone
  arity/nonvar/unsupported, atail nonvar/unsupported,
  asort arity/nonvar/unsupported/start/block, ascan
  arity/nonvar/mismatch).
- Assembler gate: 1,579 programs (1,555 + 24 new), 0
  differences both modes (1,161 .s instrument, 1,171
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
  ~/workspace/hr-gate253/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 28 modules + 28
  notes (63 git status).

Next: type_expr Call arm 1,784 remaining — the eval..val
run 294 lines (L4225-L4518) auditing its mixed conditions
(args.len/shape guards and repeated names: guard must
reproduce the complete conditions verbatim in order; if a
name repeats with a different condition, the guard
disjoins both and the helper re-tests in order,
demonstrating unreachable/fall-through); check_stmts 935
still blocked by post-match observe.
