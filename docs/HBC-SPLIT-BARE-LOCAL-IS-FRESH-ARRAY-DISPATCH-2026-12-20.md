# HBC split round 394: bare_local_is_fresh_array whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387 to round-393 splits. No commit, no push, no
rebase/merge. This is the EIGHTH round of the 387-396 batch
(8 of 10): the batch accumulates uncommitted in local, and
push preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to
be told. Round 395 is not started by this round; the
coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start and
dc08a72 by ls-remote at the end. Nothing was rebased,
merged or reverted. Incidents: two runtime restarts
truncated runs; truncated logs are preserved in
~/workspace/hr-gate394/ (*.truncated.log) and no figure
was taken from them. The first truncated the
coverage-before run (SIGTERM); it was re-run from zero
with the preserved before binary and passed. The second
truncated verify394.sh during the instrument manifest,
after build/test/fixtures/labels/gate/coverage-after had
completed in that same run; the manifests were then run
complete on their own (instrument into a fresh output
directory, the truncated one refusing reuse). The trial
phase (timeout-guarded) corrected five initial probe
expectations before fixing them: the AFill statement
consumer and a bare Array(n) first store reject, and a
folded fill (1 + 2) and folded binary prefixes run.

## Census and choice

Re-measured on that tree (hbc.rs 9,238
lines; census394.log in
~/workspace/hr-gate394/): below the
pending giants emit_asm_inner 3,379,
check_stmts 970 and real_main 628,
compute_int_only stands alone at 27,
cg_dyn_string_unary alone at 14,
trace_location alone at 13, above three
bodies at 12.
bare_local_is_fresh_array goes next as
the smaller blast radius of the 12 tie:
a read-only predicate, no asm, no
mutation, three thread-locals read (and
shared_local::active), three callers.
Of the other 12s, fd1_note_store writes
three thread-locals (and takes a
fourth) for two callers, and
cg_aview_cell emits asm for four
callers; trace_location (13) emits asm,
writes TRACE_LINE, reads four more
thread-locals and has seven callers;
cg_dyn_string_unary (14) emits asm with
fresh labels; compute_int_only (27)
writes four thread-locals the checker
reads program-wide and dereferences raw
store pointers under unsafe.

What it does: under the guard
CURDIR_LINUX_NATIVE &&
DECIMAL_LOCAL_PROFILE && !MACRO_CONTEXT
&& !shared_local::active(), walks the
statements after a bare LOCAL
declaration; the first assignment to
the name decides by constant_afill
(AFill(Array(<int >= 0>),
Int|Log|Nil)), an intervening
Local/Assign to another name must not
mention the name and must be
counter_prefix_pure (Int|Str|Log|Nil|
Var|DArrNew) or constant_afill, and
anything else (or no assignment) is
false. The callers then type the bare
Dyn/Nil slot Ty::DArr, so the initial
NIL is unobservable. Measured bounds,
kept as they are: the constant-AFill
store runs with integer (also negative
and folded 1 + 2), logical and NIL
fills, sizes 0, 1, 3 and 10, lowercase
names, explicit NIL declaration, and
after pure or constant-AFill prefixes
(Local or Assign, int/str/log/NIL/var,
even a folded binary prefix), for two
fresh locals, in a function, and with
index/Len/ValType/arith/AScan/foreach/
call consumers and re-assignment; a
print, if, while, for, call-statement,
return, call-valued or name-mentioning
prefix rejects, as do string, float,
variable or missing/extra fills,
variable, negative, float, string,
missing or two-dimensional sizes, an
array-literal receiver, a first NIL,
integer or Array(n) store, a store
inside if, a macro or thread context, a
parameter and a by-ref use, and the
AFill statement consumer on the typed
slot; no store runs as NIL, an
array-literal first store runs, index
past the end and into an empty array
fail at run time; windows and macho
reject the AFill expression itself.

AUDIT: three return statements (guard,
deciding assignment, wildcard arm) plus
the final false, no break, no continue,
no closure of its own (the three
thread-local .with closures move
verbatim), no recursion and no unsafe;
nothing is written to any thread-local
or static. No blank lines and no
comment lines in the body.

DESIGN (whole body as one helper): the
guard, the prefix whitelist and the
deciding store are one fail-closed
proof that the initial NIL cannot be
observed; splitting an arm away would
let a mention or a control-flow prefix
slip past and type a slot whose NIL is
reachable. The whole-body input is
already exactly the callers': the
statement list, the declaration index
and the name in, one bool out.

EQUIVALENCE: the same guard is read in
the same order, the same statements are
walked, and the same bool is returned,
exactly as before.

## Move

Span 12 lines, body 10, moved verbatim modulo a uniform
four-space dedent to
src/bare_local_is_fresh_array_dispatch.rs (158 lines with
header), 0 lines exempt. Inverse check 0/10 lines
different, run before writing hbc.rs (move394.py).
hbc.rs keeps the 3-line wrapper with signature intact
plus one mod line: 9,238 -> 9,230 lines. Batch total so
far: 9,299 -> 9,230 lines. Accumulated against ff8a6203:
+16/-85 tracked, 16 git status entries before this note
(M src/hbc.rs + 8 dispatch modules + 7 notes; this note
makes 17: M src/hbc.rs + 8 modules + 8 notes).

## Verification

Evidence in ~/workspace/hr-gate394/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels394.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,492 probes (74 new p394: 37 run, 2
  runfail, 31 reject, 2 winreject, 2 machoreject) PASS
  before/after in both modes, logs 21,199 lines each
  (4 parallel shards merged to the exact sequential
  log), byte-identical (the known p323-memvarnum-dbf
  stdout flake did not appear this round; both logs
  PROBE394 OK).
- Assembler-identity gate: 7,390 programs, 0
  differences in both modes, 4,997 .s instrument /
  5,159 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  instrument true), normal 2009/2010 (header instrument
  false, only t230_registry_guard, the instrument-only
  guard).

## Batch state and next candidates

Batch 387-396 is at 8 of 10: concat_operand_vars,
fd1_data_read, fd1_final_check, first_nested_counter,
cg_dyn_substr, string_iterator_observer,
fd1_collect_stores and bare_local_is_fresh_array,
whole-body dispatch splits fully verified in their
rounds, accumulated uncommitted on ff8a6203. No commit,
no push, no round 395 started here; the coordinator
chains the next round, and push preparation comes at
batch close.

Re-measured after this round (census394-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above trace_location alone at 13, then two
at 12 (fd1_note_store, cg_aview_cell), then six at 11
(trace_link, emit_f64_consts, data_obj_key, class_is_a,
cg_dyn_abs, aview_mentions);
giants emit_asm_inner 3,379, check_stmts 970, real_main
628. The chain chooses; nothing is queued.
