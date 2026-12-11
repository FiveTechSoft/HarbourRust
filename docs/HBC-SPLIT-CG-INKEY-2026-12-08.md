# HBC split: `inkey` arm of `cg_expr_inner` -> `src/cg_inkey.rs` (round 103, 2026-12-09)

The `inkey` (`Inkey(n)` / `Inkey()` / `Inkey(0)`) `Expr::Call` arm of
`cg_expr_inner` WAS separable whole and moved to new `src/cg_inkey.rs`
(123 lines) as dispatcher `handles(id)` + `cg_inkey_builtin(...)`, body
verbatim, dedent 8. The arm (L15930-15934, 5 lines — the figure inherited
from round 102 was exact).

Audit (`~/workspace/hr-gate103/audit103.py`): unique among the 122 arms
of the match (filtered by the exact guard text
`is_builtin(id,"inkey") => {`, round-91 lesson — the same text also
appears in `type_expr` L8022, `apply_moves` L13838 and `expr_ty`
L17022, different functions, not this match); 0 return/break/continue,
braces 3/3, no nested fns, no `process::exit`, no string-continuation
lines; body indent histogram {12: 3}. The match closes as the last
statement (L16182, function L16183) — moot, the body has 0 returns.
The dispatcher sits exactly where the arm was (after the round-102
`cg_setcursor` dispatcher, before the `dirmake` arm).

Two design details, both anticipated in the task:

- The body uses `id` 0 times → the dispatcher takes NO `id` parameter
  (rounds 82-89, 91, 93-102 pattern); `handles(id: &str)` is
  one-parameter and preserves the plain `is_builtin(id,"inkey")` guard
  exactly. `args` 2 uses, `out` 2 uses; `env`/`sigs`/`strs`/`target`
  0 uses → `_` prefix. `args` keeps `&Vec<Expr>`.
- The body contains TWO closures — the round-103 caution, audited
  explicitly: `|a|num_fold::num_lit(a).map_or(false,|(x,_)|x==0.0)`
  (identifiers: a, false, map_or, num_fold, num_lit, x) and
  `|a|num_fold::inkey_literal_ms(a).expect("INKEY literal validated")`
  (identifiers: a, expect, inkey_literal_ms, num_fold, unwrap_or).
  Each takes `a` as its own parameter (bound by `map_or`/`map` on
  `args.first()`); neither mentions `args`, `env`, `sigs`, `strs`,
  `out`, `target`, `id` or `e` from the enclosing scope, so neither
  captures anything outside the moved body and both moved verbatim.
  `num_fold` resolves via `use super::{num_fold, ...}`
  (expr_low.rs precedent); `format!` is std.

Incident during the round: the first draft of the move script ended
the module-header string with `// \\n'` (a literal backslash + `n`),
which would have glued the `use super::{...}` line onto the final
comment line and commented it out. Caught by a junction test before
running the move (header must end with a real newline; 0 literal
backslashes in the evaluated header). Fixed to `// \n'` and re-verified
(`use-on-own-line: True`) before moving. Lesson: when a generated
module's header ends in a comment line, test the header/use junction
explicitly — a doubled backslash there is silent until the build.

Coverage (round-92 lesson): both branches verified on the before
binary BEFORE the move. The blocking branch was covered by fixtures
already in the list: tests/cursor-stdin/programs/keys.prg (4x `call
hbc_inkey_block_linux`: Inkey(0), Inkey(0.0), Inkey(0), Inkey(0)) and
tests/pty1/ok/p_inkey.prg (1x blocking). The timeout branch had NO
fixture in the list, so 5 probes were created in
`~/workspace/hr-gate103/probes/` and verified on the before binary
first: probe103-block.prg / probe103-block-f.prg (blocking, 1x each),
probe103-timeout.prg (Inkey(0.5) → `mov $500, %rdi` +
`call hbc_inkey`), probe103-noarg.prg (Inkey() → `mov $0, %rdi` +
`call hbc_inkey`), probe103-fold.prg (Inkey(0.1+0.1) → folded
`mov $200, %rdi` + `call hbc_inkey`). All five rc 0 in both modes.
Reachability verified against the `type_expr` guard at L8022-8036
before writing this (round-102 lesson): it admits 0-1 arguments; a
single argument must be a numeric literal 0.01–86400 s or literal zero
(blocking, ordinary Linux only); negative, NIL, non-numeric and runtime
(variable) timeouts are rejected before codegen, so the `.expect("INKEY
literal validated")` cannot fail on an accepted program, and the
`blocking` test (`num_lit(a) == 0.0`) matches the guard's own blocking
definition.

Verified: build OK 1m30s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; assembler gate (164 programs: round-102 list +
2 inkey fixtures + 5 probes): 0 differences in --instrument and in
normal mode (125 with .s in each mode); coverage re-verified identical
in the after .s (block 1x, timeout $500/$0/$200, keys.prg 4x,
p_inkey.prg 1x); hello + t1711 byte-exact in both modes (.s/.err/.rc
and execution output identical; the 4 .out diffs are only the embedded
before/after path, round-34 lesson, same as round 102, verified
normalizing); instrument manifest 1993/1993 (header instrument true,
gen/linux-full-instrument-r103/, 1993 rows audited pass=true), normal
1992/1993 (header instrument false; only FAIL tests/t230_registry_guard.prg,
the expected instrument-only guard); label audit 0 collisions
(533 templates, 1543 occurrences). Remote re-verified at the start and
end: 3657916, no change. Gate inputs and before binary in
~/workspace/hr-gate103/ (hbc-before, sha f006f37e…, hbc-before.rs,
audit103.py, move103.py, gate103.sh, bytecheck103.sh, list103.txt,
probes/). No commit, no push, no rebase. Accumulated unpushed patch:
10 modified files + 93 new notes + 78 new modules; real figure hbc.rs
52,081 (HEAD) -> 29,776 lines. HEAD local still 45f6b8ca; next push
must rebase onto 3657916. README and docs/BASELINE-2026-11-13.md intact.

Next candidate (round 104): the `dirmake` arm (now L15932-15958,
27 lines, guard `is_builtin(id,"dirmake")`): three branches by
argument type (Str/StrOwn with a `cg_value` + temp-free path, Dyn with
a runtime type check, and the empty-args / Windows-vs-Linux return
forms). It uses `args`, `env`, `sigs`, `strs`, `out` AND `target`
(all, no `_` prefix), `id` 0 times, and calls `cg_value` via
`super::` (cg_setcursor.rs precedent for `cg_expr`). Audit first
whether any `return`/`process::exit` hides in the Dyn branch, and
verify coverage of all three branches (Str, Dyn, empty-args) before
moving it.
