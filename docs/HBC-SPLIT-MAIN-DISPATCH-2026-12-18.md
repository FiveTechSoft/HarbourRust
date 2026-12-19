# HBC split round 370: main whole body (2026-12-18)

Local only, on ac29ab17 plus the round-367/368/369 patch (push of
batch 357-366 confirmed in remote main as e825730 over 09467ea).
No commit, no push, no rebase/merge. This is the FOURTH round of
the 367-376 batch: rounds accumulate uncommitted in local; push
preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then push in
chunks), per Antonio's standing instruction of 2026-12-14 to push
everything pending without waiting to be told.

Remote HEAD e825730 by ls-remote at the start and e825730 by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-369 tree (hbc.rs 9,527 lines;
census370.log in ~/workspace/hr-gate370/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, data_store_check and
alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, and main stands alone at 21, the smallest remaining
span in this sweep. Earlier rounds deferred main behind
equal-span codegen helpers as the wider radius (process entry,
borrow-retry child process, environment reads, process exit);
now it is the smallest span outright and its radius fits the
whole-body pattern after audit: hbc.rs keeps the fn main entry
wrapper with name and signature exact, there are no call sites
in code (the runtime invokes it), and the body is one
self-contained entry judgement with no thread-local or static.
The larger spans above write program-wide thread-locals
(compute_int_only with four of them plus unsafe raw pointers,
data_store_check writes DATA_OBJ, alias_prepare writes
ALIAS_INFO), rewrite the whole emitted assembly
(finalize_threads pair, whose Windows leg is only reached on
the Windows target), or read CLASSES with the ambiguity error
(receiver_pin_class).

What it does: collect argv, fold the argv0 file stem to
lowercase, and go direct to real_main when HBC_BORROW_RETRY is
present in the environment (any value), the stem is hbmk2, or
argv1 is --hbmk2. Otherwise attempt 1 is the unchanged compiler
in a child process (same executable via current_exe, same
argv[1..], env mark "", stdin and stdout inherited, stderr
piped). Only a failure whose stderr contains "moved" gets
exactly one second attempt with mark "*" (which enables
borrow_readonly_args in real_main); if that succeeds its result
replaces the first, if it fails too the first error is what the
user sees. The chosen stderr is written out and the process
exits with the child status code, or 1 when the child died by
signal. Measured bounds, kept as they are: a moved failure the
borrow cannot rescue (same variable in two arguments, callee
writes the parameter) still shows the first error; a rescue
followed by a later error shows the moved error, not the later
one (under "*" directly the later error is the one shown); mark
values other than exactly "*" (empty, space, "**", garbage)
are direct without borrow; the borrow itself rejects array
arguments and uninferrable return-only parameters under "*",
which the child path never reaches when attempt 1 already
succeeds; usage exits 2 and hbmk2 mode exits 6, forwarded
exactly. The current_exe failure, child spawn failure and
signal-code legs are audited but not triggered by the probes:
no measured input reaches them on this host.

## Move

Whole body (span 21, body 19) to src/main_dispatch.rs (168
lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move370.py re-indents and compares
0/19 lines different, 0 exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the signature intact plus one
`mod` line: 9,527 -> 9,510 lines. No call sites exist to
touch. No blank lines in the body; its four comment lines move
with it.

Audit: the return type is (); the three early returns (direct
leg, current_exe error, spawn error) return from the dispatch
exactly as they returned from main, since the wrapper is a
single tail call. There is no break or continue; the one
closure (the child runner, capturing the executable path and
argv by reference) moves whole. No recursion in code: the
child is a process boundary, re-entering this same entry with
the env mark set, so argv, environment, stdin, stdout, stderr
and exit code cross it unchanged. No thread-local or static
is read or written and no declaration moves. Free names via
super:: env, process and real_main.

## Verification (~/workspace/hr-gate370/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs). - cargo test
  --release 142/142. - Fixtures hello 50 B, t1711 41 B, t1523
  73 B, t1534 26 B byte-exact in both modes (before vs after
  binary). - Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions; template multiset
  identical before/after (554 distinct, 1,592 occurrences by
  the labels370.py count). - Coverage: 5,262 probes (57 new
  p370 CLI scenarios, each in both modes with exact normalized
  stdout/stderr, exit code, output size and sha, and run
  output where linked: child attempt good (linux/windows/
  macho), rescue (linux/windows/macho), shout, nested, helper,
  reject, twoargs, writes, rescue-late, arrayfirst, giveback,
  withunit, meta-dump, spaces in file names; direct env mark
  empty/garbage/star/space/starstar on good/rescue/rescue-
  late/arrayfirst/giveback/reject; --hbmk2 noargs/help/good/
  rescue/reject; argv0 stem hbmk2/HBMK2/hbmk2.exe/other via
  symlink and hbmk2/HbMk2/./hbmk2/weird/empty via exec argv0,
  plus hbmk2 stem with --hbc-compile; usage noargs/help/
  missing/target-space/target-plan9/unknown-flag/extra-
  positional/stdin-dash, --hbc-compile good/rescue, output
  binary/omitted) PASS before/after in both modes, logs
  17,417 lines each, byte-identical (the p323 flake did not appear this round). Coverage ran in 4
  parallel shards (PROBE_SHARD in probe370.py, runprobe370.sh)
  merged back into the exact sequential log by
  mergeprobe370.py, same sharding before and after. -
  Assembler-identity gate: 6,160 programs (round-369 list
  6,147 + 13 p370 input .prg, all by absolute path, none
  missing, no duplicates; remote unmoved, no new upstream
  .prg), 0 differences in both modes; 4,204 (4,196 + 8) with
  .s instrument and 4,293 (4,285 + 8) normal - the good,
  rescue, shout, nested, helper, arrayfirst, giveback and
  withunit inputs emit .s in both modes, the reject, twoargs,
  writes, rescue-late and unit inputs emit none. - Manifest
  instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0 false);
  normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD e825730 at start and e825730 at end (git
ls-remote origin HEAD).

Accumulated patch on ac29ab17, batch 367-376 round 4 of 10: 9
git status entries (M src/hbc.rs +8/-76, 9,510 lines; new
modules method_lookup_dispatch, cg_f64_operand_dispatch,
cg_num_dispatch and main_dispatch; the four round notes). No
commit, no push. The chain continues with round 371 in this
batch; no push preparation until batch close.

Next re-measured (census370-after.log): receiver_pin_class
alone at 23, then finalize_threads and finalize_threads_windows
at 24, then data_store_check and alias_prepare at 25, then
compute_int_only alone at 27; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe), real_main 628.
