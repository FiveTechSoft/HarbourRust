# HBC split round 302: discard_main_return_values whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-301 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e.

## Census and choice

Re-measured on the current tree (after
round 301, hbc.rs 10,783 lines): the
pending giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 407. Below
them the largest whole bodies are
discard_main_return_values and cg_expr at
41 lines each, then emit_sarr_desc 40,
cg_round_discard_arg 39, cg_hb_at 39 and
fd1_floaty 38 (census302.py /
census302.log in ~/workspace/hr-gate302/).

Took discard_main_return_values
whole-body, chosen over cg_expr: it has
one call site (real_main_prepare, which
keeps calling the hbc.rs wrapper, so the
caller is unchanged), no thread-locals or
statics and no early return, while cg_expr
is the 319-call-site central dispatcher
with two recursive calls, two early
returns and many free helpers. The effect
is directly probeable: a pure value
returned from main is dropped (the exit
code stays 0 and ErrorLevel still rules),
a returned call or each call of a returned
parenthesized list runs in order as a
statement before the bare return, the walk
reaches if/else, while and for bodies but
not for-each bodies, a non-main function
keeps its value, and operator / indexing /
concat / ALTD() value forms keep their
named rejections.

Audit: no return, break or continue in
the body. The three nested fns pure,
parts and walk move with the body (only
the body calls them, plus their own
recursion; they capture nothing). The
all() closure captures the parts out
parameter and the filter closure captures
nothing, both unchanged. No shared state
is read or written; free names via
super::: types Expr, Stmt and Func, and
fn is_builtin.

The span is the main-return rewrite: in
main only, a return of a literal or
variable becomes a bare return, a return
of a call becomes that call statement
plus a bare return, and a return of a
parenthesized list becomes each of its
calls in order plus a bare return; any
other value form is left alone for the
later "main must end with return" check
(ALTD()/ctinit/ctexit calls are excluded
from the call arm, and for-each bodies
are left alone so the loop variable keeps
its borrow diagnostics).

## Move

Whole body (39 lines; span 41) to new
src/discard_main_return_values_dispatch.rs
(122 lines incl. header); hbc.rs keeps the
3-line wrapper with signature intact plus
one mod line. hbc.rs 10,783 -> 10,746 (-37
net); discard_main_return_values 41 -> 3.
Verbatim modulo uniform 4-space dedent, 0
exempt lines (no blank, column-0,
backslash-ending, odd-quote or raw-string
lines), inverse check 0/39 different before
writing hbc.rs (move302.py / move302.log
in ~/workspace/hr-gate302/).

## Verification (all measured, gate in ~/workspace/hr-gate302/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic) before and after; template
  multiset before/after identical (554
  templates, 1,592 occurrences by the
  labels302.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,681 lines):
  1,961 probes = 24 new p302
  discard_main_return_values probes (18
  run: int, str, var, float, log, nil,
  call, seq, seqmix, if, else, while, for,
  errorlevel (rc 3), nonmain, nested,
  foldop, seqfold; 6 reject: operator,
  index, altd, seqoperator, foreach,
  concat; markers are the hbc_fn_main /
  helper call counts in the emitted asm,
  pinning that a returned call is inserted
  exactly once as a statement and a pure
  value inserts no call, plus exact stdout
  and rc) + 1,937 controls. Two first-draft
  reject probes (return 1 + 2 and a seq
  containing it) turned out to compile --
  the constant folds before this pass -- so
  they stay as run probes (foldop, seqfold)
  and the operator rejects use a variable.
- Assembler-identity gate 2,827 programs
  (the round-301 list of 2,803 + 24 p302
  absolute paths), 0 differences in both
  modes (1,928 .s instrument, 1,940 normal,
  +18 / +18 exactly for the new run probes
  over round 301's 1,910 / 1,922; the six
  reject probes have no .s; gate trees
  7,582 / 7,594 files per side excluding
  .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, 2,009 rows
  true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 8d9efdd at round
start (remote-start.log) and 8d9efdd at
round end (remote-end.log) -- it did not
move during this round (it had moved
during round 301). No rebase/merge in the
round; nothing upstream was reverted. The
next push must rebase over the
then-current remote main and re-verify in
full.

Accumulated patch on 1ae914e after round
302: 13 git status entries = 1 modified
(src/hbc.rs, 10,746 lines; diff 12
insertions, 241 deletions) + 6 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs,
src/foreach_string_body_safe_m_dispatch.rs,
src/gtstd_terminal_boundaries_dispatch.rs,
src/discard_main_return_values_dispatch.rs)
+ 6 notes (rounds 297, 298, 299, 300, 301
and this one). No commit, no push; the
next push happens when Antonio asks
directly in chat, after rebase over the
then-current remote main and full
re-verification.

## Next

Re-measure first. The pending spans
re-measured after this round: real_main
407, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole body
below them is cg_expr at 41 lines (the
319-call-site dispatcher, two recursive
calls, two early returns), then
emit_sarr_desc 40, cg_round_discard_arg /
cg_hb_at 39 and fd1_floaty 38.
