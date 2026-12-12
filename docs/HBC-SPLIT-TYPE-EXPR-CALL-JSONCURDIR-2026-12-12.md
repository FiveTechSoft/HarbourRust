# HBC split, round 256 (2026-12-12): type_expr_call_jsoncurdir

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 255: `type_expr` 1,308 lines,
almost all the single `Expr::Call` arm (1,272 lines). This
round takes the full hb_jsonencode..curdir run, 202 lines
(L4255-L4456, between the sqrtatokens dispatcher guard and
the replicate block): 23 if-blocks. The shorter pure head
was not needed: the audit below makes the whole run clean,
including its three mixed / repeated conditions.

## Condition audit

20 of the 23 conditions are pure `is_builtin` tests, an
array-any of pure `is_builtin` tests (the flink family),
plain `id` equality tests, or disjunctions of those. Three
are mixed: the Dyn ctod block (ctod with `args.len()==1`
and a Dyn-var shape test on `args[0]`) and the two set
blocks (`hbc_set_deleted` / `hbc_set_fixed`, or `set` with
a literal Int selector `"11"` / `"2"` shape test on
`args.first()`). Their extra tests are pure reads only:
`args.len()`, `args.first()`, `matches!` shape tests, and
an `env.iter().rev().any(...)` predicate reading name/ty;
the array-any closures capture only `id` by reference.
`is_builtin` is pure for a fixed id (reads the
USER_FUNC_NAMES thread-local, compares names, mutates
nothing). Nothing between the guard and the re-test
mutates env, args, id or USER_FUNC_NAMES, and short-circuit
order inside each condition is preserved verbatim
(`args[0]` is only indexed after the args.len test holds;
`args.first()` cannot panic), so the duplicated tests
cannot change the outcome or any state, and cannot panic
where the original would not. Repeated names: ctod appears
in the mixed block and again in the next, pure block; set
appears in both mixed blocks and again in the pure block
after them. The guard disjoins every condition verbatim in
original order and the helper re-tests in original order,
so a typed shape or a wrong arity failing the mixed ctod
condition falls through to the pure ctod block, a
Set(5)/Set(4)/Set(99) failing both mixed set conditions
falls through to the pure set block, and Set(11)/Set(2)
still hit their mixed blocks first, exactly as before. No
block can fall out of the span (every block tail is an
unconditional return; hrbase_wait carries its reject return
and its Ok return on one line), so the helper's trailing
`unreachable!` is dead by construction and no
handled-signal design is needed.

## Move

One dispatcher guard in the caller at the span's old
position (14 lines), disjoining the 23 verbatim block
conditions in original order, each parenthesised, then
`return
type_expr_call_jsoncurdir::type_expr_call_jsoncurdir(id,
args, env, sigs, n);` (the span never reads the whole call
expression, so it is not passed), so no-match falls to the
replicate block exactly as before and match order is
untouched. The 202 lines moved verbatim modulo a uniform
8-space dedent to new `src/type_expr_call_jsoncurdir.rs`
(314 lines with header): `pub(crate) fn
type_expr_call_jsoncurdir(id: &str, args: &Vec<Expr>, env:
&mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty,
String>`. `mod type_expr_call_jsoncurdir;` after `mod
type_expr_call_sqrtatokens;` (L209). hbc.rs 15,616 ->
15,429 (-187 net); type_expr 1,308 -> 1,120; Call arm
1,272 -> 1,084.

Audit: no blank lines, no multiline-string continuations
(min indent 12, no backslash-ending line; the only
odd-quote line is the hb_jsonEncode comment carrying
escaped quotes); inverse check in move256.py 0 of 202 lines
different before writing. 72 `return`, 0 break, 0 continue;
returns and `?` propagations equivalent because the helper
returns the same `Result<Ty, String>` and the caller
returns its value directly. Free names via `super::`:
types Expr, Local, Sig, Ty; fns apply_moves, is_builtin,
ty_name, type_expr; modules dyn_expr_owned, expr_shape,
num_fold, timestamp; thread-locals CURDIR_LINUX_NATIVE,
DBF_USED, DBF_WINDOWS, DECIMAL_LOCAL_PROFILE, DIRMAKE_USED,
DIRMAKE_WIN, FILE_USED, INKEY_USED, INKEY_WIN, MACHO_MODE,
MACRO_CONTEXT, ORDINARY_NATIVE, THREADS. Closures capture
only pattern bindings / locals by reference. Module header
carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,071 (28 new p256 + 1,043 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: hb_JsonEncode scalar/hash/array and
  hb_JsonDecode number/array/not-json re-encoded; CToD
  Dyn-var (mixed-condition block) and typed/literal shapes
  failing the mixed condition and falling through to the
  pure ctod block; Transform numeric/string/logical/date;
  hb_Sha1 hex+raw and hb_Hmac_Sha1; Set(5) epoch get/set,
  __SetCentury, Set(2,.T.) fixed (mixed set condition),
  Set(4) date mask (pure set block, falling through both
  mixed set conditions); SET DECIMALS/DATE/CENTURY/EPOCH/
  FIXED statements (internal hbc_set_* ids); CurDir()/
  CurDir(NIL), File existing/missing, DirMake(""),
  SetCursor get/set and Replicate falling past the whole
  span; hb_FLink/FError/hb_MemoWrit/hb_FLinkRead/
  hb_DirCreate failure paths. Exact raw stdout with Chr(92)
  escapes, specific hbc_json_encode/decode, hbc_ctod,
  hbc_tr_apply, hbc_sha1_hex/digest, hbc_date_set/
  get_century, hbc_date_set/get_mask, hbc_curdir_linux,
  hbc_cursor_set, hbc_dirmake, hbc_replicate and
  hbc_flink_pair/memo/read/dir/error call markers. 20
  rejects inside the span, both modes (jsonencode arity,
  jsondecode type, ctod arity/type via mixed-condition
  fall-through, transform arity/picture, sha type, ALTD
  value, __SetCentury arity, Set(11) deleted without DBF,
  Set(2,"x") fixed type, Set(99) unknown via fall-through
  of both mixed set conditions, Set(5,"x") epoch value,
  setcursor/inkey/dirmake/file arity, curdir dynamic arg,
  flink/ferror arity).
- Assembler gate: 1,658 programs (1,630 + 28 new), 0
  differences both modes (1,182 .s instrument, 1,192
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
  ~/workspace/hr-gate256/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 31 modules + 31
  notes (69 git status).

Next: type_expr Call arm 1,084 remaining — the
replicate..round run (154 lines, L4270-L4423) auditing
is_output_call purity, or the shorter replicate..chr head
(81 lines); check_stmts 935 still blocked by post-match
observe.
