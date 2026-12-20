# HBC split round 380: dbf_windows_literal_path whole body (2026-12-20)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the FOURTH round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted.

One incident, preserved in ~/workspace/hr-gate380/ and
contributing no figure: a runtime restart killed the first
before-coverage run mid-shards; the tree was verified
intact against the before-tree, the truncated shard logs
preserved (*.attempt1-restart-truncated.log), and the
before coverage re-run from zero. Every figure below comes
from a complete run.

## Census and choice

Re-measured on the round-379 tree (hbc.rs 9,365 lines;
census380.log in ~/workspace/hr-gate380/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, above four bodies at 14 (operr_code_for_expr,
dbf_windows_literal_path, dbf_result, cg_dyn_string_unary).
dbf_windows_literal_path goes next as the smallest blast
radius of the 14 tie: a pure predicate over its &str
argument, no thread-local or static, no call into hbc.rs,
one call site in one module (type_expr_call_dbfresult).
compute_int_only writes four thread-locals the checker
reads program-wide (FD1_OPEN, FD1_PENDING, FD2_DEPS,
INT_ONLY_DATA) and dereferences raw store pointers under
unsafe; operr_code_for_expr reads two thread-locals
(CUR_STMT_LINE, INCDEC_LINES) and calls operr_code_for_bin;
dbf_result reads EXTERNS, calls is_builtin and hb_rdd and
is called from many modules; cg_dyn_string_unary emits asm
with fresh labels and calls cg_data_value, is_builtin and
operr_enabled. The one call site keeps the hbc.rs wrapper
with name and signature exact, so no caller changes.

What it does: the lexical gate for a literal DBF path on
the windows target, reached for the dbUseArea filename /
OrdListAdd bag literal when DBF_WINDOWS holds. It rejects
empty or over-259-byte paths, non-ASCII, control or *?"<>|
bytes, a leading backslash after / becomes \ (root, UNC
and namespace forms), a colon anywhere but drive position
1 followed by / or \, a part ending in dot or space, and
device bases CON/PRN/AUX/NUL/CONIN$/CONOUT$/CLOCK$ or
COMn/LPTn (base before the first dot, trailing spaces
trimmed, uppercased); "." ".." and empty parts are skipped.
Measured bounds, kept as they are: simple, slash, backslash
and mixed relative paths, drive-absolute with either
separator and the drive root, dotfiles, COM123 / COM12,
inner spaces, a 259-byte path, empty parts, ".." alone and
index bags by slash/backslash/mixed all compile for
windows; empty, 260-byte, unicode, UNC, namespace, root,
drive-relative, bad-drive, device, trailing dot/space,
wildcard and stray-colon literals are the named checker
rejection, for the index bag too; a non-literal path
bypasses the gate and compiles, leaving the check to
runtime.

## Audit

Five early `return false` and one `continue` move whole
with the body (same function, same loops); no break,
recursion or unsafe; the two closures, the byte-class
`any` and the `map_or` separator test, capture nothing
beyond their parameters. No thread-local, static or
hbc.rs name is read, so nothing is reached via super::
and no declaration moves. No comment lines inside the
body and no multi-line string literals, so no line is
exempt from the dedent (the round-379 lesson checked
before moving).

DESIGN (whole body as one helper): the byte class, the
drive colon and the per-part device test are one lexical
verdict over one path; splitting any arm out would publish
a partial path check whose caller could no longer tell a
bounded ordinary path from a device or namespace form.
The whole-body input is already exactly the caller's: the
literal in, the bool out.

EQUIVALENCE: the same literal is accepted or rejected by
the same tests in the same order, so the same programs
compile for windows and the same named rejection fires,
exactly as before.

## Move

Span 14 lines, body 12, moved verbatim modulo a uniform
four-space dedent to
src/dbf_windows_literal_path_dispatch.rs (140 lines with
header), 0 lines exempt. Inverse check 0/12 lines
different, run before writing hbc.rs (move380.py). hbc.rs
keeps the 3-line wrapper with signature intact plus one
mod line: 9,365 -> 9,355 lines. Accumulated against
c3b9df8e: +8/-51 tracked, 8 git status entries (M
src/hbc.rs + 4 dispatch modules + 3 notes; this note
makes 9).

## Verification

Evidence in ~/workspace/hr-gate380/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py); labels380.py multiset identical
  before/after (554 templates, 1,592 occurrences by its
  own pattern).
- Coverage: 5,739 probes (48 new p380: 20 winplain,
  28 winreject) PASS before/after in both modes, logs
  18,705 lines each (4 parallel shards merged to the
  exact sequential log), byte-identical; the
  p323-memvarnum-dbf flake did not fire.
- Assembler-identity gate: 6,637 programs, 0
  differences in both modes, 4,438 .s instrument /
  4,600 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census380-after.log):
compute_int_only alone at 27, then three bodies at 14
(operr_code_for_expr, dbf_result, cg_dyn_string_unary),
above ten at 13; giants emit_asm_inner 3,379,
check_stmts 970, real_main 628. The chain chooses;
nothing is queued.
