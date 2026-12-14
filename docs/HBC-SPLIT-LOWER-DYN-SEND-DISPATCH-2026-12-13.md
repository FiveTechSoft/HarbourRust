# HBC split round 298: lower_dyn_send whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted round-297 patch. No commit,
no push, no rebase/merge. This round
accumulates uncommitted on 1ae914e.

## Study and choice

Re-measured on the current tree (after
round 297): lower_dyn_send and
bare_local_stores_only each 43 (one-line
signature, 41-line body, closing brace);
real_main 407, check_stmts 970 and
emit_asm_inner 3,379 remain pending. Took
lower_dyn_send whole-body: one production
call site (in type_expr_blocklit_hashlit,
which imports the hbc.rs wrapper, so the
caller is unchanged), its named rejects and
the .Ldyny/.Ldyne/.Ldynsm candidate labels
are directly probeable, and its nested
recursive const_name is used only inside
the body. bare_local_stores_only stays for
the next round: three call sites (the
hb_atokens/hb_hkeys/hb_hvalues wrappers)
and a definite-initialization proof whose
effect (a typed slot replacing an invisible
initial NIL) is far subtler to probe.

Audit: seven early returns (malformed send,
non-Linux target, impure name, non-string
name, first type error with no candidate,
no method of that arity, unknown constant
name) return from the helper exactly as
they returned from lower_dyn_send -- same
Result shape, the wrapper tail-calls the
helper. No break; the five continues sit
inside the candidate for loop and move with
it. The nested recursive const_name moves
with the body (only the body calls it, plus
its own recursion). Closures (the
thread-local with calls, the duplicate any,
the retain) capture only body locals. The
two thread-local declarations
(DYN_SEND_LINUX, CLASSES) stay in hbc.rs;
the body reads DYN_SEND_LINUX once and
CLASSES twice, in the original order, via
super::.

The span lowers `obj:&name(args)` on a
declared-class receiver: it rejects a
malformed send, a non-Linux target, an
impure message name and a non-string name;
then it collects the class slots (own and
inherited) that can be candidates --
skipping @/_ slots, duplicates, wrong
arity, out-of-scope (hidden/protected)
members and the constructor -- keeping
those whose static send type-checks (the
first type error is kept and re-raised when
no candidate survives); a compile-time
constant name (literal or literal
concatenation, via const_name) retains only
its method, an unknown constant name or
empty candidate set is the named 1004-style
rejection, and the result is the @dynchain
call [name, Str(cand), call, ...] the cg
dynchain arm emits as a guarded chain with
the loud not-found stop. Free names via
super::: types Expr, Local, Sig and Ty, fns
class_name, dyn_name_pure, scope_check and
type_expr (the hbc.rs wrapper), and the two
thread-locals above.

## Move

Whole body (41 lines; span 43) to new
src/lower_dyn_send_dispatch.rs (139 lines
incl. header); hbc.rs keeps the 3-line
wrapper with signature intact plus one mod
line. hbc.rs 10,936 -> 10,897 (-39 net);
lower_dyn_send 43 -> 3. Verbatim modulo
uniform 4-space dedent, 0 exempt lines (no
blank, column-0, backslash-ending,
odd-quote or raw-string lines), inverse
check 0/41 different before writing hbc.rs
(move298.py/move298.log in
~/workspace/hr-gate298/).

## Verification (all measured, gate in ~/workspace/hr-gate298/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force and
  syntactic) before and after; template
  multiset before/after identical (554
  templates, 1,592 occurrences by the
  labels298.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,373 lines):
  1,867 probes = 22 new p298 lower_dyn_send
  probes (14 run: arity, case, concat,
  const, ctor, data, discard, hidden,
  inherit, nested, notfound, strret, var,
  varconcat; 8 reject: alltype, arity,
  ctorname, dataname, hidden, impure,
  nonstring, unknown; markers are the
  .Ldyny candidate, .Ldyne site-end and
  .Ldynsm not-found label definitions) +
  1,845 controls.
- Assembler-identity gate 2,732 programs
  (the round-297 list of 2,710 + 22 p298
  absolute paths), 0 differences in both
  modes (1,868 .s instrument, 1,878 normal,
  each +14 exactly for the new run probes
  over round 297's 1,854 / 1,864; gate trees
  7,332 / 7,342 files per side excluding
  .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, 2,009 rows
  true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 184447a at round
start (remote-start.log), 184447a at round
end (remote-end.log) -- it did not move
during the round. No rebase/merge in the
round; nothing upstream was reverted.

Accumulated patch on 1ae914e after round
298: 5 git status entries = 1 modified
(src/hbc.rs, 10,897 lines; diff 4
insertions, 82 deletions) + 2 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs) + 2 notes
(this one and the round-297 note). No
commit, no push; the next push happens when
Antonio asks directly in chat, after rebase
over the then-current remote main and full
re-verification.

## Next

Re-measure first; the next whole-body
candidate seen this round is
bare_local_stores_only, 43 (early returns
and a recursive nested walk; three call
sites via the hb_atokens/hb_hkeys/
hb_hvalues wrappers); real_main 407,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379 remain pending.
