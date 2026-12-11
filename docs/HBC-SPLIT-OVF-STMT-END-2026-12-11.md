# HBC-SPLIT-OVF-STMT-END-2026-12-11

Round 207: `ovf_stmt_end` moved whole from `src/hbc.rs` to a new
module `src/ovf_stmt_end.rs` (43 lines, measured), same shape as
rounds 166-206 (one module per fn, shared module/fn name, free
names via `super::`).

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-206 uncommitted, hbc.rs 27,716 lines): bigmul_guard
wrapper L17328 (stays), LIT_ORIGIN thread_local! L17329
(stays), blank L17330 (stays), the two-line header comment
L17331-L17332 (moves with the fn, into the module, directly
above it), fn ovf_stmt_end L17333-L17342 (10 lines); fn
cg_foreach_obj L17355 (next candidate, stays). Post-splice:
`mod ovf_stmt_end;` after `mod ovf_jump;` (L182). hbc.rs:
27,716 -> 27,705 lines (-11 net: 12 comment+fn lines removed
plus 1 mod line). The splice leaves a double blank line where
the comment+fn stood (blank L17330 + blank L17343); hbc.rs
already has 52 double-blank pairs, so it is left as is.

The fn closes the innermost statement entry: it pops the
OVF_SITES stack, and if the popped entry is Some with a label
already created (an UNTRACED statement whose checked-I64 op
used the stub via ovf_jump) it emits the stub `.Lovs{n}:` +
location (trace_location, which also saves/restores
TRACE_LINE) + `jmp hbc_static_overflow` into OVF_STUBS
(flushed after the function). If the entry is None (a traced
statement) or its label was never created (no checked op),
nothing is emitted. The stub's location is the statement's
own line, so a runtime overflow reports the statement, not
the stub.

Audit (~/workspace/hr-gate207/audit207.py, AUDIT207 OK):
single contiguous fn span; 0 return/break/continue; braces
3/3 (2 structural -- fn, if let -- plus 1 `{}` format
placeholder in `"{}:\n"`); 4 closures (`|v|` x3, `|o|` x1)
capturing only body locals and the thread-locals, moving
verbatim inside the fn; only free names OVF_SITES / OVF_STUBS
/ TRACE_LINE (thread-locals, still in hbc.rs) and
trace_location (a fn still in hbc.rs, resolves via `super::`
-- a child module may use a private item of its parent; no
other module had called trace_location before, this is the
first `super::trace_location` use); no `.Lovs` literal in the
body (the label arrives via the site stack). Two call sites,
both `if open { ovf_stmt_end(strs); }` in cg_stmts inside
hbc.rs (L17584 in the loop, L21032 after it), qualified to
the module path (round-200 precedent):
`ovf_stmt_end::ovf_stmt_end(strs)`; no call sites in other
modules. One audit-check slip corrected during the round:
the first context-below check indexed the cg_foreach_obj
comment block instead of the fn (the fn is L17355, not
L17347) -- re-measured, not assumed.

Verbatim: 0 lines different (inverse check in move207.py,
BEFORE writing hbc.rs -- round-122 lesson). One move-script
slip corrected before running: the module header first
quoted the format string as `"{}\n"` (missing the colon) and
a fix attempt briefly wrote `"\:"` inside a non-raw Python
string, which would have split the comment line; the header
is now a raw string and the line reads `"{}:\n"` exactly.

## Coverage: PASS in both modes, before and after

probe207.py, PROBE207 OK; probe207-before/ vs probe207-after/
byte-identical excluding .bin/.exe/.run per the round-129
lesson): 363 probes (7 new p207 + 356 controls p206...p169).
New probes (~/workspace/hr-gate207/probes/, markers measured
on the before binary with measure207.py, mode-stable; label
DEFINITIONS for .Lovs, round-135 lesson; the 8th marker
`jmp hbc_static_overflow` is the stub's own jump -- for these
probes, no F64 guard, it is emitted only by ovf_stmt_end, one
per stub):

- p207-add (untraced `a := a + 3`): 1 label def, 1 jo,
  1 stub jmp; prints 10.
