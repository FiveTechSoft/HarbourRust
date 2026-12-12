# HBC split, round 251 (2026-12-11): type_expr_call_thread

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 250: `type_expr` 2,402 lines,
almost all the single `Expr::Call` arm (2,366 lines), an
ordered run of `is_builtin` if-blocks each ending in a
return plus the user-call tail. The threads/mutex/pvalue
run (472) split in two: this first half
hb_threadstart..hb_mutexeval 227 lines (L5302-L5528,
between the pcount block and hb_mutexnotify), the second
half hb_mutexnotify..hb_pvalue 187 lines proper
(re-measured; the earlier 245 estimate ran into the
user-call setup), and the eval..val run 294 auditing its
mixed conditions. The first half is the clean tramo: one
theme (thread lifecycle and the basic mutex operations),
12 blocks, every condition a pure `is_builtin` test (no
mixed args.len/shape guards; those checks live inside
the blocks), every block tail an unconditional return.

## Move

One dispatcher guard in the caller at the span's old
position (6 lines), disjoining the 12 verbatim
`is_builtin` conditions in original order, then `return
type_expr_call_thread::type_expr_call_thread(id, args,
env, sigs, n);`, so no-match falls to hb_mutexnotify
exactly as before and match order is untouched. The 227
lines moved verbatim modulo a uniform 8-space dedent to
new `src/type_expr_call_thread.rs` (306 lines with
header): `pub(crate) fn type_expr_call_thread(id: &str,
args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>,
n: usize) -> Result<Ty, String>`. `mod
type_expr_call_thread;` after `mod
type_expr_call_arrtype;`. hbc.rs 16,705 -> 16,485 (-220
net); type_expr 2,402 -> 2,181; Call arm 2,366 -> 2,145.

Audit: no blank lines, no multiline-string continuations
(min indent 12, 0 odd-quote lines); inverse check in
move251.py 0 of 227 lines different before writing. 42
`return`, 1 break and 1 continue (both inside the arg_ev
for-loop in hb_threadstart, keeping their loop); returns
and `?` propagations equivalent because the helper
returns the same `Result<Ty, String>` and the caller
returns its value directly. Every block tail is an
unconditional block-level `return Ok(...)`, so the
helper's trailing `unreachable!` is dead by construction
(the guard held, so one re-tested condition holds and
its block returns), not a new failure mode. `is_builtin`
is pure for a fixed id (reads the USER_FUNC_NAMES
thread-local, compares names, mutates nothing; nothing
between guard and re-test mutates it), so the duplicated
tests cannot change outcome or state. The 4-line Threads
F2 comment between hb_threadwaitforall and
hb_mutexcreate moves with the span. Thread-locals via
`super::`: THREADS, MUTEX, THREAD_RUNTIME_NAMES. Free
names via `super::`: is_builtin, type_expr, types Expr,
Local, Sig, Ty, BRet. Closures capture only pattern
bindings / locals by reference (thread-local `.with`
setters, the sigs find/position predicates). Module
header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 948 (18 new p251 + 930 controls),
  PASS before and after in both modes, logs
  byte-identical. New live (normal mode; instrument
  rejects thread programs with the named
  `--instrument is not supported with threads` message,
  checked as such): threadStart @f() + join/@result +
  wait + self/id/ismain, name-string start + detach +
  waitforall, mutex create/lock (recursive, timeout)/
  unlock/eval, id(handle) + join; exact raw stdout with
  Chr(92) escapes, specific hbc_thread_*/hbc_mutex_*
  call markers. 14 rejects inside the span, both modes
  (start no-args/unknown/Main, join arity, wait type,
  self/id/ismain/waitforall arity, detach type,
  mutexcreate arity, mutexlock type, mutexunlock arity,
  mutexeval block).
- Assembler gate: 1,535 programs (1,517 + 18 new), 0
  differences both modes (1,156 .s instrument, 1,162
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (full touch): 9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate251/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 26 modules + 26
  notes (59 git status).

Next: type_expr Call arm 2,145 remaining — the second
threads/mutex half hb_mutexnotify..hb_pvalue 187 lines
(same guard design; hb_mutexnotify/notifyall is one
two-name block), or the eval..val run 294 auditing its
mixed conditions (args.len()/shape guards and repeated
names); check_stmts 935 still blocked by post-match
observe.
