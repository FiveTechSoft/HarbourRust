# HBC split round 375: data_store_check whole body (2026-12-19)

Local only, on ac29ab17 plus the round-367/368/369/370/371/372/373/374
patch (push of batch 357-366 confirmed in remote main as e825730
over 09467ea). No commit, no push, no rebase/merge. This is
the NINTH round of the 367-376 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD f5b9cdf by ls-remote at the start (the remote
moved from e825730 to f5b9cdf during round 372) and f5b9cdf
by ls-remote at the end. Nothing was rebased, merged or
reverted; the batch-close transplant onto the then-current
remote HEAD is where that movement is taken in, with full
re-verification.

## Census and choice

Re-measured on the round-374 tree (hbc.rs 9,430 lines;
census375.log in ~/workspace/hr-gate375/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands at 27 and data_store_check
at 25, the two largest remaining bodies in this sweep.
data_store_check goes next as the smaller blast radius: it
touches one thread-local, DATA_OBJ, twice (a borrow_mut
insert/widen in the object branch and a borrow contains_key
in the non-object branch; only one of the two runs per call),
while compute_int_only writes four thread-locals the checker
reads program-wide (FD1_OPEN, FD1_PENDING, FD2_DEPS,
INT_ONLY_DATA) and dereferences raw store pointers under
unsafe. Its one call site, the Stmt::SelfSet arm of
check_stmts (`::name := e` inside a method), keeps calling
the hbc.rs wrapper with name and signature exact through
super::, so no caller changes. The o:name := send-set path
does not come here: it rejects object slots itself and runs
check_data_value plus fd1_note_store on its own.

What it does: the check on a store into DATA `name` of class
`ci`, given the stored value's type and expression. The slot
key is the declaring class and flat offset from data_obj_key
(name lowercased first). An object-typed store is rejected
outright under the method-results / object-lifetime runtime
profile; otherwise it fixes the slot's static class in
DATA_OBJ: the first store inserts, a subclass of the slot
class is accepted without narrowing it, a base class widens
the slot to that base, and unrelated classes are a named
rejection naming both. A non-object store into a slot that
holds objects anywhere in the program is a named rejection
unless the expression is literal NIL. Any other store falls
through to check_data_value (scalars only) and then
fd1_note_store, in that order. Measured bounds, kept as they
are: first/same/subclass/grandchild object stores, widening
to a base (after which a sibling subclass is accepted, the
slot having stayed at the base), case-variant DATA names,
literal NIL before and after an object store, two slots
holding different classes, a direct `::item := P():New()`, a
Self store, an inherited slot keyed by its declaring class,
the same DATA name in two declaring classes holding
different classes, a dead-branch object store (the slot is
still fixed statically, the value still NIL at run time),
and scalar int / float / string / bool / date / NIL /
negative int / arithmetic / dyn-parameter stores into a
non-object slot all compile and run as they are; unrelated
classes in either order, a sibling after a subclass store,
an unrelated store through an inherited slot, a dead-branch
unrelated store, any scalar, container, date, dyn or
NIL-variable store into an object slot, a scalar store
textually before the object store (the slot holds objects
program-wide, order does not save it), a dead-branch scalar
into an object slot, an array / hash / codeblock into a
non-object slot, and an object store in a program where
HB_DateTime switches the object-lifetime profile on are all
named rejections.

## Move

Whole body (span 25, body 23) to
src/data_store_check_dispatch.rs (202 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move375.py re-indents and compares 0/23 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,430 -> 9,409 lines. No blank or comment lines in the body;
the object-DATA comment, the DATA_OBJ declaration and
data_obj_key / data_obj_get / nullable_objs above the
signature stay in hbc.rs with the wrapper.

Audit: the return type is Result<(), String> and every early
return moves whole: the profile rejection, the DATA_OBJ.with
result of the object branch, the literal-NIL Ok, the
holds-objects rejection, the `?` on check_data_value and the
final Ok. No break or continue, and no recursion. The two
closures (the borrow_mut match that inserts or widens, and
the borrow contains_key) move whole with their captures. The
DATA_OBJ declaration stays in hbc.rs; the body accesses it
via super:: exactly twice, in the same order, borrowing
mutably for the same span in the first and immutably in the
second, so the slot fixing and the holds-objects test are
unchanged. No other thread-local or static is accessed
directly and no declaration moves; fd1_note_store still runs
only on the fall-through scalar path, after check_data_value,
exactly as before, and the caller's FD2_CUR_DEPS cleanup
after the call still covers every early return. Free names
via super::: check_data_value, class_is_a, class_name,
data_obj_key, fd1_note_store, method_results, timestamp,
DATA_OBJ, Expr and Ty.

## Verification (~/workspace/hr-gate375/)

Build before/after OK, 9 warnings, warning lists identical.
cargo test --release 142/142. Fixtures hello 50 B, t1711 41 B,
t1523 73 B, t1534 26 B byte-exact in both modes. Labels
553 templates / 1,645 occurrences, 0 collisions (554 / 1,592
by labels375.py, multiset identical before/after). Coverage
5,501 probes (52 new p375: 28 run - object store first/same/
subclass-after-base/base-after-subclass widening, sibling
after widening or base, grandchild both ways, case-variant
name, NIL before/after, two slots, direct New, Self store,
inherited slot, same DATA name in two declaring classes,
dead-branch object store, scalar int/float/str/bool/date/
NIL/negint/arith/dyn-param/two-types/other-slot; 20 rejects
- unrelated classes both orders, sibling after subclass,
inherited slot, dead branch, scalar/container/date/dyn/
NIL-var into an object slot, scalar-first-object-later,
dead-branch scalar, array/hash/codeblock into a non-object
slot, HB_DateTime profile gate; 4 winplain windows-compile
controls; plus 5,449 accumulated) PASS before/after in both
modes, merged logs 18,059 lines each, byte-identical (4
parallel shards merged to the exact sequential log).
Assembler-identity gate 6,399 programs (list375.txt, absolute
paths, round-374 list plus the 52 p375 probes), 0 differences
in both modes, 4,286 .s instrument / 4,448 normal. Manifests
row-counted: instrument 2010/2010 (results.tsv 2,015 lines,
header instrument true), normal 2009/2010 (header false,
only t230_registry_guard, the instrument-only guard).

A runtime restart truncated the first coverage-before run
and the first gate-instrument run mid-verification (cargo
test, bytecheck and labels had already completed and their
logs are whole): the truncated probe-before shards and gate
log were preserved renamed *.truncated-restart and coverage
before, both gates and both manifests were re-run from zero;
no figure comes from a truncated run. Gate and manifests ran
in parallel with coverage under shared CPU, same binaries,
lists and logs.

Remote HEAD f5b9cdf at start and f5b9cdf at end (git
ls-remote origin HEAD). Nothing was rebased, merged or
reverted; the batch-close transplant onto the then-current
remote HEAD is where any movement is taken in, with full
re-verification.

Accumulated patch on ac29ab17, batch 367-376 round 9 of 10:
19 git status entries (M src/hbc.rs +18/-187, 9,409 lines;
new modules method_lookup_dispatch,
cg_f64_operand_dispatch, cg_num_dispatch, main_dispatch,
receiver_pin_class_dispatch, finalize_threads_dispatch,
finalize_threads_windows_dispatch, alias_prepare_dispatch
and data_store_check_dispatch; the nine round notes). No
commit, no push. The chain continues with round 376 in this
batch; no push preparation until batch close.

Next re-measured (census375-after.log): compute_int_only
alone at 27, then stmt_write_targets, cg_sarr_root,
cg_aview_whole and aview_stmts_safe tied at 15; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
