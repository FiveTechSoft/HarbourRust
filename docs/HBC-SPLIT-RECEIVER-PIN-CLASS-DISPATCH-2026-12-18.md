# HBC split round 371: receiver_pin_class whole body (2026-12-18)

Local only, on ac29ab17 plus the round-367/368/369/370 patch
(push of batch 357-366 confirmed in remote main as e825730
over 09467ea). No commit, no push, no rebase/merge. This is
the FIFTH round of the 367-376 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD e825730 by ls-remote at the start and e825730 by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-370 tree (hbc.rs 9,510 lines;
census371.log in ~/workspace/hr-gate371/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25, finalize_threads
and finalize_threads_windows tie at 24, and
receiver_pin_class stands alone at 23, the smallest remaining
span in this sweep. It goes now as that smallest span and the
smallest radius left: it only reads the CLASSES table (one
borrow, held across the scan exactly as before) and returns a
root index or the ambiguity error, while the 24 pair rewrites
the whole emitted assembly (the Windows leg only reached on
the Windows target) and the spans above write program-wide
thread-locals (data_store_check writes DATA_OBJ, alias_prepare
writes ALIAS_INFO, compute_int_only writes four of them plus
unsafe raw pointers). Every call site (6: two in pin_params
for send and send-set parameter pinning, one in
type_expr_blocklit_hashlit and one in check_stmts for a
non-object Var receiver, two in method_results for ambiguous
parameter send registration) keeps calling the hbc.rs wrapper
with name and signature exact, so no caller changes.

What it does: lowercase the member, scan every class in
CLASSES order, and let each class owning the member as a
method (method_lookup), DATA (data_lookup) or virtual
ACCESS/ASSIGN (virtual_lookup) vote for its hierarchy root,
the parent chain walked to the top. One root is
Ok(Some(root)), no owner is Ok(None), and a second distinct
root is the named ambiguity error, naming the member as passed
(the parser has already lowered it, so an upper-case send
still errors in lower case) and the first two roots in table
order; a third hierarchy is never named, the error returns at
the second root, and reversing the declaration order reverses
the two names. Measured bounds, kept as they are: a member
owned only below the root (leaf method or DATA, or by two
siblings of one root) still pins to the root, and the checker
then rejects it against the root class; an ambiguous method
or virtual-vs-method send on a parameter is not this error at
all in the measured programs, it dispatches dynamically
through method_results and runs for both hierarchies
(including a subclass owner and an upper-case send), while an
ambiguous DATA read rejects as a dynamic message with no
method and an ambiguous DATA write rejects with this
ambiguity error when the function only writes (method-vs-DATA
and subclass-owner writes included, the subclass naming its
root), or with the Dyn send-set error when it also reads the
member back; a known-class or Dyn receiver of an ambiguous
member runs untouched, the pin only judging parameter and
non-object Var receivers, and on a non-object int or string
receiver the ambiguity surfaces instead of the non-object
error, which an unambiguous or unowned member still gets;
passing base and leaf instances to the same pinned parameter
rejects at the callers as a dynamic value, separate
parameters per class run and dispatch to the override.

## Move

Whole body (span 23, body 21) to
src/receiver_pin_class_dispatch.rs (195 lines with header),
verbatim modulo a uniform four-space dedent; inverse check in
move371.py re-indents and compares 0/21 lines different, 0
exempt, before writing hbc.rs. hbc.rs keeps a 3-line wrapper
with the signature intact plus one `mod` line: 9,510 -> 9,491
lines. No blank or comment lines in the body; the seven-line
receiver-pinning comment above the signature stays in hbc.rs
with the wrapper.

Audit: the return type is Result<Option<u32>, String>; the
one early return (the ambiguity Err inside the CLASSES
closure) returns from this dispatch exactly as it returned
from receiver_pin_class, since the wrapper is a single tail
call and the closure itself moves whole. There is one
continue (a class not owning the member), no break, and the
two loops (class scan, parent walk) move whole. No recursion:
method_lookup, data_lookup and virtual_lookup are called in
the same short-circuit order and number of times as before,
each taking its own CLASSES borrow inside the outer one,
exactly as before. The CLASSES declaration stays in hbc.rs;
access is via super:: in the same order and number of times
(once). No other thread-local or static is read or written
and no declaration moves. Free names via super:: CLASSES,
data_lookup, method_lookup and virtual_lookup.

## Verification (~/workspace/hr-gate371/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs). - cargo
  test --release 142/142. - Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact in both modes (before vs
  after binary). - Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0 syntactic collisions;
  template multiset identical before/after (554 distinct,
  1,592 occurrences by the labels371.py count). - Coverage:
  5,307 probes (45 new p371: 18 run in both modes - method pin
  to root for base/leaf and three levels, args,
  case-insensitive, two params, many members, loop/if, try,
  DATA read/write and virtual ACCESS/ASSIGN through a
  parameter, known and Dyn receivers of an ambiguous member,
  ambiguous method and virtual-vs-method parameter sends
  dispatching dynamically; 21 rejects exact in both modes -
  leaf-only method/DATA and sibling method, ambiguous DATA
  write in case/reversed-order/three-roots/subclass-owner/
  method-vs-DATA forms, ambiguous DATA read and write+read,
  no-owner send/write, non-object int/string ambiguous
  send/write vs unambiguous/no-owner non-object errors, mixed
  base+leaf callers; 1 winplain + 2 machoplain compile in both
  modes, 2 winreject + 1 machoreject) with .quad slot-table,
  descriptor and class-name markers for the probe member names
  and exact stdout/stderr, PASS before/after in both modes,
  logs 17,543 lines each, byte-identical (the p323 flake did
  not appear this round). Coverage ran in 4 parallel shards
  (PROBE_SHARD in probe371.py, runprobe371.sh) merged back
  into the exact sequential log by mergeprobe371.py, same
  sharding before and after. One runtime restart killed the
  first before-coverage run mid-shards; the tree was verified
  intact (hbc.rs 9,510, 9 git status entries, remote e825730),
  the truncated shard logs were preserved in
  truncated-restart1/, and the before run was re-executed from
  scratch; no figure comes from the truncated run. -
  Assembler-identity gate: 6,205 programs (round-370 list
  6,160 + 45 p371 .prg, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 4,225 (4,204 + 21) with .s
  instrument and 4,314 (4,293 + 21) normal - the 18 run, 1
  winplain and 2 machoplain inputs emit .s in both linux
  modes, the 24 reject inputs emit none. - Manifest
  instrument 2010/2010, row-counted (results.tsv 2,015 lines,
  header instrument true, 2,010 data rows, 0 false); normal
  2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD e825730 at start and e825730 at end (git
ls-remote origin HEAD).

Accumulated patch on ac29ab17, batch 367-376 round 5 of 10:
11 git status entries (M src/hbc.rs +10/-97, 9,491 lines; new
modules method_lookup_dispatch, cg_f64_operand_dispatch,
cg_num_dispatch, main_dispatch and
receiver_pin_class_dispatch; the five round notes). No
commit, no push. The chain continues with round 372 in this
batch; no push preparation until batch close.

Next re-measured (census371-after.log): finalize_threads and
finalize_threads_windows tie at 24, then data_store_check and
alias_prepare tie at 25, then compute_int_only alone at 27;
giants emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
