# HBC split, round 262 (2026-12-12): apply_moves_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 261: `apply_moves` 374 lines
(body 372), `cg_func` 357 (two call sites), `real_main`
393, `check_stmts` 935. Candidates studied: (1) `cg_func`
whole body, also clean (inputs `f`, `sigs`, `strs`, `out`,
`target`, `byref`), left for a later round; (2) `real_main`
CLI span still builds `pos` as references into `args` and
`default_output`, so a helper returning it would be
self-referential; (3) `check_stmts` still needs the
observe-enum design (post-match `vas::observe`, arms that
continue past it, falls and ret crossing). Chosen: the
whole `apply_moves` body, the same ordered-dispatch shape
as `type_expr` in round 261, inputs/output already exactly
the caller's (`e`, `env`, `sigs`, `moving` -> `()`, moved
flags written through `env`), and the wrapper keeps the
far larger caller surface untouched: 12 call sites in
`check_stmts`, 112 call lines in the extracted modules
resolving `super::apply_moves`, and 109 recursive calls
inside the span itself.

## Move

The 372 body lines (single `match e`: Seq/ByRef/FuncRef/
Var/Bin/Cmp arms, the long Call arm with its ordered
builtin guard chain deciding borrow vs move per argument
and the sig/extern/class tail computing the per-parameter
move flag, ArrLit/Index/IdxCompound/Index2-4/BlockLit
arms) moved verbatim modulo a uniform four-space dedent
to new `src/apply_moves_dispatch.rs` (449 lines with
header): `pub(crate) fn apply_moves_dispatch(e: &Expr,
env: &mut [Local], sigs: &[Sig], moving: bool)`. One blank
line exempt, byte-exact; no column-0, backslash-ending or
odd-quote lines; inverse check in move262.py 0 of 372
different before writing. `hbc.rs` keeps the 3-line
`apply_moves` wrapper (signature and doc comment
unchanged) delegating in one line; `mod
apply_moves_dispatch;` after `mod type_expr_dispatch;`.
hbc.rs 14,317 -> 13,947 (-370 net); apply_moves 374 -> 3.

Equivalence: every guard, arm and recursive `apply_moves`
call runs in original order exactly once; recursion still
resolves to the wrapper, which delegates here, so the
recursion shape is unchanged. 107 returns, 0
break/continue. Side effects (moved-flag writes through
`env`, thread-local EXTERNS read in the tail, builtin name
checks reading USER_FUNC_NAMES, the ValtypeScalarCopy
guard) run exactly once inside the helper. Free names via
`super::`: types Expr, Local, Sig, Ty, ValtypeScalarCopy;
fns apply_moves, class_find, dbf_result, is_bitindex,
is_bitop, is_builtin, is_output_call, valtype_scalar_copy;
module timestamp; constants INTERNAL_CDPSELECT,
INTERNAL_CELL_INC, INTERNAL_GTINFO, INTERNAL_MEMVAR_READ,
INTERNAL_SETTERMCP; thread-local EXTERNS. Closures capture
only span locals. Header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,177 (12 new p262 + 1,165 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: string move on assignment, borrow
  guards (Len/Upper/Empty/Min, Bin/Cmp/Index, Empty/
  ValType output), user-call argument, hash/dynamic-array
  move, Seq/BlockLit-Eval, return move, `@s` byref borrow.
  Exact raw stdout with Chr(92) escapes. 3 rejects (use
  after move of a string, of a hash, and of a hash passed
  to a user function).
- Assembler gate: 1,764 programs (1,752 + 12 new), 0
  differences both modes (1,221 .s instrument, 1,231
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (full touch src/*.rs): 9 warnings before
  and after.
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
  ~/workspace/hr-gate262/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 37 modules + 37
  notes (81 git status).

Next: cg_func 357 whole-body candidate (two call sites,
wrapper or direct rename study); real_main 393 still needs
a non-self-referential span; check_stmts 935 still blocked
by post-match observe (observe-enum design).
