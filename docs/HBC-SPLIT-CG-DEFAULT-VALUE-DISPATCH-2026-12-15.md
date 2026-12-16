# HBC split round 333: cg_default_value whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-332
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
SEVENTH round of the 327-336 batch: it
accumulates uncommitted, and the chain
continues with round 334. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus rounds
327-332 (hbc.rs 9,936 lines;
census333.log in ~/workspace/hr-gate333/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them compute_int_only
stands alone at 27 and three whole
bodies tie at 26: prescan_numeric,
expr_mentions and cg_default_value.
cg_default_value goes first as the
smaller blast radius: compute_int_only
writes four thread-locals the checker
reads program-wide and dereferences
raw pointers under unsafe;
expr_mentions is called from all over
the checker and codegen;
prescan_numeric feeds NUM_LOCALS for
a whole function. cg_default_value
has exactly one caller
(cg_default_builtins, for
hb_defaultValue) and touches only the
output text, the string table and the
label counter it is handed.

What it does: scalar-only
hb_defaultValue(a, b) codegen. Both
arguments become independent
snapshots, left to right, on a
64-byte stack frame, with a seq guard
(.Ldf_catch) around the second
evaluation when a handler is live,
before Harbour value categories are
matched. A snapshot whose tag is
outside the scalar range jumps to
.Ldf_limit, which releases both
snapshots and reports the fatal
scalar-only limit. Kinds are
normalized for comparison: display
integer tag 9 and float kind 5 both
count as number, borrowed and owned
string tags 2 and 4 both count as
character. On a kind match the first
snapshot is the result and the
fallback is released; otherwise the
fallback is the result and the first
is released. The catch path releases
both snapshots and unwinds. Dyn
inputs are borrowed variables or this
function's own scalar result, never
an arbitrary owning container
producer, so only scalar payloads
enter snapshot cleanup.
hb_defaultValue is ordinary-Linux-only
in this increment (rejected off Linux
by the checker, measured), so there
is no windows sibling emission to
preserve and no winplain probe.

## Move

Whole body (span 26, body 24) to
src/cg_default_value_dispatch.rs (181
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move333.py re-indents and
compares 0/24 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
9,936 -> 9,914 lines. Call site
untouched (the one arm in
cg_default_builtins, which already
calls the hbc.rs wrapper by name).

Audit: return type unit and the body
ends with the .Ldf_end label push, so
the wrapper tail call returns exactly
what the original returned on every
path. No return, break or continue
anywhere in the body; the two for
loops over the snapshot offsets move
whole with it. No thread-local or
static is read or written directly
and no declaration moves: the shared
state stays behind fresh_lbl (the
label counter, called once, first),
cg_data_value (each argument
snapshot, in order) and
cg_dyn_stack_release (the unselected,
catch and limit releases), all called
in the same order and number of times
as before. Free names via super:::
the types CgLocal, Expr, Sig and
Target, the fns cg_data_value and
fresh_lbl, and the module
cg_dyn_stack_release.

## Verification (~/workspace/hr-gate333/)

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
  labels333.py count).
- Coverage: 3,352 probes (61 new p333:
  53 run ok - typed int/float/str/bool/
  NIL kind match and mismatch, int/float
  and string-tag normalization,
  zero/empty/false kept, nested and two
  calls, in-arith/helper/argument/
  discard/loop/if, ordered and eager
  evaluation, Upper snapshots, Dyn
  int/float/str/bool/NIL/mismatch/
  empty/zero, snapshot preserve and
  self-copy, left/right/nested throws
  caught, setter and IIf siblings with
  zero .Ldf; 4 limit run rc=1 with
  exact fatal scalar-only stdout - Dyn
  array left/right/both and
  stdout-before; markers exact: .Ldf
  eval/catch/check/first/done/limit/
  end/valid/num/kind label definitions,
  je .Ldf_first, jmp .Ldf_done/end,
  jne .Ldf_limit, seq push/pop/unwind,
  .Lds sibling count; no winplain -
  hb_defaultValue is ordinary-Linux-only
  and rejected off Linux; 4 reject
  exact in both modes - arity one/three,
  array and hash literals) PASS
  before/after in both modes, logs
  11,239 lines each, byte-identical
  (the documented p323-memvarnum-dbf
  flake did not trigger this round; its
  stdout is not exact-checked since
  round 324, markers and assembler gate
  exact). A runtime restart truncated
  the first probe-after run at
  9,268/11,239 lines; the truncated log
  is preserved
  (probe333-after-truncated.log), the
  tree was verified intact, and the
  probe-after run was re-executed from
  zero with the exact invocation - no
  figure comes from the truncated run.
- Assembler-identity gate: 4,290
  programs (round-332 list 4,229 + 61
  p333 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,869 (2,812 + 57) with .s
  instrument and 2,932 (2,875 + 57)
  normal - the 4 rejects emit no .s in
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
327-336 round 7 of 10: 15 git status
entries (M src/hbc.rs +14/-176, 9,914
lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch,
fold_case_chr_dispatch,
val_quiet_arg_dispatch,
win_thread_helpers_dispatch,
operr_rewrite_dispatch and
cg_default_value_dispatch; notes for
rounds 327, 328, 329, 330, 331, 332
and 333). The chain continues with
round 334; push preparation at batch
close.

Next re-measured (census333-after.log):
compute_int_only alone at 27, then
prescan_numeric and expr_mentions at
26; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe),
real_main 447.
