# HBC split round 335: memory_builtin_source whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-334
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
NINTH round of the 327-336 batch: it
accumulates uncommitted, and the chain
continues with round 336. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus rounds
327-334 (hbc.rs 9,892 lines;
census335.log in ~/workspace/hr-gate335/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them compute_int_only
stands alone at 27, expr_mentions at
26, and three whole bodies tie at 25:
memory_builtin_source, data_store_check
and alias_prepare. memory_builtin_source
goes first as the smaller blast
radius: compute_int_only writes four
thread-locals the checker reads
program-wide and dereferences raw
pointers under unsafe; expr_mentions
is called from all over the checker
and codegen; data_store_check writes
the DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO. This
scan is pure, with exactly one caller
(in real_main, after preprocessing,
before parsing), which appends the
returned source when there is some;
the scan itself reads and writes no
shared state.

What it does: decide whether the
program calls the Harbour Memory()
builtin without defining its own.
Each source line containing "memory"
(case-insensitive) is checked: a
METHOD line (method among the first
two words) is skipped; a definition
line ([STATIC|INIT|EXIT]
FUNCTION|PROCEDURE Memory, keyword at
word index at most 1) returns None at
once; any other such line is
tokenized, and an Ident Memory
directly followed by a left
parenthesis and not preceded by a
colon (a message send) marks a call.
Lines that fail to tokenize are
skipped. With no call it returns
None; otherwise it returns an
ordinary Harbour FUNCTION Memory(n,
a2, a3, a4, a5) holding the pinned
constant table: 0..4 and 101..104
give 9999, 1003 gives 200, 1004 gives
6400, 1005 gives 10, anything else 0,
with non-numbers acting as 0 and
numbers truncated by Int. Measured
quirks, kept as they are: a bare
string line "FUNCTION Memory" also
reads as a definition and suppresses
injection (the call then fails as
unknown), while a comment line does
not, because preprocessing has
already removed it; a call split
across lines is not seen.

## Move

Whole body (span 25, body 23) to
src/memory_builtin_source_dispatch.rs
(167 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move335.py re-indents
and compares 0/23 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
9,892 -> 9,871 lines. Call site
untouched (the one caller in
real_main, which already calls the
hbc.rs wrapper by name).

Audit: return type Option<String>;
the two early returns (definition
found, no call) and the final Some
move whole with the body, so the
wrapper tail call returns exactly
what the original returned on every
path. The three continue statements
sit inside the line loop and move
whole with it; no break anywhere. No
thread-local or static is read or
written and no declaration moves: the
one caller keeps appending the
returned source exactly as before.
The only outside call is
tokenizer::tokenize, once per
candidate line in line order, as
before. Free names via super::: the
tokenizer module and the Tok type.

## Verification (~/workspace/hr-gate335/)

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
  labels335.py count).
- Coverage: 3,478 probes (64 new p335:
  50 run ok - constant table
  boundaries low/mid/high and singles,
  arith/assign/nested/helper/var/expr/
  loop consumers, no-arg/string/NIL/
  bool/float-trunc/extra-args/huge/
  ValType argument kinds, upper/
  mixed-case/space/tab call spellings,
  string/comment/var/memoryx/xmemory/
  no-mention without injection, user
  definition wins after/before/static/
  procedure/lower/spaces, method-only,
  method+free, spaced send,
  method+user-free, comment-function-
  memory with call; markers exact:
  hbc_fn_memory definition, call
  hbc_fn_memory, mov $9999/$6400/$200,
  jmp .Lret_memory; 5 winplain windows
  table/user/string-only/method-only/
  no-arg; 9 reject exact in both modes
  - six args, array/block/hash args,
  split-line call, parenthesized name,
  string "FUNCTION Memory" suppressing
  injection, user six args) PASS
  before/after in both modes, logs
  11,687 lines each, identical except
  the documented p323-memvarnum-dbf
  flake (stdout 'A' before, 'N' after,
  in instrument mode; its stdout is
  not exact-checked since round 324,
  markers and assembler gate exact).
  The first probe-before run was cut
  by a runtime restart at 8,082 lines;
  the truncated log is preserved
  (probe335-before-truncated-
  restart.log) and the run was
  repeated from zero; no figure comes
  from the truncated run.
- Assembler-identity gate: 4,416
  programs (round-334 list 4,352 + 64
  p335 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,977 (2,922 + 55) with .s
  instrument and 3,040 (2,985 + 55)
  normal - the 9 rejects emit no .s in
  either mode.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015
  lines, header instrument true,
  2,010 data rows, 0 false);
  normal 2009/2010 (header false,
  2,015 lines, 2,010 data rows, only
  t230_registry_guard false, known).

Remote HEAD 07d8b75 at start and end
(git ls-remote origin refs/heads/main),
unmoved.

Accumulated patch on b6d86578, batch
327-336 round 9 of 10: 19 git status
entries (M src/hbc.rs +18/-223, 9,871
lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch,
fold_case_chr_dispatch,
val_quiet_arg_dispatch,
win_thread_helpers_dispatch,
operr_rewrite_dispatch,
cg_default_value_dispatch,
prescan_numeric_dispatch and
memory_builtin_source_dispatch; notes
for rounds 327, 328, 329, 330, 331,
332, 333, 334 and 335). The chain
continues with round 336, the last of
the batch; push preparation at batch
close.

Next re-measured (census335-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare at
25; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe),
real_main 447.