- p207-add-ovf (untraced `a := a + 1` overflows i64): the
  stub's `jo` fires -> the stub -> hbc_static_overflow, rc 1
  with the overflow message + callstack at line 3 (the add;
  the location comes from the stub).
- p207-if (untraced `a := a + 3` inside an IF body -- a
  nested cg_stmts, closed by the after-loop call site): 1
  label def, 1 jo, 1 stub jmp; prints 10.
- p207-mul (untraced `a := a * 3`): the bigmul guard's double
  path also traps on the label: 1 label def, 1 jo, 1 jae,
  1 ja, 1 stub jmp; prints 21.
- p207-noop (untraced `a := 8`, no checked op, so the label
  is never created and ovf_stmt_end pops a label-less entry):
  0 labels, 0 stub jmps; prints 8.
- p207-traced (traced `? a + 3`): jo_static 1, 0 labels,
  0 stub jmps; prints 10.
- p207-two (two untraced checked ops): 2 label defs, 2 jos,
  2 stub jmps; prints 8.

## Assembler gate 889/889 PASS in both modes

gate207.sh/list207.txt: the 882-program list of round 206
plus the 7 new p207 probe files, appended (not sed-renamed,
round-206 lesson: sed would also rename the p206 probe
paths); 705 with .s in --instrument, 707 in normal, 0
differences; before binary 68e61878... (the round-206 after
binary, rebuilt from the current tree with a full `touch`
rebuild and compared -- same sha, tree unchanged between
rounds) -- after 06e6e694... Every path in the list was
checked to exist from the repo root: the absent ones are the
nine pre-existing p181/p184 entries from list205 plus
tests/t184_md_lit_read.prg (also already in list205/list206;
the file does not exist in the repo, only
t184_md_comma_read.prg does) -- all both-sides-absent,
identical per the round-56 lesson.

## Verification

Verified: build OK 1m30s rustc 1.100.1, 9 warnings
(build207-after.log; full rebuild via `touch src/*.rs`,
round-129 lesson), cargo test 142/142 (cargotest207.log),
hello byte-exact (50 bytes), t1711 (41 bytes), t1523
(73 bytes), t1534 (26 bytes) in both modes (bytecheck207.log),
audit 0 collisions (539 templates, 1600 occurrences, +1 vs
round 206 -- the single `.Lovs{n}:` mention in the new
module's header comment, round-120 lesson: the audit counts
comment text, not a new template or collision), instrument
manifest 2010/2010 row-audited (header instrument true;
results.tsv 2015 lines = 5 header + 2010 rows, all pass=true),
normal 2009/2010 (header instrument false; 2015 lines; 2009
rows pass=true, only FAIL t230_registry_guard). Remote
verified at start (544247a) and end: the remote MOVED during
the round to 5b76d65 ("Prove fresh local integer array
subscripts for literal Val index reads"); no rebase or merge
-- the next push is prepared with a rebase over 5b76d65. No
commit, no push.

Manifest incident: the first normal-mode run was launched
without `--normal`, so the runner (default instrument=true)
ran a second instrument pass and reported 2010/2010 under
the normal output directory; it was deleted and re-run with
`--normal`, which gave the true 2009/2010 with header
instrument false. Lesson: the manifest runner defaults to
--instrument; always check the `instrument` header line of
the results.tsv before citing a normal-mode figure.

Gate inputs and before binary in ~/workspace/hr-gate207/.
On top of 1a92ed0 (tree identical to remote 544247a at round
start; remote now 5b76d65), uncommitted: 8 modified files
(src/hbc.rs, src/cg_bin_expr.rs, src/cg_cstr_dyn.rs,
src/cg_hb_cstr.rs, src/cg_index_builtins.rs,
src/cg_str_dyn_helper.rs, src/cg_str_hbntos.rs,
src/cg_cell_inc_builtins.rs) + 7 new modules + 7 new notes
(22 git status entries; gen/ ignored). Rounds keep
accumulating locally; the next push is prepared with a
rebase over remote main (now 5b76d65). Round 208 candidate:
cg_foreach_obj (now L17344-L17566, ~223 lines -- a big fn,
needs its own study; next top-level fn is cg_stmts L17567).
