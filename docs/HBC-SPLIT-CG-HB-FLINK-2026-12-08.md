# HBC split: `hb_flink` family arm of `cg_expr_inner` — round 90 (2026-12-09)

The `hb_flink`/`hb_flinksym`/`hb_flinkread`/`hb_memowrit`/`hb_dircreate`/
`ferror` arm of `cg_expr_inner` WAS separable whole and moved to new
`src/cg_hb_flink.rs` (119 lines) as dispatcher `handles(id)` + 
`cg_hb_flink_builtin(id, args, env, sigs, strs, out, target)`, body
verbatim. The arm (L15887-15915, 29 lines — the figure inherited from
round 89 was exact this time, unlike `hb_cstr` 34≠61 and `padr` 24≠73).

Audit (`~/workspace/hr-gate90/audit90.py`): arm unique among the 122
top-level arms of the match; 0 `return`/`break`/`continue`, 0 bare `e`
in the body, `id` 7 times, `args` 4 times; braces 18/18; no nested fns;
the only closures are `|b|` (guard, stays in `handles`) and `|v|` (the
`THREADS` check), neither shadows `e`; no string-continuation lines, so
no round-79 dedent hazard. The dispatcher arm sits exactly where the arm
was (after the `cg_ctod` dispatcher, before `transform`).

Deviations from the rounds 82-89 shape (documented in the module
header):

- The body uses `id` 7 times (all `is_builtin(id, ...)` guards), so the
  dispatcher DOES take `id: &str` — the first such case since round 81.
  The body never clones `id` into a `String`, so `&str` suffices
  (round-81 lesson; no E0308). `args` keeps the exact bound type
  `&Vec<Expr>` (round-76 lesson).
- The body calls `process::exit(1)` under `THREADS` (old L15888) —
  moved verbatim with identical effect, and the module has its own
  `use std::process;` (round-75 precedent: hbc.rs imports it privately
  at L130, so a child module cannot rely on `super::process`;
  `cg_generic_call_builtins.rs` does exactly this). `THREADS` resolves
  via `super::THREADS` (same precedent as `cg_valtype.rs`).
- The dedent is the usual 8 spaces (12 -> 4): every body line starts
  with 12 spaces — NOT the 4-space dedent of rounds 84/89, where the
  body sat inside an extra `if` (round-89 lesson: verify the real indent
  level before fixing the dedent). Inverse check: 0 lines different.
- The arm has a guard, so no final `unreachable!` arm is needed — the
  match keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)`
  arm.

hbc.rs 29,911 -> 29,884 lines (29-line arm replaced by 1 dispatch line,
+1 `mod cg_hb_flink;` line).

Assembler gate: sample of 76 programs (`~/workspace/hr-gate90/list90.txt`:
round-89 list of 66 + all 10 `tests/flink-linux/programs/*.prg` +
t1523/t1534/t1711 + hello + general): 0 differences in `--instrument`
and in normal mode (61 with `.s` in each mode). Branch coverage
(before `.s`, `--instrument`): `call hbc_flink_cstr` in 150 places,
`hbc_flink_pair` 57, `hbc_flink_read` 13, `hbc_flink_memo` 8,
`hbc_flink_dir` 7, `hbc_ferror_value` 98 occurrences in the flink
cluster, `.Lflink*` labels 1312. Note the arm IS exercised in
`--instrument` mode too (links.prg compiles rc 0 with 41 `hbc_flink`
references in both modes), so the round-67 worry does not bite here —
but the gate ran in both modes anyway.

Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
output identical; the 4 `.out` diffs are only the embedded before/after
path, round-34 lesson, verified normalizing the path).

New note `docs/HBC-SPLIT-CG-HB-FLINK-2026-12-08.md`. Next candidate:
the `transform` arm, verified in the current tree at L15889-15939
(51 lines), with its own study — then the `hb_sha1`/`hb_hmac_sha1`
arm (now L15940).

Verified: build OK 1m31s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; instrument manifest 1993/1993 (header
instrument true; gen/linux-full-instrument-r90/); normal 1992/1993
(header instrument false; only FAIL tests/t230_registry_guard.prg,
the expected instrument-only guard). Label audit 0 collisions
(533 templates, 1543 occurrences). Gate inputs and before binary in
`~/workspace/hr-gate90/` (hbc-before, sha 8724e10e…; hbc-before.rs
reconstructed as the exact inverse of the move — diff against the new
tree shows only the arm region + the `mod` line). Accumulated unpushed
patch: 10 modified files + 80 new notes + 65 new modules; real figure
hbc.rs 52,081 (HEAD) -> 29,884 lines. HEAD local still 45f6b8ca;
remote re-verified at the start and end: 3657916 (no change). No
rebase, commit or push; next push must rebase onto 3657916. README and
docs/BASELINE-2026-11-13.md intact. Round 91 started (`transform` arm).
