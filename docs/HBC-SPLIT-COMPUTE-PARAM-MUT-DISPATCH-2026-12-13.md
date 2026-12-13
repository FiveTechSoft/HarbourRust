# HBC split round 292: compute_param_mut whole body (2026-12-13)

Local only, on 197e71f (push-prep6; rounds 278-291
already in remote as 4fd2940 over b7cbb2e, tree
identical). No commit, no push, no rebase/merge.
First round of the resumed chain; rounds accumulate
uncommitted on 197e71f until Antonio asks for the
push directly in chat.

## Study and choice

Re-measured on the current tree: compute_param_mut
48 (one-line signature, 46-line body, closing
brace), date_static_cond 46, real_main 407,
check_stmts 970, emit_asm_inner 3,379. The last
three grew versus the round-291 note (393 / 935 /
3,357) with the upstream increment ec729b1..b7cbb2e
that landed before the push; the two small
candidates did not change.

Took compute_param_mut whole-body, the round-291
candidate. Audit: no return; one break (leaves the
fixed-point loop when a pass adds nothing) and two
continues (already-known pair, non-parameter
argument), all moving with the whole body and
keeping their targets. The is_p closure captures
the parameter name; the two visitor closures
capture hit, is_p, the parameter name, the user
set, the growing set and the builtin table; all
move together. No recursion. One production call
site, in emit_asm_inner; hbc.rs keeps the 3-line
wrapper with signature intact, so the caller is
unchanged. No unit test calls it directly.

The span is the fixed-point analysis behind the
fixed-size-array boundary rejection: for every
(function, parameter) pair it decides whether the
callee may change that parameter's elements --
element stores and in-place array statements,
aliasing into a LOCAL/STATIC/assignment, an
index-compound or inline set of the parameter, a
method send carrying it, a mutating builtin
(ASort, AFill, AIns, ADel, ASize, AAdd, AEval,
ACopy), hb_threadStart/Eval carrying it, capture
by a codeblock literal, or passing it on to a
parameter that is itself modified (the fixed point
over the call graph). The resulting set is
published into PARAM_MUT, which param_mutated
reads at the call boundary in cg_generic_call.

Thread-local audit: PARAM_MUT is written here,
once, at the end; its declaration stays in hbc.rs
because param_mutated reads it there, so the users
do not all move together (lessons
30/285/287/289/290/291). It is reached via super::
in the same order and the same number of times as
before. No other thread-local or static is
touched. Free names via super::: types Expr, Func
and Stmt, fns expr_names and visit_stmts_ref, and
thread-local PARAM_MUT.

## Move

Whole body (46 lines; span 48) to new
src/compute_param_mut_dispatch.rs (149 lines incl.
header); hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line. hbc.rs 11,182
-> 11,138 (-44 net); compute_param_mut 48 -> 3.
Verbatim modulo uniform 4-space dedent, 0 exempt
lines (no blank/col0/backslash-end/odd-quote/raw),
inverse check 0/46 different before writing hbc.rs
(move292.py).

## Verification (all measured, gate in ~/workspace/hr-gate292/)

- Build release OK (touch src/*.rs full rebuild), 9
  warnings before and after, warning lists
  identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B
  byte-exact in both modes (instrument and normal).
- Label audit 553 templates, 1,645 occurrences, 0
  collisions (brute-force and syntactic); template
  multiset before/after identical.
- Coverage PASS before and after in both modes,
  logs byte-identical (5,895 lines): 1,728 probes
  = 23 new p292 param-mutation probes (10 run:
  read-only sum, Len, read-only pass-on, conditional
  read, first-param-read/other-mutated, two read-only
  params, shadow local store, Dyn argument to a
  mutating callee, nested-array element store, ASort
  statement; 13 reject: element store, AAdd, ASize,
  case-insensitive parameter name, dead-branch store,
  second parameter, pass-on and two-step pass-on
  fixed point -- all eight with the specific "which
  can change its elements" boundary message -- plus
  alias-local, codeblock capture and method send
  rejected at the static-array boundary, AFill on a
  non-Dyn parameter, and index-compound on a
  non-fixed-integer parameter) + 1,705 controls.
  Markers: hbc_fn_f292 / hbc_fn_g292 call counts and
  the specific rejection messages. Two control
  expectations were re-measured against the upstream
  increment before the move: p255-reject-tone-arity
  (Tone message reworded upstream) and
  p195-str-reject (tagged STATIC now stores strings
  upstream, so the former reject now runs and prints
  abc; converted to a run probe).
- Assembler-identity gate 2,593 programs (the
  push-prep6 list of 2,570 + 23 p292 absolute
  paths), 0 differences in both modes (1,768 .s
  instrument, 1,778 normal, each +10 exactly for
  the new run probes over push-prep6's 1,758 /
  1,768; gate trees 9,547 / 9,557 files per side,
  0 diffs). The p281 arena probes no longer differ,
  as expected now that the round-281 fix is in
  remote.
- Manifest instrument 2010/2010 (header instrument
  true, results.tsv 2,015 lines, 2,010 rows true);
  normal 2009/2010 (header false, 2,015 lines,
  2,009 rows true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 4fd2940 at round start,
4fd2940 at round end -- it did not move during the
round. No rebase/merge in the round; nothing
upstream was reverted.

Accumulated patch on 197e71f after round 292:
3 git status entries = 1 modified (src/hbc.rs,
11,138 lines; diff 2 insertions, 46 deletions) +
1 new dispatch module + this note. No commit, no
push.

## Next

Re-measure first; the next whole-body candidate
seen this round is date_static_cond 46; real_main
407, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379 remain pending.
