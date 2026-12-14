# HBC split round 313: fd2_scan_float_assigns whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty), 308
(rewrite_field_expr), 309 (cg_stmts), 310
(str_dyn_fail_helper), 311
(validate_persistent) and 312
(cg_sarr_index) accumulated uncommitted.
No commit, no push, no rebase/merge. This
round accumulates uncommitted on f1f1a1be
in the 307-316 batch.

## Census and choice

Re-measured on the tree after round 312
(hbc.rs 10,449 lines; census313.py /
census313.log in ~/workspace/hr-gate313/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
the largest whole bodies tie at 33 lines:
mark_stod_argv, fd2_scan_float_assigns
and eval_hints_fn, then
proc_metadata_needed, cg_data_value and
bare_block_locals tied at 32.

Chosen: fd2_scan_float_assigns, the pure
leaf of the tie (precedent 308: defer the
larger blast radius). mark_stod_argv
rewrites the whole Prog (three early
returns, closures over funcs/methods,
visit_stmts_ref and visit_stmts_mut,
retain_readonly_argv, expr_shape and
builtin_names) and eval_hints_fn writes
the EVAL_HINT thread-local through two
visit_stmts_ref closures plus is_builtin;
both stay for a later round.

Audit: no return; the one continue and
the two breaks belong to the moved while
loops themselves. No closures, no nested
fns, no recursion, no thread-local or
static access, and no free names at all
beyond std (the HashSet type is fully
qualified in the signature), so the new
module needs no super:: import. The
FD2_FLOAT_VARS declaration and its
clearing stay in hbc.rs /
parse_units_dispatch; the two call sites
there (the per-logical-line scan and the
trailing-accumulator scan) keep calling
the hbc.rs wrapper with name and
signature exact, so the caller is
unchanged.

What it does: the FD2d-5 textual scan
that feeds FD2_FLOAT_VARS. Over one
lowercased logical line it finds every
assignment operator (:=, +=, -=, *=, %=,
^= and /=), takes the identifier right
before it as the lhs, scans the rhs to
the next semicolon, depth-0 comma or
assignment operator, and inserts the lhs
when the rhs visibly holds a float: a
division anywhere, a decimal literal
(digit after a dot not preceded by a
letter or underscore), or /= itself.
String literals are scanned as text;
comments never reach it (the
preprocessor strips them). The inserted
names are what the FD1 Dyn-arithmetic
guard consults: a Dyn variable in the set
used with +, - or * outside a Dyn-aware
consumer is rejected by name in a floaty
program.

## Move

Whole body (span 33, body 31) to
src/fd2_scan_float_assigns_dispatch.rs
(144 lines); hbc.rs 10,449 -> 10,420
(wrapper 3 lines + 1 mod line). Verbatim
modulo a uniform 4-space dedent, inverse
check 0/31 lines different before writing
hbc.rs (move313.py), 0 exempt lines, no
blank lines in the body; the one
backslash line is the b'\t' char literal,
untouched by the dedent.

## Verification (~/workspace/hr-gate313/)

- Build release before/after OK (full
  rebuild via touch src/*.rs), 9 warnings
  with identical sorted lists.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B /
  t1523 73 B / t1534 26 B byte-exact in
  both modes.
- Labels 553 templates / 1,645
  occurrences / 0 collisions before and
  after; template multiset 554 / 1,592
  identical.
- Coverage 2,274 probes (36 new p313:
  25 reject / 11 run. The consumer is a
  Dyn local in LOCAL z := d + 1, which is
  not dynplus-marked, so it rejects with
  the exact FD1 message iff the scanner
  inserted the name: decimal, .5,
  division, parenthesised division,
  comma-lhs, +=, -=, *= triggers, %=/^=//=
  via string literals, tab, spaces,
  uppercase, semicolon continuation,
  call-comma, string decimal,
  second-assign, index division and
  Len + .5 triggers, -/* and int-left
  consumers, underscore name and
  hash-Dyn consumer all reject; controls
  float-other, int-assign, chained-string
  (rhs ends at the next assignment),
  comma-terminated rhs, comment (stripped
  before the scan), similar name,
  string-without-dot, no-float and
  divassign-other run, as do the
  dynplus-marked print and return
  consumers. Markers on the run probes
  are the Dyn extraction and float-cell
  calls of the guarded consumer
  (hbc_dyn_to_i64, hbc_float_clone,
  hbc_print_f64 counts) plus exact stdout
  and rc; all mode-invariant, measured
  with the before binary in both modes)
  + 2,238 controls. PASS before/after in
  both modes, logs byte-identical
  (7,756 lines).
- Assembler-identity gate 3,212 programs
  (the round-312 list of 3,176 + 36 p313
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,212 .s instrument, 2,225 .s normal;
  +11 / +11 over round 312's 2,201 /
  2,214: the 25 rejects produce no .s).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015
  lines, 2,010 data rows, 0 rows false);
  normal 2009/2010 (header false, 2,015
  lines, 2,010 rows, only
  t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 906d01f7 at
round start (remote-start.log) and
906d01f7 at round end (remote-end.log)
-- it did not move during this round.
No rebase/merge in the round; nothing
upstream was reverted.

Accumulated patch on f1f1a1be after
round 313: 15 git status entries = 1
modified (src/hbc.rs, 10,420 lines;
diff 14 insertions, 238 deletions) + 7
new dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs,
src/str_dyn_fail_helper_dispatch.rs,
src/validate_persistent_dispatch.rs,
src/cg_sarr_index_dispatch.rs,
src/fd2_scan_float_assigns_dispatch.rs)
+ 7 notes (rounds 307, 308, 309, 310,
311, 312 and this one). No commit, no
push in this round; the batch continues
locally and push preparation (transplant
onto the then-current remote HEAD plus
full re-verification) happens at batch
end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census313-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are mark_stod_argv and
eval_hints_fn tied at 33 lines, then
proc_metadata_needed, cg_data_value and
bare_block_locals tied at 32.
