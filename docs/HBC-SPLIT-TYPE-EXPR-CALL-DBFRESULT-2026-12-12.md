# HBC split, round 259 (2026-12-12): type_expr_call_dbfresult

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 258: `type_expr` 820 lines,
almost all the single `Expr::Call` arm (784 lines). This
round takes the dbf_result block at the head of the arm,
124 lines (L3912-L4035, between the method_results
Dyn-consumer guard and the mixed-numeric-LOCAL guard):
the typing and shape checks for every DBF work-area call
dbf_result recognises (dbUseArea, dbSeek, OrdListAdd, the
memo and index internals, dbSkip/FieldGet/FieldPut and
the field-store internal, OrdCreate/OrdSetFocus rejection
on the native path, dbDelete/dbRecall, dbCommit, the
select/alias/used internals, dbGoTo, dbSetOrder, and the
no-argument tail), plus the IndexKey native-adapter gate
and the --harbour-rdd sub-branch.

## Design (handled signal)

The caller keeps the verbatim condition and passes the
already-resolved result type in:

    if let Some(ty) = dbf_result(id) {
        return type_expr_call_dbfresult::type_expr_call_dbfresult(ty, id, args, env, sigs, n);
    }

Only the block's interior (122 lines) moves; the if-let
line and its closing brace stay in the caller in this
three-line form. This is cleaner than the dispatcher-guard
shape of rounds 254-258 for a single conditional block:
dbf_result is called exactly once, at its original
position (after the INTERNAL_CELL_INC block and the
method_results guard, before the mixed-numeric-LOCAL
guard), so no purity argument for a duplicated test is
needed and no trailing `unreachable!` is needed either
(the helper body is unconditional and its last statement
is the original `return Ok(ty);`). For the record,
dbf_result is in fact pure: it only reads
is_builtin(id, "indexkey") (a borrow+contains on the
USER_FUNC_NAMES thread-local plus a name comparison), a
borrow+contains on the EXTERNS thread-local, and hb_rdd()
(a Cell get on HB_RDD), then matches on id; it mutates
nothing. The design simply does not rely on that.

Equivalence: handled vs fall-through is the Option
itself. Some(ty) means the helper runs and the caller
returns its Result directly; every path through the
interior returns (44 return statements, including the
--harbour-rdd `return Ok(ty);` and the tail
`return Ok(ty);`, plus the `?` propagations from the
recursive type_expr calls on arguments), so a handled
call never falls through to the mixed-numeric-LOCAL guard
or the dispatcher guards below, exactly as the original
block never fell out. None means the guard is not taken
and control falls to the mixed-numeric-LOCAL guard
exactly as before: in particular a user-defined IndexKey
(the is_builtin test inside dbf_result fails) and an
EXTERNAL-declared IndexKey (the EXTERNS test fails) both
fall past the span, probed live (the user form compiles
to the user function; the EXTERNAL form to the extern
call hbc_fn_indexkey, failing at link, both modes, before
and after). Side effects inside the block
(INDEXKEY_INTRINSIC and DBF_USED set, DBF_ALIASES pushes,
the recursive type_expr calls on arguments in their
original order) run exactly once, inside the helper, as
before: the guard only evaluates dbf_result, as the
original condition did. The span never reads the whole
call expression, so it is not passed; id keeps the
caller's &String type (the interior calls id.as_str()),
args the &Vec<Expr> type and env the &mut [Local] slice;
ty is Copy. Returns and `?` propagations are equivalent
because the helper returns the same Result<Ty, String>
and the caller returns its value directly. No break, no
continue. Match/arm order is untouched.

## Move

The 122 interior lines moved verbatim modulo a uniform
12-space dedent to new `src/type_expr_call_dbfresult.rs`
(230 lines with header): `pub(crate) fn
type_expr_call_dbfresult(ty: Ty, id: &String, args:
&Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n:
usize) -> Result<Ty, String>`. `mod
type_expr_call_dbfresult;` after `mod
type_expr_call_defaultgtinfo;` (L212). hbc.rs 15,131 ->
15,011 (-120 net); type_expr 820 -> 699; Call arm
784 -> 663.

Audit: no blank lines, no multiline-string continuations
(min indent 16, no backslash-ending line, no odd-quote
line); inverse check in move259.py 0 of 122 lines
different before writing. 44 `return`, 0 break, 0
continue. Free names via `super::`: types Expr, Local,
Sig, Ty; fns dbf_windows_literal_path, hb_rdd, type_expr;
thread-locals DBF_ALIASES, DBF_NATIVE, DBF_USED,
DBF_WINDOWS, DYN_SEND_LINUX, INDEXKEY_INTRINSIC. The
scalar/lit closures in the --harbour-rdd sub-branch
capture nothing (their parameters only); the DBF_ALIASES
closures capture the local alias binding by reference.
Module header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,146 (28 new p259 + 1,118 controls),
  PASS before and after in both modes, logs
  byte-identical. New live both modes: DBF create/open/
  append/replace with LastRec/RecNo/FCount/Bof/Eof/
  Deleted/Found/FieldGet/RecCount, GO TOP/BOTTOM, SKIP
  past end; INDEX ON + IndexKey/ValType, dbSeek hit and
  miss with Found, dbSetOrder 0/1, dbGoTo, Select/Alias/
  Used; dbAppend/FieldPut/dbCommit()/dbCommit(1)/
  dbDelete/dbRecall/CLOSE DATABASES; user-defined
  IndexKey shadow falling past dbf_result to the user
  function and EXTERNAL IndexKey falling past to the
  extern path (link failure, hbc_fn_indexkey marker);
  __defaultNIL/Min/Empty/PCount falling past the whole
  span. Exact raw stdout with Chr(92) escapes, specific
  hrdbf_app_* call markers. 22 rejects inside the span,
  both modes (IndexKey arity; dbUseArea arity/driver/
  shared-readonly/filename; dbSeek arity/flag;
  OrdListAdd type; dbSkip arity/type; FieldGet arity;
  FieldPut arity/position/value; dbGoTo/dbSetOrder type;
  OrdCreate/OrdSetFocus native rejection; dbDelete/
  RecNo/dbAppend arity; dbCommit type).
- Assembler gate: 1,733 programs (1,705 + 28 new), 0
  differences both modes (1,202 .s instrument, 1,212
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
  ~/workspace/hr-gate259/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 34 modules + 34
  notes (75 git status).

Next: type_expr Call arm 663 remaining — the sig/extern
tail from the `let si = match sigs...` binding (536 lines
to the arm end after this round; the si binding crosses
into the rest of the arm, so it needs a handled-signal
design study: extern/class None arms vs the Some(si)
fall-through, or the whole tail as one helper), or the
17-line INTERNAL_CELL_INC + method_results head of the
arm; check_stmts 935 still blocked by post-match observe.
