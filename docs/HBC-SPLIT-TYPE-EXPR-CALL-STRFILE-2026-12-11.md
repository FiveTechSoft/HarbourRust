# HBC split, round 249 (2026-12-11): type_expr_call_strfile

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 248: `type_expr` 3,068 lines,
almost all the single `Expr::Call` arm (3,032 lines), an
ordered run of `is_builtin` if-blocks each ending in a
return plus the user-call tail. Candidates re-measured:
the dispbox..hb_memcheck string/file run 337 lines
(L4189-L4525, between hb_gtinfo and afill), the
threads/mutex/pvalue run 472 (hb_threadstart..hb_pvalue,
over the 200-450 tramo), and valtype+len 236 (with len's
match tail to audit). The string/file run is the clean
tramo: one theme, 46 blocks, every block tail an
unconditional block-level return.

## Move

One dispatcher guard in the caller at the span's old
position (21 lines), disjoining the 46 verbatim
`is_builtin` conditions in original order, then
`return type_expr_call_strfile::type_expr_call_strfile(id,
args, env, sigs, n);`, so no-match falls to afill exactly
as before and match order is untouched. The 337 lines
moved verbatim modulo a uniform 8-space dedent to new
`src/type_expr_call_strfile.rs` (419 lines with header):
`pub(crate) fn type_expr_call_strfile(id: &str, args:
&[Expr], env: &mut [Local], sigs: &mut Vec<Sig>, n:
usize) -> Result<Ty, String>`. `mod
type_expr_call_strfile;` after `mod type_expr_call_hash;`.
hbc.rs 17,369 -> 17,054 (-315 net); type_expr 3,068 ->
2,752; Call arm 3,032 -> 2,716.

Audit: no blank lines, no multiline-string continuations
(min indent 12, 0 odd-quote lines); inverse check in
move249.py 0 of 337 lines different before writing.
186 `return`, 0 break, 0 continue; returns and `?`
propagations equivalent because the helper returns the
same `Result<Ty, String>` and the caller returns its
value directly. Every block ends in an unconditional
block-level return (CharNoList/CharSList returns its
Err), so the helper's trailing `unreachable!` is dead by
construction (the guard held, so one re-tested condition
holds and its block returns), not a new failure mode.
`is_builtin` is pure for a fixed id (reads the
USER_FUNC_NAMES thread-local, compares names, mutates
nothing; nothing between guard and re-test mutates it),
so the duplicated tests cannot change outcome or state.
Thread-locals via `super::`: CURDIR_LINUX_NATIVE,
DECIMAL_LOCAL_PROFILE, EXTERNS, IN_BLOCK, MACRO_CONTEXT,
SCALAR_DYN_EMPTY_LOCALS. Free names via `super::`:
apply_moves, is_builtin, is_sarr, static_dyn, type_expr,
modules box_gtstd, expr_shape, module_static,
shared_local, types Expr, Local, Sig, Ty. Closures
capture only pattern bindings / locals by reference
(thread-local `.with` readers, iterator predicates,
hb_StrFormat ok_or_else, DispBox map_err). Module header
carries no hbc.rs line numbers.

## Verification

- Coverage probes: 917 (15 new p249 + 902 controls),
  PASS before and after in both modes, logs
  byte-identical. New live: file I/O + hb_MemoRead,
  hex/base64, hb_StrFormat/AsciiSum/CharList/CharNot/
  hb_ASCIIUpper/Lower, DirSep/FName/hb_fnamesplit,
  GetEnv/hb_FileExists/hb_DirExists/hb_StrIsUTF8,
  Char*/Word* hbct ops, AscPos/ValPos/hb_B* byte ops,
  hb_DirBase/DiskSpace/osFileMask/osDriveSeparator/
  libName/ps/OS/hb_eol/hb_memcheck; exact raw stdout
  with Chr(92) escapes. 7 rejects inside the span
  (DispBox shape, hb_MemoRead type, FReadStr count,
  hb_StrFormat directive, CharNoList, hb_eol arity,
  GetEnv type).
- Assembler gate: 1,504 programs (1,489 + 15 new), 0
  differences both modes (1,151 .s instrument, 1,153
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
  ~/workspace/hr-gate249/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 24 modules + 24
  notes (55 git status).

Next: type_expr Call arm 2,716 remaining — valtype+len
236 auditing len's match tail, or afill..len 354
(afill/array/hb_isstring/hb_isnumeric/hb_isarray/
valtype/len) with the same guard design, or the
threads/mutex/pvalue run split in two (472 total);
check_stmts 935 still blocked by post-match observe.
