# HBC split, round 258 (2026-12-12): type_expr_call_defaultgtinfo

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 257: `type_expr` 970 lines,
almost all the single `Expr::Call` arm (934 lines). This
round takes the combined __defaultnil..hb_gtInfo run,
158 lines (L4040-L4197, between the mixed-numeric-LOCAL
guard and the dispbox/strfile dispatcher guard): the
__defaultnil..procname run (113 lines, L4040-L4152) plus
the contiguous fread..hb_gtInfo run (45 lines,
L4153-L4197; the dispbox dispatcher guard that follows
at L4198 was already extracted in an earlier round, so
the candidate's L4153-L4218 fread..dispbox span is
really fread..hb_gtInfo plus that guard). 11 if-blocks.
Combining is clean because the audit below covers the
EXTERNS mixed conditions the same way as
is_bitindex/is_bitop.

## Condition audit

Eight conditions are is_builtin tests (two of them
disjunctions of two); is_bitindex and is_bitop are any()
of is_builtin over hb_bittest/hb_bitset/hb_bitreset and
hb_bitand/hb_bitor/hb_bitxor/hb_bitnot respectively
(builtin_names.rs). is_builtin only reads the
USER_FUNC_NAMES thread-local (borrow + contains on the
lowercased id) and compares names case-insensitively,
plus the hb_bchar->chr and hb_bcode->asc aliases
(neither alias name occurs in this span). The remaining
three conditions are `id==INTERNAL_* ||
is_builtin(id,"hb_*") && !EXTERNS.with(|v|v.borrow()
.contains(id))`: a string comparison against a
constant, an is_builtin test, and a borrow+contains
read of the EXTERNS thread-local set; parenthesised
verbatim in the guard, so the &&-over-|| precedence is
preserved. None of these mutates id, args, env,
USER_FUNC_NAMES or EXTERNS, and nothing between the
dispatcher guard and the helper's re-test mutates them
either, so the duplicated tests cannot change the
outcome or any state and cannot panic (both
thread-locals are only borrowed inside short closures,
so no outstanding borrow can exist across the call).
No name repeats among the eleven conditions and the
three INTERNAL_* ids are distinct NUL-prefixed
constants that no is_builtin test matches, so no
fall-through between blocks of the span is possible:
either the guard matches the same first block the
original chain would, or no block matches and control
falls to the dispbox/strfile guard. In particular an
EXTERNAL-declared hb_gtInfo/hb_cdpSelect/hb_setTermCP
fails its condition in the guard exactly as in the
original chain and falls past the span to the extern
path (probed live: EXTERNAL hb_gtInfo compiles to the
extern call hbc_fn_hb_gtinfo and fails at link, both
modes, before and after). No block can fall out of the
span (every block tail is an unconditional return), so
the helper's trailing `unreachable!` is dead by
construction and no handled-signal design is needed.
Side effects inside blocks (RAW_TERMCP_USE,
LITERAL_CDPSELECT_USED, record_literal_gt_use,
apply_moves) run exactly once, in the matching block,
as before: the guard only tests conditions.

## Move

One dispatcher guard in the caller at the span's old
position (8 lines), disjoining the 11 verbatim block
conditions in original order, each parenthesised, then
`return
type_expr_call_defaultgtinfo::type_expr_call_defaultgtinfo(id,
args, env, sigs, n);` (the span never reads the whole
call expression, so it is not passed), so no-match
falls to the dispbox/strfile guard exactly as before
and match order is untouched. The 158 lines moved
verbatim modulo a uniform 8-space dedent to new
`src/type_expr_call_defaultgtinfo.rs` (287 lines with
header): `pub(crate) fn
type_expr_call_defaultgtinfo(id: &str, args: &Vec<Expr>,
env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) ->
Result<Ty, String>`. `mod
type_expr_call_defaultgtinfo;` after `mod
type_expr_call_replicateround;` (L211). hbc.rs 15,280 ->
15,131 (-149 net); type_expr 970 -> 820; Call arm
934 -> 784.

Audit: no blank lines, no multiline-string
continuations (min indent 12, no backslash-ending line,
no odd-quote line); inverse check in move258.py 0 of
158 lines different before writing. 51 `return`, 0
break, 0 continue; returns and `?` propagations
equivalent because the helper returns the same
`Result<Ty, String>` and the caller returns its value
directly. Free names via `super::`: types Expr, Local,
Sig, Ty; fns apply_moves, dyn_num_arg_ty,
expr_mentions, is_bitindex, is_bitop, is_builtin,
is_sarr, minmax_mixed_tys, record_literal_gt_use,
static_dyn, type_expr; modules module_static,
shared_local, timestamp; constants INTERNAL_CDPSELECT,
INTERNAL_GTINFO, INTERNAL_SETTERMCP; thread-locals
CURDIR_LINUX_NATIVE, DBF_USED, DECIMAL_LOCAL_PROFILE,
DYN_SEND_LINUX, EXTERNS, LITERAL_CDPSELECT_USED,
MACRO_CONTEXT, RAW_TERMCP_USE,
SCALAR_DYN_EMPTY_LOCALS. Closures capture only pattern
bindings / locals by reference, plus id in the EXTERNS
readers. Module header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,118 (25 new p258 + 1,093 controls),
  PASS before and after in both modes, logs
  byte-identical. New live both modes: __defaultNIL /
  hb_default on Dyn locals and a Dyn parameter
  (kept value and defaulted), hb_defaultValue plain,
  present and nested; hb_bitTest/Set/Reset with literal
  and variable index, hb_bitAnd/Or/Xor/Not;
  Min/Max int/float/logical and Empty
  int/string/array-var/NIL; ProcName/ProcLine plain,
  level 0 and ProcName(1) from a helper; FRead into an
  owned string (embedded Chr(0), tail preserved,
  second read at EOF); hb_cdpSelect("EN") prior value,
  hb_setTermCP("EN") and hb_gtInfo DESKTOPROWS/
  DESKTOPCOLS/CODEPAGE(255) ValTypes; EXTERNAL
  hb_gtInfo falling past the EXTERNS condition to the
  extern path (link failure, hbc_fn_hb_gtinfo marker);
  FCreate/FWrite/FClose + Len/PCount/hb_fileExists
  falling past the whole span to the dispbox/strfile
  guard. Exact raw stdout with Chr(92) escapes,
  specific hbc_procname, hbc_procline and
  hbc_fileio_read call markers. 17 rejects inside the
  span, both modes (default-setter and hb_defaultValue
  arity, bitTest arity/index-64, bitAnd/bitNot arity,
  Min arity/type, Empty arity/array-temporary,
  ProcName arity, ProcLine type, FRead arity/count,
  hb_setTermCP/hb_cdpSelect/hb_gtInfo non-literal
  forms).
- Assembler gate: 1,705 programs (1,680 + 25 new), 0
  differences both modes (1,196 .s instrument, 1,206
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
  ~/workspace/hr-gate258/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 33 modules + 33
  notes (73 git status).

Next: type_expr Call arm 784 remaining — the
dbf_result block at the head of the arm (124 lines,
L3912-L4035 after this round) auditing dbf_result
purity / handled-return design, or the sig/extern tail
from L4142; check_stmts 935 still blocked by
post-match observe.
