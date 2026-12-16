# HBC split round 330: val_quiet_arg whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-329
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
FOURTH round of the 327-336 batch: it
accumulates uncommitted, and the chain
continues with round 331. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus rounds
327-329 (hbc.rs 10,005 lines;
census330.log in ~/workspace/hr-gate330/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them four whole bodies tie
at 27 lines: win_thread_helpers,
val_quiet_arg, operr_rewrite and
compute_int_only. val_quiet_arg goes
first as the smallest blast radius of
the four: a pure predicate over an
expression and the local environment,
with no shared state, no mutation and
one call site, where operr_rewrite
mutates the emitted output and mints
labels, compute_int_only touches
thread-locals and unsafe, and
win_thread_helpers embeds thread
helper text in emitted programs.

What it does: it classifies an argument
form that can neither raise nor free
anything when evaluated and discarded -
literals (NIL included), bare variable
reads of concrete static type,
aggregates of quiet elements, chr()
over coercion-safe operands, and '+'
over coercion-safe operands. Anything
else (other calls, sends, arithmetic
other than '+', assignments, index
forms, a Dyn variable, a coercion of
NIL) is not quiet. The one caller, the
hb_ATokens arm in
type_expr_call_sqrtatokens, requires
every argument after an owned string
temporary in argument 1 or 2 to be
quiet (hb_eol() exempted there),
because the temporary stays live across
the later arguments with no unwind
cleanup in this increment.

## Move

Whole body (span 27, body 25) to
src/val_quiet_arg_dispatch.rs (145
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move330.py re-indents and
compares 0/25 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
10,005 -> 9,982 lines. Call site
untouched (the one in the hb_ATokens
arm of type_expr_call_sqrtatokens,
which already calls the hbc.rs wrapper
by name through super::).

Audit: return type bool and the body
is a single match expression in tail
position, so the wrapper tail call
returns exactly what the original
returned on every path. No return,
break or continue anywhere in the body.
No thread-local or static is read or
written and no declaration moves. The
free names are the types Expr and
Local and the functions
val_operand_concrete, is_builtin and
val_quiet_arg itself (the aggregate
arms recurse through the hbc.rs
wrapper, exactly the function they
called before), all through super:: in
the same order and number of calls as
before.

## Verification (~/workspace/hr-gate330/)

- Build release before/after OK, 9
  warnings each, warning lists
  identical (full rebuild via touch
  src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact in
  both modes (before vs after binary).
- Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0
  syntactic collisions before/after;
  template multiset identical (554
  distinct, 1,592 occurrences by the
  labels330.py count).
- Coverage: 3,196 probes (91 new p330:
  46 run - quiet separator forms after
  an owned hb_ATokens temporary
  (str/int/float/.T./.F./NIL literals,
  concrete str/int/float/bool vars,
  Chr(literal/var-plus/plus/float),
  plus of str/var/Chr operands,
  array/hash separators), quiet flags
  and extras (bool var, .T., Chr(0),
  array/hash literals incl. nested and
  element mixes, empty hash, hash key
  plus/Chr, plus int/float-var/
  var-int), multi-quiet extras, no
  later argument, owned separator,
  owned both, hb_eol() exemption,
  in-helper, two calls, borrowed and
  literal first argument with a
  not-quiet later call, constant-folded
  minus/negation; 45 reject exact in
  both modes - 37 owned-temporary
  rejections (separator/arg3/extra
  calls, Upper, var arithmetic
  -,*,/,%,^ and negation,
  .NOT./.AND./comparison, Chr(1+Dyn),
  plus with NIL/Dyn either side,
  array/hash element calls and Dyn,
  nested array call, hash key call,
  index, assignment, increment,
  helper/Val/Date calls, block, empty
  array literal and as hash value) and
  8 sibling rejections (Dyn later
  argument, Chr(NIL/Dyn/string) type,
  hb_eol(1), string index, whole
  static array, logical plus); marker
  exact call hbc_atokens count) PASS
  before/after in both modes, logs
  10,697 lines each, byte-identical
  except the one documented
  p323-memvarnum-dbf flake line
  (before 'A', after 'N'; its stdout is
  not exact-checked since round 324,
  markers and assembler gate exact).
- Assembler-identity gate: 4,134
  programs (round-329 list 4,043 + 91
  p330 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,746 (2,700 + 46) with .s
  instrument, 2,788 (2,742 + 46) normal.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015 lines,
  header instrument true, 2,010 data
  rows, 0 false); normal 2009/2010
  (header false, 2,015 lines, 2,010
  data rows, only t230_registry_guard
  false, known). The first manifest
  instrument run was truncated by a
  runtime restart (log preserved as
  manifest-instrument330-truncated.log)
  and re-run from scratch; no figure
  comes from the truncated run.

Remote HEAD 07d8b75 at start and end
(git ls-remote origin refs/heads/main),
unmoved.

Accumulated patch on b6d86578, batch
327-336 round 4 of 10: 9 git status
entries (M src/hbc.rs +8/-102, 9,982
lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch,
fold_case_chr_dispatch and
val_quiet_arg_dispatch; notes for
rounds 327, 328, 329 and 330). The
chain continues with round 331; push
preparation at batch close.

Next re-measured (census330-after.log):
win_thread_helpers, operr_rewrite and
compute_int_only tied at 27; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447.
