# HBC split round 324: scope_check whole body (2026-12-15)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-323 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the eighth round of
the 317-326 batch: it accumulates
uncommitted on 48f759d1, and push
preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end, per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told.

## Census and choice

Re-measured on the tree with rounds
317-323 accumulated (hbc.rs 10,149 lines;
census324.log in ~/workspace/hr-gate324/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447.
Below them scope_check at 29 lines is the
largest remaining whole body, then
operr_helper, mark_settime_argv,
foreach_lv_int_ok and borrow_expr_ok tied
at 28. scope_check was deferred in rounds
322 and 323 for its thread-local class
tables; it is taken now as the largest
remaining whole body, with the shared
declarations staying in hbc.rs.

What it does: compile-time model of
Harbour's runtime scope checks (oracle:
tests/scopes). A legal access compiles
unchanged; an access Harbour would reject
at run time (error BASE/41) is a named
compile error, never a silent success. A
"@super/" member dispatches from the
lexical owner's parent (CUR_METHOD_CLASS;
no current method or no parent is Ok here,
other checks own those shapes), a "@cls/"
member strips its class prefix. The owner
search walks the receiver's ancestry in
CLASSES consulting SCOPES ((class, member)
-> 0 exported, 1 protected, 2 hidden, +4
READONLY); no entry anywhere is Ok. HIDDEN
(2) allows only the owning class itself,
PROTECTED (1) the owner and its
descendants (the is_desc closure walks
CLASSES parents from the current method
class), and a write to a READONLY member
(+4) likewise requires
owner-or-descendant. Violations return the
named BASE/41 message with line, member
and class_name(owner).

## Move

Whole body (span 29, body 27) to the new
module src/scope_check_dispatch.rs (163
lines); hbc.rs keeps the 3-line wrapper
with the signature exact plus one `mod`
line: hbc.rs 10,149 -> 10,124. Body
verbatim modulo a uniform four-space
dedent; the inverse check in move324.py
re-indents and compares 0/27 lines
different, 0 exempt, before writing hbc.rs.

Audit: the return type is Result<(),
String>; the five explicit returns (Ok for
super with no current method, Ok for super
with no parent, Ok when no scope entry is
found, Err for HIDDEN or PROTECTED, Err
for READONLY assignment) and the tail
Ok(()) all return from the dispatch
unchanged, and the wrapper is a tail call
returning that Result exact. One break, in
the owner-search while-let, moves whole
with its loop; no continue. One closure,
is_desc, captures owner by reference and
moves with the body; no nested fns and no
recursion. Shared state: the thread-local
declarations CLASSES, SCOPES and
CUR_METHOD_CLASS stay in hbc.rs (other
code reads and writes them); the body
reads CUR_METHOD_CLASS twice (super
branch, then the current method class),
CLASSES in the super parent read, once per
ancestor in the owner search and once per
is_desc step, and SCOPES once per
ancestor, all in the original order and
count, via super::. No declaration moves.
Free names via super::: the thread-locals
CLASSES, SCOPES and CUR_METHOD_CLASS, and
the fn class_name. The call sites (two
write checks in check_stmts, two read
checks in type_expr_blocklit_hashlit, one
read check in lower_dyn_send_dispatch)
keep calling the hbc.rs wrapper with name
and signature exact.

## Verification (~/workspace/hr-gate324/)

- Build release before/after OK, 9
  warnings, warning lists identical
  (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523
  73 B / t1534 26 B byte-exact in both
  modes.
- Label audit 0 collisions (553 templates,
  1,645 occurrences, before and after;
  multiset 554/1,592 identical).
- Coverage 2,780 probes (52 new p324: 20
  run legal accesses - exported
  read/write/method outside, HIDDEN
  own/same-class-other read/write/method,
  PROTECTED own/sub/grandchild/other-sub/
  parent-object-from-sub, READONLY read
  outside and write own/sub, inherited
  exported, compound exported,
  case-insensitive, ::Super:
  protected/exported, ::A:/::P: protected,
  redeclared exported, exported in a plain
  function, hidden string DATA; markers
  call hbc_fn_ counts plus exact stdout;
  32 reject exact in both modes, all
  scope_check BASE/41 messages: HIDDEN/
  PROTECTED read/write/method/compound
  outside, inherited via subclass object,
  HIDDEN from subclass read/write/method,
  HIDDEN+READONLY and PROTECTED+READONLY,
  unrelated class, plain function,
  ::Super: hidden direct/grandchild,
  ::A:/::P: hidden, case-variant, inside
  IF) PASS before/after in both modes,
  logs byte-identical (9,407 lines).
  One pre-existing flake found and
  documented: p323-memvarnum-dbf stdout
  (ValType of a MEMVAR under DBF narrowing)
  is nondeterministic on the before binary
  too ('N' 9/10 runs, 'A' 1/10, measured
  this round; first probe-before run failed
  on exactly that line, preserved as
  probe324-before-flake.log). From this
  round that one probe's stdout is not
  exact-checked (comment in probe324.py);
  its markers and the assembler gate stay
  exact. Not caused by this move: the
  failing binary was the pre-move one.
- Assembler-identity gate 3,718 programs
  (round-323 list 3,666 + 52 p324, none
  missing), 0 differences in both modes
  (2,517 .s instrument, 2,559 normal; +20
  each, the 20 run probes). First gate run
  of this round had the p324 list entries
  as relative paths, so they were absent on
  both sides and counted identical without
  being compiled; caught from the unchanged
  .s counts, list fixed to absolute paths,
  gate re-run in full - the figures above
  are from the re-run.
- Manifest instrument 2010/2010
  row-counted (header instrument true,
  results.tsv 2,015 lines, 2,010 data rows,
  0 false); normal 2009/2010 (header
  false, only t230_registry_guard).
- Remote HEAD 0d5839d at start and end
  (git ls-remote origin HEAD), unmoved.

## Accumulated patch and next candidate

Accumulated on 48f759d1: 17 git status
entries (M src/hbc.rs +16/-226 vs
48f759d1, 10,124 lines; 8 new dispatch
modules; 8 notes). Next re-measured
(census324-after.log): operr_helper,
mark_settime_argv, foreach_lv_int_ok and
borrow_expr_ok tied at 28; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447.
