# HBC split round 334: prescan_numeric whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-333
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
EIGHTH round of the 327-336 batch: it
accumulates uncommitted, and the chain
continues with round 335. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus rounds
327-333 (hbc.rs 9,914 lines;
census334.log in ~/workspace/hr-gate334/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them compute_int_only
stands alone at 27 and two whole
bodies tie at 26: prescan_numeric and
expr_mentions. prescan_numeric goes
first as the smaller blast radius:
compute_int_only writes four
thread-locals the checker reads
program-wide and dereferences raw
pointers under unsafe; expr_mentions
is called from all over the checker
and codegen. prescan_numeric is a
pure syntactic scan with exactly one
caller (set_numeric, in
set_numeric_dispatch), which stores
the returned set into NUM_LOCALS for
the function being checked; the scan
itself reads and writes no shared
state.

What it does: decide which declared
LOCALs of one function are mixed
numeric (NumLocal: sometimes integer,
sometimes float). A nested collect
gathers Local and Assign stores,
recursing through If, While and For
bodies only, and records the declared
names; stores under any other
statement kind are not seen (measured:
a float store under SWITCH or FOR EACH
leaves the local Dyn, under BEGIN
SEQUENCE it is rejected). A nested
bits classifies each store expression:
integer 1, float 2, anything else 4,
an unknown variable 0, a Round call 2,
and a / % or ^ binop of classified
operands 2; other binops combine
their operand bits, and a 0 operand
makes the binop 0. A fixpoint ORs the
bits per name over all stores; a bare
FOR counter's Nil declaration counts
as integer 1 instead of 4. Names whose
bits are exactly 3 (integer and float,
nothing else) and that are declared
are mixed; a second fixpoint then
propagates mixedness backwards through
plain variable copies: if a mixed name
is stored from a declared non-counter
variable whose bits are 1, 2 or 3,
that variable is mixed too.

## Move

Whole body (span 26, body 24) to
src/prescan_numeric_dispatch.rs (179
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move334.py re-indents and
compares 0/24 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
9,914 -> 9,892 lines. Call site
untouched (the one caller in
set_numeric_dispatch, which already
calls the hbc.rs wrapper by name).

Audit: return type HashSet<String> and
the body ends with the mixed set, so
the wrapper tail call returns exactly
what the original returned on every
path. No return or continue anywhere
in the body; the two break statements
sit inside the two fixpoint loops and
move whole with them, as do the nested
collect and bits functions and their
self-recursion. No thread-local or
static is read or written directly and
no declaration moves: NUM_LOCALS and
mixed_local stay in hbc.rs, and the
one caller keeps storing the returned
set into NUM_LOCALS exactly as before.
The only shared-state reads are behind
bare_local_is_for_counter (once per
top-level Nil local, in statement
order) and is_builtin (inside bits,
per call expression), both called in
the same order and number of times as
before. Free names via super::: the
types Func, Stmt and Expr, and the fns
is_builtin and
bare_local_is_for_counter; HashMap and
HashSet come from the body's own use
line.

## Verification (~/workspace/hr-gate334/)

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
  labels334.py count).
- Coverage: 3,414 probes (62 new p334:
  48 run ok - mixed int/float both
  orders, int-only and float-only
  siblings with zero .Lnpr, Nil-first
  Dyn, negative/zero/bigint float,
  two mixed, mixed with float/int
  siblings, Round and Round-float-only,
  div const/var, mod var, pow, binop
  int+float and float+int, self-bin,
  compound assign, inc-then-float, var
  chain and copy propagation incl.
  chain and float source, if/else/
  nested-if/while/for/docase collect
  traversal, switch and for-each stores
  missed by collect staying Dyn, loop
  accumulate, counter int and counter
  float-before Dyn, str/bool/array/
  call/Nil pollution staying Dyn,
  helper-function mixed, arith/cmp/
  print-plus consumers; markers exact:
  .Lnprfloat/.Lnprdone label
  definitions, ja .Lnprfloat, jmp
  .Lnprdone, call hbc_print_num_f64,
  sibling call hbc_print_f64 and call
  hbc_print_i64; 5 winplain windows
  mixed/int-only/float-only/propagate/
  Round; 9 reject exact in both modes -
  return mixed, sequence float, param
  float, static float, counter float,
  Abs and IIf call stores, ValType and
  argument ABI) PASS before/after in
  both modes, logs 11,459 lines each,
  byte-identical (the documented
  p323-memvarnum-dbf flake did not
  trigger this round; its stdout is not
  exact-checked since round 324,
  markers and assembler gate exact).
- Assembler-identity gate: 4,352
  programs (round-333 list 4,290 + 62
  p334 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,922 (2,869 + 53) with .s
  instrument and 2,985 (2,932 + 53)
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
327-336 round 8 of 10: 17 git status
entries (M src/hbc.rs +16/-200, 9,892
lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch,
fold_case_chr_dispatch,
val_quiet_arg_dispatch,
win_thread_helpers_dispatch,
operr_rewrite_dispatch,
cg_default_value_dispatch and
prescan_numeric_dispatch; notes for
rounds 327, 328, 329, 330, 331, 332,
333 and 334). The chain continues with
round 335; push preparation at batch
close.

Next re-measured (census334-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
memory_builtin_source, data_store_check
and alias_prepare at 25; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447.
