# HBC split round 299: bare_local_stores_only whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-298 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e.

## Study and choice

Re-measured on the current tree (after
round 298): bare_local_stores_only 43
(one-line signature, 41-line body,
closing brace); real_main 407,
check_stmts 970 and emit_asm_inner 3,379
remain pending. Took bare_local_stores_
only whole-body: the last 43-line whole
body. Its three call sites are the
bare_local_is_tokens / bare_local_is_
hkeys / bare_local_is_hvalues wrappers in
hbc.rs, which keep calling the hbc.rs
wrapper, so the callers are unchanged.
The definite-initialization proof turned
out to be directly probeable: a true
verdict gives the bare LOCAL a typed
string/flat-array slot and the exact-shape
store compiles and runs, while a false
verdict leaves a Dyn slot and the same
store is rejected by name (type mismatch
in assignment to the local, or the
hb_HKeys/hb_HValues bare-LOCAL rule), so
the p299 probes discriminate the verdict
itself, not just compilation.

Audit: two early returns (profile gate,
escaped) return from the helper exactly
as they returned from
bare_local_stores_only -- same bool shape,
the wrapper tail-calls the helper. No
break, no continue. The nested recursive
walk moves with the body (only the body
calls it, plus its own recursion; its
early None returns and ? propagation are
internal to walk). The escape-scan closure
captures only body locals (escaped, name).
The three thread-local declarations
(CURDIR_LINUX_NATIVE,
DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT)
stay in hbc.rs; the body reads each once,
in the original order, via super::, and
shared_local::active() is called once,
last, as before.

The span is the shared proof behind the
three wrappers: under the ordinary-Linux
decimal-local profile (no macro context,
no shared locals), a bare LOCAL may take
the typed slot replacing its invisible
initial NIL only when every store is the
one exact builtin call (hb_atokens with a
variable source and a literal separator,
or hb_hkeys/hb_hvalues with a variable
source other than the local itself), no
mention is reachable before a dominating
store (if/else joins with ready = both
branches; while/for/foreach bodies never
initialize the suffix; try/switch/memvar/
catch mentions fail closed), the name is
never redeclared, used as a loop variable,
taken by reference, set/incremented as an
expression, or captured by a codeblock
(the escape scan over the whole statement
list), and at least one such store exists.
Free names via super::: types Expr and
Stmt, fns expr_mentions, is_builtin,
stmt_mentions and visit_stmts_ref, module
shared_local, and the three thread-locals
above.

## Move

Whole body (41 lines; span 43) to new
src/bare_local_stores_only_dispatch.rs
(153 lines incl. header); hbc.rs keeps the
3-line wrapper with signature intact plus
one mod line. hbc.rs 10,897 -> 10,858 (-39
net); bare_local_stores_only 43 -> 3.
Verbatim modulo uniform 4-space dedent, 0
exempt lines (no blank, column-0,
backslash-ending, odd-quote or raw-string
lines), inverse check 0/41 different
before writing hbc.rs (move299.py/
move299.log in ~/workspace/hr-gate299/).

## Verification (all measured, gate in ~/workspace/hr-gate299/)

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
  labels299.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,455 lines):
  1,896 probes = 29 new p299
  bare_local_stores_only probes (12 run:
  tokens, hkeys, hvalues, ifelse, while,
  for, foreach, hkeys-ifelse,
  hvalues-while, twice, nested-if,
  elemstore; 17 reject: readfirst, ifonly,
  whileonly, foronly, condmention, varsep,
  selfarg, byref, redeclare, whilecond,
  try, switch, forcounter, foreachvar,
  hkeys-readfirst, hvalues-ifonly,
  wrongstore; markers are the
  call hbc_atokens/hbc_hkeys/hbc_hvalues
  counts plus the .Lbaretoken count, and
  the rejects pin the false-verdict named
  diagnostic) + 1,867 controls.
- Assembler-identity gate 2,761 programs
  (the round-298 list of 2,732 + 29 p299
  absolute paths), 0 differences in both
  modes (1,880 .s instrument, 1,890 normal,
  each +12 exactly for the new run probes
  over round 298's 1,868 / 1,878; gate trees
  7,402 / 7,412 files per side excluding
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
299: 7 git status entries = 1 modified
(src/hbc.rs, 10,858 lines; diff 6
insertions, 123 deletions) + 3 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs) + 3
notes (rounds 297, 298 and this one). No
commit, no push; the next push happens when
Antonio asks directly in chat, after rebase
over the then-current remote main and full
re-verification.

## Next

Re-measure first; no 43-line whole body
remains. The pending spans re-measured
after this round: real_main 407,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next round needs
either a small separable tranche inside
one of those or the next whole body below
them in size, chosen by study.
