# HBC split, round 252 (2026-12-11): type_expr_call_mutex2

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 251: `type_expr` 2,181 lines,
almost all the single `Expr::Call` arm (2,145 lines), an
ordered run of `is_builtin` if-blocks each ending in a
return plus the user-call tail. This round takes the
second half of the threads/mutex/pvalue run split in
round 251: hb_mutexnotify..hb_pvalue, 187 lines
(L5309-L5495, between the round-251 dispatcher guard and
the user-call setup `let si = match
sigs.iter().position(...)`). It is the clean tramo: 6
blocks covering 7 names (hb_mutexnotify and
hb_mutexnotifyall share one two-name block), every
condition a pure `is_builtin` test (no mixed
args.len/shape guards; those checks live inside the
blocks), every block tail an unconditional return. The
alternative, the eval..val run (294 lines), has mixed
conditions (args.len/shape guards, repeated names) to
audit, so it waits.

## Move

One dispatcher guard in the caller at the span's old
position (5 lines), disjoining the 6 verbatim block
conditions in original order (the first condition is
itself the notify/notifyall two-name disjunction, kept
verbatim), then `return
type_expr_call_mutex2::type_expr_call_mutex2(id, args,
env, sigs, n);`, so no-match falls to the user-call
setup exactly as before and match order is untouched.
The 187 lines moved verbatim modulo a uniform 8-space
dedent to new `src/type_expr_call_mutex2.rs` (267 lines
with header): `pub(crate) fn type_expr_call_mutex2(id:
&str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut
Vec<Sig>, n: usize) -> Result<Ty, String>`. `mod
type_expr_call_mutex2;` after `mod
type_expr_call_thread;`. hbc.rs 16,485 -> 16,304 (-181
net); type_expr 2,181 -> 1,999; Call arm 2,145 -> 1,963.

Audit: no blank lines, no multiline-string continuations
(min indent 12, 0 odd-quote lines); inverse check in
move252.py 0 of 187 lines different before writing. 33
`return`, 0 break, 0 continue; returns and `?`
propagations equivalent because the helper returns the
same `Result<Ty, String>` and the caller returns its
value directly. Every block tail is an unconditional
block-level `return Ok(...)` (Dyn, Bool, Bool, Bool,
Bool, Dyn), so the helper's trailing `unreachable!` is
dead by construction (the guard held, so one re-tested
condition holds and its block returns), not a new
failure mode. `is_builtin` is pure for a fixed id (reads
the USER_FUNC_NAMES thread-local, compares names,
mutates nothing; nothing between guard and re-test
mutates it), so the duplicated tests cannot change
outcome or state. Thread-locals via `super::`: THREADS,
MUTEX, CUR_FN, ROOT_PARAMS, IN_BLOCK. Free names via
`super::`: is_builtin, type_expr, fd2c_ix, ty_name,
types Expr, Local, Sig, Ty. Closures capture only
pattern bindings / locals by reference (thread-local
`.with` setters/getters, the ROOT_PARAMS map_or closure,
the sigs find predicate). Module header carries no
hbc.rs line numbers.

## Verification

- Coverage probes: 968 (20 new p252 + 948 controls),
  PASS before and after in both modes, logs
  byte-identical. New live threadrun (normal mode;
  instrument rejects thread programs with the named
  `--instrument is not supported with threads` message,
  checked as such): notify enqueued + subscribe,
  notifyall late subscriber sees nothing (@val
  untouched), notify no-value, subscribenow flush +
  timeout untouched then subscribe, threadOnce
  block/claim/later, queueInfo empty/queued/1-arg/drain;
  hb_PValue live in both modes (args, out-of-range NIL,
  main NIL); exact raw stdout with Chr(92) escapes,
  specific hbc_mutex_*/hbc_thread_once_* call markers.
  15 rejects inside the span, both modes (notify
  arity/type/value, subscribe arity/timeout/byref,
  subscribenow arity/dyn, once arity/control/block,
  queueinfo arity/byref, pvalue arity/index).
- Assembler gate: 1,555 programs (1,535 + 20 new), 0
  differences both modes (1,157 .s instrument, 1,167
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
  ~/workspace/hr-gate252/ (before-tree rsync excluding
  target/.git/gen, hbc.rs byte-identical to pre-move).
  On bfe6bb1 uncommitted: 7 modified + 27 modules + 27
  notes (61 git status).

Next: type_expr Call arm 1,963 remaining — the eval..val
run 294 lines auditing its mixed conditions
(args.len/shape guards and repeated names), or a cleaner
pure run such as dtos..ascan 184 lines (array-any
is_builtin conditions to audit); check_stmts 935 still
blocked by post-match observe.
